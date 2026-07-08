package com.elex.timeline.utils;

import android.graphics.Color;
import android.text.TextUtils;
import com.elex.chatservice.util.LogUtil;
import com.facebook.internal.security.CertificateUtil;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class ColorCache implements Serializable {
    private static final String TAG = "ColorCache";
    private int cache;
    private String color;
    private boolean hasCache;

    public int getColor(String str) {
        if (isChange(str)) {
            clear();
        }
        this.color = str;
        return getCache();
    }

    private boolean isChange(String str) {
        if (this.color == null) {
            return str != null;
        }
        return !r0.equals(str);
    }

    private int getCache() {
        if (!this.hasCache) {
            init();
        }
        return this.cache;
    }

    private void init() {
        this.cache = parseColor(this.color);
        this.hasCache = true;
    }

    private void clear() {
        this.hasCache = false;
        this.cache = -1;
    }

    private static int parseColor(String str) {
        String[] strArrSplit;
        try {
            if (!TextUtils.isEmpty(str) && (strArrSplit = str.split(CertificateUtil.DELIMITER)) != null && strArrSplit.length >= 3) {
                int[] iArr = new int[3];
                for (int i = 0; i < 3; i++) {
                    iArr[i] = Integer.parseInt(strArrSplit[i]);
                }
                return Color.rgb(iArr[0], iArr[1], iArr[2]);
            }
            return -1;
        } catch (Exception e) {
            LogUtil.printVariablesWithFuctionName(3, TAG, "error:", e);
            return -1;
        }
    }
}
