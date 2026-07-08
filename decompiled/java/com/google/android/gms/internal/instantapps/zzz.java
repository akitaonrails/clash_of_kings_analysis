package com.google.android.gms.internal.instantapps;

import android.os.ParcelFileDescriptor;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzz extends zzd {
    final /* synthetic */ zzaa zza;

    zzz(zzaa zzaaVar) {
        this.zza = zzaaVar;
    }

    @Override // com.google.android.gms.internal.instantapps.zzd, com.google.android.gms.internal.instantapps.zzr
    public final void zzf(Status status, ParcelFileDescriptor parcelFileDescriptor) {
        this.zza.setResult(new zzy(this, parcelFileDescriptor, status));
    }
}
