package com.hitsync.replay;

import com.mojang.authlib.GameProfile;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.GuiDownloadTerrain;
import net.minecraft.client.gui.GuiMainMenu;
import net.minecraft.client.multiplayer.WorldClient;
import net.minecraft.entity.Entity;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.server.integrated.IntegratedServer;
import net.minecraft.util.BlockPos;
import net.minecraft.util.MathHelper;
import net.minecraft.world.GameRules;
import net.minecraft.world.WorldServer;
import net.minecraft.world.WorldSettings;
import net.minecraft.world.WorldType;
import net.minecraft.world.storage.ISaveFormat;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

public class ReplayPlayer {
    public static final String WORLD_FOLDER = "hitsync_replay";
    private static final String FLAT_PRESET = "3;minecraft:bedrock,2*minecraft:dirt,minecraft:grass;1;";
    private static final float[] SPEEDS = {0.1F, 0.25F, 0.5F, 1.0F, 2.0F, 4.0F};

    private static ReplayData data;
    private static int viewKey;
    private static boolean pending;
    private static boolean active;
    private static boolean paused;
    private static double playhead;
    private static int speedIndex = 3;
    private static double offX, offY, offZ;
    private static int waitTicks;
    private static int cleanTicks;
    private static final Map<Integer, ReplayEntity> entities = new HashMap<Integer, ReplayEntity>();

    public static boolean isActive() {
        return active || pending;
    }

    public static void begin(ReplayData d, int key) {
        Minecraft mc = Minecraft.getMinecraft();
        if (d == null || d.frames.isEmpty()) return;
        data = d;
        viewKey = key;
        pending = true;
        active = false;
        paused = false;
        playhead = 0;
        speedIndex = 3;
        waitTicks = 0;
        cleanTicks = 0;
        entities.clear();

        ISaveFormat saves = mc.getSaveLoader();
        saves.flushCache();
        saves.deleteWorldDirectory(WORLD_FOLDER);

        WorldSettings settings = new WorldSettings(0L, WorldSettings.GameType.CREATIVE, false, false, WorldType.FLAT);
        settings.setWorldName(FLAT_PRESET);
        settings.enableCommands();
        mc.launchIntegratedServer(WORLD_FOLDER, "HitSync Replay", settings);
    }

    public static void onClientTick() {
        Minecraft mc = Minecraft.getMinecraft();
        if (pending) {
            if (mc.theWorld != null && mc.thePlayer != null && !(mc.currentScreen instanceof GuiDownloadTerrain)) {
                if (++waitTicks >= 10) setup(mc);
            }
            return;
        }
        if (!active) return;
        if (mc.theWorld == null || mc.thePlayer == null) {
            cleanup();
            return;
        }

        mc.thePlayer.setInvisible(true);
        mc.thePlayer.capabilities.isFlying = true;
        mc.theWorld.setWorldTime(6000L);
        if (++cleanTicks >= 40) {
            cleanTicks = 0;
            clearServerMobs(mc);
        }
        if (!(mc.currentScreen instanceof GuiReplayViewer)) {
            mc.displayGuiScreen(new GuiReplayViewer());
        }

        int last = data.frames.size() - 1;
        boolean advancing = false;
        if (!paused) {
            playhead += SPEEDS[speedIndex];
            advancing = true;
            if (playhead >= last) {
                playhead = last;
                paused = true;
            }
        }
        apply(false, advancing);

        ReplayEntity view = entities.get(viewKey);
        if (view != null && mc.getRenderViewEntity() != view) {
            mc.setRenderViewEntity(view);
        }
    }

    public static void onRenderTick(float partialTicks) {
        if (!active) return;
        ReplayEntity view = entities.get(viewKey);
        if (view == null || viewKey == ReplayData.SELF_KEY) return;
        ReplayEntity target = entities.get(ReplayData.SELF_KEY);
        if (target == null || target.isInvisible()) return;

        double vx = view.lastTickPosX + (view.posX - view.lastTickPosX) * partialTicks;
        double vy = view.lastTickPosY + (view.posY - view.lastTickPosY) * partialTicks + view.getEyeHeight();
        double vz = view.lastTickPosZ + (view.posZ - view.lastTickPosZ) * partialTicks;
        double tx = target.lastTickPosX + (target.posX - target.lastTickPosX) * partialTicks;
        double ty = target.lastTickPosY + (target.posY - target.lastTickPosY) * partialTicks + target.getEyeHeight();
        double tz = target.lastTickPosZ + (target.posZ - target.lastTickPosZ) * partialTicks;

        double dx = tx - vx;
        double dy = ty - vy;
        double dz = tz - vz;
        double horizontal = Math.sqrt(dx * dx + dz * dz);
        float yaw = (float) (Math.atan2(dz, dx) * 180.0D / Math.PI) - 90.0F;
        float pitch = (float) -(Math.atan2(dy, horizontal) * 180.0D / Math.PI);

        view.rotationYaw = yaw;
        view.prevRotationYaw = yaw;
        view.rotationPitch = pitch;
        view.prevRotationPitch = pitch;
        view.rotationYawHead = yaw;
        view.prevRotationYawHead = yaw;
    }

    private static void setup(Minecraft mc) {
        pending = false;
        BlockPos spawn = mc.theWorld.getSpawnPoint();
        double baseX = spawn.getX() + 0.5D;
        double baseZ = spawn.getZ() + 0.5D;
        double baseY = 4.0D;

        ReplayData.Frame firstFrame = data.frames.get(0);
        ReplayData.EntityFrame first = firstFrame.find(ReplayData.SELF_KEY);
        if (first == null && !firstFrame.entities.isEmpty()) first = firstFrame.entities.get(0);
        if (first != null) {
            offX = baseX - first.x;
            offY = baseY - first.y;
            offZ = baseZ - first.z;
        } else {
            offX = baseX;
            offY = baseY;
            offZ = baseZ;
        }

        clearServerMobs(mc);

        mc.thePlayer.capabilities.allowFlying = true;
        mc.thePlayer.capabilities.isFlying = true;
        mc.thePlayer.sendPlayerAbilities();
        mc.thePlayer.setPosition(baseX, baseY + 40.0D, baseZ);
        mc.thePlayer.setInvisible(true);
        mc.gameSettings.thirdPersonView = 0;

        int fakeId = -200000;
        for (ReplayData.EntityInfo info : data.infos) {
            GameProfile profile = new GameProfile(parseUuid(info.uuid), info.name == null || info.name.isEmpty() ? "Player" : info.name);
            ReplayEntity e = new ReplayEntity(mc.theWorld, profile, info.key);
            mc.theWorld.addEntityToWorld(fakeId--, e);
            entities.put(info.key, e);
        }

        active = true;
        playhead = 0;
        paused = false;
        apply(true, false);

        ReplayEntity view = entities.get(viewKey);
        if (view != null) mc.setRenderViewEntity(view);
        mc.displayGuiScreen(new GuiReplayViewer());
    }

    private static void clearServerMobs(Minecraft mc) {
        final IntegratedServer server = mc.getIntegratedServer();
        if (server == null) return;
        server.addScheduledTask(new Runnable() {
            @Override
            public void run() {
                WorldServer world = server.worldServerForDimension(0);
                if (world == null) return;
                GameRules rules = world.getGameRules();
                rules.setOrCreateGameRule("doMobSpawning", "false");
                rules.setOrCreateGameRule("doDaylightCycle", "false");
                world.setWorldTime(6000L);
                for (Entity e : new ArrayList<Entity>(world.loadedEntityList)) {
                    if (!(e instanceof EntityPlayer)) e.setDead();
                }
            }
        });
    }

    private static UUID parseUuid(String s) {
        try {
            if (s != null && !s.isEmpty()) return UUID.fromString(s);
        } catch (IllegalArgumentException ignored) {
        }
        return UUID.randomUUID();
    }

    private static void apply(boolean snap, boolean advancing) {
        int last = data.frames.size() - 1;
        int i = MathHelper.floor_double(playhead);
        if (i < 0) i = 0;
        if (i > last) i = last;
        int j = Math.min(i + 1, last);
        float t = (float) (playhead - i);
        ReplayData.Frame a = data.frames.get(i);
        ReplayData.Frame b = data.frames.get(j);

        for (Map.Entry<Integer, ReplayEntity> en : entities.entrySet()) {
            ReplayEntity e = en.getValue();
            ReplayData.EntityFrame fa = a.find(en.getKey());
            ReplayData.EntityFrame fb = b.find(en.getKey());
            if (fa == null) {
                e.setInvisible(true);
                continue;
            }
            if (fb == null) fb = fa;
            e.setInvisible(false);

            double oldX = e.posX;
            double oldZ = e.posZ;
            float oldSwing = e.swingProgress;
            e.prevPosX = e.posX;
            e.prevPosY = e.posY;
            e.prevPosZ = e.posZ;
            e.prevRenderYawOffset = e.renderYawOffset;
            e.prevRotationYawHead = e.rotationYawHead;

            double x = lerp(fa.x, fb.x, t) + offX;
            double y = lerp(fa.y, fb.y, t) + offY;
            double z = lerp(fa.z, fb.z, t) + offZ;
            e.setPosition(x, y, z);
            e.rotationYaw = lerpAngle(fa.yaw, fb.yaw, t);
            e.rotationPitch = (float) lerp(fa.pitch, fb.pitch, t);
            e.rotationYawHead = lerpAngle(fa.yawHead, fb.yawHead, t);
            e.renderYawOffset = lerpAngle(fa.bodyYaw, fb.bodyYaw, t);

            e.hurtTime = fa.hurtTime;
            e.maxHurtTime = 10;
            e.attackedAtYaw = fa.attackedAtYaw;

            float swing = fb.swing >= fa.swing ? (float) lerp(fa.swing, fb.swing, t) : fa.swing;
            e.prevSwingProgress = oldSwing;
            e.swingProgress = swing;
            e.isSwingInProgress = swing > 0.0F;

            e.setSneaking(fa.sneaking);
            for (int k = 0; k < 5; k++) {
                e.setCurrentItemOrArmor(k, fa.equipment[k]);
            }

            e.prevLimbSwingAmount = e.limbSwingAmount;
            if (advancing) {
                double dx = x - oldX;
                double dz = z - oldZ;
                float f = MathHelper.sqrt_double(dx * dx + dz * dz) * 4.0F;
                if (f > 1.0F) f = 1.0F;
                e.limbSwingAmount += (f - e.limbSwingAmount) * 0.4F;
                e.limbSwing += e.limbSwingAmount;
            }

            if (snap) {
                e.lastTickPosX = e.prevPosX = e.posX;
                e.lastTickPosY = e.prevPosY = e.posY;
                e.lastTickPosZ = e.prevPosZ = e.posZ;
                e.prevRotationYaw = e.rotationYaw;
                e.prevRotationPitch = e.rotationPitch;
                e.prevRotationYawHead = e.rotationYawHead;
                e.prevRenderYawOffset = e.renderYawOffset;
                e.prevSwingProgress = e.swingProgress;
                e.prevLimbSwingAmount = e.limbSwingAmount;
            }
        }
    }

    private static double lerp(double a, double b, float t) {
        return a + (b - a) * t;
    }

    private static float lerpAngle(float a, float b, float t) {
        return a + MathHelper.wrapAngleTo180_float(b - a) * t;
    }

    public static void togglePause() {
        if (!active) return;
        if (paused && playhead >= data.frames.size() - 1) playhead = 0;
        paused = !paused;
    }

    public static void seek(double ticks) {
        seekTo(playhead + ticks);
    }

    public static void seekTo(double tick) {
        if (!active) return;
        int last = data.frames.size() - 1;
        playhead = Math.max(0, Math.min(last, tick));
        apply(true, false);
    }

    public static void step(int dir) {
        if (!active) return;
        paused = true;
        seekTo(Math.floor(playhead) + dir);
    }

    public static void restart() {
        if (!active) return;
        paused = false;
        seekTo(0);
    }

    public static void changeSpeed(int dir) {
        speedIndex = Math.max(0, Math.min(SPEEDS.length - 1, speedIndex + dir));
    }

    public static float speed() {
        return SPEEDS[speedIndex];
    }

    public static boolean isPaused() {
        return paused;
    }

    public static double playhead() {
        return playhead;
    }

    public static int length() {
        return data == null ? 0 : data.frames.size();
    }

    public static String viewName() {
        if (data == null) return "";
        ReplayData.EntityInfo info = data.info(viewKey);
        return info == null ? "?" : info.name;
    }

    public static ReplayData.HudFrame currentHud() {
        if (data == null || data.frames.isEmpty()) return null;
        int i = Math.max(0, Math.min(data.frames.size() - 1, MathHelper.floor_double(playhead)));
        return data.frames.get(i).hud;
    }

    public static void exit() {
        Minecraft mc = Minecraft.getMinecraft();
        cleanup();
        if (mc.theWorld != null) {
            mc.theWorld.sendQuittingDisconnectingPacket();
            mc.loadWorld((WorldClient) null);
        }
        mc.displayGuiScreen(new GuiReplayList(new GuiMainMenu()));
    }

    private static void cleanup() {
        active = false;
        pending = false;
        paused = false;
        entities.clear();
        data = null;
    }
}
