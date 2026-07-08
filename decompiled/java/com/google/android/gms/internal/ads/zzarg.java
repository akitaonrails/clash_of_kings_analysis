package com.google.android.gms.internal.ads;

import android.content.Context;
import com.naver.glink.android.sdk.api.request.VideoUploadRequests;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzarg {
    public static zzaqd zza(Context context, zzaqo zzaqoVar) {
        zzaqd zzaqdVar = new zzaqd(new zzaqw(new zzarf(context.getApplicationContext()), VideoUploadRequests.CHUNK_SIZE), new zzaqp(new zzara()), 4);
        zzaqdVar.zzd();
        return zzaqdVar;
    }
}
