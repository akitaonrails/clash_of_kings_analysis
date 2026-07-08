package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzqe {
    private static final zzqc zza = new zzqd();
    private static final zzqc zzb;

    static {
        zzqc zzqcVar = null;
        try {
            zzqcVar = (zzqc) Class.forName("com.google.protobuf.ExtensionSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zzb = zzqcVar;
    }

    static zzqc zza() {
        zzqc zzqcVar = zzb;
        if (zzqcVar != null) {
            return zzqcVar;
        }
        throw new IllegalStateException("Protobuf runtime is not correctly loaded.");
    }

    static zzqc zzb() {
        return zza;
    }
}
