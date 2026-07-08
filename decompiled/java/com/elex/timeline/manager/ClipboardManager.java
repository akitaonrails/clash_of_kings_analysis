package com.elex.timeline.manager;

import android.content.ClipData;
import android.content.Context;
import android.text.TextUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ClipboardManager {
    public static void copy(Context context, String str) {
        if (TextUtils.isEmpty(str)) {
            str = "";
        }
        ((android.content.ClipboardManager) context.getSystemService("clipboard")).setPrimaryClip(ClipData.newPlainText("cok_" + System.currentTimeMillis(), str));
    }
}
