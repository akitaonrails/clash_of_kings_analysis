package com.google.android.gms.internal.instantapps;

import android.content.Context;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.util.Log;
import com.google.android.gms.common.GoogleSignatureVerifier;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzau {
    static boolean zza(Context context) {
        try {
            PackageInfo packageInfo = context.getPackageManager().getPackageInfo("com.google.android.gms", 64);
            if (GoogleSignatureVerifier.getInstance(context).isGooglePublicSignedPackage(packageInfo)) {
                return true;
            }
            String strValueOf = String.valueOf(packageInfo.packageName);
            Log.e("InstantAppsApi", strValueOf.length() != 0 ? "Incorrect signature for package ".concat(strValueOf) : new String("Incorrect signature for package "));
            return false;
        } catch (PackageManager.NameNotFoundException unused) {
            return false;
        }
    }
}
