package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzay extends zzcr<zzaz, zzay> implements zzdy {
    private zzay() {
        super(zzaz.zzb);
    }

    public final int zza() {
        return ((zzaz) this.zza).zza();
    }

    public final zzay zzb(zzbb zzbbVar) {
        if (this.zzb) {
            zzn();
            this.zzb = false;
        }
        zzaz.zzd((zzaz) this.zza, zzbbVar);
        return this;
    }

    public final zzay zzc(int i, zzbb zzbbVar) {
        if (this.zzb) {
            zzn();
            this.zzb = false;
        }
        zzaz.zze((zzaz) this.zza, i, zzbbVar);
        return this;
    }

    /* synthetic */ zzay(zzax zzaxVar) {
        super(zzaz.zzb);
    }
}
