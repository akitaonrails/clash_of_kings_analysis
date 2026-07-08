package com.elex.ecg.chatui.ninepatch;

import android.content.Context;
import android.graphics.drawable.NinePatchDrawable;
import com.bumptech.glide.load.Options;
import com.bumptech.glide.load.ResourceDecoder;
import com.bumptech.glide.load.engine.Resource;
import com.elex.ecg.chatui.ninepatch.decoder.NinePatchChunk;
import java.io.IOException;
import java.io.InputStream;

/* JADX INFO: loaded from: classes3.dex */
public class StreamNinePatchDecoder implements ResourceDecoder<InputStream, NinePatchDrawable> {
    private final Context context;

    @Override // com.bumptech.glide.load.ResourceDecoder
    public boolean handles(InputStream inputStream, Options options) throws IOException {
        return true;
    }

    public StreamNinePatchDecoder(Context context) {
        this.context = context;
    }

    @Override // com.bumptech.glide.load.ResourceDecoder
    public Resource<NinePatchDrawable> decode(InputStream inputStream, int i, int i2, Options options) throws IOException {
        return new NinePatchDrawableResource(NinePatchChunk.create9PatchDrawable(this.context, inputStream, 240, null));
    }
}
