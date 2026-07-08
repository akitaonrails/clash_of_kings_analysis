package com.google.android.gms.internal.contextmanager;

import android.os.Parcel;
import android.os.RemoteException;
import com.google.android.gms.common.api.Status;
import com.google.android.gms.common.data.DataHolder;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzcq extends zzb implements zzcr {
    public zzcq() {
        super("com.google.android.gms.contextmanager.internal.IContextManagerPendingResult");
    }

    @Override // com.google.android.gms.internal.contextmanager.zzb
    protected final boolean zza(int i, Parcel parcel, Parcel parcel2, int i2) throws RemoteException {
        switch (i) {
            case 1:
                zzj((Status) zzc.zza(parcel, Status.CREATOR));
                break;
            case 2:
                zzh((Status) zzc.zza(parcel, Status.CREATOR), (DataHolder) zzc.zza(parcel, DataHolder.CREATOR), (DataHolder) zzc.zza(parcel, DataHolder.CREATOR));
                break;
            case 3:
                zzk((Status) zzc.zza(parcel, Status.CREATOR), (zzct) zzc.zza(parcel, zzct.CREATOR));
                break;
            case 4:
            default:
                return false;
            case 5:
                zze((Status) zzc.zza(parcel, Status.CREATOR), (DataHolder) zzc.zza(parcel, DataHolder.CREATOR));
                break;
            case 6:
                zzi((Status) zzc.zza(parcel, Status.CREATOR), (zzz) zzc.zza(parcel, zzz.CREATOR));
                break;
            case 7:
                zzg((Status) zzc.zza(parcel, Status.CREATOR), (zzbq) zzc.zza(parcel, zzbq.CREATOR));
                break;
            case 8:
                zzf((Status) zzc.zza(parcel, Status.CREATOR), (zzbo) zzc.zza(parcel, zzbo.CREATOR));
                break;
        }
        parcel2.writeNoException();
        return true;
    }
}
