package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzkb implements zzmh {
    UNKNOWN_METER_TYPE(0),
    METERED(1),
    UNMETERED(2);

    private static final zzmi<zzkb> zzd = new zzmi<zzkb>() { // from class: com.google.android.gms.internal.contextmanager.zzjz
    };
    private final int zzf;

    zzkb(int i) {
        this.zzf = i;
    }

    public static zzkb zzb(int i) {
        if (i == 0) {
            return UNKNOWN_METER_TYPE;
        }
        if (i == 1) {
            return METERED;
        }
        if (i != 2) {
            return null;
        }
        return UNMETERED;
    }

    public static zzmj zzc() {
        return zzka.zza;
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
