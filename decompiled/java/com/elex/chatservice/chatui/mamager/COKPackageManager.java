package com.elex.chatservice.chatui.mamager;

import android.content.Context;
import com.elex.chatservice.chatui.log.SDKLog;

/* JADX INFO: loaded from: classes.dex */
public class COKPackageManager {
    private static final String PACKAGE_COK_AMAZON = "com.hcg.cok.amazon";
    private static final String PACKAGE_COK_AU = "com.hcg.cok.au";
    private static final String PACKAGE_COK_BETA = "com.hcg.cok.beta";
    private static final String PACKAGE_COK_CAFEBAZAAR = "com.hcg.cok.cafebazaar";
    private static final String PACKAGE_COK_CN1 = "com.hcg.cok.cn1";
    private static final String PACKAGE_COK_EWAN = "com.hcg.cok.ewan";
    private static final String PACKAGE_COK_GASH = "com.hcg.cok.gash";
    private static final String PACKAGE_COK_GOOGLE = "com.hcg.cok.gp";
    private static final String PACKAGE_COK_HUAWEI = "com.hcg.cok.huawei";
    private static final String PACKAGE_COK_INNER = "com.clash.of.kings.inner";
    private static final String PACKAGE_COK_MI = "com.hcg.cok.mi";
    private static final String PACKAGE_COK_MIHY = "com.hcg.cok.mihy";
    private static final String PACKAGE_COK_MYCARD = "com.hcg.cok.mycard";
    private static final String PACKAGE_COK_TSTORE = "com.hcg.cok.tstore";
    private static final String PACKAGE_COK_TX = "com.tencent.tmgp.cokqq";
    private static final String PACKAGE_COK_UC = "com.hcg.cok.uc";
    private static final String PACKAGE_COK_VIVO = "com.hcg.cok.vivo";
    private static final String TAG = "COKPackageManager";

    public static boolean isInner(Context context) {
        return isInner(getPackageName(context));
    }

    public static boolean isInner(String str) {
        return PACKAGE_COK_INNER.equals(str);
    }

    public static boolean isBeta(Context context) {
        return isBeta(getPackageName(context));
    }

    public static boolean isBeta(String str) {
        return PACKAGE_COK_BETA.equals(str);
    }

    public static boolean isCN1(Context context) {
        return isCN1(getPackageName(context));
    }

    public static boolean isCN1(String str) {
        return PACKAGE_COK_CN1.equals(str);
    }

    public static boolean isGoogle(Context context) {
        return isGoogle(getPackageName(context));
    }

    public static boolean isGoogle(String str) {
        return "com.hcg.cok.gp".equals(str);
    }

    public static boolean isAmazon(Context context) {
        return isAmazon(getPackageName(context));
    }

    public static boolean isAmazon(String str) {
        return PACKAGE_COK_AMAZON.equals(str);
    }

    public static boolean isAu(Context context) {
        return isAu(getPackageName(context));
    }

    public static boolean isAu(String str) {
        return PACKAGE_COK_AU.equals(str);
    }

    public static boolean isCafebazaar(Context context) {
        return isCafebazaar(getPackageName(context));
    }

    public static boolean isCafebazaar(String str) {
        return PACKAGE_COK_CAFEBAZAAR.equals(str);
    }

    public static boolean isGash(Context context) {
        return isGash(getPackageName(context));
    }

    public static boolean isGash(String str) {
        return PACKAGE_COK_GASH.equals(str);
    }

    public static boolean isMycard(Context context) {
        return isMycard(getPackageName(context));
    }

    public static boolean isMycard(String str) {
        return PACKAGE_COK_MYCARD.equals(str);
    }

    public static boolean isTstore(Context context) {
        return isTstore(getPackageName(context));
    }

    public static boolean isTstore(String str) {
        return PACKAGE_COK_TSTORE.equals(str);
    }

    public static boolean isMi(Context context) {
        return isMi(getPackageName(context));
    }

    public static boolean isMi(String str) {
        return PACKAGE_COK_MI.equals(str);
    }

    public static boolean isTx(Context context) {
        return isTx(getPackageName(context));
    }

    public static boolean isTx(String str) {
        return PACKAGE_COK_TX.equals(str);
    }

    public static boolean isHuawei(Context context) {
        return isHuawei(getPackageName(context));
    }

    public static boolean isHuawei(String str) {
        return PACKAGE_COK_HUAWEI.equals(str);
    }

    public static boolean isVivo(Context context) {
        return isVivo(getPackageName(context));
    }

    public static boolean isVivo(String str) {
        return PACKAGE_COK_VIVO.equals(str);
    }

    public static boolean isMihy(Context context) {
        return isMihy(getPackageName(context));
    }

    public static boolean isMihy(String str) {
        return PACKAGE_COK_MIHY.equals(str);
    }

    public static boolean isEwan(Context context) {
        return isEwan(getPackageName(context));
    }

    public static boolean isEwan(String str) {
        return PACKAGE_COK_EWAN.equals(str);
    }

    public static boolean isUc(Context context) {
        return isUc(getPackageName(context));
    }

    public static boolean isUc(String str) {
        return PACKAGE_COK_UC.equals(str);
    }

    public static String getPackageName(Context context) {
        try {
            return context.getPackageName();
        } catch (Exception e) {
            SDKLog.d(TAG, "getPackageName err:", e);
            return null;
        }
    }
}
