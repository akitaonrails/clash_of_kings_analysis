package com.elex.chatservice.view.allianceshare.util;

import android.content.Context;
import com.bumptech.glide.Glide;
import com.bumptech.glide.GlideBuilder;
import com.bumptech.glide.Registry;
import com.bumptech.glide.load.engine.cache.DiskCache;
import com.bumptech.glide.load.engine.cache.DiskLruCacheWrapper;
import com.bumptech.glide.module.GlideModule;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.db.DBHelper;

/* JADX INFO: loaded from: classes3.dex */
public class ChatServiceGlideModule implements GlideModule {
    @Override // com.bumptech.glide.module.RegistersComponents
    public void registerComponents(Context context, Glide glide, Registry registry) {
    }

    @Override // com.bumptech.glide.module.AppliesOptions
    public void applyOptions(Context context, GlideBuilder glideBuilder) {
        glideBuilder.setDiskCache(new DiskCache.Factory() { // from class: com.elex.chatservice.view.allianceshare.util.ChatServiceGlideModule.1
            @Override // com.bumptech.glide.load.engine.cache.DiskCache.Factory
            public DiskCache build() {
                return DiskLruCacheWrapper.get(DBHelper.getLocalDirectoryFile(ChatServiceController.hostActivity, "alliance_share_image"), 262144000L);
            }
        });
    }
}
