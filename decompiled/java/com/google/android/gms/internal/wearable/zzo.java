package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzo extends zzbs implements zzdd {
    private zzo() {
        super(zzw.zzb);
    }

    public final zzo zza(String str) {
        if (this.zzb) {
            zzx();
            this.zzb = false;
        }
        zzw.zze((zzw) this.zza, str);
        return this;
    }

    public final zzo zzb(zzv zzvVar) {
        if (this.zzb) {
            zzx();
            this.zzb = false;
        }
        zzw.zzf((zzw) this.zza, zzvVar);
        return this;
    }

    /* synthetic */ zzo(zzm zzmVar) {
        super(zzw.zzb);
    }
}
