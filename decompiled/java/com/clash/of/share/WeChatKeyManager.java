package com.clash.of.share;

import android.content.Context;

/* JADX INFO: loaded from: classes.dex */
public class WeChatKeyManager {
    private static final String KEY_COK_BETA = "wxb8f607f2592a07e5";
    private static final String KEY_COK_CN1 = "wx18e5b56e133c99a5";
    private static final String KEY_COK_EWAN = "wxa4d30f0cfb6521ce";
    private static final String KEY_COK_GOOGLE = "wxd7cd8ec74fd1f290";
    private static final String KEY_COK_GOOGLE_GREEN = "wxedc6253224f99470";
    private static final String KEY_COK_HUAWEI = "wxcb5a0382c8a0c3a6";
    private static final String KEY_COK_MI = "wx9fdda23457a62fb5";
    private static final String KEY_COK_MIHY = "wx503a55c1e924f85f";
    private static final String KEY_COK_TX = "wx13ee52a3795c04aa";
    private static final String KEY_COK_UC = "wxf68615eaffac5e0b";
    private static final String KEY_COK_VIVO = "wxee86b4ee723cf1a5";
    private static final String PACKAGE_COK_BETA = "com.hcg.cok.beta";
    private static final String PACKAGE_COK_CN1 = "com.hcg.cok.cn1";
    private static final String PACKAGE_COK_EWAN = "com.hcg.cok.ewan";
    private static final String PACKAGE_COK_GOOGLE = "com.hcg.cok.gp";
    private static final String PACKAGE_COK_GOOGLE_GREEN = "com.hcg.cokgreen.gp";
    private static final String PACKAGE_COK_HUAWEI = "com.hcg.cok.huawei";
    private static final String PACKAGE_COK_MI = "com.hcg.cok.mi";
    private static final String PACKAGE_COK_MIHY = "com.hcg.cok.mihy";
    private static final String PACKAGE_COK_TX = "com.tencent.tmgp.cokqq";
    private static final String PACKAGE_COK_UC = "com.hcg.cok.uc";
    private static final String PACKAGE_COK_VIVO = "com.hcg.cok.vivo";

    public static String getApiKey(Context context) {
        String packageName = context.getPackageName();
        if (PACKAGE_COK_MI.equals(packageName)) {
            return KEY_COK_MI;
        }
        if (PACKAGE_COK_TX.equals(packageName)) {
            return KEY_COK_TX;
        }
        if (PACKAGE_COK_HUAWEI.equals(packageName)) {
            return KEY_COK_HUAWEI;
        }
        if (PACKAGE_COK_CN1.equals(packageName)) {
            return KEY_COK_CN1;
        }
        if ("com.hcg.cok.gp".equals(packageName)) {
            return KEY_COK_GOOGLE;
        }
        if (PACKAGE_COK_VIVO.equals(packageName)) {
            return KEY_COK_VIVO;
        }
        if (PACKAGE_COK_MIHY.equals(packageName)) {
            return KEY_COK_MIHY;
        }
        if (PACKAGE_COK_EWAN.equals(packageName)) {
            return KEY_COK_EWAN;
        }
        if (PACKAGE_COK_UC.equals(packageName)) {
            return KEY_COK_UC;
        }
        if (PACKAGE_COK_BETA.equals(packageName)) {
            return KEY_COK_BETA;
        }
        return PACKAGE_COK_GOOGLE_GREEN.equals(packageName) ? KEY_COK_GOOGLE_GREEN : KEY_COK_GOOGLE;
    }
}
