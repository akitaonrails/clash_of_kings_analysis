package com.elex.ecg.chatui.ninepatch.decoder;

import android.content.res.Resources;
import android.graphics.Bitmap;
import android.graphics.Rect;
import android.graphics.drawable.NinePatchDrawable;

/* JADX INFO: loaded from: classes3.dex */
public class ImageLoadingResult {
    public final Bitmap bitmap;
    public final NinePatchChunk chunk;

    protected ImageLoadingResult(Bitmap bitmap, NinePatchChunk ninePatchChunk) {
        this.bitmap = bitmap;
        this.chunk = ninePatchChunk;
    }

    public NinePatchDrawable getNinePatchDrawable(Resources resources, String str) {
        if (this.bitmap == null) {
            return null;
        }
        if (this.chunk == null) {
            return new NinePatchDrawable(resources, this.bitmap, null, new Rect(), str);
        }
        return new NinePatchDrawable(resources, this.bitmap, this.chunk.toBytes(), this.chunk.padding, str);
    }
}
