package com.elex.timeline.utils;

import android.content.ContentResolver;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Rect;
import android.graphics.drawable.Drawable;
import android.net.Uri;
import android.os.Environment;
import android.text.TextUtils;
import android.util.Log;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferListener;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferState;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.timeline.manager.AwsManager;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.PhotoInfo;
import com.hcg.cok.StorageAdapter;
import java.io.Closeable;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Map;
import javax.microedition.khronos.egl.EGL10;
import javax.microedition.khronos.egl.EGLConfig;
import javax.microedition.khronos.egl.EGLContext;
import javax.microedition.khronos.egl.EGLDisplay;
import org.apache.commons.io.IOUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ImageUtil {
    private static final String TAG = "ImageUtil";
    private static int mMaxTextureSize;
    static final Rect EMPTY_RECT = new Rect();
    private static Map<String, Drawable> resMap = new HashMap();

    public static String getLocalDirectoryPath(Context context, String str) {
        if (isSDCardWritable()) {
            return StorageAdapter.getExternalStorageDirectory() + "/data/data/" + context.getPackageName() + "/" + str + "/";
        }
        return context.getCacheDir().getAbsolutePath() + "/" + str + "/";
    }

    public static File compressImage(String str, String str2) {
        File fileSaveImage;
        try {
            BitmapFactory.Options options = new BitmapFactory.Options();
            options.inJustDecodeBounds = true;
            BitmapFactory.decodeFile(str, options);
            int i = options.outHeight;
            int i2 = options.outWidth;
            if (i * i2 >= 1572864) {
                double dSqrt = Math.sqrt(r4 / 1572864.0f);
                options.outHeight = (int) (((double) i) / dSqrt);
                options.outWidth = (int) (((double) i2) / dSqrt);
                options.inSampleSize = (int) (dSqrt + 0.5d);
                options.inJustDecodeBounds = false;
                fileSaveImage = saveImage(str, str2, options);
            } else {
                options.inJustDecodeBounds = false;
                fileSaveImage = saveImage(str, str2, null);
            }
            return fileSaveImage;
        } catch (OutOfMemoryError e) {
            e.printStackTrace();
            return null;
        }
    }

    public static boolean isSDCardWritable() {
        return isSDcardAvaiable();
    }

    public static boolean isSDcardAvaiable() {
        return Environment.getExternalStorageState().equals("mounted");
    }

    private static File saveImage(String str, String str2, BitmapFactory.Options options) {
        try {
            Bitmap bitmapDecodeFile = BitmapFactory.decodeFile(str, options);
            if (bitmapDecodeFile == null) {
                return null;
            }
            SDKLog.d(TAG, "compressImage compressFileName:" + str2);
            File file = new File(str2);
            try {
                if (!file.exists()) {
                    file.createNewFile();
                }
                FileOutputStream fileOutputStream = new FileOutputStream(file);
                bitmapDecodeFile.compress(Bitmap.CompressFormat.JPEG, 75, fileOutputStream);
                fileOutputStream.close();
            } catch (IOException e) {
                if (file.exists()) {
                    file.delete();
                }
                e.printStackTrace();
            }
            if (!bitmapDecodeFile.isRecycled()) {
                bitmapDecodeFile.recycle();
            }
            return file;
        } catch (Exception e2) {
            e2.printStackTrace();
            return null;
        } catch (OutOfMemoryError e3) {
            e3.printStackTrace();
            return null;
        }
    }

    public static Bitmap decodeSampledBitmap(Context context, Uri uri) throws Throwable {
        try {
            ContentResolver contentResolver = context.getContentResolver();
            BitmapFactory.Options optionsDecodeImageForOption = decodeImageForOption(contentResolver, uri);
            optionsDecodeImageForOption.inSampleSize = Math.max(calculateInSampleSizeByReqestedSize(optionsDecodeImageForOption.outWidth, optionsDecodeImageForOption.outHeight, context.getResources().getDisplayMetrics().widthPixels, context.getResources().getDisplayMetrics().heightPixels), calculateInSampleSizeByMaxTextureSize(optionsDecodeImageForOption.outWidth, optionsDecodeImageForOption.outHeight));
            return decodeImage(contentResolver, uri, optionsDecodeImageForOption);
        } catch (Exception e) {
            throw new RuntimeException("Failed to load sampled bitmap: " + uri + IOUtils.LINE_SEPARATOR_WINDOWS + e.getMessage(), e);
        }
    }

    public static BitmapFactory.Options decodeImageForOption(ContentResolver contentResolver, Uri uri) throws Throwable {
        InputStream inputStreamOpenInputStream;
        try {
            inputStreamOpenInputStream = contentResolver.openInputStream(uri);
            try {
                BitmapFactory.Options options = new BitmapFactory.Options();
                options.inJustDecodeBounds = true;
                BitmapFactory.decodeStream(inputStreamOpenInputStream, EMPTY_RECT, options);
                options.inJustDecodeBounds = false;
                closeSafe(inputStreamOpenInputStream);
                return options;
            } catch (Throwable th) {
                th = th;
                closeSafe(inputStreamOpenInputStream);
                throw th;
            }
        } catch (Throwable th2) {
            th = th2;
            inputStreamOpenInputStream = null;
        }
    }

    private static int calculateInSampleSizeByReqestedSize(int i, int i2, int i3, int i4) {
        int i5 = 1;
        if (i2 > i4 || i > i3) {
            while ((i2 / 2) / i5 > i4 && (i / 2) / i5 > i3) {
                i5 *= 2;
            }
        }
        return i5;
    }

    private static void closeSafe(Closeable closeable) {
        if (closeable != null) {
            try {
                closeable.close();
            } catch (IOException unused) {
            }
        }
    }

    private static int calculateInSampleSizeByMaxTextureSize(int i, int i2) {
        if (mMaxTextureSize == 0) {
            mMaxTextureSize = getMaxTextureSize();
        }
        int i3 = 1;
        if (mMaxTextureSize > 0) {
            while (true) {
                int i4 = i2 / i3;
                int i5 = mMaxTextureSize;
                if (i4 <= i5 && i / i3 <= i5) {
                    break;
                }
                i3 *= 2;
            }
        }
        return i3;
    }

    private static Bitmap decodeImage(ContentResolver contentResolver, Uri uri, BitmapFactory.Options options) throws FileNotFoundException {
        do {
            InputStream inputStreamOpenInputStream = null;
            try {
                try {
                    inputStreamOpenInputStream = contentResolver.openInputStream(uri);
                    return BitmapFactory.decodeStream(inputStreamOpenInputStream, EMPTY_RECT, options);
                } catch (OutOfMemoryError unused) {
                    options.inSampleSize *= 2;
                    closeSafe(inputStreamOpenInputStream);
                }
            } finally {
                closeSafe(inputStreamOpenInputStream);
            }
        } while (options.inSampleSize <= 512);
        throw new RuntimeException("Failed to decode image: " + uri);
    }

    private static int getMaxTextureSize() {
        try {
            EGL10 egl10 = (EGL10) EGLContext.getEGL();
            EGLDisplay eGLDisplayEglGetDisplay = egl10.eglGetDisplay(EGL10.EGL_DEFAULT_DISPLAY);
            egl10.eglInitialize(eGLDisplayEglGetDisplay, new int[2]);
            int[] iArr = new int[1];
            egl10.eglGetConfigs(eGLDisplayEglGetDisplay, null, 0, iArr);
            int i = iArr[0];
            EGLConfig[] eGLConfigArr = new EGLConfig[i];
            egl10.eglGetConfigs(eGLDisplayEglGetDisplay, eGLConfigArr, i, iArr);
            int[] iArr2 = new int[1];
            int i2 = 0;
            for (int i3 = 0; i3 < iArr[0]; i3++) {
                egl10.eglGetConfigAttrib(eGLDisplayEglGetDisplay, eGLConfigArr[i3], 12332, iArr2);
                int i4 = iArr2[0];
                if (i2 < i4) {
                    i2 = i4;
                }
            }
            egl10.eglTerminate(eGLDisplayEglGetDisplay);
            return Math.max(i2, 2048);
        } catch (Exception unused) {
            return 2048;
        }
    }

    public static String getImageSuffix(String str) {
        if (TextUtils.isEmpty(str)) {
            return "jpg";
        }
        String name = new File(str).getName();
        String strSubstring = name.substring(name.lastIndexOf(InstructionFileId.DOT) + 1);
        return TextUtils.isEmpty(strSubstring) ? "jpg" : strSubstring;
    }

    public static PhotoInfo sendImageToAws(Context context, String str) throws Throwable {
        try {
            PhotoInfo photoInfoCompressImage = ImageHelper.compressImage(context, str);
            if (photoInfoCompressImage != null && !TextUtils.isEmpty(photoInfoCompressImage.getUrl())) {
                String url = photoInfoCompressImage.getUrl();
                String str2 = "topic/" + UserManager.getInstance().user.getUid() + System.currentTimeMillis() + ".jpg";
                photoInfoCompressImage.setUrl(str2);
                Log.d("sendImageToAws", "url:" + url + ", w:" + photoInfoCompressImage.getW() + ", h:" + photoInfoCompressImage.getH() + ", fileName:" + str2);
                AwsManager.getInstance(context).uploadImage(2, new File(url), str2, new TransferListener() { // from class: com.elex.timeline.utils.ImageUtil.1
                    @Override // com.amazonaws.mobileconnectors.s3.transferutility.TransferListener
                    public void onError(int i, Exception exc) {
                    }

                    @Override // com.amazonaws.mobileconnectors.s3.transferutility.TransferListener
                    public void onProgressChanged(int i, long j, long j2) {
                    }

                    @Override // com.amazonaws.mobileconnectors.s3.transferutility.TransferListener
                    public void onStateChanged(int i, TransferState transferState) {
                    }
                });
                return photoInfoCompressImage;
            }
            return null;
        } catch (Exception e) {
            Log.e("sendImageToAws", "error:", e);
            return null;
        }
    }
}
