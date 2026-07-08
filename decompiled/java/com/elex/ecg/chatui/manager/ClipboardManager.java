package com.elex.ecg.chatui.manager;

import android.content.ClipData;
import android.content.Context;
import android.text.TextUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ClipboardManager {
    public static void copy(Context context, String str) {
        if (TextUtils.isEmpty(str)) {
            str = "";
        }
        ((android.content.ClipboardManager) context.getSystemService("clipboard")).setPrimaryClip(ClipData.newPlainText("cok_chatui_" + System.currentTimeMillis(), str));
    }
}
