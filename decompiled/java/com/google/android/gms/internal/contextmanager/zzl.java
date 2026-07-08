package com.google.android.gms.internal.contextmanager;

import android.os.IInterface;
import android.os.Looper;
import java.util.HashMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzl<L, W extends IInterface> {
    private final Looper zza;
    private final zzk<L, W> zzb;
    private final HashMap<L, W> zzc = new HashMap<>();

    public zzl(Looper looper, zzk<L, W> zzkVar) {
        this.zza = looper;
        this.zzb = zzkVar;
    }
}
