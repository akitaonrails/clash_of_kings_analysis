package net.aihelp.ui.helper;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Matrix;
import android.util.DisplayMetrics;
import android.view.View;
import net.aihelp.config.AIHelpContext;
import net.aihelp.utils.TLog;

/* JADX INFO: loaded from: classes6.dex */
public class BitmapHelper {
    public static int[] computeSize(String str) {
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inJustDecodeBounds = true;
        BitmapFactory.decodeFile(str, options);
        float f = options.outWidth;
        float f2 = options.outHeight;
        double dCeil = Math.ceil(Math.max(f2, f) / 700.0f);
        if (dCeil <= 1.0d) {
            dCeil = 1.0d;
        }
        int[] iArr = {(int) (((double) f) / dCeil), (int) (((double) f2) / dCeil)};
        TLog.e(String.format("宽高信息为：%s -> %s", f + "x" + f2, iArr[0] + "x" + iArr[1]));
        return iArr;
    }

    public static Bitmap scaleBitmap(Bitmap bitmap, int i, int i2) {
        if (bitmap == null) {
            return null;
        }
        try {
            int width = bitmap.getWidth();
            int height = bitmap.getHeight();
            Matrix matrix = new Matrix();
            matrix.postScale(0.8f, 0.9f);
            return Bitmap.createBitmap(bitmap, 0, 0, width, height, matrix, false);
        } catch (Exception unused) {
            return bitmap;
        }
    }

    public static Bitmap scaleBitmap(Bitmap bitmap, float f) {
        if (bitmap == null) {
            return null;
        }
        int width = bitmap.getWidth();
        int height = bitmap.getHeight();
        Matrix matrix = new Matrix();
        matrix.preScale(f, f);
        Bitmap bitmapCreateBitmap = Bitmap.createBitmap(bitmap, 0, 0, width, height, matrix, false);
        bitmapCreateBitmap.equals(bitmap);
        return bitmapCreateBitmap;
    }

    public static Bitmap cropBitmap(Bitmap bitmap) {
        int width = bitmap.getWidth();
        int height = bitmap.getHeight();
        if (width < height) {
            height = width;
        }
        int i = height / 2;
        return Bitmap.createBitmap(bitmap, width / 3, 0, i, (int) (((double) i) / 1.2d), (Matrix) null, false);
    }

    public static Bitmap cropBitmap(Bitmap bitmap, int i, int i2, boolean z) {
        if (i <= 0 || i2 <= 0) {
            return bitmap;
        }
        int width = bitmap.getWidth();
        int height = bitmap.getHeight();
        int i3 = width > i ? (width - i) / 2 : 0;
        int i4 = (!z || height <= i2) ? 0 : (height - i2) / 2;
        return (i3 + i > width || i4 + i2 > height) ? bitmap : Bitmap.createBitmap(bitmap, i3, i4, i, i2, (Matrix) null, false);
    }

    public static Bitmap cropBitmapToFitTarget(Bitmap bitmap, View view) {
        return view == null ? bitmap : cropBitmap(bitmap, view.getWidth(), view.getHeight(), false);
    }

    public static Bitmap cropBitmapToFitDevice(Bitmap bitmap) {
        DisplayMetrics displayMetrics = AIHelpContext.getInstance().getContext().getResources().getDisplayMetrics();
        return cropBitmap(bitmap, displayMetrics.widthPixels, displayMetrics.heightPixels, false);
    }
}
