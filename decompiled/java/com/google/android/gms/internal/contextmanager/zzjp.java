package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzjp implements zzmh {
    UNKNOWN_SPEAKERPHONE_STATE(0),
    SPEAKER_PHONE_ON(1),
    SPEAKER_PHONE_OFF(2);

    private static final zzmi<zzjp> zzd = new zzmi<zzjp>() { // from class: com.google.android.gms.internal.contextmanager.zzjn
    };
    private final int zzf;

    zzjp(int i) {
        this.zzf = i;
    }

    public static zzjp zzb(int i) {
        if (i == 0) {
            return UNKNOWN_SPEAKERPHONE_STATE;
        }
        if (i == 1) {
            return SPEAKER_PHONE_ON;
        }
        if (i != 2) {
            return null;
        }
        return SPEAKER_PHONE_OFF;
    }

    public static zzmj zzc() {
        return zzjo.zza;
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
