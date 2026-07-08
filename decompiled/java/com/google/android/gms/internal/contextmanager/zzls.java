package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzls {
    private static final zzlq<?> zza = new zzlr();
    private static final zzlq<?> zzb;

    static {
        zzlq<?> zzlqVar = null;
        try {
            zzlqVar = (zzlq) Class.forName("com.google.protobuf.ExtensionSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zzb = zzlqVar;
    }

    static zzlq<?> zza() {
        zzlq<?> zzlqVar = zzb;
        if (zzlqVar != null) {
            return zzlqVar;
        }
        throw new IllegalStateException("Protobuf runtime is not correctly loaded.");
    }

    static zzlq<?> zzb() {
        return zza;
    }
}
