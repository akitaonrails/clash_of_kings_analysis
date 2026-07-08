package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdp implements zzej {
    private static final zzdv zza = new zzdn();
    private final zzdv zzb;

    public zzdp() {
        zzdv zzdvVar;
        zzdv[] zzdvVarArr = new zzdv[2];
        zzdvVarArr[0] = zzcq.zza();
        try {
            zzdvVar = (zzdv) Class.forName("com.google.protobuf.DescriptorMessageInfoFactory").getDeclaredMethod("getInstance", null).invoke(null, null);
        } catch (Exception unused) {
            zzdvVar = zza;
        }
        zzdvVarArr[1] = zzdvVar;
        zzdo zzdoVar = new zzdo(zzdvVarArr);
        zzda.zzf(zzdoVar, "messageInfoFactory");
        this.zzb = zzdoVar;
    }

    private static boolean zzb(zzdu zzduVar) {
        return zzduVar.zzc() == 1;
    }

    @Override // com.google.android.gms.internal.instantapps.zzej
    public final <T> zzei<T> zza(Class<T> cls) {
        zzek.zzG(cls);
        zzdu zzduVarZzb = this.zzb.zzb(cls);
        return zzduVarZzb.zzb() ? zzcu.class.isAssignableFrom(cls) ? zzeb.zzc(zzek.zzB(), zzcl.zzb(), zzduVarZzb.zza()) : zzeb.zzc(zzek.zzz(), zzcl.zza(), zzduVarZzb.zza()) : zzcu.class.isAssignableFrom(cls) ? zzb(zzduVarZzb) ? zzea.zzk(cls, zzduVarZzb, zzed.zzb(), zzdl.zzd(), zzek.zzB(), zzcl.zzb(), zzdt.zzb()) : zzea.zzk(cls, zzduVarZzb, zzed.zzb(), zzdl.zzd(), zzek.zzB(), null, zzdt.zzb()) : zzb(zzduVarZzb) ? zzea.zzk(cls, zzduVarZzb, zzed.zza(), zzdl.zzc(), zzek.zzz(), zzcl.zza(), zzdt.zza()) : zzea.zzk(cls, zzduVarZzb, zzed.zza(), zzdl.zzc(), zzek.zzA(), null, zzdt.zza());
    }
}
