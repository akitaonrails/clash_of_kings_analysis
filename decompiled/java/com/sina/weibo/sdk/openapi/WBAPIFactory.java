package com.sina.weibo.sdk.openapi;

import android.content.Context;
import com.sina.weibo.sdk.e0;

/* JADX INFO: loaded from: classes5.dex */
public class WBAPIFactory {
    public static IWBAPI createWBAPI(Context context) {
        return new e0(context);
    }
}
