package com.sina.weibo.sdk;

import android.content.Context;
import android.media.MediaMetadataRetriever;
import android.net.Uri;
import android.text.TextUtils;
import android.webkit.MimeTypeMap;
import java.io.File;

/* JADX INFO: loaded from: classes5.dex */
public final class l {
    public static long a(String str) {
        if (TextUtils.isEmpty(str) || !new File(str).exists()) {
            return 0L;
        }
        MediaMetadataRetriever mediaMetadataRetriever = new MediaMetadataRetriever();
        mediaMetadataRetriever.setDataSource(str);
        return Long.parseLong(mediaMetadataRetriever.extractMetadata(9));
    }

    public static boolean b(Context context, Uri uri) {
        String mimeTypeFromExtension;
        try {
            if ("content".equals(uri.getScheme())) {
                mimeTypeFromExtension = context.getContentResolver().getType(uri);
            } else {
                mimeTypeFromExtension = MimeTypeMap.getSingleton().getMimeTypeFromExtension(MimeTypeMap.getFileExtensionFromUrl(uri.toString()).toLowerCase());
            }
            if (!TextUtils.isEmpty(mimeTypeFromExtension) && mimeTypeFromExtension.startsWith("image/") && (mimeTypeFromExtension.contains("jpg") || mimeTypeFromExtension.contains("gif") || mimeTypeFromExtension.contains("png") || mimeTypeFromExtension.contains("jpeg"))) {
                return true;
            }
            n.b(n.b, "unexpected mimeType(" + mimeTypeFromExtension + ") for image " + uri);
            return false;
        } catch (Exception e) {
            n.a(n.b, "process mimeType fail ", e);
            return false;
        }
    }

    public static boolean c(Context context, Uri uri) {
        try {
            String type = "content".equals(uri.getScheme()) ? context.getContentResolver().getType(uri) : MimeTypeMap.getSingleton().getMimeTypeFromExtension(MimeTypeMap.getFileExtensionFromUrl(uri.toString()).toLowerCase());
            if (!TextUtils.isEmpty(type) ? type.startsWith("video/") : false) {
                return true;
            }
            n.b(n.b, "unexpected mimeType(" + type + ") for video " + uri);
            return false;
        } catch (Exception e) {
            n.a(n.b, "process mimeType fail ", e);
            return false;
        }
    }

    public static String a(Context context, Uri uri) {
        String string = uri.toString();
        return new File(context.getExternalFilesDir(null), string.substring(string.lastIndexOf("/"))).getAbsolutePath();
    }
}
