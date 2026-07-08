package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.internal.contextmanager.zzkl;
import com.google.android.gms.internal.contextmanager.zzkm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzkl<MessageType extends zzkm<MessageType, BuilderType>, BuilderType extends zzkl<MessageType, BuilderType>> implements zznm {
    @Override // 
    public abstract BuilderType zzl();

    protected abstract BuilderType zzm(MessageType messagetype);

    @Override // com.google.android.gms.internal.contextmanager.zznm
    public final /* bridge */ /* synthetic */ zznm zzn(zznn zznnVar) {
        if (zzu().getClass().isInstance(zznnVar)) {
            return zzm((zzkm) zznnVar);
        }
        throw new IllegalArgumentException("mergeFrom(MessageLite) can only merge messages of the same type.");
    }
}
