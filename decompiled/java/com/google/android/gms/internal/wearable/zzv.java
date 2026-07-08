package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzv extends zzbv implements zzdd {
    private static final zzv zzb;
    private int zze;
    private zzu zzg;
    private byte zzh = 2;
    private int zzf = 1;

    static {
        zzv zzvVar = new zzv();
        zzb = zzvVar;
        zzbv.zzZ(zzv.class, zzvVar);
    }

    private zzv() {
    }

    public static zzp zza() {
        return (zzp) zzb.zzN();
    }

    public static zzv zzd() {
        return zzb;
    }

    static /* synthetic */ void zze(zzv zzvVar, zzu zzuVar) {
        zzuVar.getClass();
        zzvVar.zzg = zzuVar;
        zzvVar.zze |= 2;
    }

    static /* synthetic */ void zzg(zzv zzvVar, int i) {
        zzvVar.zzf = i;
        zzvVar.zze |= 1;
    }

    public final zzu zzb() {
        zzu zzuVar = this.zzg;
        return zzuVar == null ? zzu.zzj() : zzuVar;
    }

    public final int zzf() {
        int iZza = zzs.zza(this.zzf);
        if (iZza == 0) {
            return 1;
        }
        return iZza;
    }

    @Override // com.google.android.gms.internal.wearable.zzbv
    protected final Object zzG(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return Byte.valueOf(this.zzh);
        }
        if (i2 == 2) {
            return zzY(zzb, "\u0001\u0002\u0000\u0001\u0001\u0002\u0002\u0000\u0000\u0002\u0001ᔌ\u0000\u0002ᐉ\u0001", new Object[]{"zze", "zzf", zzr.zza, "zzg"});
        }
        if (i2 == 3) {
            return new zzv();
        }
        zzm zzmVar = null;
        if (i2 == 4) {
            return new zzp(zzmVar);
        }
        if (i2 == 5) {
            return zzb;
        }
        this.zzh = obj == null ? (byte) 0 : (byte) 1;
        return null;
    }
}
