package com.clash.of.vk;

import android.content.ContentUris;
import android.content.Context;
import android.database.Cursor;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.provider.DocumentsContract;
import android.provider.MediaStore;
import androidx.core.content.FileProvider;
import com.facebook.internal.security.CertificateUtil;
import java.io.File;

/* JADX INFO: loaded from: classes.dex */
public class FileUtil {
    public static String getFileAbsolutePath(Context context, Uri uri) {
        Uri uri2 = null;
        if (context != null && uri != null) {
            if (Build.VERSION.SDK_INT < 29 && DocumentsContract.isDocumentUri(context, uri)) {
                if (isExternalStorageDocument(uri)) {
                    String[] strArrSplit = DocumentsContract.getDocumentId(uri).split(CertificateUtil.DELIMITER);
                    if ("primary".equalsIgnoreCase(strArrSplit[0])) {
                        return Environment.getExternalStorageDirectory() + "/" + strArrSplit[1];
                    }
                } else {
                    if (isDownloadsDocument(uri)) {
                        return getDataColumn(context, ContentUris.withAppendedId(Uri.parse("content://downloads/public_downloads"), Long.valueOf(DocumentsContract.getDocumentId(uri)).longValue()), null, null);
                    }
                    if (isMediaDocument(uri)) {
                        String[] strArrSplit2 = DocumentsContract.getDocumentId(uri).split(CertificateUtil.DELIMITER);
                        String str = strArrSplit2[0];
                        if ("image".equals(str)) {
                            uri2 = MediaStore.Images.Media.EXTERNAL_CONTENT_URI;
                        } else if ("video".equals(str)) {
                            uri2 = MediaStore.Video.Media.EXTERNAL_CONTENT_URI;
                        } else if ("audio".equals(str)) {
                            uri2 = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI;
                        }
                        return getDataColumn(context, uri2, "_id=?", new String[]{strArrSplit2[1]});
                    }
                }
            }
            if (Build.VERSION.SDK_INT >= 29) {
                return uriToFileApiQ(context, uri);
            }
            if ("content".equalsIgnoreCase(uri.getScheme())) {
                if (isGooglePhotosUri(uri)) {
                    return uri.getLastPathSegment();
                }
                return getDataColumn(context, uri, null, null);
            }
            if ("file".equalsIgnoreCase(uri.getScheme())) {
                return uri.getPath();
            }
        }
        return null;
    }

    private static synchronized String getRealFilePath(Context context, Uri uri) {
        int columnIndex;
        String string = null;
        if (uri == null) {
            return null;
        }
        String scheme = uri.getScheme();
        if (scheme == null || "file".equals(scheme)) {
            string = uri.getPath();
        } else if ("content".equals(scheme)) {
            Cursor cursorQuery = context.getContentResolver().query(uri, new String[]{"_data"}, null, null, null);
            if (cursorQuery != null) {
                if (cursorQuery.moveToFirst() && (columnIndex = cursorQuery.getColumnIndex("_data")) > -1) {
                    string = cursorQuery.getString(columnIndex);
                }
                cursorQuery.close();
            }
        }
        return string;
    }

    private static boolean isExternalStorageDocument(Uri uri) {
        return "com.android.externalstorage.documents".equals(uri.getAuthority());
    }

    private static boolean isDownloadsDocument(Uri uri) {
        return "com.android.providers.downloads.documents".equals(uri.getAuthority());
    }

    private static synchronized String getDataColumn(Context context, Uri uri, String str, String[] strArr) {
        Cursor cursor = null;
        try {
            Cursor cursorQuery = context.getContentResolver().query(uri, new String[]{"_data"}, str, strArr, null);
            if (cursorQuery != null) {
                try {
                    if (cursorQuery.moveToFirst()) {
                        String string = cursorQuery.getString(cursorQuery.getColumnIndexOrThrow("_data"));
                        if (cursorQuery != null) {
                            cursorQuery.close();
                        }
                        return string;
                    }
                } catch (Throwable th) {
                    th = th;
                    cursor = cursorQuery;
                    if (cursor != null) {
                        cursor.close();
                    }
                    throw th;
                }
            }
            if (cursorQuery != null) {
                cursorQuery.close();
            }
            return null;
        } catch (Throwable th2) {
            th = th2;
        }
    }

    private static boolean isMediaDocument(Uri uri) {
        return "com.android.providers.media.documents".equals(uri.getAuthority());
    }

    private static boolean isGooglePhotosUri(Uri uri) {
        return "com.google.android.apps.photos.content".equals(uri.getAuthority());
    }

    private static synchronized String getFileFromContentUri(Context context, Uri uri) {
        if (uri == null) {
            return null;
        }
        String[] strArr = {"_data", "_display_name"};
        Cursor cursorQuery = context.getContentResolver().query(uri, strArr, null, null, null);
        if (cursorQuery != null) {
            cursorQuery.moveToFirst();
            try {
                return cursorQuery.getString(cursorQuery.getColumnIndex(strArr[0]));
            } catch (Exception unused) {
            } finally {
                cursorQuery.close();
            }
        }
        return "";
    }

    /* JADX WARN: Removed duplicated region for block: B:19:0x008e A[PHI: r2
      0x008e: PHI (r2v3 java.io.File) = (r2v2 java.io.File), (r2v2 java.io.File), (r2v4 java.io.File) binds: [B:8:0x0025, B:10:0x0039, B:18:0x008b] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static synchronized java.lang.String uriToFileApiQ(android.content.Context r9, android.net.Uri r10) {
        /*
            java.lang.Class<com.clash.of.vk.FileUtil> r0 = com.clash.of.vk.FileUtil.class
            monitor-enter(r0)
            java.lang.String r1 = r10.getScheme()     // Catch: java.lang.Throwable -> L95
            java.lang.String r2 = "file"
            boolean r1 = r1.equals(r2)     // Catch: java.lang.Throwable -> L95
            if (r1 == 0) goto L1a
            java.io.File r9 = new java.io.File     // Catch: java.lang.Throwable -> L95
            java.lang.String r10 = r10.getPath()     // Catch: java.lang.Throwable -> L95
            r9.<init>(r10)     // Catch: java.lang.Throwable -> L95
            goto L8f
        L1a:
            java.lang.String r1 = r10.getScheme()     // Catch: java.lang.Throwable -> L95
            java.lang.String r2 = "content"
            boolean r1 = r1.equals(r2)     // Catch: java.lang.Throwable -> L95
            r2 = 0
            if (r1 == 0) goto L8e
            android.content.ContentResolver r1 = r9.getContentResolver()     // Catch: java.lang.Throwable -> L95
            r7 = 0
            r8 = 0
            r5 = 0
            r6 = 0
            r3 = r1
            r4 = r10
            android.database.Cursor r3 = r3.query(r4, r5, r6, r7, r8)     // Catch: java.lang.Throwable -> L95
            boolean r4 = r3.moveToFirst()     // Catch: java.lang.Throwable -> L95
            if (r4 == 0) goto L8e
            java.lang.String r4 = "_display_name"
            int r4 = r3.getColumnIndex(r4)     // Catch: java.lang.Throwable -> L95
            java.lang.String r3 = r3.getString(r4)     // Catch: java.lang.Throwable -> L95
            java.io.InputStream r10 = r1.openInputStream(r10)     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            java.io.File r1 = new java.io.File     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            java.io.File r9 = r9.getExternalCacheDir()     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            java.lang.String r9 = r9.getAbsolutePath()     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            java.lang.StringBuilder r4 = new java.lang.StringBuilder     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            r4.<init>()     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            double r5 = java.lang.Math.random()     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            r7 = 4607182418800017408(0x3ff0000000000000, double:1.0)
            double r5 = r5 + r7
            r7 = 4652007308841189376(0x408f400000000000, double:1000.0)
            double r5 = r5 * r7
            long r5 = java.lang.Math.round(r5)     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            r4.append(r5)     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            r4.append(r3)     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            java.lang.String r3 = r4.toString()     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            r1.<init>(r9, r3)     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            java.io.FileOutputStream r9 = new java.io.FileOutputStream     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            r9.<init>(r1)     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            net.sobot.SobotHelper$$ExternalSyntheticApiModelOutline0.m(r10, r9)     // Catch: java.io.IOException -> L8a java.lang.Throwable -> L95
            r9.close()     // Catch: java.io.IOException -> L87 java.lang.Throwable -> L95
            r10.close()     // Catch: java.io.IOException -> L87 java.lang.Throwable -> L95
            r9 = r1
            goto L8f
        L87:
            r9 = move-exception
            r2 = r1
            goto L8b
        L8a:
            r9 = move-exception
        L8b:
            r9.printStackTrace()     // Catch: java.lang.Throwable -> L95
        L8e:
            r9 = r2
        L8f:
            java.lang.String r9 = r9.getAbsolutePath()     // Catch: java.lang.Throwable -> L95
            monitor-exit(r0)
            return r9
        L95:
            r9 = move-exception
            monitor-exit(r0)     // Catch: java.lang.Throwable -> L95
            throw r9
        */
        throw new UnsupportedOperationException("Method not decompiled: com.clash.of.vk.FileUtil.uriToFileApiQ(android.content.Context, android.net.Uri):java.lang.String");
    }

    public static Uri toUri(Context context, String str) {
        if (Build.VERSION.SDK_INT >= 24) {
            return FileProvider.getUriForFile(context, context.getApplicationInfo().packageName + ".fileprovider", new File(str));
        }
        return Uri.fromFile(new File(str));
    }
}
