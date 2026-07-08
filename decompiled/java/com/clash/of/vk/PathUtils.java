package com.clash.of.vk;

import android.content.Context;
import android.database.Cursor;
import android.net.Uri;

/* JADX INFO: loaded from: classes.dex */
public class PathUtils {
    public static synchronized String getPath(Context context, Uri uri) {
        if (uri.getScheme() == "file") {
            if (uri.getPath() == null) {
                return "";
            }
            return uri.getPath();
        }
        Cursor cursorQuery = context.getContentResolver().query(uri, new String[]{"_data"}, null, null, null);
        if (cursorQuery != null) {
            int columnIndexOrThrow = cursorQuery.getColumnIndexOrThrow("_data");
            cursorQuery.moveToFirst();
            return "file://" + cursorQuery.getString(columnIndexOrThrow);
        }
        return "";
    }
}
