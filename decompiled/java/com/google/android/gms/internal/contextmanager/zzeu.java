package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzeu implements zzmh {
    UNKNOWN_INSTALLED_APPS_TRIGGER_TYPE(0),
    INSTALLED(1),
    NOT_INSTALLED(2);

    private static final zzmi<zzeu> zzd = new zzmi<zzeu>() { // from class: com.google.android.gms.internal.contextmanager.zzes
    };
    private final int zzf;

    zzeu(int i) {
        this.zzf = i;
    }

    public static zzeu zzb(int i) {
        if (i == 0) {
            return UNKNOWN_INSTALLED_APPS_TRIGGER_TYPE;
        }
        if (i == 1) {
            return INSTALLED;
        }
        if (i != 2) {
            return null;
        }
        return NOT_INSTALLED;
    }

    public static zzmj zzc() {
        return zzet.zza;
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
