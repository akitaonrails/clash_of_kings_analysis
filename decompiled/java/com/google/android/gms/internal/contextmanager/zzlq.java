package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.internal.contextmanager.zzlt;
import java.io.IOException;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
abstract class zzlq<T extends zzlt<T>> {
    zzlq() {
    }

    abstract int zza(Map.Entry<?, ?> entry);

    abstract zzlu<T> zzb(Object obj);

    abstract zzlu<T> zzc(Object obj);

    abstract Object zzd(zzlp zzlpVar, zznn zznnVar, int i);

    abstract void zze(Object obj);

    abstract boolean zzf(zznn zznnVar);

    abstract void zzg(zzll zzllVar, Map.Entry<?, ?> entry) throws IOException;
}
