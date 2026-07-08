package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzda extends zzmf<zzda, zzcw> implements zzno {
    private static final zzml<Integer, zzjv> zza = new zzcv();
    private static final zzda zze;
    private int zzf;
    private int zzg;
    private long zzh;
    private zzmk zzi = zzC();

    static {
        zzda zzdaVar = new zzda();
        zze = zzdaVar;
        zzmf.zzH(zzda.class, zzdaVar);
    }

    private zzda() {
    }

    public static zzcw zza() {
        return zze.zzx();
    }

    static /* synthetic */ void zzc(zzda zzdaVar, zzcz zzczVar) {
        zzdaVar.zzg = zzczVar.zza();
        zzdaVar.zzf |= 1;
    }

    static /* synthetic */ void zzd(zzda zzdaVar, long j) {
        zzdaVar.zzf |= 2;
        zzdaVar.zzh = 3000L;
    }

    static /* synthetic */ void zze(zzda zzdaVar, zzjv zzjvVar) {
        zzjvVar.getClass();
        zzmk zzmkVar = zzdaVar.zzi;
        if (!zzmkVar.zzc()) {
            int size = zzmkVar.size();
            zzdaVar.zzi = zzmkVar.zzd(size == 0 ? 10 : size + size);
        }
        zzdaVar.zzi.zzh(zzjvVar.zza());
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zze, "\u0001\u0003\u0000\u0001\u0001\u0003\u0003\u0000\u0001\u0000\u0001ဌ\u0000\u0002ဂ\u0001\u0003\u001e", new Object[]{"zzf", "zzg", zzcz.zzc(), "zzh", "zzi", zzjv.zzc()});
        }
        if (i2 == 3) {
            return new zzda();
        }
        zzcv zzcvVar = null;
        if (i2 == 4) {
            return new zzcw(zzcvVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zze;
    }
}
