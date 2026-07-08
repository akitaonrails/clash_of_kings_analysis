package com.elex.chatservice.image;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.util.Log;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.NinePatchUtils;
import java.io.ByteArrayInputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.Locale;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ImageStoreCache extends MemoryCache<String, Bitmap> {
    private static final int JPG_FILE_FORMAT = 1;
    private static final int PNG_FILE_FORMAT = 2;

    public ImageStoreCache(int i) {
        super(i);
    }

    @Override // com.elex.chatservice.image.MemoryCache, com.elex.chatservice.image.InAbsCache
    public void cache(String str, Bitmap bitmap) throws Throwable {
        if (bitmap == null || isStringInvalid(str)) {
            return;
        }
        cacheToMemory(str, bitmap);
        cacheToStore(str, bitmap);
    }

    public Bitmap cache(String str, byte[] bArr) {
        Bitmap bitmapDecodeByteArray = null;
        if (bArr != null && bArr.length >= 1 && !StringUtils.isEmpty(str)) {
            cacheRawData(str, bArr);
            try {
                bitmapDecodeByteArray = BitmapFactory.decodeByteArray(bArr, 0, bArr.length);
            } catch (Exception e) {
                LogUtil.printException(e);
            } catch (OutOfMemoryError e2) {
                e2.printStackTrace();
            }
            if (bitmapDecodeByteArray != null) {
                cache(str, bitmapDecodeByteArray);
            }
        }
        return bitmapDecodeByteArray;
    }

    public Bitmap cacheNinePatchImage(String str, byte[] bArr) {
        Bitmap bitmapDecodeFromStream = null;
        if (bArr != null && bArr.length >= 1 && !StringUtils.isEmpty(str)) {
            cacheRawData(str, bArr);
            try {
                bitmapDecodeFromStream = NinePatchUtils.decodeFromStream(new ByteArrayInputStream(bArr));
            } catch (Exception e) {
                LogUtil.printException(e);
            } catch (OutOfMemoryError e2) {
                e2.printStackTrace();
            }
            if (bitmapDecodeFromStream != null) {
                cacheToMemory(str, bitmapDecodeFromStream);
            }
        }
        return bitmapDecodeFromStream;
    }

    public static Bitmap cacheCompressImage(String str, byte[] bArr) {
        if (bArr.length >= 1048576) {
            BitmapFactory.Options options = new BitmapFactory.Options();
            options.inJustDecodeBounds = true;
            BitmapFactory.decodeByteArray(bArr, 0, bArr.length, options);
            int i = options.outHeight;
            int i2 = options.outWidth;
            double dSqrt = Math.sqrt(r0 / 1048576.0f);
            options.outHeight = (int) (((double) i) / dSqrt);
            options.outWidth = (int) (((double) i2) / dSqrt);
            options.inSampleSize = (int) (dSqrt + 0.5d);
            options.inJustDecodeBounds = false;
            Bitmap bitmapDecodeByteArray = BitmapFactory.decodeByteArray(bArr, 0, bArr.length, options);
            try {
                FileOutputStream fileOutputStream = new FileOutputStream(new File(str));
                bitmapDecodeByteArray.compress(Bitmap.CompressFormat.JPEG, 50, fileOutputStream);
                fileOutputStream.close();
                return bitmapDecodeByteArray;
            } catch (IOException e) {
                e.printStackTrace();
                return bitmapDecodeByteArray;
            } catch (OutOfMemoryError e2) {
                e2.printStackTrace();
                return bitmapDecodeByteArray;
            }
        }
        return BitmapFactory.decodeByteArray(bArr, 0, bArr.length);
    }

    public static void cacheRawData(String str, byte[] bArr) {
        FileOutputStream fileOutputStream;
        if (bArr == null || bArr.length < 1 || StringUtils.isEmpty(str)) {
            return;
        }
        File file = new File(str);
        FileOutputStream fileOutputStream2 = null;
        try {
            try {
                try {
                    if (!file.exists()) {
                        file.createNewFile();
                    }
                    fileOutputStream = new FileOutputStream(file);
                } catch (Throwable th) {
                    th = th;
                }
            } catch (IOException unused) {
            } catch (OutOfMemoryError e) {
                e = e;
            }
            try {
                fileOutputStream.write(bArr, 0, bArr.length);
                fileOutputStream.flush();
                fileOutputStream.close();
            } catch (IOException unused2) {
                fileOutputStream2 = fileOutputStream;
                if (file.exists()) {
                    file.delete();
                }
                Log.e("cacheRawData", "store bitmap to store device failed.");
                if (fileOutputStream2 == null) {
                    return;
                }
                fileOutputStream2.close();
            } catch (OutOfMemoryError e2) {
                e = e2;
                fileOutputStream2 = fileOutputStream;
                e.printStackTrace();
                if (fileOutputStream2 == null) {
                    return;
                }
                fileOutputStream2.close();
            } catch (Throwable th2) {
                th = th2;
                fileOutputStream2 = fileOutputStream;
                if (fileOutputStream2 != null) {
                    try {
                        fileOutputStream2.close();
                    } catch (Exception unused3) {
                    }
                }
                throw th;
            }
        } catch (Exception unused4) {
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:55:0x0083 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Type inference failed for: r0v0 */
    /* JADX WARN: Type inference failed for: r0v1 */
    /* JADX WARN: Type inference failed for: r0v2, types: [java.io.FileOutputStream] */
    /* JADX WARN: Type inference failed for: r0v3 */
    /* JADX WARN: Type inference failed for: r7v0, types: [android.graphics.Bitmap] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String cacheToStore(java.lang.String r6, android.graphics.Bitmap r7) throws java.lang.Throwable {
        /*
            r0 = 0
            if (r7 == 0) goto L87
            boolean r1 = isStringInvalid(r6)
            if (r1 == 0) goto Lb
            goto L87
        Lb:
            java.io.File r1 = new java.io.File
            r1.<init>(r6)
            boolean r2 = r1.exists()     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
            if (r2 != 0) goto L19
            r1.createNewFile()     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
        L19:
            java.io.ByteArrayOutputStream r2 = new java.io.ByteArrayOutputStream     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
            r2.<init>()     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
            int r6 = getFileFormat(r6)     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
            r3 = 1
            r4 = 100
            if (r6 != r3) goto L2d
            android.graphics.Bitmap$CompressFormat r6 = android.graphics.Bitmap.CompressFormat.JPEG     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
            r7.compress(r6, r4, r2)     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
            goto L32
        L2d:
            android.graphics.Bitmap$CompressFormat r6 = android.graphics.Bitmap.CompressFormat.PNG     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
            r7.compress(r6, r4, r2)     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
        L32:
            java.io.FileOutputStream r6 = new java.io.FileOutputStream     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
            r6.<init>(r1)     // Catch: java.lang.Throwable -> L56 java.io.IOException -> L58 java.lang.OutOfMemoryError -> L74
            byte[] r7 = r2.toByteArray()     // Catch: java.lang.OutOfMemoryError -> L51 java.io.IOException -> L59 java.lang.Throwable -> L70
            java.io.BufferedOutputStream r2 = new java.io.BufferedOutputStream     // Catch: java.lang.OutOfMemoryError -> L51 java.io.IOException -> L59 java.lang.Throwable -> L70
            r2.<init>(r6)     // Catch: java.lang.OutOfMemoryError -> L51 java.io.IOException -> L59 java.lang.Throwable -> L70
            r2.write(r7)     // Catch: java.lang.OutOfMemoryError -> L51 java.io.IOException -> L59 java.lang.Throwable -> L70
            r2.close()     // Catch: java.lang.OutOfMemoryError -> L51 java.io.IOException -> L59 java.lang.Throwable -> L70
            r6.flush()     // Catch: java.lang.OutOfMemoryError -> L51 java.io.IOException -> L59 java.lang.Throwable -> L70
            java.lang.String r7 = r1.getAbsolutePath()     // Catch: java.lang.OutOfMemoryError -> L51 java.io.IOException -> L59 java.lang.Throwable -> L70
            r6.close()     // Catch: java.lang.Exception -> L50
        L50:
            return r7
        L51:
            r7 = move-exception
            r5 = r7
            r7 = r6
            r6 = r5
            goto L76
        L56:
            r6 = move-exception
            goto L81
        L58:
            r6 = r0
        L59:
            boolean r7 = r1.exists()     // Catch: java.lang.Throwable -> L70
            if (r7 == 0) goto L62
            r1.delete()     // Catch: java.lang.Throwable -> L70
        L62:
            java.lang.String r7 = "cacheToStore"
            java.lang.String r1 = "store raw data to store device failed."
            android.util.Log.e(r7, r1)     // Catch: java.lang.Throwable -> L70
            if (r6 == 0) goto L7e
            r6.close()     // Catch: java.lang.Exception -> L7e
            goto L7e
        L70:
            r7 = move-exception
            r0 = r6
            r6 = r7
            goto L81
        L74:
            r6 = move-exception
            r7 = r0
        L76:
            r6.printStackTrace()     // Catch: java.lang.Throwable -> L7f
            if (r7 == 0) goto L7e
            r7.close()     // Catch: java.lang.Exception -> L7e
        L7e:
            return r0
        L7f:
            r6 = move-exception
            r0 = r7
        L81:
            if (r0 == 0) goto L86
            r0.close()     // Catch: java.lang.Exception -> L86
        L86:
            throw r6
        L87:
            return r0
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.image.ImageStoreCache.cacheToStore(java.lang.String, android.graphics.Bitmap):java.lang.String");
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:27:0x0052 A[Catch: Exception -> 0x0064, PHI: r0
      0x0052: PHI (r0v7 java.io.ByteArrayOutputStream) = (r0v6 java.io.ByteArrayOutputStream), (r0v8 java.io.ByteArrayOutputStream) binds: [B:34:0x0061, B:26:0x0050] A[DONT_GENERATE, DONT_INLINE], TRY_LEAVE, TryCatch #7 {Exception -> 0x0064, blocks: (B:33:0x005e, B:27:0x0052, B:25:0x004d), top: B:52:0x0006 }] */
    /* JADX WARN: Type inference failed for: r0v0, types: [java.io.File] */
    /* JADX WARN: Type inference failed for: r0v10 */
    /* JADX WARN: Type inference failed for: r0v2 */
    /* JADX WARN: Type inference failed for: r0v5, types: [java.io.ByteArrayOutputStream] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static byte[] getRawCacheData(java.lang.String r7) throws java.lang.Throwable {
        /*
            java.io.File r0 = new java.io.File
            r0.<init>(r7)
            r7 = 0
            java.io.FileInputStream r1 = new java.io.FileInputStream     // Catch: java.lang.Throwable -> L3d java.lang.Exception -> L42 java.lang.OutOfMemoryError -> L56
            r1.<init>(r0)     // Catch: java.lang.Throwable -> L3d java.lang.Exception -> L42 java.lang.OutOfMemoryError -> L56
            java.io.ByteArrayOutputStream r0 = new java.io.ByteArrayOutputStream     // Catch: java.lang.Throwable -> L33 java.lang.Exception -> L38 java.lang.OutOfMemoryError -> L3a
            int r2 = r1.available()     // Catch: java.lang.Throwable -> L33 java.lang.Exception -> L38 java.lang.OutOfMemoryError -> L3a
            r0.<init>(r2)     // Catch: java.lang.Throwable -> L33 java.lang.Exception -> L38 java.lang.OutOfMemoryError -> L3a
            r2 = 1024(0x400, float:1.435E-42)
            byte[] r2 = new byte[r2]     // Catch: java.lang.OutOfMemoryError -> L31 java.lang.Exception -> L44 java.lang.Throwable -> L65
        L18:
            r3 = 1023(0x3ff, float:1.434E-42)
            r4 = 0
            int r3 = r1.read(r2, r4, r3)     // Catch: java.lang.OutOfMemoryError -> L31 java.lang.Exception -> L44 java.lang.Throwable -> L65
            r5 = -1
            if (r3 == r5) goto L26
            r0.write(r2, r4, r3)     // Catch: java.lang.OutOfMemoryError -> L31 java.lang.Exception -> L44 java.lang.Throwable -> L65
            goto L18
        L26:
            byte[] r7 = r0.toByteArray()     // Catch: java.lang.OutOfMemoryError -> L31 java.lang.Exception -> L44 java.lang.Throwable -> L65
            r1.close()     // Catch: java.lang.Exception -> L30
            r0.close()     // Catch: java.lang.Exception -> L30
        L30:
            return r7
        L31:
            r2 = move-exception
            goto L59
        L33:
            r0 = move-exception
            r6 = r0
            r0 = r7
            r7 = r6
            goto L66
        L38:
            r0 = r7
            goto L44
        L3a:
            r2 = move-exception
            r0 = r7
            goto L59
        L3d:
            r0 = move-exception
            r1 = r7
            r7 = r0
            r0 = r1
            goto L66
        L42:
            r0 = r7
            r1 = r0
        L44:
            java.lang.String r2 = "getRawCacheData"
            java.lang.String r3 = "get raw data from store device failed."
            android.util.Log.e(r2, r3)     // Catch: java.lang.Throwable -> L65
            if (r1 == 0) goto L50
            r1.close()     // Catch: java.lang.Exception -> L64
        L50:
            if (r0 == 0) goto L64
        L52:
            r0.close()     // Catch: java.lang.Exception -> L64
            goto L64
        L56:
            r2 = move-exception
            r0 = r7
            r1 = r0
        L59:
            r2.printStackTrace()     // Catch: java.lang.Throwable -> L65
            if (r1 == 0) goto L61
            r1.close()     // Catch: java.lang.Exception -> L64
        L61:
            if (r0 == 0) goto L64
            goto L52
        L64:
            return r7
        L65:
            r7 = move-exception
        L66:
            if (r1 == 0) goto L6b
            r1.close()     // Catch: java.lang.Exception -> L70
        L6b:
            if (r0 == 0) goto L70
            r0.close()     // Catch: java.lang.Exception -> L70
        L70:
            throw r7
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.image.ImageStoreCache.getRawCacheData(java.lang.String):byte[]");
    }

    @Override // com.elex.chatservice.image.MemoryCache, com.elex.chatservice.image.InAbsCache
    public Bitmap get(String str) {
        if (StringUtils.isEmpty(str)) {
            return null;
        }
        return getFromMemory(str);
    }

    public Bitmap getFromLocalPath(String str) {
        Bitmap bitmapDecodeFile;
        if (!ImageUtil.isFileExist(str)) {
            return null;
        }
        try {
            if (str.endsWith(".9.png")) {
                bitmapDecodeFile = NinePatchUtils.decodeFromFile(str);
            } else {
                bitmapDecodeFile = BitmapFactory.decodeFile(str);
            }
            if (bitmapDecodeFile != null) {
                cacheToMemory(str, bitmapDecodeFile);
            } else {
                if (new File(str + ".png").exists()) {
                    bitmapDecodeFile = BitmapFactory.decodeFile(str);
                    if (bitmapDecodeFile != null) {
                        cacheToMemory(str, bitmapDecodeFile);
                    }
                } else {
                    if (new File(str + ".jpg").exists() && (bitmapDecodeFile = BitmapFactory.decodeFile(str)) != null) {
                        cacheToMemory(str, bitmapDecodeFile);
                    }
                }
            }
            return bitmapDecodeFile;
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        } catch (OutOfMemoryError e2) {
            e2.printStackTrace();
            return null;
        }
    }

    @Override // com.elex.chatservice.image.MemoryCache, com.elex.chatservice.image.InAbsCache
    public void removeCache(String str) {
        if (isStringInvalid(str)) {
            return;
        }
        removeMemoryCache(str);
        File file = new File(str);
        if (file.exists()) {
            file.delete();
        }
    }

    private static int getFileFormat(String str) {
        return (str.toUpperCase(Locale.getDefault()).endsWith(".jpg") || str.toUpperCase(Locale.getDefault()).endsWith(".png")) ? 1 : -1;
    }

    public static boolean isStringInvalid(String str) {
        return str == null || str.length() < 1;
    }
}
