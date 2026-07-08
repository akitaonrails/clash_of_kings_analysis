package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzik implements zzmh {
    UNKNOWN_WANDER_STATE_FENCE_TRIGGER_TYPE(0),
    IS_WANDERING(1),
    STARTING_WANDER(2),
    STOPPING_WANDER(3);

    private static final zzmi<zzik> zze = new zzmi<zzik>() { // from class: com.google.android.gms.internal.contextmanager.zzii
    };
    private final int zzg;

    zzik(int i) {
        this.zzg = i;
    }

    public static zzik zzb(int i) {
        if (i == 0) {
            return UNKNOWN_WANDER_STATE_FENCE_TRIGGER_TYPE;
        }
        if (i == 1) {
            return IS_WANDERING;
        }
        if (i == 2) {
            return STARTING_WANDER;
        }
        if (i != 3) {
            return null;
        }
        return STOPPING_WANDER;
    }

    public static zzmj zzc() {
        return zzij.zza;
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
