package com.naver.glink.android.sdk.a;

import android.content.Context;
import android.database.Cursor;
import android.net.Uri;
import android.text.TextUtils;
import android.webkit.MimeTypeMap;
import com.amazonaws.services.s3.model.InstructionFileId;
import java.io.File;

/* JADX INFO: compiled from: FileUtils.java */
/* JADX INFO: loaded from: classes5.dex */
public class d {
    public static String a(Context context, Uri uri) throws Throwable {
        Cursor cursorQuery;
        Cursor cursor = null;
        string = null;
        string = null;
        string = null;
        String string = null;
        if ("content".equalsIgnoreCase(uri.getScheme())) {
            try {
                cursorQuery = context.getContentResolver().query(uri, new String[]{"_data"}, null, null, null);
                if (cursorQuery != null) {
                    try {
                        int columnIndexOrThrow = cursorQuery.getColumnIndexOrThrow("_data");
                        if (cursorQuery.moveToFirst()) {
                            string = cursorQuery.getString(columnIndexOrThrow);
                        }
                    } catch (Exception unused) {
                        if (cursorQuery != null) {
                        }
                        return string;
                    } catch (Throwable th) {
                        th = th;
                        cursor = cursorQuery;
                        if (cursor != null) {
                            cursor.close();
                        }
                        throw th;
                    }
                }
            } catch (Exception unused2) {
                cursorQuery = null;
            } catch (Throwable th2) {
                th = th2;
            }
            if (cursorQuery != null) {
                cursorQuery.close();
            }
            return string;
        }
        if ("file".equalsIgnoreCase(uri.getScheme())) {
            return uri.getPath();
        }
        return null;
    }

    public static long b(Context context, Uri uri) {
        long j = 0;
        if ("content".equalsIgnoreCase(uri.getScheme())) {
            Cursor cursorQuery = null;
            try {
                cursorQuery = context.getContentResolver().query(uri, new String[]{"_size"}, null, null, null);
                if (cursorQuery != null) {
                    int columnIndexOrThrow = cursorQuery.getColumnIndexOrThrow("_size");
                    if (cursorQuery.moveToFirst()) {
                        j = cursorQuery.getLong(columnIndexOrThrow);
                    }
                }
            } catch (Exception unused) {
                if (cursorQuery != null) {
                }
            } catch (Throwable th) {
                if (cursorQuery != null) {
                    cursorQuery.close();
                }
                throw th;
            }
            if (cursorQuery != null) {
                cursorQuery.close();
            }
            return j;
        }
        if ("file".equalsIgnoreCase(uri.getScheme())) {
            return new File(uri.getPath()).length();
        }
        return 0L;
    }

    public static String a(File file) {
        String name;
        int iLastIndexOf;
        if (file == null || (name = file.getName()) == null || (iLastIndexOf = name.lastIndexOf(InstructionFileId.DOT)) <= 0 || name.endsWith(InstructionFileId.DOT)) {
            return "";
        }
        return name.substring(iLastIndexOf + 1);
    }

    public static String b(File file) {
        String mimeTypeFromExtension = MimeTypeMap.getSingleton().getMimeTypeFromExtension(a(file));
        return TextUtils.isEmpty(mimeTypeFromExtension) ? "application/octet-stream" : mimeTypeFromExtension;
    }
}
