package com.naver.glink.android.sdk.ui.profile.image;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.Environment;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;

/* JADX INFO: compiled from: BitmapUtil.java */
/* JADX INFO: loaded from: classes5.dex */
public class a {
    public static final String c;
    public static final String b = "plug";

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final String f440a = Environment.getExternalStorageDirectory().getPath() + File.separator + b + File.separator + ".img";

    private static int a(Context context, int i) {
        return 1;
    }

    static {
        StringBuilder sb = new StringBuilder();
        sb.append(Environment.getExternalStorageDirectory().getAbsolutePath());
        sb.append(File.separator);
        sb.append(b);
        c = sb.toString();
    }

    public static Bitmap a(Context context, String str) {
        C0094a c0094aA = a(str);
        int i = c0094aA.c;
        int i2 = c0094aA.b;
        if (i == 0 && i2 == 0) {
            return null;
        }
        if (i <= i2) {
            i = i2;
        }
        int iA = a(context, i);
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inSampleSize = iA;
        return BitmapFactory.decodeFile(str, options);
    }

    public static C0094a a(String str) {
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inJustDecodeBounds = true;
        BitmapFactory.decodeFile(str, options);
        return new C0094a(str, options.outHeight, options.outWidth);
    }

    public static boolean a(String str, Bitmap bitmap) throws Throwable {
        FileOutputStream fileOutputStream;
        if (bitmap != null && !bitmap.isRecycled()) {
            a();
            File file = new File(str);
            try {
                file.createNewFile();
                if (bitmap.isRecycled()) {
                    return false;
                }
                FileOutputStream fileOutputStream2 = null;
                try {
                    try {
                        fileOutputStream = new FileOutputStream(file);
                    } catch (Throwable th) {
                        th = th;
                    }
                } catch (FileNotFoundException e) {
                    e = e;
                } catch (Exception e2) {
                    e = e2;
                }
                try {
                    if (str.endsWith("png")) {
                        bitmap.compress(Bitmap.CompressFormat.PNG, 100, fileOutputStream);
                    } else {
                        bitmap.compress(Bitmap.CompressFormat.JPEG, 90, fileOutputStream);
                    }
                    try {
                        fileOutputStream.close();
                        return true;
                    } catch (IOException e3) {
                        e3.printStackTrace();
                        return true;
                    }
                } catch (FileNotFoundException e4) {
                    e = e4;
                    fileOutputStream2 = fileOutputStream;
                    e.printStackTrace();
                    if (fileOutputStream2 != null) {
                        try {
                            fileOutputStream2.close();
                        } catch (IOException e5) {
                            e5.printStackTrace();
                        }
                    }
                    return false;
                } catch (Exception e6) {
                    e = e6;
                    fileOutputStream2 = fileOutputStream;
                    e.printStackTrace();
                    if (fileOutputStream2 != null) {
                        try {
                            fileOutputStream2.close();
                        } catch (IOException e7) {
                            e7.printStackTrace();
                        }
                    }
                    return false;
                } catch (Throwable th2) {
                    th = th2;
                    fileOutputStream2 = fileOutputStream;
                    if (fileOutputStream2 != null) {
                        try {
                            fileOutputStream2.close();
                        } catch (IOException e8) {
                            e8.printStackTrace();
                        }
                    }
                    throw th;
                }
            } catch (IOException e9) {
                e9.printStackTrace();
            }
        }
        return false;
    }

    public static void b(String str) {
        File file = new File(str);
        if (file.isDirectory()) {
            for (String str2 : file.list()) {
                File file2 = new File(file, str2);
                if (file2.isFile()) {
                    file2.delete();
                }
            }
        }
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.profile.image.a$a, reason: collision with other inner class name */
    /* JADX INFO: compiled from: BitmapUtil.java */
    public static class C0094a {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public String f441a;
        public int b;
        public int c;

        public C0094a(String str, int i, int i2) {
            this.f441a = str;
            this.b = i;
            this.c = i2;
        }
    }

    public static void a() {
        String str = f440a;
        File file = new File(str);
        if (!file.exists()) {
            file.mkdirs();
        }
        File file2 = new File(str, ".nomedia");
        if (!file2.exists()) {
            try {
                file2.createNewFile();
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
        File file3 = new File(c);
        if (file3.exists()) {
            return;
        }
        file3.mkdirs();
    }
}
