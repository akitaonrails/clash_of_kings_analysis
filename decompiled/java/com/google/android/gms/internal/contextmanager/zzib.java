package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzib extends zzlz<zzif, zzib> implements zzno {
    private zzib() {
        super(zzif.zza);
    }

    public final zzib zza(zzjs zzjsVar) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzif.zzd((zzif) this.zza, zzjsVar);
        return this;
    }

    public final zzib zzb(zzie zzieVar) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzif.zzc((zzif) this.zza, zzieVar);
        return this;
    }

    /* synthetic */ zzib(zzia zziaVar) {
        super(zzif.zza);
    }
}
