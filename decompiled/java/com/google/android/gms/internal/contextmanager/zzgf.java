package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzgf implements zzmh {
    UNKNOWN_PLACE_FENCE_TRIGGER_TYPE(0),
    IN(1),
    ENTERING(2),
    EXITING(3),
    SCREEN_ON_CHANGE(4),
    AT_A_PLACE_CHANGE(5);

    private static final zzmi<zzgf> zzg = new zzmi<zzgf>() { // from class: com.google.android.gms.internal.contextmanager.zzgd
    };
    private final int zzi;

    zzgf(int i) {
        this.zzi = i;
    }

    public static zzgf zzb(int i) {
        if (i == 0) {
            return UNKNOWN_PLACE_FENCE_TRIGGER_TYPE;
        }
        if (i == 1) {
            return IN;
        }
        if (i == 2) {
            return ENTERING;
        }
        if (i == 3) {
            return EXITING;
        }
        if (i == 4) {
            return SCREEN_ON_CHANGE;
        }
        if (i != 5) {
            return null;
        }
        return AT_A_PLACE_CHANGE;
    }

    public static zzmj zzc() {
        return zzge.zza;
    }

    @Override // java.lang.Enum
    public final String toString() {
        return "<" + getClass().getName() + '@' + Integer.toHexString(System.identityHashCode(this)) + " number=" + this.zzi + " name=" + name() + Typography.greater;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmh
    public final int zza() {
        return this.zzi;
    }
}
