package com.google.android.gms.internal.instantapps;

import android.content.ComponentName;
import android.content.Context;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageInfo;
import android.content.pm.ProviderInfo;
import android.os.Binder;
import android.os.Bundle;
import android.os.RemoteException;
import android.util.Log;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.google.android.gms.common.internal.Preconditions;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzag {
    private static zzag zza;
    private final Context zzb;

    private zzag(Context context) {
        this.zzb = context;
    }

    public static synchronized zzag zzf(Context context) {
        ProviderInfo providerInfoResolveContentProvider;
        Context contextZza = zzm.zza(context);
        zzag zzagVar = zza;
        if (zzagVar == null || zzagVar.zzb != contextZza) {
            zzag zzagVar2 = null;
            if (zzau.zza(contextZza) && (providerInfoResolveContentProvider = contextZza.getPackageManager().resolveContentProvider((String) Preconditions.checkNotNull(zzah.zza.getAuthority()), 0)) != null) {
                if (providerInfoResolveContentProvider.packageName.equals("com.google.android.gms")) {
                    zzagVar2 = new zzag(contextZza);
                } else {
                    String str = providerInfoResolveContentProvider.packageName;
                    StringBuilder sb = new StringBuilder(String.valueOf(str).length() + 85);
                    sb.append("Package ");
                    sb.append(str);
                    sb.append(" is invalid for instant apps content provider; instant apps will be disabled.");
                    Log.e("IAMetadataClient", sb.toString());
                }
            }
            zza = zzagVar2;
        }
        return zza;
    }

    public static synchronized void zzi() {
        zza = null;
    }

    private final Bundle zzm(String str, Bundle bundle) throws RemoteException {
        long jClearCallingIdentity = Binder.clearCallingIdentity();
        try {
            try {
                Bundle bundleCall = this.zzb.getContentResolver().call(zzah.zza, str, (String) null, bundle);
                if (bundleCall != null) {
                    return bundleCall;
                }
                throw new RemoteException();
            } catch (IllegalArgumentException unused) {
                zzi();
                throw new RemoteException("IAE: Content provider unavailable. Likely GmsCore down.");
            } catch (SecurityException unused2) {
                zzi();
                throw new RemoteException("SecurityException: Content provider unavailable. Likely framework issue.");
            }
        } finally {
            Binder.restoreCallingIdentity(jClearCallingIdentity);
        }
    }

    public final int zza() throws RemoteException {
        return zzm("getInstantAppCookieMaxSize", new Bundle()).getInt("result");
    }

    public final int zzb(String str) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putString(PurchaseData.PACKAGE_NAME, str);
        return zzm("getUidForPackage", bundle).getInt("result");
    }

    public final ComponentName zzc(String str) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putString("shadowActivity", str);
        return (ComponentName) zzm("getCallingActivity", bundle).getParcelable("result");
    }

    public final ApplicationInfo zzd(String str, int i) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putString(PurchaseData.PACKAGE_NAME, str);
        bundle.putInt("flags", i);
        return (ApplicationInfo) zzm("getWHApplicationInfo", bundle).getParcelable("result");
    }

    public final PackageInfo zze(String str, int i) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putString(PurchaseData.PACKAGE_NAME, str);
        bundle.putInt("flags", i);
        return (PackageInfo) zzm("getWHPackageInfo", bundle).getParcelable("result");
    }

    public final String zzg(String str) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putString(PurchaseData.PACKAGE_NAME, str);
        return zzm("getApplicationLabel", bundle).getString("result");
    }

    public final String zzh(int i) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putInt("uid", i);
        return zzm("getAppPackageForUid", bundle).getString("result");
    }

    public final boolean zzj(String str) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putString(PurchaseData.PACKAGE_NAME, str);
        return zzm("isInstantApp", bundle).getBoolean("result");
    }

    public final boolean zzk(int i, byte[] bArr) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putInt("uid", i);
        bundle.putByteArray("cookie", bArr);
        return zzm("setInstantAppCookie", bundle).getBoolean("result");
    }

    public final byte[] zzl(int i) throws RemoteException {
        Bundle bundle = new Bundle();
        bundle.putInt("uid", i);
        return zzm("getInstantAppCookie", bundle).getByteArray("result");
    }
}
