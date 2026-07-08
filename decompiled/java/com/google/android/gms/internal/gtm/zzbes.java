package com.google.android.gms.internal.gtm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzbes {
    private static final zzbeq zza = new zzber();
    private static final zzbeq zzb;

    static {
        zzbeq zzbeqVar = null;
        try {
            zzbeqVar = (zzbeq) Class.forName("com.google.protobuf.ExtensionSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zzb = zzbeqVar;
    }

    static zzbeq zza() {
        zzbeq zzbeqVar = zzb;
        if (zzbeqVar != null) {
            return zzbeqVar;
        }
        throw new IllegalStateException("Protobuf runtime is not correctly loaded.");
    }

    static zzbeq zzb() {
        return zza;
    }
}
