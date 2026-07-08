package com.elex.ecg.chatui.ninepatch.decoder;

import android.content.res.Resources;
import android.graphics.Bitmap;
import android.graphics.NinePatch;
import android.graphics.Rect;
import android.graphics.drawable.NinePatchDrawable;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes3.dex */
public enum BitmapType {
    NinePatch { // from class: com.elex.ecg.chatui.ninepatch.decoder.BitmapType.1
        @Override // com.elex.ecg.chatui.ninepatch.decoder.BitmapType
        public NinePatchChunk createChunk(Bitmap bitmap) {
            return NinePatchChunk.parse(bitmap.getNinePatchChunk());
        }
    },
    RawNinePatch { // from class: com.elex.ecg.chatui.ninepatch.decoder.BitmapType.2
        @Override // com.elex.ecg.chatui.ninepatch.decoder.BitmapType
        protected NinePatchChunk createChunk(Bitmap bitmap) {
            try {
                return NinePatchChunk.createChunkFromRawBitmap(bitmap, false);
            } catch (DivLengthException unused) {
                return NinePatchChunk.createEmptyChunk();
            } catch (WrongPaddingException unused2) {
                return NinePatchChunk.createEmptyChunk();
            }
        }

        @Override // com.elex.ecg.chatui.ninepatch.decoder.BitmapType
        protected Bitmap modifyBitmap(Resources resources, Bitmap bitmap, NinePatchChunk ninePatchChunk) {
            Bitmap bitmapCreateBitmap = Bitmap.createBitmap(bitmap, 1, 1, bitmap.getWidth() - 2, bitmap.getHeight() - 2);
            int i = resources.getDisplayMetrics().densityDpi;
            float density = i / bitmap.getDensity();
            if (density == 1.0f) {
                return bitmapCreateBitmap;
            }
            Bitmap bitmapCreateScaledBitmap = Bitmap.createScaledBitmap(bitmapCreateBitmap, Math.round(bitmapCreateBitmap.getWidth() * density), Math.round(bitmapCreateBitmap.getHeight() * density), true);
            bitmapCreateScaledBitmap.setDensity(i);
            ninePatchChunk.padding = new Rect(Math.round(ninePatchChunk.padding.left * density), Math.round(ninePatchChunk.padding.top * density), Math.round(ninePatchChunk.padding.right * density), Math.round(ninePatchChunk.padding.bottom * density));
            recalculateDivs(density, ninePatchChunk.xDivs);
            recalculateDivs(density, ninePatchChunk.yDivs);
            return bitmapCreateScaledBitmap;
        }

        private void recalculateDivs(float f, ArrayList<Div> arrayList) {
            for (Div div : arrayList) {
                div.start = Math.round(div.start * f);
                div.stop = Math.round(div.stop * f);
            }
        }
    },
    PlainImage { // from class: com.elex.ecg.chatui.ninepatch.decoder.BitmapType.3
        @Override // com.elex.ecg.chatui.ninepatch.decoder.BitmapType
        protected NinePatchChunk createChunk(Bitmap bitmap) {
            return NinePatchChunk.createEmptyChunk();
        }
    },
    NULL { // from class: com.elex.ecg.chatui.ninepatch.decoder.BitmapType.4
        @Override // com.elex.ecg.chatui.ninepatch.decoder.BitmapType
        protected NinePatchDrawable createNinePatchDrawable(Resources resources, Bitmap bitmap, String str) {
            return null;
        }
    };

    protected Bitmap modifyBitmap(Resources resources, Bitmap bitmap, NinePatchChunk ninePatchChunk) {
        return bitmap;
    }

    protected NinePatchChunk createChunk(Bitmap bitmap) {
        return NinePatchChunk.createEmptyChunk();
    }

    public static BitmapType determineBitmapType(Bitmap bitmap) {
        if (bitmap == null) {
            return NULL;
        }
        byte[] ninePatchChunk = bitmap.getNinePatchChunk();
        if (ninePatchChunk != null && NinePatch.isNinePatchChunk(ninePatchChunk)) {
            return NinePatch;
        }
        if (NinePatchChunk.isRawNinePatchBitmap(bitmap)) {
            return RawNinePatch;
        }
        return PlainImage;
    }

    public static NinePatchDrawable getNinePatchDrawable(Resources resources, Bitmap bitmap, String str) {
        return determineBitmapType(bitmap).createNinePatchDrawable(resources, bitmap, str);
    }

    protected NinePatchDrawable createNinePatchDrawable(Resources resources, Bitmap bitmap, String str) {
        NinePatchChunk ninePatchChunkCreateChunk = createChunk(bitmap);
        return new NinePatchDrawable(resources, modifyBitmap(resources, bitmap, ninePatchChunkCreateChunk), ninePatchChunkCreateChunk.toBytes(), ninePatchChunkCreateChunk.padding, str);
    }
}
