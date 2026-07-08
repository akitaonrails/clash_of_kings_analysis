package com.elex.chatservice.util;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.NinePatch;
import android.graphics.Rect;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.NinePatchDrawable;
import com.elex.chatservice.chatui.log.SDKLog;
import com.google.common.base.Ascii;
import java.io.ByteArrayOutputStream;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.lang.reflect.Field;
import org.apache.commons.io.IOUtils;

/* JADX INFO: loaded from: classes3.dex */
public class NinePatchUtils {
    private static final int NO_COLOR = 1;
    private static final String TAG = "NinePatchUtils";

    private NinePatchUtils() {
    }

    public static Drawable decodeDrawableFromAsset(Context context, String str) throws Exception {
        Bitmap fromAsset = readFromAsset(context, str);
        if (fromAsset.getNinePatchChunk() == null) {
            return new BitmapDrawable(fromAsset);
        }
        Rect rect = new Rect();
        readPaddingFromChunk(fromAsset.getNinePatchChunk(), rect);
        return new NinePatchDrawable(context.getResources(), fromAsset, fromAsset.getNinePatchChunk(), rect, null);
    }

    public static Drawable decodeDrawableFromOtherResour(Context context, String str) throws Exception {
        Bitmap bitmapDecodeFromFile = decodeFromFile(str);
        if (bitmapDecodeFromFile.getNinePatchChunk() == null) {
            return new BitmapDrawable(bitmapDecodeFromFile);
        }
        Rect rect = new Rect();
        readPaddingFromChunk(bitmapDecodeFromFile.getNinePatchChunk(), rect);
        return new NinePatchDrawable(context.getResources(), bitmapDecodeFromFile, bitmapDecodeFromFile.getNinePatchChunk(), rect, null);
    }

    public static Bitmap decodeNineFromStream(InputStream inputStream) throws Exception {
        Rect rect = new Rect();
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inScreenDensity = ScaleUtil.getScreenDensity();
        options.inDensity = 240;
        options.inTargetDensity = ScaleUtil.getScreenDensity();
        Bitmap bitmapDecodeStream = BitmapFactory.decodeStream(inputStream, rect, options);
        byte[] chunk = readChunk(bitmapDecodeStream);
        if (!NinePatch.isNinePatchChunk(chunk)) {
            return bitmapDecodeStream;
        }
        Bitmap bitmapCreateBitmap = Bitmap.createBitmap(bitmapDecodeStream, 1, 1, bitmapDecodeStream.getWidth() - 2, bitmapDecodeStream.getHeight() - 2);
        bitmapDecodeStream.recycle();
        Field declaredField = bitmapCreateBitmap.getClass().getDeclaredField("mNinePatchChunk");
        declaredField.setAccessible(true);
        declaredField.set(bitmapCreateBitmap, chunk);
        return bitmapCreateBitmap;
    }

    public static Bitmap decodeFromStream(InputStream inputStream) throws Exception {
        Bitmap bitmapDecodeStream;
        int iCeil;
        Rect rect = new Rect();
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inScreenDensity = ScaleUtil.getScreenDensity();
        options.inDensity = 240;
        options.inTargetDensity = ScaleUtil.getScreenDensity();
        if (ScaleUtil.getScreenDensity() > options.inDensity) {
            iCeil = (int) Math.ceil((((double) ScaleUtil.getScreenDensity()) / ((double) options.inDensity)) + 0.5d);
            bitmapDecodeStream = BitmapFactory.decodeStream(inputStream, rect, options);
        } else {
            bitmapDecodeStream = BitmapFactory.decodeStream(inputStream);
            iCeil = 1;
        }
        byte[] chunk = readChunk(bitmapDecodeStream);
        if (!NinePatch.isNinePatchChunk(chunk)) {
            return bitmapDecodeStream;
        }
        int i = iCeil * 2;
        Bitmap bitmapCreateBitmap = Bitmap.createBitmap(bitmapDecodeStream, iCeil, iCeil, bitmapDecodeStream.getWidth() - i, bitmapDecodeStream.getHeight() - i);
        bitmapDecodeStream.recycle();
        Field declaredField = bitmapCreateBitmap.getClass().getDeclaredField("mNinePatchChunk");
        declaredField.setAccessible(true);
        declaredField.set(bitmapCreateBitmap, chunk);
        return bitmapCreateBitmap;
    }

    public static Bitmap decodeFromFile(String str) throws Exception {
        FileInputStream fileInputStream = new FileInputStream(str);
        Bitmap bitmapDecodeFromStream = decodeFromStream(fileInputStream);
        fileInputStream.close();
        return bitmapDecodeFromStream;
    }

    public static Bitmap readFromAsset(Context context, String str) throws Exception {
        InputStream inputStreamOpen = context.getAssets().open(str);
        Bitmap bitmapDecodeFromStream = decodeFromStream(inputStreamOpen);
        inputStreamOpen.close();
        return bitmapDecodeFromStream;
    }

    public static void readPaddingFromChunk(byte[] bArr, Rect rect) {
        rect.left = getInt(bArr, 12);
        rect.right = getInt(bArr, 16);
        rect.top = getInt(bArr, 20);
        rect.bottom = getInt(bArr, 24);
    }

    public static byte[] readChunk(Bitmap bitmap) throws IOException {
        int width = bitmap.getWidth();
        int height = bitmap.getHeight();
        ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
        for (int i = 0; i < 32; i++) {
            byteArrayOutputStream.write(0);
        }
        int i2 = width - 2;
        int[] iArr = new int[i2];
        bitmap.getPixels(iArr, 0, width, 1, 0, i2, 1);
        boolean z = iArr[0] == -16777216;
        boolean z2 = iArr[width - 3] == -16777216;
        int i3 = 0;
        int i4 = 0;
        for (int i5 = 0; i5 < i2; i5++) {
            if (i3 != iArr[i5]) {
                i4++;
                writeInt(byteArrayOutputStream, i5);
                i3 = iArr[i5];
            }
        }
        if (z2) {
            i4++;
            writeInt(byteArrayOutputStream, i2);
        }
        int i6 = i4 + 1;
        if (z) {
            i6 = i4;
        }
        if (z2) {
            i6--;
        }
        int i7 = height - 2;
        int[] iArr2 = new int[i7];
        bitmap.getPixels(iArr2, 0, 1, 0, 1, 1, i7);
        boolean z3 = iArr2[0] == -16777216;
        boolean z4 = iArr2[height - 3] == -16777216;
        int i8 = 0;
        int i9 = 0;
        for (int i10 = 0; i10 < i7; i10++) {
            if (i8 != iArr2[i10]) {
                i9++;
                writeInt(byteArrayOutputStream, i10);
                i8 = iArr2[i10];
            }
        }
        if (z4) {
            i9++;
            writeInt(byteArrayOutputStream, i7);
        }
        int i11 = i9 + 1;
        if (z3) {
            i11 = i9;
        }
        if (z4) {
            i11--;
        }
        int i12 = 0;
        while (true) {
            int i13 = i6 * i11;
            if (i12 < i13) {
                writeInt(byteArrayOutputStream, 1);
                i12++;
            } else {
                byte[] byteArray = byteArrayOutputStream.toByteArray();
                byteArray[0] = 1;
                byteArray[1] = (byte) i4;
                byteArray[2] = (byte) i9;
                byteArray[3] = (byte) i13;
                dealPaddingInfo(bitmap, byteArray);
                return byteArray;
            }
        }
    }

    private static void dealPaddingInfo(Bitmap bitmap, byte[] bArr) {
        int width = bitmap.getWidth();
        int i = width - 2;
        int[] iArr = new int[i];
        bitmap.getPixels(iArr, 0, i, 1, bitmap.getHeight() - 1, i, 1);
        int i2 = 0;
        int i3 = 0;
        while (true) {
            if (i3 >= i) {
                break;
            }
            if (-16777216 == iArr[i3]) {
                writeInt(bArr, 12, i3);
                break;
            }
            i3++;
        }
        int i4 = width - 3;
        while (true) {
            if (i4 < 0) {
                break;
            }
            if (-16777216 == iArr[i4]) {
                writeInt(bArr, 16, (i - i4) - 2);
                break;
            }
            i4--;
        }
        int width2 = bitmap.getWidth();
        int height = bitmap.getHeight();
        int i5 = height - 2;
        int[] iArr2 = new int[i5];
        bitmap.getPixels(iArr2, 0, 1, width2 - 1, 0, 1, i5);
        while (true) {
            if (i2 >= i5) {
                break;
            }
            if (-16777216 == iArr2[i2]) {
                writeInt(bArr, 20, i2);
                break;
            }
            i2++;
        }
        for (int i6 = height - 3; i6 >= 0; i6--) {
            if (-16777216 == iArr2[i6]) {
                writeInt(bArr, 24, (i5 - i6) - 2);
                return;
            }
        }
    }

    private static void writeInt(OutputStream outputStream, int i) throws IOException {
        outputStream.write(i & 255);
        outputStream.write((i >> 8) & 255);
        outputStream.write((i >> 16) & 255);
        outputStream.write((i >> 24) & 255);
    }

    private static void writeInt(byte[] bArr, int i, int i2) {
        bArr[i] = (byte) i2;
        bArr[i + 1] = (byte) (i2 >> 8);
        bArr[i + 2] = (byte) (i2 >> 16);
        bArr[i + 3] = (byte) (i2 >> 24);
    }

    private static int getInt(byte[] bArr, int i) {
        byte b = bArr[i];
        byte b2 = bArr[i + 1];
        byte b3 = bArr[i + 2];
        byte b4 = bArr[i + 3];
        return (b4 << Ascii.CAN) | (b2 << 8) | b | (b3 << Ascii.DLE);
    }

    public static void printChunkInfo(Bitmap bitmap) {
        byte[] ninePatchChunk = bitmap.getNinePatchChunk();
        if (ninePatchChunk == null) {
            SDKLog.e(TAG, "can't find chunk info from this bitmap(" + bitmap + ")");
            return;
        }
        byte b = ninePatchChunk[1];
        byte b2 = ninePatchChunk[2];
        byte b3 = ninePatchChunk[3];
        StringBuilder sb = new StringBuilder();
        int i = getInt(ninePatchChunk, 12);
        int i2 = getInt(ninePatchChunk, 16);
        int i3 = getInt(ninePatchChunk, 20);
        int i4 = getInt(ninePatchChunk, 24);
        sb.append("peddingLeft=" + i);
        sb.append(IOUtils.LINE_SEPARATOR_WINDOWS);
        sb.append("paddingRight=" + i2);
        sb.append(IOUtils.LINE_SEPARATOR_WINDOWS);
        sb.append("paddingTop=" + i3);
        sb.append(IOUtils.LINE_SEPARATOR_WINDOWS);
        sb.append("paddingBottom=" + i4);
        sb.append("\r\nx info=");
        for (int i5 = 0; i5 < b; i5++) {
            sb.append("," + getInt(ninePatchChunk, (i5 * 4) + 32));
        }
        sb.append("\r\ny info=");
        for (int i6 = 0; i6 < b2; i6++) {
            sb.append("," + getInt(ninePatchChunk, (b * 4) + 32 + (i6 * 4)));
        }
        sb.append("\r\ncolor info=");
        for (int i7 = 0; i7 < b3; i7++) {
            sb.append("," + getInt(ninePatchChunk, (b * 4) + (b2 * 4) + 32 + (i7 * 4)));
        }
        SDKLog.e(TAG, "" + ((Object) sb));
    }
}
