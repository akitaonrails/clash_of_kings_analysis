package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzcm implements zzaq {
    final /* synthetic */ Status zza;
    final /* synthetic */ zzz zzb;

    zzcm(zzcp zzcpVar, Status status, zzz zzzVar) {
        this.zza = status;
        this.zzb = zzzVar;
    }

    @Override // com.google.android.gms.common.api.Result
    public final Status getStatus() {
        return this.zza;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzaq
    public final zzz zza() {
        return this.zzb;
    }
}
