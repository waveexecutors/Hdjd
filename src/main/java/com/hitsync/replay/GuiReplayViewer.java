package com.hitsync.replay;

import net.minecraft.client.gui.GuiScreen;
import org.lwjgl.input.Keyboard;

import java.io.IOException;

public class GuiReplayViewer extends GuiScreen {
    private final HudRenderer hud = new HudRenderer();
    private boolean showHelp = true;

    @Override
    public boolean doesGuiPauseGame() {
        return false;
    }

    @Override
    public void drawScreen(int mouseX, int mouseY, float partialTicks) {
        ReplayData.HudFrame frame = ReplayPlayer.currentHud();
        if (frame != null) hud.render(mc, width, height, frame);

        int length = Math.max(1, ReplayPlayer.length() - 1);
        double head = ReplayPlayer.playhead();
        String status = "§cPOV: §f" + ReplayPlayer.viewName()
                + " §7| §f" + String.format("%.1f", head / 20.0D) + "s / " + String.format("%.1f", length / 20.0D) + "s"
                + " §7| §fx" + ReplayPlayer.speed()
                + (ReplayPlayer.isPaused() ? " §e[PAUSED]" : "");
        drawString(fontRendererObj, status, 4, 4, 0xFFFFFF);

        drawRect(4, 15, width - 4, 18, 0x80000000);
        int barWidth = (int) ((width - 8) * (head / length));
        drawRect(4, 15, 4 + barWidth, 18, 0xFFFF5555);

        if (!ReplayPlayer.isWorldReady()) {
            drawCenteredString(fontRendererObj, "Loading recorded world...", width / 2, height / 2 - 20, 0xFFFF55);
        }
        if (showHelp) {
            drawString(fontRendererObj, "SPACE pause  ←/→ seek 5s  ,/. frame  ↑/↓ speed  R restart  H hide  ESC exit", 4, 22, 0xAAAAAA);
        }
        super.drawScreen(mouseX, mouseY, partialTicks);
    }

    @Override
    protected void keyTyped(char typedChar, int keyCode) throws IOException {
        switch (keyCode) {
            case Keyboard.KEY_ESCAPE:
                ReplayPlayer.exit();
                break;
            case Keyboard.KEY_SPACE:
                ReplayPlayer.togglePause();
                break;
            case Keyboard.KEY_LEFT:
                ReplayPlayer.seek(-100);
                break;
            case Keyboard.KEY_RIGHT:
                ReplayPlayer.seek(100);
                break;
            case Keyboard.KEY_COMMA:
                ReplayPlayer.step(-1);
                break;
            case Keyboard.KEY_PERIOD:
                ReplayPlayer.step(1);
                break;
            case Keyboard.KEY_UP:
                ReplayPlayer.changeSpeed(1);
                break;
            case Keyboard.KEY_DOWN:
                ReplayPlayer.changeSpeed(-1);
                break;
            case Keyboard.KEY_R:
                ReplayPlayer.restart();
                break;
            case Keyboard.KEY_H:
                showHelp = !showHelp;
                break;
            default:
                break;
        }
    }

    @Override
    protected void mouseClicked(int mouseX, int mouseY, int mouseButton) throws IOException {
        if (mouseButton == 0 && mouseY >= 12 && mouseY <= 21 && mouseX >= 4 && mouseX <= width - 4) {
            double frac = (mouseX - 4) / (double) (width - 8);
            ReplayPlayer.seekTo(frac * Math.max(1, ReplayPlayer.length() - 1));
            return;
        }
        super.mouseClicked(mouseX, mouseY, mouseButton);
    }
}
