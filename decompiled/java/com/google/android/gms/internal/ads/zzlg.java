package com.google.android.gms.internal.ads;

import java.util.Arrays;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzlg {
    public final long zza;
    public final float zzb;
    public final long zzc;

    /* synthetic */ zzlg(zzle zzleVar, zzlf zzlfVar) {
        this.zza = zzleVar.zza;
        this.zzb = zzleVar.zzb;
        this.zzc = zzleVar.zzc;
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (!(obj instanceof zzlg)) {
            return false;
        }
        zzlg zzlgVar = (zzlg) obj;
        return this.zza == zzlgVar.zza && this.zzb == zzlgVar.zzb && this.zzc == zzlgVar.zzc;
    }

    public final int hashCode() {
        return Arrays.hashCode(new Object[]{Long.valueOf(this.zza), Float.valueOf(this.zzb), Long.valueOf(this.zzc)});
    }

    public final zzle zza() {
        return new zzle(this, null);
    }
}
