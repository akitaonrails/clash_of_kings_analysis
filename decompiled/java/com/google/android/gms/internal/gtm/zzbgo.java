package com.google.android.gms.internal.gtm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzbgo {
    private static final zzbgn zza;
    private static final zzbgn zzb;

    static {
        zzbgn zzbgnVar = null;
        try {
            zzbgnVar = (zzbgn) Class.forName("com.google.protobuf.MapFieldSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zza = zzbgnVar;
        zzb = new zzbgn();
    }

    static zzbgn zza() {
        return zza;
    }

    static zzbgn zzb() {
        return zzb;
    }
}
