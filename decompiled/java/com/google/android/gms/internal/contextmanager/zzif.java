package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzif extends zzmf<zzif, zzib> implements zzno {
    private static final zzif zza;
    private int zze;
    private int zzf;
    private int zzg;

    static {
        zzif zzifVar = new zzif();
        zza = zzifVar;
        zzmf.zzH(zzif.class, zzifVar);
    }

    private zzif() {
    }

    public static zzib zza() {
        return zza.zzx();
    }

    static /* synthetic */ void zzc(zzif zzifVar, zzie zzieVar) {
        zzifVar.zzf = zzieVar.zza();
        zzifVar.zze |= 1;
    }

    static /* synthetic */ void zzd(zzif zzifVar, zzjs zzjsVar) {
        zzifVar.zzg = zzjsVar.zza();
        zzifVar.zze |= 2;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmf
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzG(zza, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0000\u0001ဌ\u0000\u0002ဌ\u0001", new Object[]{"zze", "zzf", zzie.zzc(), "zzg", zzjs.zzc()});
        }
        if (i2 == 3) {
            return new zzif();
        }
        zzia zziaVar = null;
        if (i2 == 4) {
            return new zzib(zziaVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zza;
    }
}
