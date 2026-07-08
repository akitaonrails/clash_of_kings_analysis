package com.elex.optc.log;

import android.content.Context;
import android.os.Environment;
import android.text.TextUtils;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.hcg.cok.StorageAdapter;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes3.dex */
public class FileUtil {
    private static final String TAG = "OPT.FILE";

    public static boolean isExternalStorageWritable() {
        return "mounted".equals(Environment.getExternalStorageState());
    }

    public boolean isExternalStorageReadable() {
        String externalStorageState = Environment.getExternalStorageState();
        return "mounted".equals(externalStorageState) || "mounted_ro".equals(externalStorageState);
    }

    public static File getFileStorageDir(Context context, String str) {
        File file;
        try {
            file = new File(context.getExternalFilesDir(Environment.DIRECTORY_DOCUMENTS), str);
        } catch (Exception e) {
            e.printStackTrace();
            LogUtil.e(TAG, "getFileStorageDir e : " + e.getMessage());
            file = null;
        }
        if (file == null || !file.mkdirs()) {
            LogUtil.e(TAG, "Directory not created");
        }
        return file;
    }

    public static File getFileInternalDir(Context context, String str) {
        File file = new File(context.getFilesDir(), str);
        if (!file.mkdirs()) {
            LogUtil.e(TAG, "Directory internal not created");
        }
        return file;
    }

    public static boolean writeFile(Context context, String str, String str2, boolean z) {
        FileOutputStream fileOutputStream;
        FileOutputStream fileOutputStream2 = null;
        try {
            try {
                File file = new File(getFileRootPath(context), str);
                LogUtil.d(TAG, "writeFile filename : " + str + "  content : " + str2);
                fileOutputStream = new FileOutputStream(file, z);
            } catch (Exception e) {
                e = e;
            }
        } catch (Throwable th) {
            th = th;
        }
        try {
            fileOutputStream.write(str2.getBytes());
            fileOutputStream.flush();
            try {
                fileOutputStream.close();
                return true;
            } catch (IOException e2) {
                e2.printStackTrace();
                return true;
            }
        } catch (Exception e3) {
            e = e3;
            fileOutputStream2 = fileOutputStream;
            e.printStackTrace();
            LogUtil.e(TAG, "writeFile e : " + e.getMessage());
            if (fileOutputStream2 == null) {
                return false;
            }
            try {
                fileOutputStream2.close();
                return false;
            } catch (IOException e4) {
                e4.printStackTrace();
                return false;
            }
        } catch (Throwable th2) {
            th = th2;
            fileOutputStream2 = fileOutputStream;
            if (fileOutputStream2 != null) {
                try {
                    fileOutputStream2.close();
                } catch (IOException e5) {
                    e5.printStackTrace();
                }
            }
            throw th;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:37:0x003b A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String readFile(android.content.Context r2, java.lang.String r3) {
        /*
            r2 = 0
            java.io.FileInputStream r0 = new java.io.FileInputStream     // Catch: java.lang.Throwable -> L21 java.lang.Exception -> L25
            r0.<init>(r3)     // Catch: java.lang.Throwable -> L21 java.lang.Exception -> L25
            int r2 = r0.available()     // Catch: java.lang.Exception -> L1f java.lang.Throwable -> L38
            byte[] r2 = new byte[r2]     // Catch: java.lang.Exception -> L1f java.lang.Throwable -> L38
            r0.read(r2)     // Catch: java.lang.Exception -> L1f java.lang.Throwable -> L38
            java.lang.String r3 = new java.lang.String     // Catch: java.lang.Exception -> L1f java.lang.Throwable -> L38
            java.lang.String r1 = "UTF-8"
            r3.<init>(r2, r1)     // Catch: java.lang.Exception -> L1f java.lang.Throwable -> L38
            r0.close()     // Catch: java.io.IOException -> L1a
            goto L37
        L1a:
            r2 = move-exception
            r2.printStackTrace()
            goto L37
        L1f:
            r2 = move-exception
            goto L28
        L21:
            r3 = move-exception
            r0 = r2
            r2 = r3
            goto L39
        L25:
            r3 = move-exception
            r0 = r2
            r2 = r3
        L28:
            r2.printStackTrace()     // Catch: java.lang.Throwable -> L38
            if (r0 == 0) goto L35
            r0.close()     // Catch: java.io.IOException -> L31
            goto L35
        L31:
            r2 = move-exception
            r2.printStackTrace()
        L35:
            java.lang.String r3 = ""
        L37:
            return r3
        L38:
            r2 = move-exception
        L39:
            if (r0 == 0) goto L43
            r0.close()     // Catch: java.io.IOException -> L3f
            goto L43
        L3f:
            r3 = move-exception
            r3.printStackTrace()
        L43:
            throw r2
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.optc.log.FileUtil.readFile(android.content.Context, java.lang.String):java.lang.String");
    }

    public static File getFileRootPath(Context context) {
        File fileInternalDir;
        File file = null;
        try {
            if (isExternalStorageWritable()) {
                fileInternalDir = getFileStorageDir(context, "log");
            } else {
                fileInternalDir = getFileInternalDir(context, "log");
            }
            file = fileInternalDir;
            return file == null ? new File(StorageAdapter.getExternalStorageDirectory(), "optLog") : file;
        } catch (Exception e) {
            e.printStackTrace();
            LogUtil.e(TAG, "getFileRootPath e : " + e.getMessage());
            return file;
        }
    }

    public static ArrayList<String> getFiles(String str, String str2) {
        ArrayList<String> arrayList = new ArrayList<>();
        File[] fileArrListFiles = new File(str).listFiles();
        if (fileArrListFiles != null && fileArrListFiles.length != 0) {
            for (File file : fileArrListFiles) {
                if (file.isFile() && file.getPath().substring(file.getPath().lastIndexOf(InstructionFileId.DOT) + 1).equals(str2)) {
                    arrayList.add(file.getPath());
                }
            }
        }
        return arrayList;
    }

    public static boolean exists(String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        return new File(str).exists();
    }

    public static boolean exists(File file) {
        if (file == null) {
            return false;
        }
        return file.exists();
    }

    public static void deleteAll(File file) {
        if (exists(file)) {
            if (file.isFile()) {
                file.delete();
                return;
            }
            if (file.isDirectory()) {
                File[] fileArrListFiles = file.listFiles();
                if (fileArrListFiles == null || fileArrListFiles.length == 0) {
                    file.delete();
                    return;
                }
                for (File file2 : fileArrListFiles) {
                    delete(file2);
                }
                file.delete();
            }
        }
    }

    public static boolean delete(File file) {
        if (exists(file) && file.isFile()) {
            return file.delete();
        }
        return false;
    }

    public static boolean delete(String str) {
        if (!TextUtils.isEmpty(str) && exists(str)) {
            return delete(new File(str));
        }
        return false;
    }

    public static String getFilePath(Context context, String str) {
        return getFileRootPath(context) + "/" + str;
    }
}
