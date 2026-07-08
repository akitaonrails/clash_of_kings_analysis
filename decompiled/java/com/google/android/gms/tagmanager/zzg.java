package com.google.android.gms.tagmanager;

import android.content.Context;
import android.net.Uri;
import com.google.android.apps.analytics.MyAnalyticsReceiver;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-tagmanager-v4-impl@@18.0.2 */
/* JADX INFO: loaded from: classes5.dex */
final class zzg implements zzau {
    private final Context zza;

    public zzg(Context context) {
        this.zza = context;
    }

    @Override // com.google.android.gms.tagmanager.zzau
    public final void zza(Map map) {
        String queryParameter;
        Object obj;
        Object obj2 = map.get("gtm.url");
        if (obj2 == null && (obj = map.get("gtm")) != null && (obj instanceof Map)) {
            obj2 = ((Map) obj).get("url");
        }
        if (obj2 == null || !(obj2 instanceof String) || (queryParameter = Uri.parse((String) obj2).getQueryParameter(MyAnalyticsReceiver.AD_REF)) == null) {
            return;
        }
        zzcw.zzc(this.zza, queryParameter);
    }
}
