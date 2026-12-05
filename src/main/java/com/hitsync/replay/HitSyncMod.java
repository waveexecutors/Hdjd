package com.hitsync.replay;

import net.minecraftforge.common.MinecraftForge;
import net.minecraftforge.fml.common.Mod;
import net.minecraftforge.fml.common.event.FMLInitializationEvent;

@Mod(modid = HitSyncMod.MODID, name = "HitSync Replay", version = HitSyncMod.VERSION, clientSideOnly = true, acceptedMinecraftVersions = "[1.8.9]")
public class HitSyncMod {
    public static final String MODID = "hitsyncreplay";
    public static final String VERSION = "1.0.0";

    @Mod.EventHandler
    public void init(FMLInitializationEvent event) {
        MinecraftForge.EVENT_BUS.register(new ClientEvents());
    }
}
