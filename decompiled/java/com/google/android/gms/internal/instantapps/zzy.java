package com.google.android.gms.internal.instantapps;

import android.os.ParcelFileDescriptor;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzy implements com.google.android.gms.instantapps.zzd {
    final /* synthetic */ ParcelFileDescriptor zza;
    final /* synthetic */ Status zzb;

    zzy(zzz zzzVar, ParcelFileDescriptor parcelFileDescriptor, Status status) {
        this.zza = parcelFileDescriptor;
        this.zzb = status;
    }

    @Override // com.google.android.gms.common.api.Result
    public final Status getStatus() {
        return this.zzb;
    }

    @Override // com.google.android.gms.instantapps.zzd
    public final ParcelFileDescriptor zza() {
        return this.zza;
    }
}
