package com.hitsync.replay;

import com.mojang.authlib.GameProfile;
import net.minecraft.client.entity.EntityOtherPlayerMP;
import net.minecraft.util.ResourceLocation;
import net.minecraft.world.World;

public class ReplayEntity extends EntityOtherPlayerMP {
    public final int key;
    private ResourceLocation customSkin;
    private String customSkinType;

    public ReplayEntity(World world, GameProfile profile, int key) {
        super(world, profile);
        this.key = key;
        this.noClip = true;
    }

    public void setCustomSkin(ResourceLocation skin, String skinType) {
        this.customSkin = skin;
        this.customSkinType = skinType;
    }

    @Override
    public ResourceLocation getLocationSkin() {
        return customSkin != null ? customSkin : super.getLocationSkin();
    }

    @Override
    public boolean hasSkin() {
        return customSkin != null || super.hasSkin();
    }

    @Override
    public String getSkinType() {
        return customSkinType != null ? customSkinType : super.getSkinType();
    }

    @Override
    public void onUpdate() {
    }

    @Override
    public void onLivingUpdate() {
    }

    @Override
    public boolean canBeCollidedWith() {
        return false;
    }

    @Override
    public boolean canBePushed() {
        return false;
    }
}
