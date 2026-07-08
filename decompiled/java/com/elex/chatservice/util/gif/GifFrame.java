package com.elex.chatservice.util.gif;

import android.graphics.Bitmap;

/* JADX INFO: loaded from: classes3.dex */
public class GifFrame {
    public int delay;
    public Bitmap image;
    public GifFrame nextFrame = null;

    public GifFrame(Bitmap bitmap, int i) {
        this.image = bitmap;
        this.delay = i;
    }
}
