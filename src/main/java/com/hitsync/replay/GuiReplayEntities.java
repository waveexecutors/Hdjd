package com.hitsync.replay;

import net.minecraft.client.gui.GuiButton;
import net.minecraft.client.gui.GuiScreen;

import java.io.File;
import java.io.IOException;

public class GuiReplayEntities extends GuiScreen {
    private static final int PER_PAGE = 7;
    private final GuiScreen parent;
    private final File file;
    private ReplayData data;
    private String error;
    private int page;

    public GuiReplayEntities(GuiScreen parent, File file) {
        this.parent = parent;
        this.file = file;
        try {
            data = ReplayData.load(file);
            if (data.frames.isEmpty()) error = "This replay is empty.";
        } catch (Exception e) {
            e.printStackTrace();
            error = "Failed to load: " + e.getMessage();
        }
    }

    @Override
    public void initGui() {
        buttonList.clear();
        int count = data == null || error != null ? 0 : data.infos.size();
        int pages = Math.max(1, (count + PER_PAGE - 1) / PER_PAGE);
        if (page >= pages) page = pages - 1;
        if (page < 0) page = 0;

        int start = page * PER_PAGE;
        for (int k = 0; k < PER_PAGE && start + k < count; k++) {
            ReplayData.EntityInfo info = data.infos.get(start + k);
            String label = info.self ? info.name + " §a(You)" : info.name;
            buttonList.add(new GuiButton(100 + k, width / 2 - 100, 52 + k * 22, 200, 20, label));
        }

        int by = height - 28;
        GuiButton prev = new GuiButton(1, width / 2 - 154, by, 50, 20, "<");
        GuiButton next = new GuiButton(2, width / 2 + 104, by, 50, 20, ">");
        prev.enabled = page > 0;
        next.enabled = page < pages - 1;
        buttonList.add(prev);
        buttonList.add(next);
        buttonList.add(new GuiButton(0, width / 2 - 100, by, 200, 20, "Back"));
    }

    @Override
    protected void actionPerformed(GuiButton button) throws IOException {
        if (!button.enabled) return;
        switch (button.id) {
            case 0:
                mc.displayGuiScreen(parent);
                return;
            case 1:
                page--;
                initGui();
                return;
            case 2:
                page++;
                initGui();
                return;
            default:
                int idx = page * PER_PAGE + button.id - 100;
                if (button.id >= 100 && data != null && idx >= 0 && idx < data.infos.size()) {
                    ReplayPlayer.begin(data, data.infos.get(idx).key);
                }
        }
    }

    @Override
    public void drawScreen(int mouseX, int mouseY, float partialTicks) {
        drawDefaultBackground();
        String name = file.getName();
        if (name.endsWith(".hsr")) name = name.substring(0, name.length() - 4);
        drawCenteredString(fontRendererObj, name, width / 2, 12, 0xFFFFFF);
        if (error != null) {
            drawCenteredString(fontRendererObj, error, width / 2, height / 2 - 10, 0xFF5555);
        } else {
            drawCenteredString(fontRendererObj, "Source: " + data.source + "  |  Duration: " + String.format("%.1f", data.frames.size() / 20.0F) + "s", width / 2, 25, 0xAAAAAA);
            drawCenteredString(fontRendererObj, "Choose whose vision to view:", width / 2, 38, 0xFFFF55);
        }
        super.drawScreen(mouseX, mouseY, partialTicks);
    }
}
