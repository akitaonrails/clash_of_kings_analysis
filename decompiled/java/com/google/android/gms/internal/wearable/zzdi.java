package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdi {
    private static final zzdh zza;
    private static final zzdh zzb;

    static {
        zzdh zzdhVar = null;
        try {
            zzdhVar = (zzdh) Class.forName("com.google.protobuf.NewInstanceSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zza = zzdhVar;
        zzb = new zzdh();
    }

    static zzdh zza() {
        return zza;
    }

    static zzdh zzb() {
        return zzb;
    }
}
