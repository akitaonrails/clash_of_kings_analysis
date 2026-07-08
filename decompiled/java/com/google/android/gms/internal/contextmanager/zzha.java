package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzha implements zzmh {
    UNKNOWN_SCREEN_FENCE_TRIGGER_TYPE(0),
    DURING(1),
    TURNING_ON(2),
    TURNING_OFF(3);

    private static final zzmi<zzha> zze = new zzmi<zzha>() { // from class: com.google.android.gms.internal.contextmanager.zzgy
    };
    private final int zzg;

    zzha(int i) {
        this.zzg = i;
    }

    public static zzha zzb(int i) {
        if (i == 0) {
            return UNKNOWN_SCREEN_FENCE_TRIGGER_TYPE;
        }
        if (i == 1) {
            return DURING;
        }
        if (i == 2) {
            return TURNING_ON;
        }
        if (i != 3) {
            return null;
        }
        return TURNING_OFF;
    }

    public static zzmj zzc() {
        return zzgz.zza;
    }

    @Override // java.lang.Enum
    public final String toString() {
        return "<" + getClass().getName() + '@' + Integer.toHexString(System.identityHashCode(this)) + " number=" + this.zzg + " name=" + name() + Typography.greater;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmh
    public final int zza() {
        return this.zzg;
    }
}
