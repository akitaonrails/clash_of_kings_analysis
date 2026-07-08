package com.google.android.gms.internal.ads;

import android.content.Context;
import java.util.WeakHashMap;
import java.util.concurrent.Future;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbzm {
    private final WeakHashMap zza = new WeakHashMap();

    public final Future zzb(Context context) {
        return zzcep.zza.zzb(new zzbzk(this, context));
    }
}
