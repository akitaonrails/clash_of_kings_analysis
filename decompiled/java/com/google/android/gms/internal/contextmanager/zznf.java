package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zznf implements zzoa {
    private static final zznl zza = new zznd();
    private final zznl zzb;

    public zznf() {
        zznl zznlVar;
        zznl[] zznlVarArr = new zznl[2];
        zznlVarArr[0] = zzly.zza();
        try {
            zznlVar = (zznl) Class.forName("com.google.protobuf.DescriptorMessageInfoFactory").getDeclaredMethod("getInstance", null).invoke(null, null);
        } catch (Exception unused) {
            zznlVar = zza;
        }
        zznlVarArr[1] = zznlVar;
        zzne zzneVar = new zzne(zznlVarArr);
        zzmn.zzf(zzneVar, "messageInfoFactory");
        this.zzb = zzneVar;
    }

    private static boolean zzb(zznk zznkVar) {
        return zznkVar.zzc() == 1;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzoa
    public final <T> zznz<T> zza(Class<T> cls) {
        zzob.zzG(cls);
        zznk zznkVarZzb = this.zzb.zzb(cls);
        return zznkVarZzb.zzb() ? zzmf.class.isAssignableFrom(cls) ? zznr.zzc(zzob.zzB(), zzls.zzb(), zznkVarZzb.zza()) : zznr.zzc(zzob.zzz(), zzls.zza(), zznkVarZzb.zza()) : zzmf.class.isAssignableFrom(cls) ? zzb(zznkVarZzb) ? zznq.zzk(cls, zznkVarZzb, zznu.zzb(), zznb.zzd(), zzob.zzB(), zzls.zzb(), zznj.zzb()) : zznq.zzk(cls, zznkVarZzb, zznu.zzb(), zznb.zzd(), zzob.zzB(), null, zznj.zzb()) : zzb(zznkVarZzb) ? zznq.zzk(cls, zznkVarZzb, zznu.zza(), zznb.zzc(), zzob.zzz(), zzls.zza(), zznj.zza()) : zznq.zzk(cls, zznkVarZzb, zznu.zza(), zznb.zzc(), zzob.zzA(), null, zznj.zza());
    }
}
