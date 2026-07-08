package com.google.android.gms.internal.instantapps;

import android.content.Context;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Process;
import android.os.RemoteException;
import android.util.Log;
import com.google.android.gms.instantapps.PackageManagerCompat;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzal implements PackageManagerCompat {
    private static zzal zza;
    private final Context zzb;
    private final boolean zzc = true;

    zzal(Context context, boolean z) {
        this.zzb = context;
    }

    public static synchronized zzal zza(Context context, boolean z) {
        Context contextZza = zzm.zza(context);
        zzal zzalVar = zza;
        if (zzalVar == null || zzalVar.zzb != contextZza) {
            zza = new zzal(contextZza, true);
        } else {
            boolean z2 = zzalVar.zzc;
        }
        return zza;
    }

    @Override // com.google.android.gms.instantapps.PackageManagerCompat
    public final ApplicationInfo getApplicationInfo(String str, int i) throws PackageManager.NameNotFoundException {
        try {
            return this.zzb.getPackageManager().getApplicationInfo(str, i);
        } catch (PackageManager.NameNotFoundException unused) {
            zzag zzagVarZzf = zzag.zzf(this.zzb);
            if (zzagVarZzf != null) {
                try {
                    ApplicationInfo applicationInfoZzd = zzagVarZzf.zzd(str, i);
                    if (applicationInfoZzd != null) {
                        return applicationInfoZzd;
                    }
                } catch (RemoteException e) {
                    Log.e("InstantAppsPMW", "Error getting application info", e);
                }
            }
            throw new PackageManager.NameNotFoundException();
        }
    }

    @Override // com.google.android.gms.instantapps.PackageManagerCompat
    public final CharSequence getApplicationLabel(ApplicationInfo applicationInfo) {
        if (this.zzb.getPackageManager().getPackagesForUid(applicationInfo.uid) != null) {
            return this.zzb.getPackageManager().getApplicationLabel(applicationInfo);
        }
        zzag zzagVarZzf = zzag.zzf(this.zzb);
        if (zzagVarZzf == null) {
            return null;
        }
        try {
            return zzagVarZzf.zzg(applicationInfo.packageName);
        } catch (RemoteException e) {
            Log.e("InstantAppsPMW", "Error getting application label", e);
            return null;
        }
    }

    @Override // com.google.android.gms.instantapps.PackageManagerCompat
    public final String getInstallerPackageName(String str) {
        try {
            return this.zzb.getPackageManager().getInstallerPackageName(str);
        } catch (IllegalArgumentException e) {
            zzag zzagVarZzf = zzag.zzf(this.zzb);
            if (zzagVarZzf != null) {
                try {
                    if (zzagVarZzf.zzb(str) != 0) {
                        return "com.android.vending";
                    }
                } catch (RemoteException e2) {
                    Log.e("InstantAppsPMW", "Error getting UID for app package", e2);
                }
            }
            throw e;
        }
    }

    @Override // com.google.android.gms.instantapps.PackageManagerCompat
    public final byte[] getInstantAppCookie() {
        zzag zzagVarZzf = zzag.zzf(this.zzb);
        if (zzagVarZzf == null) {
            return null;
        }
        try {
            return zzagVarZzf.zzl(Process.myUid());
        } catch (RemoteException e) {
            Log.e("InstantAppsPMW", "Error setting cookie", e);
            return null;
        }
    }

    @Override // com.google.android.gms.instantapps.PackageManagerCompat
    public final int getInstantAppCookieMaxSize() {
        zzag zzagVarZzf = zzag.zzf(this.zzb);
        if (zzagVarZzf == null) {
            return 0;
        }
        try {
            return zzagVarZzf.zza();
        } catch (RemoteException e) {
            Log.e("InstantAppsPMW", "Error fetching max cookie size", e);
            return 0;
        }
    }

    @Override // com.google.android.gms.instantapps.PackageManagerCompat
    public final PackageInfo getPackageInfo(String str, int i) throws PackageManager.NameNotFoundException {
        try {
            return this.zzb.getPackageManager().getPackageInfo(str, i);
        } catch (PackageManager.NameNotFoundException unused) {
            zzag zzagVarZzf = zzag.zzf(this.zzb);
            if (zzagVarZzf != null) {
                try {
                    PackageInfo packageInfoZze = zzagVarZzf.zze(str, i);
                    if (packageInfoZze != null) {
                        return packageInfoZze;
                    }
                } catch (RemoteException e) {
                    Log.e("InstantAppsPMW", "Error getting package info", e);
                }
            }
            throw new PackageManager.NameNotFoundException();
        }
    }

    @Override // com.google.android.gms.instantapps.PackageManagerCompat
    public final String[] getPackagesForUid(int i) {
        String[] packagesForUid = this.zzb.getPackageManager().getPackagesForUid(i);
        if (packagesForUid != null) {
            return packagesForUid;
        }
        zzag zzagVarZzf = zzag.zzf(this.zzb);
        if (zzagVarZzf != null) {
            try {
                String strZzh = zzagVarZzf.zzh(i);
                if (strZzh == null) {
                    return null;
                }
                return new String[]{strZzh};
            } catch (RemoteException e) {
                Log.e("InstantAppsPMW", "Error getting app package for UID", e);
            }
        }
        return null;
    }

    @Override // com.google.android.gms.instantapps.PackageManagerCompat
    public final boolean isInstantApp() {
        String packageName = this.zzb.getPackageName();
        if (Build.VERSION.SDK_INT >= 26) {
            return this.zzb.getPackageManager().isInstantApp(packageName);
        }
        zzag zzagVarZzf = zzag.zzf(this.zzb);
        if (zzagVarZzf != null) {
            try {
                return zzagVarZzf.zzj(packageName);
            } catch (RemoteException e) {
                Log.e("InstantAppsPMW", "Error checking if app is instant app", e);
            }
        }
        return false;
    }

    @Override // com.google.android.gms.instantapps.PackageManagerCompat
    public final boolean setInstantAppCookie(byte[] bArr) {
        zzag zzagVarZzf = zzag.zzf(this.zzb);
        if (zzagVarZzf == null) {
            return false;
        }
        try {
            return zzagVarZzf.zzk(Process.myUid(), bArr);
        } catch (RemoteException e) {
            Log.e("InstantAppsPMW", "Error setting cookie", e);
            return false;
        }
    }

    @Override // com.google.android.gms.instantapps.PackageManagerCompat
    public final boolean isInstantApp(String str) {
        if (Build.VERSION.SDK_INT >= 26) {
            return this.zzb.getPackageManager().isInstantApp(str);
        }
        zzag zzagVarZzf = zzag.zzf(this.zzb);
        if (zzagVarZzf == null) {
            return false;
        }
        try {
            return zzagVarZzf.zzj(str);
        } catch (RemoteException e) {
            Log.e("InstantAppsPMW", "Error checking if app is instant app", e);
            return false;
        }
    }
}
