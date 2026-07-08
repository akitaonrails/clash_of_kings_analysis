package com.google.android.gms.cast.internal;

import android.os.Handler;
import android.os.Looper;
import com.google.android.gms.internal.cast.zzdm;
import java.util.Locale;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes3.dex */
public final class zzaw {
    zzau zzc;
    Runnable zzd;
    private final long zzf;
    private static final Logger zze = new Logger("RequestTracker");
    public static final Object zza = new Object();
    long zzb = -1;
    private final Handler zzg = new zzdm(Looper.getMainLooper());

    public zzaw(long j) {
        this.zzf = j;
    }

    public static /* synthetic */ void zza(zzaw zzawVar) {
        synchronized (zza) {
            if (zzawVar.zzb == -1) {
                return;
            }
            zzawVar.zzh(15, null);
        }
    }

    private final void zzg(int i, Object obj, String str) {
        zze.d(str, new Object[0]);
        Object obj2 = zza;
        synchronized (obj2) {
            zzau zzauVar = this.zzc;
            if (zzauVar != null) {
                zzauVar.zza(this.zzb, i, obj);
            }
            this.zzb = -1L;
            this.zzc = null;
            synchronized (obj2) {
                Runnable runnable = this.zzd;
                if (runnable != null) {
                    this.zzg.removeCallbacks(runnable);
                    this.zzd = null;
                }
            }
        }
    }

    private final boolean zzh(int i, Object obj) {
        synchronized (zza) {
            if (this.zzb == -1) {
                return false;
            }
            zzg(i, null, String.format(Locale.ROOT, "clearing request %d", Long.valueOf(this.zzb)));
            return true;
        }
    }

    public final void zzb(long j, zzau zzauVar) {
        zzau zzauVar2;
        long j2;
        Object obj = zza;
        synchronized (obj) {
            zzauVar2 = this.zzc;
            j2 = this.zzb;
            this.zzb = j;
            this.zzc = zzauVar;
        }
        if (zzauVar2 != null) {
            zzauVar2.zzb(j2);
        }
        synchronized (obj) {
            Runnable runnable = this.zzd;
            if (runnable != null) {
                this.zzg.removeCallbacks(runnable);
            }
            Runnable runnable2 = new Runnable() { // from class: com.google.android.gms.cast.internal.zzav
                @Override // java.lang.Runnable
                public final void run() {
                    zzaw.zza(this.zza);
                }
            };
            this.zzd = runnable2;
            this.zzg.postDelayed(runnable2, this.zzf);
        }
    }

    public final boolean zzc(int i) {
        return zzh(2002, null);
    }

    public final boolean zzd(long j, int i, Object obj) {
        synchronized (zza) {
            long j2 = this.zzb;
            if (j2 == -1 || j2 != j) {
                return false;
            }
            zzg(i, obj, String.format(Locale.ROOT, "request %d completed", Long.valueOf(j)));
            return true;
        }
    }

    public final boolean zze() {
        boolean z;
        synchronized (zza) {
            z = this.zzb != -1;
        }
        return z;
    }

    public final boolean zzf(long j) {
        boolean z;
        synchronized (zza) {
            long j2 = this.zzb;
            z = false;
            if (j2 != -1 && j2 == j) {
                z = true;
            }
        }
        return z;
    }
}
