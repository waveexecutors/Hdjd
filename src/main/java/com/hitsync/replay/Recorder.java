package com.hitsync.replay;

import net.minecraft.block.Block;
import net.minecraft.client.Minecraft;
import net.minecraft.client.entity.AbstractClientPlayer;
import net.minecraft.client.multiplayer.WorldClient;
import net.minecraft.client.renderer.GlStateManager;
import net.minecraft.client.renderer.texture.ITextureObject;
import net.minecraft.client.entity.EntityPlayerSP;
import net.minecraft.client.multiplayer.ServerData;
import net.minecraft.entity.Entity;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.item.ItemStack;
import net.minecraft.util.BlockPos;
import net.minecraft.util.ChatComponentText;
import net.minecraft.util.MathHelper;
import net.minecraft.util.ResourceLocation;
import org.lwjgl.BufferUtils;
import org.lwjgl.opengl.GL11;
import org.lwjgl.opengl.GL12;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;

import java.io.File;
import java.nio.IntBuffer;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class Recorder {
    private static final double RANGE = 64.0D;
    private static final int SNAP_RADIUS = 48;
    private static final int SNAP_DOWN = 20;
    private static final int SNAP_UP = 28;
    private static ReplayData data;
    private static boolean recording;

    public static boolean isRecording() {
        return recording;
    }

    public static int frameCount() {
        return data == null ? 0 : data.frames.size();
    }

    public static File replayDir() {
        return new File(Minecraft.getMinecraft().mcDataDir, "hitsync-replays");
    }

    public static void start() {
        Minecraft mc = Minecraft.getMinecraft();
        if (recording || mc.theWorld == null || mc.thePlayer == null) return;
        data = new ReplayData();
        data.created = System.currentTimeMillis();
        ServerData sd = mc.getCurrentServerData();
        data.source = mc.isSingleplayer() ? "Singleplayer" : (sd != null ? sd.serverIP : "Multiplayer");
        data.worldTime = mc.theWorld.getWorldTime();
        snapshot(mc.theWorld, mc.thePlayer);
        recording = true;
        chat("§aRecording started.");
    }

    public static void stop() {
        if (!recording) return;
        recording = false;
        ReplayData d = data;
        data = null;
        if (d == null || d.frames.isEmpty()) {
            chat("§cNothing was recorded.");
            return;
        }
        File dir = replayDir();
        if (!dir.exists()) dir.mkdirs();
        String name = "replay_" + new SimpleDateFormat("yyyy-MM-dd_HH-mm-ss").format(new Date(d.created)) + ".hsr";
        try {
            d.save(new File(dir, name));
            chat("§aSaved replay §f" + name + "§a (" + String.format("%.1f", d.frames.size() / 20.0F) + "s).");
        } catch (Exception e) {
            e.printStackTrace();
            chat("§cFailed to save replay: " + e.getMessage());
        }
    }

    public static void tick() {
        if (!recording) return;
        Minecraft mc = Minecraft.getMinecraft();
        if (mc.theWorld == null || mc.thePlayer == null) return;
        EntityPlayerSP me = mc.thePlayer;
        ReplayData.Frame frame = new ReplayData.Frame();
        frame.entities.add(capture(me, ReplayData.SELF_KEY));
        ensureInfo(ReplayData.SELF_KEY, me, true);

        List<EntityPlayer> players = new ArrayList<EntityPlayer>(mc.theWorld.playerEntities);
        for (EntityPlayer p : players) {
            if (p == me || p.isDead) continue;
            if (me.getDistanceToEntity(p) > RANGE) continue;
            frame.entities.add(capture(p, p.getEntityId()));
            ensureInfo(p.getEntityId(), p, false);
        }

        frame.hud = captureHud(me);
        data.frames.add(frame);

        if (data.frames.size() % 10 == 1) {
            for (ReplayData.EntityInfo info : data.infos) {
                if (info.skin != null) continue;
                EntityPlayer p = info.self ? me : null;
                if (p == null) {
                    Entity e = mc.theWorld.getEntityByID(info.key);
                    if (e instanceof EntityPlayer) p = (EntityPlayer) e;
                }
                if (p instanceof AbstractClientPlayer) captureSkin(info, (AbstractClientPlayer) p);
            }
        }
    }

    private static void snapshot(WorldClient world, EntityPlayer me) {
        int cx = MathHelper.floor_double(me.posX);
        int cy = MathHelper.floor_double(me.posY);
        int cz = MathHelper.floor_double(me.posZ);
        int minY = Math.max(0, cy - SNAP_DOWN);
        int maxY = Math.min(255, cy + SNAP_UP);
        data.snapX = cx - SNAP_RADIUS;
        data.snapY = minY;
        data.snapZ = cz - SNAP_RADIUS;
        data.sizeX = SNAP_RADIUS * 2 + 1;
        data.sizeY = maxY - minY + 1;
        data.sizeZ = SNAP_RADIUS * 2 + 1;
        int[] blocks = new int[data.sizeX * data.sizeY * data.sizeZ];
        int i = 0;
        for (int y = 0; y < data.sizeY; y++) {
            for (int z = 0; z < data.sizeZ; z++) {
                for (int x = 0; x < data.sizeX; x++) {
                    blocks[i++] = Block.getStateId(world.getBlockState(new BlockPos(data.snapX + x, data.snapY + y, data.snapZ + z)));
                }
            }
        }
        data.blocks = blocks;
    }

    private static void captureSkin(ReplayData.EntityInfo info, AbstractClientPlayer p) {
        info.skinType = p.getSkinType();
        if (!p.hasSkin()) return;
        try {
            ResourceLocation loc = p.getLocationSkin();
            ITextureObject tex = Minecraft.getMinecraft().getTextureManager().getTexture(loc);
            if (tex == null) return;
            GlStateManager.bindTexture(tex.getGlTextureId());
            int w = GL11.glGetTexLevelParameteri(GL11.GL_TEXTURE_2D, 0, GL11.GL_TEXTURE_WIDTH);
            int h = GL11.glGetTexLevelParameteri(GL11.GL_TEXTURE_2D, 0, GL11.GL_TEXTURE_HEIGHT);
            if (w <= 0 || h <= 0 || w > 1024 || h > 1024) return;
            IntBuffer buf = BufferUtils.createIntBuffer(w * h);
            GL11.glGetTexImage(GL11.GL_TEXTURE_2D, 0, GL12.GL_BGRA, GL12.GL_UNSIGNED_INT_8_8_8_8_REV, buf);
            int[] px = new int[w * h];
            buf.get(px);
            BufferedImage img = new BufferedImage(w, h, BufferedImage.TYPE_INT_ARGB);
            img.setRGB(0, 0, w, h, px, 0, w);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            ImageIO.write(img, "png", out);
            info.skin = out.toByteArray();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private static void ensureInfo(int key, EntityPlayer p, boolean self) {
        if (data.info(key) != null) return;
        ReplayData.EntityInfo info = new ReplayData.EntityInfo();
        info.key = key;
        info.name = p.getName();
        info.uuid = p.getUniqueID() == null ? "" : p.getUniqueID().toString();
        info.self = self;
        data.infos.add(info);
        if (p instanceof AbstractClientPlayer) captureSkin(info, (AbstractClientPlayer) p);
    }

    private static ReplayData.EntityFrame capture(EntityPlayer p, int key) {
        ReplayData.EntityFrame f = new ReplayData.EntityFrame();
        f.key = key;
        f.x = p.posX;
        f.y = p.posY;
        f.z = p.posZ;
        f.yaw = p.rotationYaw;
        f.pitch = p.rotationPitch;
        f.yawHead = p.rotationYawHead;
        f.bodyYaw = p.renderYawOffset;
        f.attackedAtYaw = p.attackedAtYaw;
        f.swing = p.swingProgress;
        f.hurtTime = p.hurtTime;
        f.sneaking = p.isSneaking();
        for (int i = 0; i < 5; i++) {
            f.equipment[i] = ItemStack.copyItemStack(p.getEquipmentInSlot(i));
        }
        return f;
    }

    private static ReplayData.HudFrame captureHud(EntityPlayerSP me) {
        ReplayData.HudFrame h = new ReplayData.HudFrame();
        h.health = me.getHealth();
        h.maxHealth = me.getMaxHealth();
        h.absorption = me.getAbsorptionAmount();
        h.food = me.getFoodStats().getFoodLevel();
        h.saturation = me.getFoodStats().getSaturationLevel();
        h.xpLevel = me.experienceLevel;
        h.xpBar = me.experience;
        h.armor = me.getTotalArmorValue();
        h.hurtTime = me.hurtTime;
        h.currentItem = me.inventory.currentItem;
        for (int i = 0; i < 9; i++) {
            h.hotbar[i] = ItemStack.copyItemStack(me.inventory.mainInventory[i]);
        }
        return h;
    }

    private static void chat(String msg) {
        Minecraft mc = Minecraft.getMinecraft();
        if (mc.thePlayer != null) {
            mc.thePlayer.addChatMessage(new ChatComponentText("§7[§cHitSync§7] " + msg));
        }
    }
}
