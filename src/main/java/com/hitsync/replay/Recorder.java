package com.hitsync.replay;

import net.minecraft.client.Minecraft;
import net.minecraft.client.entity.EntityPlayerSP;
import net.minecraft.client.multiplayer.ServerData;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.item.ItemStack;
import net.minecraft.util.ChatComponentText;

import java.io.File;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class Recorder {
    private static final double RANGE = 64.0D;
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
    }

    private static void ensureInfo(int key, EntityPlayer p, boolean self) {
        if (data.info(key) != null) return;
        ReplayData.EntityInfo info = new ReplayData.EntityInfo();
        info.key = key;
        info.name = p.getName();
        info.uuid = p.getUniqueID() == null ? "" : p.getUniqueID().toString();
        info.self = self;
        data.infos.add(info);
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
