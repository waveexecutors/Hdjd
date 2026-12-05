package com.hitsync.replay;

import net.minecraft.item.ItemStack;
import net.minecraft.nbt.CompressedStreamTools;
import net.minecraft.nbt.NBTTagCompound;
import net.minecraft.nbt.NBTTagList;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

public class ReplayData {
    public static final int FORMAT = 1;
    public static final int SELF_KEY = -1;

    public static class EntityInfo {
        public int key;
        public String name;
        public String uuid;
        public boolean self;
        public byte[] skin;
        public String skinType = "default";
    }

    public static class EntityFrame {
        public int key;
        public double x, y, z;
        public float yaw, pitch, yawHead, bodyYaw, attackedAtYaw, swing;
        public int hurtTime;
        public boolean sneaking;
        public final ItemStack[] equipment = new ItemStack[5];
    }

    public static class HudFrame {
        public float health, maxHealth, absorption, saturation, xpBar;
        public int food, xpLevel, armor, hurtTime, currentItem;
        public final ItemStack[] hotbar = new ItemStack[9];
    }

    public static class Frame {
        public final List<EntityFrame> entities = new ArrayList<EntityFrame>();
        public HudFrame hud;

        public EntityFrame find(int key) {
            for (EntityFrame f : entities) {
                if (f.key == key) return f;
            }
            return null;
        }
    }

    public final List<EntityInfo> infos = new ArrayList<EntityInfo>();
    public final List<Frame> frames = new ArrayList<Frame>();
    public String source = "";
    public long created;
    public long worldTime = 6000L;
    public int snapX, snapY, snapZ, sizeX, sizeY, sizeZ;
    public int[] blocks;

    public EntityInfo info(int key) {
        for (EntityInfo i : infos) {
            if (i.key == key) return i;
        }
        return null;
    }

    public void save(File file) throws IOException {
        NBTTagCompound root = new NBTTagCompound();
        root.setInteger("format", FORMAT);
        root.setString("source", source);
        root.setLong("created", created);
        root.setLong("worldTime", worldTime);
        if (blocks != null) {
            NBTTagCompound w = new NBTTagCompound();
            w.setInteger("x", snapX);
            w.setInteger("y", snapY);
            w.setInteger("z", snapZ);
            w.setInteger("sx", sizeX);
            w.setInteger("sy", sizeY);
            w.setInteger("sz", sizeZ);
            w.setIntArray("b", blocks);
            root.setTag("world", w);
        }

        NBTTagList infoList = new NBTTagList();
        for (EntityInfo i : infos) {
            NBTTagCompound c = new NBTTagCompound();
            c.setInteger("key", i.key);
            c.setString("name", i.name == null ? "" : i.name);
            c.setString("uuid", i.uuid == null ? "" : i.uuid);
            c.setBoolean("self", i.self);
            c.setString("skinType", i.skinType == null ? "default" : i.skinType);
            if (i.skin != null) c.setByteArray("skin", i.skin);
            infoList.appendTag(c);
        }
        root.setTag("infos", infoList);

        NBTTagList frameList = new NBTTagList();
        for (Frame f : frames) {
            NBTTagCompound fc = new NBTTagCompound();
            NBTTagList el = new NBTTagList();
            for (EntityFrame e : f.entities) {
                el.appendTag(writeEntity(e));
            }
            fc.setTag("e", el);
            if (f.hud != null) fc.setTag("h", writeHud(f.hud));
            frameList.appendTag(fc);
        }
        root.setTag("frames", frameList);

        FileOutputStream out = new FileOutputStream(file);
        try {
            CompressedStreamTools.writeCompressed(root, out);
        } finally {
            out.close();
        }
    }

    public static ReplayData load(File file) throws IOException {
        NBTTagCompound root;
        FileInputStream in = new FileInputStream(file);
        try {
            root = CompressedStreamTools.readCompressed(in);
        } finally {
            in.close();
        }
        ReplayData d = new ReplayData();
        d.source = root.getString("source");
        d.created = root.getLong("created");
        d.worldTime = root.hasKey("worldTime") ? root.getLong("worldTime") : 6000L;
        if (root.hasKey("world")) {
            NBTTagCompound w = root.getCompoundTag("world");
            d.snapX = w.getInteger("x");
            d.snapY = w.getInteger("y");
            d.snapZ = w.getInteger("z");
            d.sizeX = w.getInteger("sx");
            d.sizeY = w.getInteger("sy");
            d.sizeZ = w.getInteger("sz");
            d.blocks = w.getIntArray("b");
            if (d.blocks.length != d.sizeX * d.sizeY * d.sizeZ) d.blocks = null;
        }

        NBTTagList infoList = root.getTagList("infos", 10);
        for (int i = 0; i < infoList.tagCount(); i++) {
            NBTTagCompound c = infoList.getCompoundTagAt(i);
            EntityInfo info = new EntityInfo();
            info.key = c.getInteger("key");
            info.name = c.getString("name");
            info.uuid = c.getString("uuid");
            info.self = c.getBoolean("self");
            info.skinType = c.hasKey("skinType") ? c.getString("skinType") : "default";
            if (c.hasKey("skin")) info.skin = c.getByteArray("skin");
            d.infos.add(info);
        }

        NBTTagList frameList = root.getTagList("frames", 10);
        for (int i = 0; i < frameList.tagCount(); i++) {
            NBTTagCompound fc = frameList.getCompoundTagAt(i);
            Frame f = new Frame();
            NBTTagList el = fc.getTagList("e", 10);
            for (int j = 0; j < el.tagCount(); j++) {
                f.entities.add(readEntity(el.getCompoundTagAt(j)));
            }
            if (fc.hasKey("h")) f.hud = readHud(fc.getCompoundTag("h"));
            d.frames.add(f);
        }
        return d;
    }

    private static NBTTagCompound writeEntity(EntityFrame e) {
        NBTTagCompound c = new NBTTagCompound();
        c.setInteger("k", e.key);
        c.setDouble("x", e.x);
        c.setDouble("y", e.y);
        c.setDouble("z", e.z);
        c.setFloat("yaw", e.yaw);
        c.setFloat("pitch", e.pitch);
        c.setFloat("yh", e.yawHead);
        c.setFloat("by", e.bodyYaw);
        c.setFloat("ay", e.attackedAtYaw);
        c.setFloat("sw", e.swing);
        c.setInteger("ht", e.hurtTime);
        c.setBoolean("sn", e.sneaking);
        c.setTag("eq", writeStacks(e.equipment));
        return c;
    }

    private static EntityFrame readEntity(NBTTagCompound c) {
        EntityFrame e = new EntityFrame();
        e.key = c.getInteger("k");
        e.x = c.getDouble("x");
        e.y = c.getDouble("y");
        e.z = c.getDouble("z");
        e.yaw = c.getFloat("yaw");
        e.pitch = c.getFloat("pitch");
        e.yawHead = c.getFloat("yh");
        e.bodyYaw = c.getFloat("by");
        e.attackedAtYaw = c.getFloat("ay");
        e.swing = c.getFloat("sw");
        e.hurtTime = c.getInteger("ht");
        e.sneaking = c.getBoolean("sn");
        readStacks(c.getTagList("eq", 10), e.equipment);
        return e;
    }

    private static NBTTagCompound writeHud(HudFrame h) {
        NBTTagCompound c = new NBTTagCompound();
        c.setFloat("hp", h.health);
        c.setFloat("mhp", h.maxHealth);
        c.setFloat("ab", h.absorption);
        c.setFloat("sat", h.saturation);
        c.setFloat("xpb", h.xpBar);
        c.setInteger("food", h.food);
        c.setInteger("lvl", h.xpLevel);
        c.setInteger("arm", h.armor);
        c.setInteger("ht", h.hurtTime);
        c.setInteger("cur", h.currentItem);
        c.setTag("hb", writeStacks(h.hotbar));
        return c;
    }

    private static HudFrame readHud(NBTTagCompound c) {
        HudFrame h = new HudFrame();
        h.health = c.getFloat("hp");
        h.maxHealth = c.getFloat("mhp");
        h.absorption = c.getFloat("ab");
        h.saturation = c.getFloat("sat");
        h.xpBar = c.getFloat("xpb");
        h.food = c.getInteger("food");
        h.xpLevel = c.getInteger("lvl");
        h.armor = c.getInteger("arm");
        h.hurtTime = c.getInteger("ht");
        h.currentItem = c.getInteger("cur");
        readStacks(c.getTagList("hb", 10), h.hotbar);
        return h;
    }

    private static NBTTagList writeStacks(ItemStack[] stacks) {
        NBTTagList list = new NBTTagList();
        for (int i = 0; i < stacks.length; i++) {
            if (stacks[i] != null) {
                NBTTagCompound c = new NBTTagCompound();
                stacks[i].writeToNBT(c);
                c.setByte("s", (byte) i);
                list.appendTag(c);
            }
        }
        return list;
    }

    private static void readStacks(NBTTagList list, ItemStack[] into) {
        for (int i = 0; i < list.tagCount(); i++) {
            NBTTagCompound c = list.getCompoundTagAt(i);
            int s = c.getByte("s");
            if (s >= 0 && s < into.length) {
                into[s] = ItemStack.loadItemStackFromNBT(c);
            }
        }
    }
}
