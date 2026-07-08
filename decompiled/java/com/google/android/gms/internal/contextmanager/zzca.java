package com.google.android.gms.internal.contextmanager;

import android.text.TextUtils;
import com.google.android.gms.common.internal.Preconditions;
import java.util.TimeZone;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzca {
    private static final TimeZone zza = TimeZone.getTimeZone("UTC");
    private final zzhz zzb;

    public zzca(zzhz zzhzVar) {
        this.zzb = (zzhz) Preconditions.checkNotNull(zzhzVar);
    }

    public static zzca zza(long j, long j2) {
        boolean z = j >= 0;
        TimeZone timeZone = zza;
        Preconditions.checkArgument(z);
        Preconditions.checkArgument(j2 >= 0);
        Preconditions.checkArgument(j <= j2);
        return new zzca(zze(zzhy.ABSOLUTE_INTERVAL, timeZone, j, j2));
    }

    public static zzca zzb(int i, TimeZone timeZone, long j, long j2) {
        Preconditions.checkArgument(true);
        Preconditions.checkArgument(j >= 0);
        Preconditions.checkArgument(j <= 86400000);
        Preconditions.checkArgument(j2 >= 0);
        Preconditions.checkArgument(j2 <= 86400000);
        Preconditions.checkArgument(j <= j2);
        zzhy zzhyVarZzb = zzhy.zzb(i);
        if (zzhyVarZzb == null) {
            zzhyVarZzb = zzhy.UNKNOWN_TIME_FENCE_TRIGGER_TYPE;
        }
        return new zzca(zze(zzhyVarZzb, timeZone, j, j2));
    }

    public static zzca zzc(int i, TimeZone timeZone, long j, long j2) {
        boolean z;
        zzhy zzhyVar;
        if (i == 1 || i == 2 || i == 3 || i == 4 || i == 5 || i == 6) {
            z = true;
        } else if (i == 7) {
            i = 7;
            z = true;
        } else {
            z = false;
        }
        Preconditions.checkArgument(z);
        Preconditions.checkArgument(j >= 0);
        Preconditions.checkArgument(j <= 86400000);
        Preconditions.checkArgument(j2 >= 0);
        Preconditions.checkArgument(j2 <= 86400000);
        Preconditions.checkArgument(j <= j2);
        switch (i) {
            case 1:
                zzhyVar = zzhy.SUNDAY_INTERVAL;
                break;
            case 2:
                zzhyVar = zzhy.MONDAY_INTERVAL;
                break;
            case 3:
                zzhyVar = zzhy.TUESDAY_INTERVAL;
                break;
            case 4:
                zzhyVar = zzhy.WEDNESDAY_INTERVAL;
                break;
            case 5:
                zzhyVar = zzhy.THURSDAY_INTERVAL;
                break;
            case 6:
                zzhyVar = zzhy.FRIDAY_INTERVAL;
                break;
            case 7:
                zzhyVar = zzhy.SATURDAY_INTERVAL;
                break;
            default:
                zzhyVar = zzhy.UNKNOWN_TIME_FENCE_TRIGGER_TYPE;
                break;
        }
        return new zzca(zze(zzhyVar, timeZone, j, j2));
    }

    private static zzhz zze(zzhy zzhyVar, TimeZone timeZone, long j, long j2) {
        zzhv zzhvVarZza = zzhz.zza();
        zzhvVarZza.zzd(zzhyVar);
        if (timeZone == null || TextUtils.isEmpty(timeZone.getID())) {
            zzhvVarZza.zze(true);
        } else {
            zzhvVarZza.zzc(timeZone.getID());
            zzhvVarZza.zze(false);
        }
        zzhvVarZza.zza(j);
        zzhvVarZza.zzb(j2);
        return zzhvVarZza.zzs();
    }

    public final zzhz zzd() {
        return this.zzb;
    }
}
