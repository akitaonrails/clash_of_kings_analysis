package com.google.android.gms.internal.instantapps;

import android.app.Activity;
import android.content.ComponentName;
import android.os.RemoteException;
import android.util.Log;
import com.google.android.gms.instantapps.ActivityCompat;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zze implements ActivityCompat {
    private final Activity zza;

    public zze(Activity activity) {
        this.zza = activity;
    }

    @Override // com.google.android.gms.instantapps.ActivityCompat
    public final ComponentName getCallingActivity() {
        zzag zzagVarZzf;
        ComponentName callingActivity = this.zza.getCallingActivity();
        if (callingActivity != null && callingActivity.getPackageName() != null && callingActivity.getPackageName().equals("com.google.android.instantapps.supervisor") && (zzagVarZzf = zzag.zzf(this.zza)) != null) {
            try {
                ComponentName componentNameZzc = zzagVarZzf.zzc(callingActivity.getClassName());
                if (componentNameZzc != null) {
                    return componentNameZzc;
                }
            } catch (RemoteException e) {
                Log.e("IAActivityCompat", "Error getting calling activity", e);
            }
        }
        return callingActivity;
    }

    @Override // com.google.android.gms.instantapps.ActivityCompat
    public final String getCallingPackage() {
        zzag zzagVarZzf;
        ComponentName callingActivity = this.zza.getCallingActivity();
        if (callingActivity != null && callingActivity.getPackageName() != null && callingActivity.getPackageName().equals("com.google.android.instantapps.supervisor") && (zzagVarZzf = zzag.zzf(this.zza)) != null) {
            try {
                ComponentName componentNameZzc = zzagVarZzf.zzc(callingActivity.getClassName());
                if (componentNameZzc != null) {
                    callingActivity = componentNameZzc;
                }
            } catch (RemoteException e) {
                Log.e("IAActivityCompat", "Error getting calling activity", e);
            }
        }
        if (callingActivity != null) {
            return callingActivity.getPackageName();
        }
        return null;
    }
}
