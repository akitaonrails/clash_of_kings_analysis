package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.internal.contextmanager.zzma;
import com.google.android.gms.internal.contextmanager.zzmb;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzmb<MessageType extends zzmb<MessageType, BuilderType>, BuilderType extends zzma<MessageType, BuilderType>> extends zzmf<MessageType, BuilderType> implements zzno {
    protected zzlu<zzmc> zza = zzlu.zzd();

    final zzlu<zzmc> zzc() {
        if (this.zza.zzj()) {
            this.zza = this.zza.clone();
        }
        return this.zza;
    }
}
