package com.google.android.gms.internal.contextmanager;

import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zziq implements zzmh {
    UNKNOWN_WEATHER_FENCE_TRIGGER_TYPE(0),
    IN_TEMPERATURE_RANGE(1),
    IN_FEELS_LIKE_TEMPERATURE_RANGE(2),
    IN_DEW_POINT_RANGE(3),
    IN_HUMIDITY_RANGE(4),
    IN_CONDITION(5);

    private static final zzmi<zziq> zzg = new zzmi<zziq>() { // from class: com.google.android.gms.internal.contextmanager.zzio
    };
    private final int zzi;

    zziq(int i) {
        this.zzi = i;
    }

    public static zziq zzb(int i) {
        if (i == 0) {
            return UNKNOWN_WEATHER_FENCE_TRIGGER_TYPE;
        }
        if (i == 1) {
            return IN_TEMPERATURE_RANGE;
        }
        if (i == 2) {
            return IN_FEELS_LIKE_TEMPERATURE_RANGE;
        }
        if (i == 3) {
            return IN_DEW_POINT_RANGE;
        }
        if (i == 4) {
            return IN_HUMIDITY_RANGE;
        }
        if (i != 5) {
            return null;
        }
        return IN_CONDITION;
    }

    public static zzmj zzc() {
        return zzip.zza;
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
