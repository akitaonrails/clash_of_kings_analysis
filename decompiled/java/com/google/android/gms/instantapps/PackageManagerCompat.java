package com.google.android.gms.instantapps;

import android.content.pm.ApplicationInfo;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes3.dex */
public interface PackageManagerCompat {
    ApplicationInfo getApplicationInfo(String str, int i) throws PackageManager.NameNotFoundException;

    CharSequence getApplicationLabel(ApplicationInfo applicationInfo);

    String getInstallerPackageName(String str);

    byte[] getInstantAppCookie();

    int getInstantAppCookieMaxSize();

    PackageInfo getPackageInfo(String str, int i) throws PackageManager.NameNotFoundException;

    String[] getPackagesForUid(int i);

    boolean isInstantApp();

    boolean isInstantApp(String str);

    boolean setInstantAppCookie(byte[] bArr);
}
