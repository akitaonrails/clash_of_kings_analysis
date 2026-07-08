package com.google.android.gms.internal.ads;

import android.view.View;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzfod {
    public abstract void zzb(View view, zzfok zzfokVar, String str);

    public abstract void zzc();

    public abstract void zzd(View view);

    public abstract void zze();

    public static zzfod zza(zzfoe zzfoeVar, zzfof zzfofVar) {
        if (zzfob.zzb()) {
            return new zzfoh(zzfoeVar, zzfofVar);
        }
        throw new IllegalStateException("Method called before OM SDK activation");
    }
}
