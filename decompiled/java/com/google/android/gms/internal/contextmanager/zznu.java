package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zznu {
    private static final zznt zza;
    private static final zznt zzb;

    static {
        zznt zzntVar = null;
        try {
            zzntVar = (zznt) Class.forName("com.google.protobuf.NewInstanceSchemaFull").getDeclaredConstructor(null).newInstance(null);
        } catch (Exception unused) {
        }
        zza = zzntVar;
        zzb = new zznt();
    }

    static zznt zza() {
        return zza;
    }

    static zznt zzb() {
        return zzb;
    }
}
