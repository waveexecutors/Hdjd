package com.hitsync.replay;

import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.GuiButton;
import net.minecraft.client.gui.GuiIngameMenu;
import net.minecraft.client.gui.GuiMainMenu;
import net.minecraftforge.client.event.GuiScreenEvent;
import net.minecraftforge.client.event.RenderGameOverlayEvent;
import net.minecraftforge.client.event.RenderHandEvent;
import net.minecraftforge.event.world.WorldEvent;
import net.minecraftforge.fml.common.eventhandler.SubscribeEvent;
import net.minecraftforge.fml.common.gameevent.TickEvent;

public class ClientEvents {
    private static final int REC_BUTTON = 48531;
    private static final int REPLAYS_BUTTON = 48532;

    @SubscribeEvent
    public void onClientTick(TickEvent.ClientTickEvent event) {
        if (event.phase != TickEvent.Phase.END) return;
        Recorder.tick();
        ReplayPlayer.onClientTick();
    }

    @SubscribeEvent
    public void onRenderTick(TickEvent.RenderTickEvent event) {
        if (event.phase == TickEvent.Phase.START) {
            ReplayPlayer.onRenderTick(event.renderTickTime);
        }
    }

    @SubscribeEvent
    public void onInitGui(GuiScreenEvent.InitGuiEvent.Post event) {
        if (event.gui instanceof GuiIngameMenu && !ReplayPlayer.isActive()) {
            event.buttonList.add(new GuiButton(REC_BUTTON, event.gui.width / 2 - 100, event.gui.height / 4 + 128, recLabel()));
        } else if (event.gui instanceof GuiMainMenu) {
            event.buttonList.add(new GuiButton(REPLAYS_BUTTON, event.gui.width / 2 + 104, event.gui.height / 4 + 48, 70, 20, "Replays"));
        }
    }

    @SubscribeEvent
    public void onAction(GuiScreenEvent.ActionPerformedEvent.Pre event) {
        if (event.gui instanceof GuiIngameMenu && event.button.id == REC_BUTTON) {
            if (Recorder.isRecording()) {
                Recorder.stop();
            } else {
                Recorder.start();
            }
            event.button.displayString = recLabel();
            event.setCanceled(true);
        } else if (event.gui instanceof GuiMainMenu && event.button.id == REPLAYS_BUTTON) {
            Minecraft.getMinecraft().displayGuiScreen(new GuiReplayList(event.gui));
            event.setCanceled(true);
        }
    }

    private static String recLabel() {
        if (Recorder.isRecording()) {
            return "§cStop Recording §7(" + (Recorder.frameCount() / 20) + "s)";
        }
        return "§aStart Recording";
    }

    @SubscribeEvent
    public void onOverlayPre(RenderGameOverlayEvent.Pre event) {
        if (!ReplayPlayer.isActive()) return;
        switch (event.type) {
            case HOTBAR:
            case HEALTH:
            case FOOD:
            case EXPERIENCE:
            case ARMOR:
            case AIR:
            case HEALTHMOUNT:
            case JUMPBAR:
                event.setCanceled(true);
                break;
            default:
                break;
        }
    }

    @SubscribeEvent
    public void onOverlayPost(RenderGameOverlayEvent.Post event) {
        if (event.type != RenderGameOverlayEvent.ElementType.ALL || !Recorder.isRecording()) return;
        Minecraft mc = Minecraft.getMinecraft();
        int secs = Recorder.frameCount() / 20;
        String text = "§c● REC §f" + String.format("%02d:%02d", secs / 60, secs % 60);
        int w = event.resolution.getScaledWidth();
        mc.fontRendererObj.drawStringWithShadow(text, w - mc.fontRendererObj.getStringWidth(text) - 4, 4, 0xFFFFFF);
    }

    @SubscribeEvent
    public void onRenderHand(RenderHandEvent event) {
        if (ReplayPlayer.isActive()) event.setCanceled(true);
    }

    @SubscribeEvent
    public void onWorldUnload(WorldEvent.Unload event) {
        if (event.world.isRemote && Recorder.isRecording()) {
            Recorder.stop();
        }
    }
}
