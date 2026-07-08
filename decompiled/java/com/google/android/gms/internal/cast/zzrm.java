package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzrm implements zzsg {
    private static final zzrs zza = new zzrk();
    private final zzrs zzb;

    public zzrm() {
        zzrs zzrsVar;
        zzrs[] zzrsVarArr = new zzrs[2];
        zzrsVarArr[0] = zzqi.zza();
        try {
            zzrsVar = (zzrs) Class.forName("com.google.protobuf.DescriptorMessageInfoFactory").getDeclaredMethod("getInstance", null).invoke(null, null);
        } catch (Exception unused) {
            zzrsVar = zza;
        }
        zzrsVarArr[1] = zzrsVar;
        zzrl zzrlVar = new zzrl(zzrsVarArr);
        zzqv.zzf(zzrlVar, "messageInfoFactory");
        this.zzb = zzrlVar;
    }

    private static boolean zzb(zzrr zzrrVar) {
        return zzrrVar.zzc() == 1;
    }

    @Override // com.google.android.gms.internal.cast.zzsg
    public final zzsf zza(Class cls) {
        zzsh.zzE(cls);
        zzrr zzrrVarZzb = this.zzb.zzb(cls);
        return zzrrVarZzb.zzb() ? zzqm.class.isAssignableFrom(cls) ? zzry.zzi(zzsh.zzB(), zzqe.zzb(), zzrrVarZzb.zza()) : zzry.zzi(zzsh.zzz(), zzqe.zza(), zzrrVarZzb.zza()) : zzqm.class.isAssignableFrom(cls) ? zzb(zzrrVarZzb) ? zzrx.zzi(cls, zzrrVarZzb, zzsa.zzb(), zzri.zzd(), zzsh.zzB(), zzqe.zzb(), zzrq.zzb()) : zzrx.zzi(cls, zzrrVarZzb, zzsa.zzb(), zzri.zzd(), zzsh.zzB(), null, zzrq.zzb()) : zzb(zzrrVarZzb) ? zzrx.zzi(cls, zzrrVarZzb, zzsa.zza(), zzri.zzc(), zzsh.zzz(), zzqe.zza(), zzrq.zza()) : zzrx.zzi(cls, zzrrVarZzb, zzsa.zza(), zzri.zzc(), zzsh.zzA(), null, zzrq.zza());
    }
}
