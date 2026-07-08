package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zznj {
    private static final zzni zza;
    private static final zzni zzb;

    static {
        zzni zzniVar = null;
        try {
            zzniVar = (zzni) Class.forName("com.google.protobuf.MapFieldSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zza = zzniVar;
        zzb = new zzni();
    }

    static zzni zza() {
        return zza;
    }

    static zzni zzb() {
        return zzb;
    }
}
