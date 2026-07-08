package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.common.internal.Preconditions;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzba {
    private final zzdg zza;

    public zzba(zzdg zzdgVar) {
        this.zza = (zzdg) Preconditions.checkNotNull(zzdgVar);
    }

    public static zzba zza(int i) {
        return new zzba(zze(zzdf.HEADPHONE_DURING, 0L, i));
    }

    public static zzba zzb() {
        return new zzba(zze(zzdf.HEADPHONE_PLUGGING, 3000L, 0));
    }

    public static zzba zzc() {
        return new zzba(zze(zzdf.HEADPHONE_UNPLUGGING, 3000L, 0));
    }

    private static zzdg zze(zzdf zzdfVar, long j, int i) {
        zzdc zzdcVarZza = zzdg.zza();
        zzdcVarZza.zzh(zzdfVar);
        zzdcVarZza.zzc(j);
        switch (zzdfVar.zza()) {
            case 1:
            case 2:
            case 3:
                zzjg zzjgVarZzb = zzjg.zzb(i);
                if (zzjgVarZzb == null) {
                    zzjgVarZzb = zzjg.UNKNOWN_HEADPHONE_STATE;
                }
                zzdcVarZza.zzd(zzjgVarZzb);
                break;
            case 4:
            case 5:
            case 6:
                zzja zzjaVarZzb = zzja.zzb(i);
                if (zzjaVarZzb == null) {
                    zzjaVarZzb = zzja.UNKNOWN_BLUETOOTH_A2DP_STATE;
                }
                zzdcVarZza.zza(zzjaVarZzb);
                break;
            case 7:
            case 8:
            case 9:
                zzjd zzjdVarZzb = zzjd.zzb(i);
                if (zzjdVarZzb == null) {
                    zzjdVarZzb = zzjd.UNKNOWN_BLUETOOTH_SCO_STATE;
                }
                zzdcVarZza.zzb(zzjdVarZzb);
                break;
            case 10:
            case 11:
            case 12:
                zzjj zzjjVarZzb = zzjj.zzb(i);
                if (zzjjVarZzb == null) {
                    zzjjVarZzb = zzjj.UNKNOWN_MICROPHONE_STATE;
                }
                zzdcVarZza.zze(zzjjVarZzb);
                break;
            case 13:
            case 14:
            case 15:
                zzjm zzjmVarZzb = zzjm.zzb(i);
                if (zzjmVarZzb == null) {
                    zzjmVarZzb = zzjm.UNKNOWN_MUSIC_STATE;
                }
                zzdcVarZza.zzf(zzjmVarZzb);
                break;
            case 16:
            case 17:
            case 18:
                zzjp zzjpVarZzb = zzjp.zzb(i);
                if (zzjpVarZzb == null) {
                    zzjpVarZzb = zzjp.UNKNOWN_SPEAKERPHONE_STATE;
                }
                zzdcVarZza.zzg(zzjpVarZzb);
                break;
            default:
                zzj.zzb("AudioStateFenceStub", "Unknown trigger type=%s", zzdfVar);
                break;
        }
        return zzdcVarZza.zzs();
    }

    public final zzdg zzd() {
        return this.zza;
    }
}
