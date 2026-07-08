package com.nhn.android.naverlogin.util;

/* JADX WARN: Classes with same name are omitted, all sources:
  classes5.dex
  com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk:3rdparty_login_library_android_4.1.4_source.jar:com/nhn/android/naverlogin/util/DeviceDisplayInfo.class
 */
/* JADX INFO: loaded from: classes5.dex */
public class DeviceDisplayInfo {
    public static boolean isMdpi(int i) {
        return i <= 160;
    }

    public static boolean isHdpi(int i) {
        return !isMdpi(i) && i <= 240;
    }

    public static boolean isXhdpi(int i) {
        return (isMdpi(i) || isHdpi(i)) ? false : true;
    }
}
