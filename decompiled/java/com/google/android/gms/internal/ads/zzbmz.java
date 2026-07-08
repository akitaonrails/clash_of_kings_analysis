package com.google.android.gms.internal.ads;

import java.util.Map;
import net.sf.json.xml.JSONTypes;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzbmz implements zzbng {
    zzbmz() {
    }

    @Override // com.google.android.gms.internal.ads.zzbng
    public final void zza(Object obj, Map map) {
        zzcec.zzi("Received log message: ".concat(String.valueOf((String) map.get(JSONTypes.STRING))));
    }
}
