package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzfg implements zzmh {
    UNKNOWN_LOCATION_FENCE_TRIGGER_TYPE(0),
    IN(1),
    ENTERING(2),
    EXITING(3);

    private static final zzmi<zzfg> zze = new zzmi<zzfg>() { // from class: com.google.android.gms.internal.contextmanager.zzfe
    };
    private final int zzg;

    zzfg(int i) {
        this.zzg = i;
    }

    public static zzfg zzb(int i) {
        if (i == 0) {
            return UNKNOWN_LOCATION_FENCE_TRIGGER_TYPE;
        }
        if (i == 1) {
            return IN;
        }
        if (i == 2) {
            return ENTERING;
        }
        if (i != 3) {
            return null;
        }
        return EXITING;
    }

    public static zzmj zzc() {
        return zzff.zza;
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
