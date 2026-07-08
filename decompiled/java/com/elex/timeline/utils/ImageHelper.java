package com.elex.timeline.utils;

import android.content.Context;
import android.content.Intent;
import android.database.Cursor;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Matrix;
import android.media.ExifInterface;
import android.net.Uri;
import android.os.Environment;
import android.provider.MediaStore;
import android.text.TextUtils;
import android.util.Log;
import com.alibaba.fastjson.asm.Opcodes;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.elex.timeline.model.PhotoInfo;
import com.hcg.cok.StorageAdapter;
import java.io.File;
import java.text.SimpleDateFormat;
import java.util.Date;

/* JADX INFO: loaded from: classes3.dex */
public class ImageHelper {
    private static boolean DEBUG = true;
    private static final String TAG = "ImageHelper";
    private static String TIMELINE_DIR = "timeline_comp_image";
    private static SimpleDateFormat sFormat = new SimpleDateFormat("yyyyMMdd-HHmmss");
    private static String COMPRESS_FORMAT = "CMP_%s.jpg";
    private static String CAPTURE_FORMAT = "CAPTURE_%s.jpg";

    public static PhotoInfo compressImage(Context context, String str) throws Throwable {
        try {
            if (DEBUG) {
                Log.d(TAG, "compressImage:" + str);
            }
            String strQueryFilePath = queryFilePath(context, str);
            int rotation = getRotation(strQueryFilePath);
            BitmapFactory.Options options = new BitmapFactory.Options();
            options.inJustDecodeBounds = true;
            BitmapFactory.decodeFile(strQueryFilePath, options);
            options.inSampleSize = calculateInSampleSize(options, 1080, 1920, rotation);
            options.inJustDecodeBounds = false;
            String str2 = options.outMimeType;
            Bitmap bitmapDecodeFile = BitmapFactory.decodeFile(strQueryFilePath, options);
            if (bitmapDecodeFile == null) {
                return null;
            }
            Matrix matrix = new Matrix();
            matrix.preRotate(rotation);
            Bitmap bitmapCreateBitmap = Bitmap.createBitmap(bitmapDecodeFile, 0, 0, bitmapDecodeFile.getWidth(), bitmapDecodeFile.getHeight(), matrix, true);
            if (bitmapCreateBitmap != bitmapDecodeFile && !bitmapDecodeFile.isRecycled()) {
                bitmapDecodeFile.recycle();
            }
            String strSaveBitmapToFile = saveBitmapToFile(bitmapCreateBitmap, getCompressFilePath(context));
            if (!TextUtils.isEmpty(strSaveBitmapToFile)) {
                strQueryFilePath = strSaveBitmapToFile;
            }
            PhotoInfo photoInfo = new PhotoInfo();
            photoInfo.setW(bitmapCreateBitmap.getWidth());
            photoInfo.setH(bitmapCreateBitmap.getHeight());
            photoInfo.setUrl(strQueryFilePath);
            if (DEBUG) {
                Log.d("compressImage", "url:" + strQueryFilePath + ",w:" + bitmapCreateBitmap.getWidth() + ",h:" + bitmapCreateBitmap.getHeight());
            }
            if (bitmapCreateBitmap != null && !bitmapCreateBitmap.isRecycled()) {
                bitmapCreateBitmap.recycle();
            }
            return photoInfo;
        } catch (Exception e) {
            if (DEBUG) {
                Log.e(TAG, "compressImage", e);
            }
            return null;
        }
    }

    public static String saveImageToFile(Context context, Intent intent) {
        try {
            if (!"mounted".equals(Environment.getExternalStorageState())) {
                if (DEBUG) {
                    Log.e(TAG, "SD card is not avaiable/writeable right now.");
                }
                return null;
            }
            File file = new File(StorageAdapter.getExternalStorageDirectory() + "/image/image.jpg");
            if (!file.exists()) {
                Log.e(TAG, "image.jpg does not exist.");
                return null;
            }
            Uri uriFromFile = Uri.fromFile(file);
            Bitmap bitmap = MediaStore.Images.Media.getBitmap(context.getContentResolver(), uriFromFile);
            String captureFilePath = getCaptureFilePath(context);
            Log.d(TAG, "info: uri=" + uriFromFile + "bitmap=" + bitmap + ", dstPath=" + captureFilePath);
            return saveBitmapToFile(bitmap, captureFilePath);
        } catch (Exception e) {
            if (DEBUG) {
                Log.e(TAG, "saveImageToFile", e);
            }
            return null;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:101:0x00ce A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:93:0x00c4 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static java.lang.String saveBitmapToFile(android.graphics.Bitmap r7, java.lang.String r8) throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 226
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.timeline.utils.ImageHelper.saveBitmapToFile(android.graphics.Bitmap, java.lang.String):java.lang.String");
    }

    private static synchronized String queryFilePath(Context context, String str) {
        Cursor cursorQuery = null;
        try {
            try {
                Uri uri = Uri.parse(str);
                if ("content".equalsIgnoreCase(uri.getScheme())) {
                    cursorQuery = context.getContentResolver().query(uri, new String[]{"_data"}, null, null, null);
                    if (cursorQuery != null && cursorQuery.moveToFirst()) {
                        return cursorQuery.getString(0);
                    }
                } else if ("file".equalsIgnoreCase(uri.getScheme())) {
                    return uri.getPath();
                }
            } catch (Exception e) {
                if (DEBUG) {
                    Log.e(TAG, "queryFilePath", e);
                }
                if (0 != 0) {
                }
            }
            if (cursorQuery != null) {
                cursorQuery.close();
            }
            return str;
        } finally {
            if (0 != 0) {
                cursorQuery.close();
            }
        }
    }

    private static String getCompressFilePath(Context context) {
        String localDirectoryPath = getLocalDirectoryPath(context, TIMELINE_DIR);
        if (!new File(localDirectoryPath).exists()) {
            new File(localDirectoryPath).mkdir();
        }
        return localDirectoryPath + getCompressFileName();
    }

    private static String getCompressFileName() {
        return String.format(COMPRESS_FORMAT, sFormat.format(new Date()));
    }

    private static String getCaptureFilePath(Context context) {
        String localDirectoryPath = getLocalDirectoryPath(context, TIMELINE_DIR);
        if (!new File(localDirectoryPath).exists()) {
            new File(localDirectoryPath).mkdir();
        }
        return localDirectoryPath + getCaptureFileName();
    }

    private static String getCaptureFileName() {
        return String.format(CAPTURE_FORMAT, sFormat.format(new Date()));
    }

    public static String getLocalDirectoryPath(Context context, String str) {
        if (Environment.getExternalStorageState().equals("mounted")) {
            return StorageAdapter.getExternalStorageDirectory() + "/data/data/" + context.getPackageName() + "/" + str + "/";
        }
        return context.getCacheDir().getAbsolutePath() + "/" + str + "/";
    }

    public static String getImageSuffix(String str) {
        try {
            int iLastIndexOf = str.lastIndexOf(InstructionFileId.DOT);
            if (iLastIndexOf == -1) {
                return null;
            }
            return str.substring(iLastIndexOf + 1);
        } catch (Exception e) {
            if (DEBUG) {
                Log.e(TAG, "queryFilePath", e);
            }
            return null;
        }
    }

    private static int getRotation(String str) {
        try {
            int attributeInt = new ExifInterface(str).getAttributeInt(androidx.exifinterface.media.ExifInterface.TAG_ORIENTATION, 1);
            if (attributeInt == 3) {
                return Opcodes.GETFIELD;
            }
            if (attributeInt != 6) {
                return attributeInt != 8 ? 0 : 270;
            }
            return 90;
        } catch (Exception e) {
            Log.e(TAG, "getRotation", e);
            return 0;
        }
    }

    private static int calculateInSampleSize(BitmapFactory.Options options, int i, int i2, int i3) {
        int i4;
        int i5;
        if (i3 == 90 || i3 == 270) {
            int i6 = options.outHeight;
            i4 = options.outWidth;
            i5 = i6;
        } else {
            i4 = options.outHeight;
            i5 = options.outWidth;
        }
        int i7 = 1;
        if (i4 > i2 || i5 > i) {
            int i8 = i4 / 2;
            int i9 = i5 / 2;
            while (i8 / i7 >= i2 && i9 / i7 >= i) {
                i7 *= 2;
            }
        }
        return i7;
    }
}
