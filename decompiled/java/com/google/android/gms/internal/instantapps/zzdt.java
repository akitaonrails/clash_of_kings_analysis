package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdt {
    private static final zzds zza;
    private static final zzds zzb;

    static {
        zzds zzdsVar = null;
        try {
            zzdsVar = (zzds) Class.forName("com.google.protobuf.MapFieldSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zza = zzdsVar;
        zzb = new zzds();
    }

    static zzds zza() {
        return zza;
    }

    static zzds zzb() {
        return zzb;
    }
}
