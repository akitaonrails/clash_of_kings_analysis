package com.google.android.gms.internal.ads;

import com.appcoins.sdk.billing.analytics.SdkUpdateFlowActions;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzbnd implements zzbng {
    zzbnd() {
    }

    @Override // com.google.android.gms.internal.ads.zzbng
    public final /* bridge */ /* synthetic */ void zza(Object obj, Map map) {
        zzcjk zzcjkVar = (zzcjk) obj;
        if (map.keySet().contains("start")) {
            zzcjkVar.zzN().zzl();
        } else if (map.keySet().contains("stop")) {
            zzcjkVar.zzN().zzm();
        } else if (map.keySet().contains(SdkUpdateFlowActions.CANCEL)) {
            zzcjkVar.zzN().zzk();
        }
    }
}
