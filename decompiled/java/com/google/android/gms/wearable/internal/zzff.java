package com.google.android.gms.wearable.internal;

import android.os.IBinder;
import android.os.IInterface;
import android.os.RemoteException;
import android.util.Log;
import com.google.android.gms.common.api.Status;
import com.google.android.gms.common.api.internal.BaseImplementation;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes5.dex */
final class zzff {
    private final Map zza = new HashMap();

    zzff() {
    }

    /* JADX WARN: Multi-variable type inference failed */
    public final void zza(zzim zzimVar, BaseImplementation.ResultHolder resultHolder, Object obj, zzit zzitVar) throws RemoteException {
        synchronized (this.zza) {
            if (this.zza.get(obj) != null) {
                if (Log.isLoggable("WearableClient", 2)) {
                    Log.v("WearableClient", "duplicate listener: " + String.valueOf(obj));
                }
                resultHolder.setResult(new Status(4001));
                return;
            }
            if (Log.isLoggable("WearableClient", 2)) {
                Log.v("WearableClient", "new listener: " + String.valueOf(obj));
            }
            this.zza.put(obj, zzitVar);
            try {
                ((zzfb) zzimVar.getService()).zzd(new zzfd(this.zza, obj, resultHolder), new zzd(zzitVar));
            } catch (RemoteException e) {
                if (Log.isLoggable("WearableClient", 3)) {
                    Log.d("WearableClient", "addListener failed, removing listener: " + String.valueOf(obj));
                }
                this.zza.remove(obj);
                throw e;
            }
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    public final void zzc(zzim zzimVar, BaseImplementation.ResultHolder resultHolder, Object obj) throws RemoteException {
        synchronized (this.zza) {
            zzit zzitVar = (zzit) this.zza.remove(obj);
            if (zzitVar == null) {
                if (Log.isLoggable("WearableClient", 2)) {
                    Log.v("WearableClient", "remove Listener unknown: " + String.valueOf(obj));
                }
                resultHolder.setResult(new Status(4002));
                return;
            }
            zzitVar.zzs();
            if (Log.isLoggable("WearableClient", 2)) {
                Log.v("WearableClient", "service.removeListener: " + String.valueOf(obj));
            }
            ((zzfb) zzimVar.getService()).zzx(new zzfe(this.zza, obj, resultHolder), new zzgw(zzitVar));
        }
    }

    public final void zzb(IBinder iBinder) {
        zzfb zzfbVar;
        synchronized (this.zza) {
            if (iBinder == null) {
                zzfbVar = null;
            } else {
                IInterface iInterfaceQueryLocalInterface = iBinder.queryLocalInterface("com.google.android.gms.wearable.internal.IWearableService");
                zzfbVar = iInterfaceQueryLocalInterface instanceof zzfb ? (zzfb) iInterfaceQueryLocalInterface : new zzfb(iBinder);
            }
            zzib zzibVar = new zzib();
            for (Map.Entry entry : this.zza.entrySet()) {
                zzit zzitVar = (zzit) entry.getValue();
                try {
                    zzfbVar.zzd(zzibVar, new zzd(zzitVar));
                    if (Log.isLoggable("WearableClient", 3)) {
                        Log.d("WearableClient", "onPostInitHandler: added: " + String.valueOf(entry.getKey()) + "/" + String.valueOf(zzitVar));
                    }
                } catch (RemoteException unused) {
                    Log.w("WearableClient", "onPostInitHandler: Didn't add: " + String.valueOf(entry.getKey()) + "/" + String.valueOf(zzitVar));
                }
            }
        }
    }
}
