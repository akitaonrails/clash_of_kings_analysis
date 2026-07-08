package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzkk implements zzmh {
    UNKNOWN(0),
    OFF(1),
    ON(2);

    private static final zzmi<zzkk> zzd = new zzmi<zzkk>() { // from class: com.google.android.gms.internal.contextmanager.zzki
    };
    private final int zzf;

    zzkk(int i) {
        this.zzf = i;
    }

    public static zzkk zzb(int i) {
        if (i == 0) {
            return UNKNOWN;
        }
        if (i == 1) {
            return OFF;
        }
        if (i != 2) {
            return null;
        }
        return ON;
    }

    public static zzmj zzc() {
        return zzkj.zza;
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
