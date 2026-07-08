package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzp extends zzbs implements zzdd {
    private zzp() {
        super(zzv.zzb);
    }

    public final zzp zza(zzt zztVar) {
        if (this.zzb) {
            zzx();
            this.zzb = false;
        }
        zzv.zze((zzv) this.zza, (zzu) zztVar.zzt());
        return this;
    }

    public final zzp zzb(int i) {
        if (this.zzb) {
            zzx();
            this.zzb = false;
        }
        zzv.zzg((zzv) this.zza, i);
        return this;
    }

    /* synthetic */ zzp(zzm zzmVar) {
        super(zzv.zzb);
    }
}
