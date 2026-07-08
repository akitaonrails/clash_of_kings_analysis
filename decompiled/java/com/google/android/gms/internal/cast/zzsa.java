package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzsa {
    private static final zzrz zza;
    private static final zzrz zzb;

    static {
        zzrz zzrzVar = null;
        try {
            zzrzVar = (zzrz) Class.forName("com.google.protobuf.NewInstanceSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zza = zzrzVar;
        zzb = new zzrz();
    }

    static zzrz zza() {
        return zza;
    }

    static zzrz zzb() {
        return zzb;
    }
}
