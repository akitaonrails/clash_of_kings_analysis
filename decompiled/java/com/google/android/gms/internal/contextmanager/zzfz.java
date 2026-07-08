package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzfz implements zzmh {
    UNKNOWN_PHONE_LOCK_FENCE_TRIGGER_TYPE(0),
    DURING(1),
    UNLOCKING(2),
    LOCKING(3);

    private static final zzmi<zzfz> zze = new zzmi<zzfz>() { // from class: com.google.android.gms.internal.contextmanager.zzfx
    };
    private final int zzg;

    zzfz(int i) {
        this.zzg = i;
    }

    public static zzfz zzb(int i) {
        if (i == 0) {
            return UNKNOWN_PHONE_LOCK_FENCE_TRIGGER_TYPE;
        }
        if (i == 1) {
            return DURING;
        }
        if (i == 2) {
            return UNLOCKING;
        }
        if (i != 3) {
            return null;
        }
        return LOCKING;
    }

    public static zzmj zzc() {
        return zzfy.zza;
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
