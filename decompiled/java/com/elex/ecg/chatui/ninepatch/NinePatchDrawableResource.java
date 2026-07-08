package com.elex.ecg.chatui.ninepatch;

import android.graphics.drawable.NinePatchDrawable;
import com.bumptech.glide.load.engine.Initializable;
import com.bumptech.glide.load.resource.drawable.DrawableResource;

/* JADX INFO: loaded from: classes3.dex */
public class NinePatchDrawableResource extends DrawableResource<NinePatchDrawable> implements Initializable {
    @Override // com.bumptech.glide.load.resource.drawable.DrawableResource, com.bumptech.glide.load.engine.Initializable
    public void initialize() {
    }

    @Override // com.bumptech.glide.load.engine.Resource
    public void recycle() {
    }

    public NinePatchDrawableResource(NinePatchDrawable ninePatchDrawable) {
        super(ninePatchDrawable);
    }

    @Override // com.bumptech.glide.load.engine.Resource
    public Class<NinePatchDrawable> getResourceClass() {
        return NinePatchDrawable.class;
    }

    @Override // com.bumptech.glide.load.engine.Resource
    public int getSize() {
        if (this.drawable == 0) {
            return 1;
        }
        return Math.max(1, ((NinePatchDrawable) this.drawable).getIntrinsicWidth() * ((NinePatchDrawable) this.drawable).getIntrinsicHeight() * 4);
    }
}
