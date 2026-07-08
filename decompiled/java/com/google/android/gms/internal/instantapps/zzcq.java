package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzcq implements zzdv {
    private static final zzcq zza = new zzcq();

    private zzcq() {
    }

    public static zzcq zza() {
        return zza;
    }

    @Override // com.google.android.gms.internal.instantapps.zzdv
    public final zzdu zzb(Class<?> cls) {
        if (!zzcu.class.isAssignableFrom(cls)) {
            String strValueOf = String.valueOf(cls.getName());
            throw new IllegalArgumentException(strValueOf.length() != 0 ? "Unsupported message type: ".concat(strValueOf) : new String("Unsupported message type: "));
        }
        try {
            return (zzdu) zzcu.zzl(cls.asSubclass(zzcu.class)).zzf(3, null, null);
        } catch (Exception e) {
            String strValueOf2 = String.valueOf(cls.getName());
            throw new RuntimeException(strValueOf2.length() != 0 ? "Unable to get message info for ".concat(strValueOf2) : new String("Unable to get message info for "), e);
        }
    }

    @Override // com.google.android.gms.internal.instantapps.zzdv
    public final boolean zzc(Class<?> cls) {
        return zzcu.class.isAssignableFrom(cls);
    }
}
