package com.hitsync.replay;

import net.minecraft.client.gui.GuiButton;
import net.minecraft.client.gui.GuiScreen;
import org.lwjgl.Sys;

import java.io.File;
import java.io.FilenameFilter;
import java.io.IOException;
import java.util.Arrays;
import java.util.Comparator;

public class GuiReplayList extends GuiScreen {
    private static final int PER_PAGE = 7;
    private final GuiScreen parent;
    private File[] files = new File[0];
    private int page;

    public GuiReplayList(GuiScreen parent) {
        this.parent = parent;
    }

    @Override
    public void initGui() {
        File dir = Recorder.replayDir();
        if (!dir.exists()) dir.mkdirs();
        File[] list = dir.listFiles(new FilenameFilter() {
            @Override
            public boolean accept(File d, String name) {
                return name.endsWith(".hsr");
            }
        });
        if (list == null) list = new File[0];
        Arrays.sort(list, new Comparator<File>() {
            @Override
            public int compare(File a, File b) {
                return Long.compare(b.lastModified(), a.lastModified());
            }
        });
        files = list;
        int pages = Math.max(1, (files.length + PER_PAGE - 1) / PER_PAGE);
        if (page >= pages) page = pages - 1;
        if (page < 0) page = 0;

        buttonList.clear();
        int start = page * PER_PAGE;
        for (int k = 0; k < PER_PAGE && start + k < files.length; k++) {
            File f = files[start + k];
            buttonList.add(new GuiButton(100 + k, width / 2 - 120, 40 + k * 22, 240, 20, label(f)));
        }

        int by = height - 28;
        GuiButton prev = new GuiButton(1, width / 2 - 154, by, 50, 20, "<");
        GuiButton next = new GuiButton(2, width / 2 + 104, by, 50, 20, ">");
        prev.enabled = page > 0;
        next.enabled = page < pages - 1;
        buttonList.add(prev);
        buttonList.add(next);
        buttonList.add(new GuiButton(3, width / 2 - 100, by, 98, 20, "Open Folder"));
        buttonList.add(new GuiButton(0, width / 2 + 2, by, 98, 20, "Done"));
    }

    private static String label(File f) {
        String name = f.getName();
        if (name.endsWith(".hsr")) name = name.substring(0, name.length() - 4);
        return name + " §7(" + Math.max(1, f.length() / 1024) + " KB)";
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
            case 3:
                Sys.openURL("file://" + Recorder.replayDir().getAbsolutePath());
                return;
            default:
                int idx = page * PER_PAGE + button.id - 100;
                if (button.id >= 100 && idx >= 0 && idx < files.length) {
                    mc.displayGuiScreen(new GuiReplayEntities(this, files[idx]));
                }
        }
    }

    @Override
    public void drawScreen(int mouseX, int mouseY, float partialTicks) {
        drawDefaultBackground();
        drawCenteredString(fontRendererObj, "HitSync Replays", width / 2, 15, 0xFFFFFF);
        if (files.length == 0) {
            drawCenteredString(fontRendererObj, "No replays yet. Start recording from the pause menu.", width / 2, height / 2 - 10, 0xAAAAAA);
        } else {
            int pages = Math.max(1, (files.length + PER_PAGE - 1) / PER_PAGE);
            drawCenteredString(fontRendererObj, "Page " + (page + 1) + "/" + pages, width / 2, 27, 0xAAAAAA);
        }
        super.drawScreen(mouseX, mouseY, partialTicks);
    }
}
