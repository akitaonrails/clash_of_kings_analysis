package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zziw implements zzmh {
    UNKNOWN_WIFI_FENCE_TRIGGER_TYPE(0),
    CONNECTED(1),
    FOUND(2);

    private static final zzmi<zziw> zzd = new zzmi<zziw>() { // from class: com.google.android.gms.internal.contextmanager.zziu
    };
    private final int zzf;

    zziw(int i) {
        this.zzf = i;
    }

    public static zziw zzb(int i) {
        if (i == 0) {
            return UNKNOWN_WIFI_FENCE_TRIGGER_TYPE;
        }
        if (i == 1) {
            return CONNECTED;
        }
        if (i != 2) {
            return null;
        }
        return FOUND;
    }

    public static zzmj zzc() {
        return zziv.zza;
    }

    @Override // java.lang.Enum
    public final String toString() {
        return "<" + getClass().getName() + '@' + Integer.toHexString(System.identityHashCode(this)) + " number=" + this.zzf + " name=" + name() + Typography.greater;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmh
    public final int zza() {
        return this.zzf;
    }
}
