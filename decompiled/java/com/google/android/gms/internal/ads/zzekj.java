package com.google.android.gms.internal.ads;

import android.os.RemoteException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzekj extends zzbta implements zzdch {
    private zzbtb zza;
    private zzdcg zzb;

    @Override // com.google.android.gms.internal.ads.zzdch
    public final synchronized void zza(zzdcg zzdcgVar) {
        this.zzb = zzdcgVar;
    }

    public final synchronized void zzc(zzbtb zzbtbVar) {
        this.zza = zzbtbVar;
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zze() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zze();
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzf() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzf();
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzg(int i) throws RemoteException {
        zzdcg zzdcgVar = this.zzb;
        if (zzdcgVar != null) {
            zzdcgVar.zza(i);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzh(com.google.android.gms.ads.internal.client.zze zzeVar) throws RemoteException {
        zzdcg zzdcgVar = this.zzb;
        if (zzdcgVar != null) {
            zzdcgVar.zzb(zzeVar);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzi(int i, String str) throws RemoteException {
        zzdcg zzdcgVar = this.zzb;
        if (zzdcgVar != null) {
            zzdcgVar.zzc(i, str);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzj(int i) throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzj(i);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzk(com.google.android.gms.ads.internal.client.zze zzeVar) throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzk(zzeVar);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzl(String str) throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzl(str);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzm() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzm();
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzn() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzn();
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzo() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzo();
        }
        zzdcg zzdcgVar = this.zzb;
        if (zzdcgVar != null) {
            zzdcgVar.zzd();
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzp() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzp();
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzq(String str, String str2) throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzq(str, str2);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzr(zzbkg zzbkgVar, String str) throws RemoteException {
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzs(zzcag zzcagVar) throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzs(zzcagVar);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzt(zzcak zzcakVar) throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzt(zzcakVar);
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzu() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzu();
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzv() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzv();
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzw() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzw();
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzx() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzx();
        }
    }

    @Override // com.google.android.gms.internal.ads.zzbtb
    public final synchronized void zzy() throws RemoteException {
        zzbtb zzbtbVar = this.zza;
        if (zzbtbVar != null) {
            zzbtbVar.zzy();
        }
    }
}
