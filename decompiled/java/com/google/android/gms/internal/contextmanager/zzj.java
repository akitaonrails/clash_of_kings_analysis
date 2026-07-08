package com.google.android.gms.internal.contextmanager;

import android.util.Log;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzj {
    public static String zza(String str, String str2) {
        if (!zzd(6)) {
            return "";
        }
        String strZzc = zzc(str, str2, new Object[0]);
        Log.e("ctxmgr", strZzc);
        return strZzc;
    }

    public static String zzb(String str, String str2, Object obj) {
        if (!zzd(6)) {
            return "";
        }
        String strZzc = zzc(str, str2, obj);
        Log.e("ctxmgr", strZzc);
        return strZzc;
    }

    private static String zzc(String str, String str2, Object... objArr) {
        if (objArr.length == 0) {
            return String.format("[%s]%s", str, str2);
        }
        String strValueOf = String.valueOf(String.format("[%s]", str));
        String strValueOf2 = String.valueOf(String.format(str2, objArr));
        return strValueOf2.length() != 0 ? strValueOf.concat(strValueOf2) : new String(strValueOf);
    }

    private static boolean zzd(int i) {
        return Log.isLoggable("ctxmgr", 6);
    }
}
