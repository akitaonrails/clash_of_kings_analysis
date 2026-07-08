package com.google.android.gms.internal.ads;

import android.content.Context;
import android.os.Bundle;
import com.google.common.util.concurrent.ListenableFuture;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.util.Map;
import java.util.Objects;
import org.json.JSONObject;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzedn {
    public ListenableFuture zza;
    private final zzddq zzb;
    private final zzecv zzc;
    private final zzflm zzd;
    private final zzfhh zze;
    private final zzcei zzf;
    private final zzfnc zzg;
    private final zzfmz zzh;
    private final Context zzi;
    private final zzgey zzj;

    zzedn(zzddq zzddqVar, zzecv zzecvVar, zzflm zzflmVar, zzfhh zzfhhVar, zzcei zzceiVar, zzfnc zzfncVar, zzfmz zzfmzVar, Context context, zzgey zzgeyVar) {
        this.zzb = zzddqVar;
        this.zzc = zzecvVar;
        this.zzd = zzflmVar;
        this.zze = zzfhhVar;
        this.zzf = zzceiVar;
        this.zzg = zzfncVar;
        this.zzh = zzfmzVar;
        this.zzi = context;
        this.zzj = zzgeyVar;
    }

    final /* synthetic */ zzbym zza(zzbze zzbzeVar, zzeey zzeeyVar) {
        zzeeyVar.zzc.put("Content-Type", zzeeyVar.zze);
        zzeeyVar.zzc.put("User-Agent", com.google.android.gms.ads.internal.zzt.zzp().zzc(this.zzi, zzbzeVar.zzb.zza));
        Bundle bundle = new Bundle();
        for (Map.Entry entry : zzeeyVar.zzc.entrySet()) {
            bundle.putString((String) entry.getKey(), (String) entry.getValue());
        }
        return new zzbym(zzeeyVar.zza, zzeeyVar.zzb, bundle, zzeeyVar.zzd, zzeeyVar.zzf, zzbzeVar.zzd, zzbzeVar.zzh);
    }

    public final ListenableFuture zzc(final zzbze zzbzeVar, final JSONObject jSONObject, final zzbzh zzbzhVar) {
        this.zzb.zzbw(zzbzeVar);
        zzfld zzfldVarZzb = this.zzd.zzb(zzflg.PROXY, zzgen.zzm(this.zzd.zzb(zzflg.PREPARE_HTTP_REQUEST, zzgen.zzh(new zzefc(jSONObject, zzbzhVar))).zze(new zzefd(zzbzeVar.zzg, this.zzh, zzfmn.zza(this.zzi, 9))).zza(), new zzfws() { // from class: com.google.android.gms.internal.ads.zzedj
            @Override // com.google.android.gms.internal.ads.zzfws
            public final Object apply(Object obj) {
                return this.zza.zza(zzbzeVar, (zzeey) obj);
            }
        }, this.zzj));
        final zzecv zzecvVar = this.zzc;
        Objects.requireNonNull(zzecvVar);
        zzfkr zzfkrVarZza = zzfldVarZzb.zzf(new zzgdu() { // from class: com.google.android.gms.internal.ads.zzedk
            @Override // com.google.android.gms.internal.ads.zzgdu
            public final ListenableFuture zza(Object obj) {
                return zzecvVar.zzc((zzbym) obj);
            }
        }).zza();
        this.zza = zzfkrVarZza;
        ListenableFuture listenableFutureZzn = zzgen.zzn(this.zzd.zzb(zzflg.PRE_PROCESS, zzfkrVarZza).zze(new zzfkp() { // from class: com.google.android.gms.internal.ads.zzedi
            @Override // com.google.android.gms.internal.ads.zzfkp
            public final Object zza(Object obj) {
                return new zzeel(zzeez.zza(new InputStreamReader((InputStream) obj)), jSONObject, zzbzhVar);
            }
        }).zzf(com.google.android.gms.ads.internal.zzt.zzf().zza(this.zzi, this.zzf, this.zzg).zza("google.afma.response.normalize", zzeel.zza, zzbru.zzb)).zza(), new zzgdu() { // from class: com.google.android.gms.internal.ads.zzedl
            @Override // com.google.android.gms.internal.ads.zzgdu
            public final ListenableFuture zza(Object obj) {
                return this.zza.zzd((InputStream) obj);
            }
        }, this.zzj);
        zzgen.zzr(listenableFutureZzn, new zzedm(this), this.zzj);
        return listenableFutureZzn;
    }

    final /* synthetic */ ListenableFuture zzd(InputStream inputStream) throws Exception {
        return zzgen.zzh(new zzfgy(new zzfgv(this.zze), zzfgx.zza(new InputStreamReader(inputStream))));
    }
}
