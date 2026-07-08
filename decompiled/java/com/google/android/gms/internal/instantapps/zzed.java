package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzed {
    private static final zzec zza;
    private static final zzec zzb;

    static {
        zzec zzecVar = null;
        try {
            zzecVar = (zzec) Class.forName("com.google.protobuf.NewInstanceSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zza = zzecVar;
        zzb = new zzec();
    }

    static zzec zza() {
        return zza;
    }

    static zzec zzb() {
        return zzb;
    }
}
