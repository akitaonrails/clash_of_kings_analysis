package com.google.android.gms.internal.panorama;

import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.RemoteException;

/* JADX INFO: loaded from: classes4.dex */
final class zzl extends zzf {
    private final /* synthetic */ Context val$context;
    private final /* synthetic */ Uri zzf;
    private final /* synthetic */ zze zzg;

    zzl(Context context, Uri uri, zze zzeVar) {
        this.val$context = context;
        this.zzf = uri;
        this.zzg = zzeVar;
    }

    @Override // com.google.android.gms.internal.panorama.zze
    public final void zza(int i, Bundle bundle, int i2, Intent intent) throws RemoteException {
        zzi.zza(this.val$context, this.zzf);
        this.zzg.zza(i, bundle, i2, intent);
    }
}
