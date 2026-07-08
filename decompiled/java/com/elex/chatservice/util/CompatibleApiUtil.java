package com.elex.chatservice.util;

import android.view.View;
import com.nineoldandroids.view.ViewHelper;

/* JADX INFO: loaded from: classes3.dex */
public class CompatibleApiUtil {
    private static CompatibleApiUtil instance;

    public static CompatibleApiUtil getInstance() {
        if (instance == null) {
            instance = new CompatibleApiUtil();
        }
        return instance;
    }

    private CompatibleApiUtil() {
    }

    public void setButtonAlpha(View view, boolean z) {
        ViewHelper.setAlpha(view, z ? 1.0f : 0.4f);
    }
}
