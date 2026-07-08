package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzed extends RuntimeException {
    public zzed(zzdc zzdcVar) {
        super("Message was missing required fields.  (Lite runtime could not determine which fields were missing).");
    }

    public final zzcf zza() {
        return new zzcf(getMessage());
    }
}
