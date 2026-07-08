package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzcz implements zzmh {
    UKNOWN_ACTIVITY_FENCE_TRIGGER_TYPE(0),
    DURING(1),
    STARTING(2),
    STOPPING(3);

    private static final zzmi<zzcz> zze = new zzmi<zzcz>() { // from class: com.google.android.gms.internal.contextmanager.zzcx
    };
    private final int zzg;

    zzcz(int i) {
        this.zzg = i;
    }

    public static zzcz zzb(int i) {
        if (i == 0) {
            return UKNOWN_ACTIVITY_FENCE_TRIGGER_TYPE;
        }
        if (i == 1) {
            return DURING;
        }
        if (i == 2) {
            return STARTING;
        }
        if (i != 3) {
            return null;
        }
        return STOPPING;
    }

    public static zzmj zzc() {
        return zzcy.zza;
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
