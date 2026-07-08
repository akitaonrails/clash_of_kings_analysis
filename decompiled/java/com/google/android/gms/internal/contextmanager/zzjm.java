package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzjm implements zzmh {
    UNKNOWN_MUSIC_STATE(0),
    MUSIC_ACTIVE(1),
    MUSIC_INACTIVE(2);

    private static final zzmi<zzjm> zzd = new zzmi<zzjm>() { // from class: com.google.android.gms.internal.contextmanager.zzjk
    };
    private final int zzf;

    zzjm(int i) {
        this.zzf = i;
    }

    public static zzjm zzb(int i) {
        if (i == 0) {
            return UNKNOWN_MUSIC_STATE;
        }
        if (i == 1) {
            return MUSIC_ACTIVE;
        }
        if (i != 2) {
            return null;
        }
        return MUSIC_INACTIVE;
    }

    public static zzmj zzc() {
        return zzjl.zza;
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
