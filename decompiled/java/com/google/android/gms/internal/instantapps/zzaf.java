package com.google.android.gms.internal.instantapps;

import android.content.ContentProviderClient;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ProviderInfo;
import android.os.Bundle;
import android.os.DeadObjectException;
import android.os.Parcelable;
import android.os.RemoteException;
import android.util.Log;
import com.google.android.gms.common.internal.Preconditions;
import com.google.android.gms.common.internal.safeparcel.SafeParcelableSerializer;
import com.google.android.gms.instantapps.InstantAppIntentData;
import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzaf {
    private static Boolean zza;
    private static ContentProviderClient zzb;

    static InstantAppIntentData zza(Context context, String str, Intent intent, zzaq zzaqVar, Bundle bundle) {
        return zzf(context, str, intent, true, zzaqVar, bundle);
    }

    static synchronized void zzb() {
        ContentProviderClient contentProviderClient = zzb;
        if (contentProviderClient != null) {
            contentProviderClient.release();
            zzb = null;
        }
        zza = null;
    }

    static synchronized boolean zzc(Context context) {
        if (context == null) {
            throw new IllegalArgumentException("Parameter is null");
        }
        Boolean bool = zza;
        if (bool != null) {
            return bool.booleanValue();
        }
        Boolean boolValueOf = Boolean.valueOf(zzh(context));
        zza = boolValueOf;
        return boolValueOf.booleanValue();
    }

    private static synchronized Bundle zzd(Context context, String str, String str2, Bundle bundle) throws RemoteException {
        if (zzb == null) {
            return context.getContentResolver().call(zzj.zza, "method_getInstantAppIntentData", str2, bundle);
        }
        return zze("method_getInstantAppIntentData", str2, bundle);
    }

    private static synchronized Bundle zze(String str, String str2, Bundle bundle) throws RemoteException {
        return ((ContentProviderClient) Preconditions.checkNotNull(zzb)).call("method_getInstantAppIntentData", str2, bundle);
    }

    private static synchronized boolean zzg(Context context) {
        if (zzb == null) {
            zzb = context.getApplicationContext().getContentResolver().acquireUnstableContentProviderClient(zzj.zza);
        }
        return zzb != null;
    }

    private static synchronized boolean zzh(Context context) {
        if (!zzau.zza(context)) {
            return false;
        }
        ProviderInfo providerInfoResolveContentProvider = context.getPackageManager().resolveContentProvider((String) Preconditions.checkNotNull(zzj.zza.getAuthority()), 0);
        if (providerInfoResolveContentProvider == null) {
            return false;
        }
        if (providerInfoResolveContentProvider.packageName.equals("com.google.android.gms")) {
            return zzg(context);
        }
        String strValueOf = String.valueOf(providerInfoResolveContentProvider.packageName);
        Log.e("InstantAppsApi", strValueOf.length() != 0 ? "Incorrect package name for instant apps content provider: ".concat(strValueOf) : new String("Incorrect package name for instant apps content provider: "));
        return false;
    }

    private static InstantAppIntentData zzf(Context context, String str, Parcelable parcelable, boolean z, zzaq zzaqVar, Bundle bundle) {
        InstantAppIntentData instantAppIntentData;
        Intent intent;
        if (context == null || str == null) {
            throw new IllegalArgumentException("Parameter is null");
        }
        zzbb zzbbVarZza = zzp.zza(zzbe.GET_IA_INTENT_DATA_START);
        if (!zzc(context)) {
            return InstantAppIntentData.zza;
        }
        Bundle bundle2 = new Bundle();
        bundle2.putBoolean("key_preferParcelableIntentData", true);
        if (parcelable != null) {
            bundle2.putParcelable("key_fallbackIntent", parcelable);
        }
        bundle2.putByteArray("key_routingOptions", SafeParcelableSerializer.serializeToBytes(zzaqVar));
        if (bundle != null) {
            bundle2.putAll(bundle);
        }
        try {
            Bundle bundleZzd = zzd(context, "method_getInstantAppIntentData", str, bundle2);
            if (bundleZzd == null) {
                return InstantAppIntentData.zza;
            }
            bundleZzd.setClassLoader((ClassLoader) Preconditions.checkNotNull(InstantAppIntentData.class.getClassLoader()));
            zzay zzayVarZzb = null;
            try {
                instantAppIntentData = (InstantAppIntentData) bundleZzd.getParcelable("key_instantAppIntentDataParcelable");
            } catch (Exception unused) {
                instantAppIntentData = null;
            }
            if (instantAppIntentData == null) {
                byte[] byteArray = bundleZzd.getByteArray("key_instantAppIntentData");
                if (byteArray == null) {
                    return InstantAppIntentData.zza;
                }
                instantAppIntentData = (InstantAppIntentData) SafeParcelableSerializer.deserializeFromBytes(byteArray, InstantAppIntentData.CREATOR);
            }
            if (instantAppIntentData == null || (intent = instantAppIntentData.getIntent()) == null || !intent.hasExtra("key_eventListProtoBytes")) {
                return instantAppIntentData;
            }
            zzbb zzbbVarZza2 = zzp.zza(zzbe.GET_IA_INTENT_DATA_END);
            byte[] byteArrayExtra = intent.getByteArrayExtra("key_eventListProtoBytes");
            if (byteArrayExtra != null) {
                try {
                    zzay zzayVarZzb2 = zzaz.zzb();
                    zzayVarZzb2.zzi(byteArrayExtra, 0, byteArrayExtra.length, zzci.zza());
                    zzayVarZzb = zzayVarZzb2;
                } catch (zzdc e) {
                    Log.e("EventLogHelper", "Could not read event list proto", e);
                }
            }
            if (zzayVarZzb == null) {
                zzayVarZzb = zzaz.zzb();
                zzayVarZzb.zzb(zzbbVarZza);
                zzayVarZzb.zzb(zzbbVarZza2);
            } else {
                zzayVarZzb.zzc(0, zzbbVarZza);
                zzayVarZzb.zzc(zzayVarZzb.zza(), zzbbVarZza2);
            }
            zzaz zzazVarZzj = zzayVarZzb.zzj();
            try {
                byte[] bArr = new byte[zzazVarZzj.zzj()];
                zzcd zzcdVarZzC = zzcd.zzC(bArr);
                zzazVarZzj.zzt(zzcdVarZzC);
                zzcdVarZzC.zzD();
                intent.putExtra("key_eventListProtoBytes", bArr);
                return instantAppIntentData;
            } catch (IOException e2) {
                String name = zzazVarZzj.getClass().getName();
                StringBuilder sb = new StringBuilder(String.valueOf(name).length() + 72);
                sb.append("Serializing ");
                sb.append(name);
                sb.append(" to a byte array threw an IOException (should never happen).");
                throw new RuntimeException(sb.toString(), e2);
            }
        } catch (DeadObjectException e3) {
            Log.e("InstantAppsApi", String.format("While calling %s %s:\n", zzj.zza, "method_getInstantAppIntentData"), e3);
            zzb();
            return z ? zzf(context, str, parcelable, false, zzaqVar, bundle) : InstantAppIntentData.zza;
        } catch (RemoteException e4) {
            e = e4;
            Log.e("InstantAppsApi", String.format("While calling %s %s:\n", zzj.zza, "method_getInstantAppIntentData"), e);
            return InstantAppIntentData.zza;
        } catch (IllegalArgumentException e5) {
            e = e5;
            Log.e("InstantAppsApi", String.format("While calling %s %s:\n", zzj.zza, "method_getInstantAppIntentData"), e);
            return InstantAppIntentData.zza;
        }
    }
}
