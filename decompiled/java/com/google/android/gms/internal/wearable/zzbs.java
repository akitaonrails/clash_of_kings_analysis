package com.google.android.gms.internal.wearable;

import com.google.android.gms.internal.wearable.zzbs;
import com.google.android.gms.internal.wearable.zzbv;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public class zzbs<MessageType extends zzbv<MessageType, BuilderType>, BuilderType extends zzbs<MessageType, BuilderType>> extends zzaf<MessageType, BuilderType> {
    protected zzbv zza;
    protected boolean zzb = false;
    private final zzbv zzc;

    protected zzbs(MessageType messagetype) {
        this.zzc = messagetype;
        this.zza = (zzbv) messagetype.zzG(4, null, null);
    }

    private static final void zza(zzbv zzbvVar, zzbv zzbvVar2) {
        zzdk.zza().zzb(zzbvVar.getClass()).zzg(zzbvVar, zzbvVar2);
    }

    @Override // com.google.android.gms.internal.wearable.zzdd
    public final /* synthetic */ zzdc zzac() {
        return this.zzc;
    }

    @Override // com.google.android.gms.internal.wearable.zzaf
    protected final /* synthetic */ zzaf zzp(zzag zzagVar) {
        zzs((zzbv) zzagVar);
        return this;
    }

    @Override // com.google.android.gms.internal.wearable.zzaf
    /* JADX INFO: renamed from: zzr, reason: merged with bridge method [inline-methods] and merged with bridge method [inline-methods] */
    public final zzbs zzo() {
        zzbs zzbsVar = (zzbs) this.zzc.zzG(5, null, null);
        zzbsVar.zzs(zzv());
        return zzbsVar;
    }

    public final zzbs zzs(zzbv zzbvVar) {
        if (this.zzb) {
            zzx();
            this.zzb = false;
        }
        zza(this.zza, zzbvVar);
        return this;
    }

    public final MessageType zzt() {
        MessageType messagetype = (MessageType) zzv();
        if (messagetype.zzab()) {
            return messagetype;
        }
        throw new zzed(messagetype);
    }

    @Override // com.google.android.gms.internal.wearable.zzdb
    /* JADX INFO: renamed from: zzu, reason: merged with bridge method [inline-methods] */
    public MessageType zzv() {
        if (this.zzb) {
            return (MessageType) this.zza;
        }
        zzbv zzbvVar = this.zza;
        zzdk.zza().zzb(zzbvVar.getClass()).zzf(zzbvVar);
        this.zzb = true;
        return (MessageType) this.zza;
    }

    protected void zzx() {
        zzbv zzbvVar = (zzbv) this.zza.zzG(4, null, null);
        zza(zzbvVar, this.zza);
        this.zza = zzbvVar;
    }
}
