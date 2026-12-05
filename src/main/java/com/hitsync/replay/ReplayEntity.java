package com.hitsync.replay;

import com.mojang.authlib.GameProfile;
import net.minecraft.client.entity.EntityOtherPlayerMP;
import net.minecraft.world.World;

public class ReplayEntity extends EntityOtherPlayerMP {
    public final int key;

    public ReplayEntity(World world, GameProfile profile, int key) {
        super(world, profile);
        this.key = key;
        this.noClip = true;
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
