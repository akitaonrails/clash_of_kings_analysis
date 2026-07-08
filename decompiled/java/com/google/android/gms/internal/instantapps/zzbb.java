package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbb extends zzcu<zzbb, zzba> implements zzdy {
    private static final zzbb zzb;
    private int zze;
    private int zzf;
    private long zzg;

    static {
        zzbb zzbbVar = new zzbb();
        zzb = zzbbVar;
        zzcu.zzs(zzbb.class, zzbbVar);
    }

    private zzbb() {
    }

    public static zzba zza() {
        return zzb.zzk();
    }

    static /* synthetic */ void zzc(zzbb zzbbVar, zzbe zzbeVar) {
        zzbbVar.zzf = zzbeVar.zza();
        zzbbVar.zze |= 1;
    }

    static /* synthetic */ void zzd(zzbb zzbbVar, long j) {
        zzbbVar.zze |= 2;
        zzbbVar.zzg = j;
    }

    @Override // com.google.android.gms.internal.instantapps.zzcu
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzr(zzb, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဂ\u0001", new Object[]{"zze", "zzf", zzbe.zzc(), "zzg"});
        }
        if (i2 == 3) {
            return new zzbb();
        }
        zzax zzaxVar = null;
        if (i2 == 4) {
            return new zzba(zzaxVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
