package com.google.android.gms.awareness.fence;

import com.google.android.gms.internal.contextmanager.zzba;
import com.google.android.gms.internal.contextmanager.zzbj;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes3.dex */
public final class HeadphoneFence {
    private HeadphoneFence() {
    }

    public static AwarenessFence during(int i) {
        return zzbj.zzb(zzba.zza(i));
    }

    public static AwarenessFence pluggingIn() {
        return zzbj.zzb(zzba.zzb());
    }

    public static AwarenessFence unplugging() {
        return zzbj.zzb(zzba.zzc());
    }
}
