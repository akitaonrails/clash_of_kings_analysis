package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzja implements zzmh {
    UNKNOWN_BLUETOOTH_A2DP_STATE(0),
    BLUETOOTH_A2DP_ON(1),
    BLUETOOTH_A2DP_OFF(2);

    private static final zzmi<zzja> zzd = new zzmi<zzja>() { // from class: com.google.android.gms.internal.contextmanager.zziy
    };
    private final int zzf;

    zzja(int i) {
        this.zzf = i;
    }

    public static zzja zzb(int i) {
        if (i == 0) {
            return UNKNOWN_BLUETOOTH_A2DP_STATE;
        }
        if (i == 1) {
            return BLUETOOTH_A2DP_ON;
        }
        if (i != 2) {
            return null;
        }
        return BLUETOOTH_A2DP_OFF;
    }

    public static zzmj zzc() {
        return zziz.zza;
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
