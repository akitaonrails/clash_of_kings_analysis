package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzrq {
    private static final zzrp zza;
    private static final zzrp zzb;

    static {
        zzrp zzrpVar = null;
        try {
            zzrpVar = (zzrp) Class.forName("com.google.protobuf.MapFieldSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zza = zzrpVar;
        zzb = new zzrp();
    }

    static zzrp zza() {
        return zza;
    }

    static zzrp zzb() {
        return zzb;
    }
}
