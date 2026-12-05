package com.hitsync.replay;

import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.FontRenderer;
import net.minecraft.client.gui.Gui;
import net.minecraft.client.renderer.GlStateManager;
import net.minecraft.client.renderer.RenderHelper;
import net.minecraft.item.ItemStack;
import net.minecraft.util.MathHelper;
import net.minecraft.util.ResourceLocation;

public class HudRenderer extends Gui {
    private static final ResourceLocation WIDGETS = new ResourceLocation("textures/gui/widgets.png");
    private static final ResourceLocation ICONS = new ResourceLocation("textures/gui/icons.png");

    public void render(Minecraft mc, int width, int height, ReplayData.HudFrame f) {
        GlStateManager.enableBlend();
        GlStateManager.tryBlendFuncSeparate(770, 771, 1, 0);
        GlStateManager.color(1.0F, 1.0F, 1.0F, 1.0F);

        // Hotbar
        mc.getTextureManager().bindTexture(WIDGETS);
        float oldZ = this.zLevel;
        this.zLevel = -90.0F;
        drawTexturedModalRect(width / 2 - 91, height - 22, 0, 0, 182, 22);
        drawTexturedModalRect(width / 2 - 91 - 1 + f.currentItem * 20, height - 22 - 1, 0, 22, 24, 22);
        this.zLevel = oldZ;

        GlStateManager.enableRescaleNormal();
        RenderHelper.enableGUIStandardItemLighting();
        for (int i = 0; i < 9; i++) {
            ItemStack stack = f.hotbar[i];
            if (stack == null) continue;
            int x = width / 2 - 90 + i * 20 + 2;
            int y = height - 16 - 3;
            mc.getRenderItem().renderItemAndEffectIntoGUI(stack, x, y);
            mc.getRenderItem().renderItemOverlayIntoGUI(mc.fontRendererObj, stack, x, y, null);
        }
        RenderHelper.disableStandardItemLighting();
        GlStateManager.disableRescaleNormal();

        GlStateManager.enableBlend();
        GlStateManager.tryBlendFuncSeparate(770, 771, 1, 0);
        GlStateManager.color(1.0F, 1.0F, 1.0F, 1.0F);
        mc.getTextureManager().bindTexture(ICONS);

        // Experience bar
        int left = width / 2 - 91;
        int xpTop = height - 32 + 3;
        drawTexturedModalRect(left, xpTop, 0, 64, 182, 5);
        int filled = (int) (f.xpBar * 183.0F);
        if (filled > 0) drawTexturedModalRect(left, xpTop, 0, 69, Math.min(filled, 182), 5);

        // Health
        int top = height - 39;
        int health = MathHelper.ceiling_float_int(f.health);
        float maxHealth = Math.max(f.maxHealth, 1.0F);
        float absorb = f.absorption;
        int healthRows = MathHelper.ceiling_float_int((maxHealth + absorb) / 2.0F / 10.0F);
        int rowHeight = Math.max(10 - (healthRows - 2), 3);
        boolean highlight = f.hurtTime > 0 && (f.hurtTime / 3) % 2 == 1;
        float absorbRemaining = absorb;
        int hearts = MathHelper.ceiling_float_int((maxHealth + absorb) / 2.0F);
        for (int i = hearts - 1; i >= 0; --i) {
            int row = MathHelper.ceiling_float_int((float) (i + 1) / 10.0F) - 1;
            int x = left + i % 10 * 8;
            int y = top - row * rowHeight;
            drawTexturedModalRect(x, y, highlight ? 25 : 16, 0, 9, 9);
            if (absorbRemaining > 0.0F) {
                if (absorbRemaining == absorb && absorb % 2.0F == 1.0F) {
                    drawTexturedModalRect(x, y, 16 + 153, 0, 9, 9);
                } else {
                    drawTexturedModalRect(x, y, 16 + 144, 0, 9, 9);
                }
                absorbRemaining -= 2.0F;
            } else {
                if (i * 2 + 1 < health) {
                    drawTexturedModalRect(x, y, 16 + 36, 0, 9, 9);
                } else if (i * 2 + 1 == health) {
                    drawTexturedModalRect(x, y, 16 + 45, 0, 9, 9);
                }
            }
        }

        // Armor
        if (f.armor > 0) {
            int leftHeight = 39 + healthRows * rowHeight;
            if (rowHeight != 10) leftHeight += 10 - rowHeight;
            int armorTop = height - leftHeight;
            for (int i = 1; i < 20; i += 2) {
                int x = left + (i - 1) / 2 * 8;
                if (i < f.armor) {
                    drawTexturedModalRect(x, armorTop, 34, 9, 9, 9);
                } else if (i == f.armor) {
                    drawTexturedModalRect(x, armorTop, 25, 9, 9, 9);
                } else {
                    drawTexturedModalRect(x, armorTop, 16, 9, 9, 9);
                }
            }
        }

        // Food
        int right = width / 2 + 91;
        for (int i = 0; i < 10; i++) {
            int idx = i * 2 + 1;
            int x = right - i * 8 - 9;
            drawTexturedModalRect(x, top, 16, 27, 9, 9);
            if (idx < f.food) {
                drawTexturedModalRect(x, top, 52, 27, 9, 9);
            } else if (idx == f.food) {
                drawTexturedModalRect(x, top, 61, 27, 9, 9);
            }
        }

        // Experience level
        if (f.xpLevel > 0) {
            FontRenderer fr = mc.fontRendererObj;
            String s = String.valueOf(f.xpLevel);
            int x = (width - fr.getStringWidth(s)) / 2;
            int y = height - 31 - 4;
            fr.drawString(s, x + 1, y, 0);
            fr.drawString(s, x - 1, y, 0);
            fr.drawString(s, x, y + 1, 0);
            fr.drawString(s, x, y - 1, 0);
            fr.drawString(s, x, y, 8453920);
        }

        GlStateManager.color(1.0F, 1.0F, 1.0F, 1.0F);
    }
}
