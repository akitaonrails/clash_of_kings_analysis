package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzcu implements zzdo {
    private static final zzda zza = new zzcs();
    private final zzda zzb;

    public zzcu() {
        zzda zzdaVar;
        zzda[] zzdaVarArr = new zzda[2];
        zzdaVarArr[0] = zzbr.zza();
        try {
            zzdaVar = (zzda) Class.forName("com.google.protobuf.DescriptorMessageInfoFactory").getDeclaredMethod("getInstance", null).invoke(null, null);
        } catch (Exception unused) {
            zzdaVar = zza;
        }
        zzdaVarArr[1] = zzdaVar;
        zzct zzctVar = new zzct(zzdaVarArr);
        zzcd.zzf(zzctVar, "messageInfoFactory");
        this.zzb = zzctVar;
    }

    private static boolean zzb(zzcz zzczVar) {
        return zzczVar.zzc() == 1;
    }

    @Override // com.google.android.gms.internal.wearable.zzdo
    public final zzdn zza(Class cls) {
        zzdp.zzG(cls);
        zzcz zzczVarZzb = this.zzb.zzb(cls);
        return zzczVarZzb.zzb() ? zzbv.class.isAssignableFrom(cls) ? zzdg.zzc(zzdp.zzB(), zzbm.zzb(), zzczVarZzb.zza()) : zzdg.zzc(zzdp.zzz(), zzbm.zza(), zzczVarZzb.zza()) : zzbv.class.isAssignableFrom(cls) ? zzb(zzczVarZzb) ? zzdf.zzl(cls, zzczVarZzb, zzdi.zzb(), zzcq.zzd(), zzdp.zzB(), zzbm.zzb(), zzcy.zzb()) : zzdf.zzl(cls, zzczVarZzb, zzdi.zzb(), zzcq.zzd(), zzdp.zzB(), null, zzcy.zzb()) : zzb(zzczVarZzb) ? zzdf.zzl(cls, zzczVarZzb, zzdi.zza(), zzcq.zzc(), zzdp.zzz(), zzbm.zza(), zzcy.zza()) : zzdf.zzl(cls, zzczVarZzb, zzdi.zza(), zzcq.zzc(), zzdp.zzA(), null, zzcy.zza());
    }
}
