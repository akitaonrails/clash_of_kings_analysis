package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzdt implements zzmh {
    UNKNOWN_SIGNAL_TYPE(0),
    OBSERVED(1),
    INFERRED(2),
    MODEL(3),
    REPLAY_INJECTED(4);

    private static final zzmi<zzdt> zzf = new zzmi<zzdt>() { // from class: com.google.android.gms.internal.contextmanager.zzdr
    };
    private final int zzh;

    zzdt(int i) {
        this.zzh = i;
    }

    public static zzdt zzb(int i) {
        if (i == 0) {
            return UNKNOWN_SIGNAL_TYPE;
        }
        if (i == 1) {
            return OBSERVED;
        }
        if (i == 2) {
            return INFERRED;
        }
        if (i == 3) {
            return MODEL;
        }
        if (i != 4) {
            return null;
        }
        return REPLAY_INJECTED;
    }

    public static zzmj zzc() {
        return zzds.zza;
    }

    @Override // java.lang.Enum
    public final String toString() {
        return "<" + getClass().getName() + '@' + Integer.toHexString(System.identityHashCode(this)) + " number=" + this.zzh + " name=" + name() + Typography.greater;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmh
    public final int zza() {
        return this.zzh;
    }
}
