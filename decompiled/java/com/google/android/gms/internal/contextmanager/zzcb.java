package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.common.internal.Preconditions;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzcb {
    private final zzif zza;

    public zzcb(zzif zzifVar) {
        this.zza = (zzif) Preconditions.checkNotNull(zzifVar);
    }

    public final zzif zza() {
        return this.zza;
    }
}
