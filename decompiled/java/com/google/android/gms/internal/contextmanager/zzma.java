package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.internal.contextmanager.zzma;
import com.google.android.gms.internal.contextmanager.zzmb;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public class zzma<MessageType extends zzmb<MessageType, BuilderType>, BuilderType extends zzma<MessageType, BuilderType>> extends zzlz<MessageType, BuilderType> implements zzno {
    protected zzma(MessageType messagetype) {
        super(messagetype);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlz, com.google.android.gms.internal.contextmanager.zznm
    /* JADX INFO: renamed from: zza, reason: merged with bridge method [inline-methods] */
    public final MessageType zzt() {
        if (this.zzb) {
            return (MessageType) this.zza;
        }
        ((zzmb) this.zza).zza.zzg();
        return (MessageType) super.zzt();
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlz
    protected final void zzv() {
        super.zzv();
        zzmb zzmbVar = (zzmb) this.zza;
        zzmbVar.zza = zzmbVar.zza.clone();
    }
}
