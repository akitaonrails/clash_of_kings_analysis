package com.google.android.gms.instantapps;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.text.TextUtils;
import com.google.android.apps.analytics.MyAnalyticsReceiver;
import com.google.android.gms.common.api.Api;
import com.google.android.gms.internal.instantapps.zzad;
import com.google.android.gms.internal.instantapps.zzae;
import com.google.android.gms.internal.instantapps.zzai;
import com.google.android.gms.internal.instantapps.zzal;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes3.dex */
public final class InstantApps {

    @Deprecated
    public static final Api<Api.ApiOptions.NoOptions> zza;

    @Deprecated
    public static final zzad zzb;
    private static final Api.ClientKey<zzae> zzc;
    private static final Api.AbstractClientBuilder<zzae, Api.ApiOptions.NoOptions> zzd;

    static {
        Api.ClientKey<zzae> clientKey = new Api.ClientKey<>();
        zzc = clientKey;
        zzc zzcVar = new zzc();
        zzd = zzcVar;
        zza = new Api<>("InstantApps.API", zzcVar, clientKey);
        zzb = new zzad();
    }

    private InstantApps() {
    }

    public static ActivityCompat getActivityCompat(Activity activity) {
        return new com.google.android.gms.internal.instantapps.zze(activity);
    }

    public static InstantAppsClient getInstantAppsClient(Activity activity) {
        return new InstantAppsClient(activity);
    }

    public static Launcher getLauncher(Context context) {
        return zzai.zza(context);
    }

    public static PackageManagerCompat getPackageManagerCompat(Context context) {
        return zzal.zza(context, true);
    }

    public static boolean showInstallPrompt(Activity activity, Intent intent, int i, String str) {
        boolean z = false;
        if (getPackageManagerCompat(activity).isInstantApp()) {
            if (intent == null) {
                intent = new Intent();
            }
            Uri.Builder builderAppendQueryParameter = new Uri.Builder().scheme("market").authority("details").appendQueryParameter("id", activity.getPackageName());
            if (!TextUtils.isEmpty(str)) {
                builderAppendQueryParameter.appendQueryParameter(MyAnalyticsReceiver.AD_REF, str);
            }
            Intent intent2 = new Intent("com.google.android.finsky.action.IA_INSTALL").setData(builderAppendQueryParameter.build()).setPackage("com.android.vending");
            intent2.putExtra("postInstallIntent", intent);
            z = true;
            if (activity.getPackageManager().resolveActivity(intent2, 0) != null) {
                activity.startActivityForResult(intent2, i);
            } else {
                Intent intentPutExtra = new Intent("android.intent.action.VIEW").setPackage("com.android.vending").addCategory("android.intent.category.DEFAULT").putExtra("callerId", activity.getPackageName()).putExtra("overlay", true);
                Uri.Builder builderAppendQueryParameter2 = new Uri.Builder().scheme("market").authority("details").appendQueryParameter("id", activity.getPackageName());
                if (!TextUtils.isEmpty(str)) {
                    builderAppendQueryParameter2.appendQueryParameter(MyAnalyticsReceiver.AD_REF, str);
                }
                intentPutExtra.setData(builderAppendQueryParameter2.build());
                activity.startActivityForResult(intentPutExtra, i);
            }
        }
        return z;
    }

    public static InstantAppsClient getInstantAppsClient(Context context) {
        return new InstantAppsClient(context);
    }
}
