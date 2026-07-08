package com.naver.glink.android.sdk.ui.write;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Matrix;
import android.media.ExifInterface;
import android.net.Uri;
import android.os.AsyncTask;
import android.text.TextUtils;
import android.util.Log;
import com.alibaba.fastjson.asm.Opcodes;
import com.bumptech.glide.Glide;
import com.naver.glink.android.sdk.ui.a.g;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.UUID;

/* JADX INFO: compiled from: ImageResizeAsyncTask.java */
/* JADX INFO: loaded from: classes5.dex */
public class a extends AsyncTask<Uri, Integer, Uri> {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final int f480a = 1280;
    private static final String b = "a";
    private static final int c = 90;
    private Context d;
    private InterfaceC0098a e;
    private int f;

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.write.a$a, reason: collision with other inner class name */
    /* JADX INFO: compiled from: ImageResizeAsyncTask.java */
    public interface InterfaceC0098a {
        void a(Uri uri);
    }

    public a(Context context) {
        this.f = 90;
        this.d = context;
    }

    public a(Context context, int i) {
        this.d = context;
        this.f = i;
    }

    public static void a(Context context, Uri uri, final InterfaceC0098a interfaceC0098a, int i, boolean z) {
        if (uri == null || interfaceC0098a == null) {
            return;
        }
        if (z && a(context, uri)) {
            interfaceC0098a.a(uri);
            return;
        }
        g.a(context, (CharSequence) null);
        a aVar = new a(context, i);
        aVar.a(new InterfaceC0098a() { // from class: com.naver.glink.android.sdk.ui.write.a.1
            @Override // com.naver.glink.android.sdk.ui.write.a.InterfaceC0098a
            public void a(Uri uri2) {
                interfaceC0098a.a(uri2);
                g.a();
            }
        });
        aVar.executeOnExecutor(AsyncTask.THREAD_POOL_EXECUTOR, uri);
    }

    public static void a(Context context, Uri uri, InterfaceC0098a interfaceC0098a) {
        a(context, uri, interfaceC0098a, 90, true);
    }

    public static boolean a(Context context, Uri uri) {
        if (uri == null) {
            return false;
        }
        if ("image/gif".equals(b(context, uri))) {
            return true;
        }
        String path = uri.getPath();
        return path != null && path.toLowerCase().endsWith(".gif");
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:24:0x003f  */
    /* JADX WARN: Type inference failed for: r0v0 */
    /* JADX WARN: Type inference failed for: r0v1, types: [android.database.Cursor] */
    /* JADX WARN: Type inference failed for: r0v2 */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String b(android.content.Context r7, android.net.Uri r8) throws java.lang.Throwable {
        /*
            r0 = 0
            android.content.ContentResolver r1 = r7.getContentResolver()     // Catch: java.lang.Throwable -> L2a java.lang.Exception -> L2c
            java.lang.String r7 = "mime_type"
            java.lang.String[] r3 = new java.lang.String[]{r7}     // Catch: java.lang.Throwable -> L2a java.lang.Exception -> L2c
            r5 = 0
            r6 = 0
            r4 = 0
            r2 = r8
            android.database.Cursor r7 = r1.query(r2, r3, r4, r5, r6)     // Catch: java.lang.Throwable -> L2a java.lang.Exception -> L2c
            if (r7 == 0) goto L24
            boolean r8 = r7.moveToNext()     // Catch: java.lang.Exception -> L22 java.lang.Throwable -> L3b
            if (r8 == 0) goto L24
            r8 = 0
            java.lang.String r8 = r7.getString(r8)     // Catch: java.lang.Exception -> L22 java.lang.Throwable -> L3b
            r0 = r8
            goto L24
        L22:
            r8 = move-exception
            goto L2e
        L24:
            if (r7 == 0) goto L3a
        L26:
            r7.close()
            goto L3a
        L2a:
            r8 = move-exception
            goto L3d
        L2c:
            r8 = move-exception
            r7 = r0
        L2e:
            java.lang.String r1 = com.naver.glink.android.sdk.ui.write.a.b     // Catch: java.lang.Throwable -> L3b
            java.lang.String r8 = r8.toString()     // Catch: java.lang.Throwable -> L3b
            android.util.Log.e(r1, r8)     // Catch: java.lang.Throwable -> L3b
            if (r7 == 0) goto L3a
            goto L26
        L3a:
            return r0
        L3b:
            r8 = move-exception
            r0 = r7
        L3d:
            if (r0 == 0) goto L42
            r0.close()
        L42:
            throw r8
        */
        throw new UnsupportedOperationException("Method not decompiled: com.naver.glink.android.sdk.ui.write.a.b(android.content.Context, android.net.Uri):java.lang.String");
    }

    public static void a(final Context context) {
        if (context == null) {
            return;
        }
        new Thread(new Runnable() { // from class: com.naver.glink.android.sdk.ui.write.a.2
            @Override // java.lang.Runnable
            public void run() {
                File fileB = a.b(context);
                if (fileB == null || fileB.listFiles() == null) {
                    return;
                }
                for (File file : fileB.listFiles()) {
                    if (TextUtils.equals(com.naver.glink.android.sdk.a.d.a(file), "jpeg")) {
                        Log.d(a.b, "delete temporary file: " + file.getAbsolutePath());
                        file.delete();
                    }
                }
            }
        }).start();
    }

    public static File b(Context context) {
        return Glide.getPhotoCacheDir(context, "write_temporary_images_disk_cache");
    }

    private static int a(BitmapFactory.Options options, int i, int i2) {
        int i3 = options.outHeight;
        int i4 = options.outWidth;
        int i5 = 1;
        if (i3 > i2 || i4 > i) {
            int i6 = i3 / 2;
            int i7 = i4 / 2;
            while (i6 / i5 >= i2 && i7 / i5 >= i) {
                i5 *= 2;
            }
        }
        return i5;
    }

    public void a(InterfaceC0098a interfaceC0098a) {
        this.e = interfaceC0098a;
    }

    public int a(String str) {
        try {
            int attributeInt = new ExifInterface(str).getAttributeInt(androidx.exifinterface.media.ExifInterface.TAG_ORIENTATION, 0);
            if (attributeInt == 3) {
                return Opcodes.GETFIELD;
            }
            if (attributeInt != 6) {
                return attributeInt != 8 ? 0 : 270;
            }
            return 90;
        } catch (IOException e) {
            Log.d(b, "exception: " + e);
            return 0;
        }
    }

    /* JADX INFO: Access modifiers changed from: protected */
    /* JADX WARN: Multi-variable type inference failed */
    @Override // android.os.AsyncTask
    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
    public Uri doInBackground(Uri... uriArr) throws Throwable {
        File file;
        int iMin;
        int iMin2;
        Uri uri = uriArr[0];
        try {
            if (TextUtils.equals(uri.getScheme(), "file")) {
                file = new File(uri.getPath());
                if (!file.exists()) {
                    throw new FileNotFoundException();
                }
            } else {
                file = (File) Glide.with(this.d).load(uri).downloadOnly(Integer.MIN_VALUE, Integer.MIN_VALUE).get();
            }
            BitmapFactory.Options options = new BitmapFactory.Options();
            options.inJustDecodeBounds = true;
            BitmapFactory.decodeFile(file.getPath(), options);
            if (options.outWidth > options.outHeight) {
                iMin2 = Math.min(options.outWidth, f480a);
                iMin = (options.outHeight * iMin2) / options.outWidth;
            } else {
                iMin = Math.min(options.outHeight, f480a);
                iMin2 = (options.outWidth * iMin) / options.outHeight;
            }
            options.inSampleSize = a(options, iMin2, iMin);
            options.inJustDecodeBounds = false;
            Bitmap bitmapDecodeFile = BitmapFactory.decodeFile(file.getPath(), options);
            if (bitmapDecodeFile.getWidth() > 1280) {
                bitmapDecodeFile = Bitmap.createScaledBitmap(bitmapDecodeFile, iMin2, iMin, false);
            }
            Bitmap bitmapCreateBitmap = bitmapDecodeFile;
            int iA = a(file.getPath());
            if (iA != 0) {
                Matrix matrix = new Matrix();
                matrix.setRotate(iA);
                bitmapCreateBitmap = Bitmap.createBitmap(bitmapCreateBitmap, 0, 0, bitmapCreateBitmap.getWidth(), bitmapCreateBitmap.getHeight(), matrix, true);
            }
            String str = b(this.d) + "/" + UUID.randomUUID().toString() + ".jpeg";
            a(str, bitmapCreateBitmap, Bitmap.CompressFormat.JPEG, this.f);
            return Uri.parse("file://" + str);
        } catch (Exception e) {
            Log.d(b, e.toString());
            return uri;
        }
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // android.os.AsyncTask
    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
    public void onPostExecute(Uri uri) {
        this.e.a(uri);
    }

    public boolean a(String str, Bitmap bitmap, Bitmap.CompressFormat compressFormat, int i) throws Throwable {
        if (bitmap == null) {
            return false;
        }
        File file = new File(str);
        FileOutputStream fileOutputStream = null;
        try {
            try {
                if (!file.createNewFile()) {
                    return false;
                }
                FileOutputStream fileOutputStream2 = new FileOutputStream(file);
                try {
                    boolean zCompress = bitmap.compress(compressFormat, i, fileOutputStream2);
                    try {
                        fileOutputStream2.close();
                    } catch (IOException e) {
                        Log.e(b, e.getMessage());
                    }
                    return zCompress;
                } catch (Exception e2) {
                    e = e2;
                    fileOutputStream = fileOutputStream2;
                    Log.e(b, "error while saveDataToFile, filePath : " + str, e);
                    if (fileOutputStream != null) {
                        try {
                            fileOutputStream.close();
                        } catch (IOException e3) {
                            Log.e(b, e3.getMessage());
                        }
                    }
                    return false;
                } catch (Throwable th) {
                    th = th;
                    fileOutputStream = fileOutputStream2;
                }
            } catch (Throwable th2) {
                th = th2;
            }
            if (fileOutputStream != null) {
                try {
                    fileOutputStream.close();
                } catch (IOException e4) {
                    Log.e(b, e4.getMessage());
                }
            }
            throw th;
        } catch (Exception e5) {
            e = e5;
        }
    }
}
