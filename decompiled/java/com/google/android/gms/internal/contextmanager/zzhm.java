package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzhm implements zzmh {
    UNKNOWN_MOMENT_FENCE_TRIGGER_TYPE(0),
    AROUND_SUNRISE(1),
    AROUND_SUNSET(2);

    private static final zzmi<zzhm> zzd = new zzmi<zzhm>() { // from class: com.google.android.gms.internal.contextmanager.zzhk
    };
    private final int zzf;

    zzhm(int i) {
        this.zzf = i;
    }

    public static zzhm zzb(int i) {
        if (i == 0) {
            return UNKNOWN_MOMENT_FENCE_TRIGGER_TYPE;
        }
        if (i == 1) {
            return AROUND_SUNRISE;
        }
        if (i != 2) {
            return null;
        }
        return AROUND_SUNSET;
    }

    public static zzmj zzc() {
        return zzhl.zza;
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
