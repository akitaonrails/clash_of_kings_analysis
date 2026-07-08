package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzbm {
    private static final zzbk zza = new zzbl();
    private static final zzbk zzb;

    static {
        zzbk zzbkVar = null;
        try {
            zzbkVar = (zzbk) Class.forName("com.google.protobuf.ExtensionSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zzb = zzbkVar;
    }

    static zzbk zza() {
        zzbk zzbkVar = zzb;
        if (zzbkVar != null) {
            return zzbkVar;
        }
        throw new IllegalStateException("Protobuf runtime is not correctly loaded.");
    }

    static zzbk zzb() {
        return zza;
    }
}
