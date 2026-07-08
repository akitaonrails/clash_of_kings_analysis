package org.cocos2dx.lib;

import android.content.Context;
import android.opengl.ETC1Util;
import android.util.Log;
import java.io.FileInputStream;
import java.io.InputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;

/* JADX INFO: loaded from: classes7.dex */
public class Cocos2dxETCLoader {
    private static final String ASSETS_PATH = "assets/";
    private static Context context;

    private static native void nativeSetTextureInfo(int i, int i2, byte[] bArr, int i3);

    public static boolean loadTexture(String str) {
        ETC1Util.ETC1Texture eTC1TextureCreateTexture;
        InputStream inputStreamOpen;
        if (!ETC1Util.isETC1Supported() || str.length() == 0) {
            return false;
        }
        try {
            if (str.charAt(0) == '/') {
                inputStreamOpen = new FileInputStream(str);
            } else {
                if (str.startsWith(ASSETS_PATH)) {
                    str = str.substring(7);
                }
                inputStreamOpen = context.getAssets().open(str);
            }
            eTC1TextureCreateTexture = ETC1Util.createTexture(inputStreamOpen);
            inputStreamOpen.close();
        } catch (Exception unused) {
            Log.d("Cocos2dx", "Unable to create texture for " + str);
            eTC1TextureCreateTexture = null;
        }
        if (eTC1TextureCreateTexture == null) {
            return false;
        }
        try {
            int width = eTC1TextureCreateTexture.getWidth();
            int height = eTC1TextureCreateTexture.getHeight();
            int iRemaining = eTC1TextureCreateTexture.getData().remaining();
            byte[] bArr = new byte[iRemaining];
            ByteBuffer byteBufferWrap = ByteBuffer.wrap(bArr);
            byteBufferWrap.order(ByteOrder.nativeOrder());
            byteBufferWrap.put(eTC1TextureCreateTexture.getData());
            nativeSetTextureInfo(width, height, bArr, iRemaining);
            return true;
        } catch (Exception e) {
            Log.d("invoke native function error", e.toString());
            return false;
        }
    }

    public static void setContext(Context context2) {
        context = context2;
    }
}
