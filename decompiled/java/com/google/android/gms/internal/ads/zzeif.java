package com.google.android.gms.internal.ads;

import android.content.Context;
import android.view.View;
import android.webkit.WebView;
import com.facebook.internal.AnalyticsEvents;
import java.util.Objects;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzeif implements zzeig {
    static /* synthetic */ zzfod zzc(String str, String str2, String str3, zzeih zzeihVar, String str4, WebView webView, String str5, String str6, zzeii zzeiiVar) {
        zzfon zzfonVarZza = zzfon.zza("Google", str2);
        zzfom zzfomVarZzm = zzm("javascript");
        zzfoi zzfoiVarZzk = zzk(zzeihVar.toString());
        if (zzfomVarZzm == zzfom.NONE) {
            zzcec.zzj("Omid html session error; Unable to parse impression owner: javascript");
            return null;
        }
        if (zzfoiVarZzk == null) {
            zzcec.zzj("Omid html session error; Unable to parse creative type: ".concat(String.valueOf(String.valueOf(zzeihVar))));
            return null;
        }
        zzfom zzfomVarZzm2 = zzm(str4);
        if (zzfoiVarZzk == zzfoi.VIDEO && zzfomVarZzm2 == zzfom.NONE) {
            zzcec.zzj("Omid html session error; Video events owner unknown for video creative: ".concat(String.valueOf(str4)));
            return null;
        }
        return zzfod.zza(zzfoe.zza(zzfoiVarZzk, zzl(zzeiiVar.toString()), zzfomVarZzm, zzfomVarZzm2, true), zzfof.zzb(zzfonVarZza, webView, str5, ""));
    }

    static /* synthetic */ zzfod zzd(String str, String str2, String str3, String str4, zzeih zzeihVar, WebView webView, String str5, String str6, zzeii zzeiiVar) {
        zzfon zzfonVarZza = zzfon.zza(str, str2);
        zzfom zzfomVarZzm = zzm("javascript");
        zzfom zzfomVarZzm2 = zzm(str4);
        zzfoi zzfoiVarZzk = zzk(zzeihVar.toString());
        if (zzfomVarZzm == zzfom.NONE) {
            zzcec.zzj("Omid js session error; Unable to parse impression owner: javascript");
            return null;
        }
        if (zzfoiVarZzk == null) {
            zzcec.zzj("Omid js session error; Unable to parse creative type: ".concat(String.valueOf(String.valueOf(zzeihVar))));
            return null;
        }
        if (zzfoiVarZzk == zzfoi.VIDEO && zzfomVarZzm2 == zzfom.NONE) {
            zzcec.zzj("Omid js session error; Video events owner unknown for video creative: ".concat(String.valueOf(str4)));
            return null;
        }
        return zzfod.zza(zzfoe.zza(zzfoiVarZzk, zzl(zzeiiVar.toString()), zzfomVarZzm, zzfomVarZzm2, true), zzfof.zzc(zzfonVarZza, webView, str5, ""));
    }

    /* JADX WARN: Removed duplicated region for block: B:18:0x0034  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static com.google.android.gms.internal.ads.zzfoi zzk(java.lang.String r4) {
        /*
            int r0 = r4.hashCode()
            r1 = -382745961(0xffffffffe92fc297, float:-1.3280059E25)
            r2 = 2
            r3 = 1
            if (r0 == r1) goto L2a
            r1 = 112202875(0x6b0147b, float:6.6233935E-35)
            if (r0 == r1) goto L20
            r1 = 714893483(0x2a9c68ab, float:2.7783795E-13)
            if (r0 == r1) goto L16
            goto L34
        L16:
            java.lang.String r0 = "nativeDisplay"
            boolean r4 = r4.equals(r0)
            if (r4 == 0) goto L34
            r4 = 1
            goto L35
        L20:
            java.lang.String r0 = "video"
            boolean r4 = r4.equals(r0)
            if (r4 == 0) goto L34
            r4 = 2
            goto L35
        L2a:
            java.lang.String r0 = "htmlDisplay"
            boolean r4 = r4.equals(r0)
            if (r4 == 0) goto L34
            r4 = 0
            goto L35
        L34:
            r4 = -1
        L35:
            if (r4 == 0) goto L43
            if (r4 == r3) goto L40
            if (r4 == r2) goto L3d
            r4 = 0
            return r4
        L3d:
            com.google.android.gms.internal.ads.zzfoi r4 = com.google.android.gms.internal.ads.zzfoi.VIDEO
            return r4
        L40:
            com.google.android.gms.internal.ads.zzfoi r4 = com.google.android.gms.internal.ads.zzfoi.NATIVE_DISPLAY
            return r4
        L43:
            com.google.android.gms.internal.ads.zzfoi r4 = com.google.android.gms.internal.ads.zzfoi.HTML_DISPLAY
            return r4
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzeif.zzk(java.lang.String):com.google.android.gms.internal.ads.zzfoi");
    }

    /* JADX WARN: Removed duplicated region for block: B:18:0x0034  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static com.google.android.gms.internal.ads.zzfol zzl(java.lang.String r4) {
        /*
            int r0 = r4.hashCode()
            r1 = -1104128070(0xffffffffbe3057ba, float:-0.17220965)
            r2 = 2
            r3 = 1
            if (r0 == r1) goto L2a
            r1 = 1318088141(0x4e906dcd, float:1.2115575E9)
            if (r0 == r1) goto L20
            r1 = 1988248512(0x768243c0, float:1.3210405E33)
            if (r0 == r1) goto L16
            goto L34
        L16:
            java.lang.String r0 = "onePixel"
            boolean r4 = r4.equals(r0)
            if (r4 == 0) goto L34
            r4 = 2
            goto L35
        L20:
            java.lang.String r0 = "definedByJavascript"
            boolean r4 = r4.equals(r0)
            if (r4 == 0) goto L34
            r4 = 1
            goto L35
        L2a:
            java.lang.String r0 = "beginToRender"
            boolean r4 = r4.equals(r0)
            if (r4 == 0) goto L34
            r4 = 0
            goto L35
        L34:
            r4 = -1
        L35:
            if (r4 == 0) goto L44
            if (r4 == r3) goto L41
            if (r4 == r2) goto L3e
            com.google.android.gms.internal.ads.zzfol r4 = com.google.android.gms.internal.ads.zzfol.UNSPECIFIED
            return r4
        L3e:
            com.google.android.gms.internal.ads.zzfol r4 = com.google.android.gms.internal.ads.zzfol.ONE_PIXEL
            return r4
        L41:
            com.google.android.gms.internal.ads.zzfol r4 = com.google.android.gms.internal.ads.zzfol.DEFINED_BY_JAVASCRIPT
            return r4
        L44:
            com.google.android.gms.internal.ads.zzfol r4 = com.google.android.gms.internal.ads.zzfol.BEGIN_TO_RENDER
            return r4
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzeif.zzl(java.lang.String):com.google.android.gms.internal.ads.zzfol");
    }

    private static zzfom zzm(String str) {
        return AnalyticsEvents.PARAMETER_SHARE_DIALOG_SHOW_NATIVE.equals(str) ? zzfom.NATIVE : "javascript".equals(str) ? zzfom.JAVASCRIPT : zzfom.NONE;
    }

    private static final Object zzn(zzeie zzeieVar) {
        try {
            return zzeieVar.zza();
        } catch (RuntimeException e) {
            com.google.android.gms.ads.internal.zzt.zzo().zzv(e, "omid exception");
            return null;
        }
    }

    private static final void zzo(Runnable runnable) {
        try {
            runnable.run();
        } catch (RuntimeException e) {
            com.google.android.gms.ads.internal.zzt.zzo().zzv(e, "omid exception");
        }
    }

    @Override // com.google.android.gms.internal.ads.zzeig
    public final zzfod zza(final String str, final WebView webView, String str2, String str3, final String str4, final zzeii zzeiiVar, final zzeih zzeihVar, final String str5) {
        if (!((Boolean) com.google.android.gms.ads.internal.client.zzba.zzc().zza(zzbgc.zzeU)).booleanValue() || !zzfob.zzb()) {
            return null;
        }
        final String str6 = "javascript";
        final String str7 = "Google";
        final String str8 = "";
        return (zzfod) zzn(new zzeie(str7, str, str6, zzeihVar, str4, webView, str5, str8, zzeiiVar) { // from class: com.google.android.gms.internal.ads.zzeib
            public final /* synthetic */ String zzb;
            public final /* synthetic */ zzeih zzd;
            public final /* synthetic */ String zze;
            public final /* synthetic */ WebView zzf;
            public final /* synthetic */ String zzg;
            public final /* synthetic */ zzeii zzi;
            public final /* synthetic */ String zza = "Google";
            public final /* synthetic */ String zzc = "javascript";
            public final /* synthetic */ String zzh = "";

            {
                this.zzb = str;
                this.zzd = zzeihVar;
                this.zze = str4;
                this.zzf = webView;
                this.zzg = str5;
                this.zzi = zzeiiVar;
            }

            @Override // com.google.android.gms.internal.ads.zzeie
            public final Object zza() {
                return zzeif.zzc(this.zza, this.zzb, this.zzc, this.zzd, this.zze, this.zzf, this.zzg, this.zzh, this.zzi);
            }
        });
    }

    @Override // com.google.android.gms.internal.ads.zzeig
    public final zzfod zzb(final String str, final WebView webView, String str2, String str3, final String str4, final String str5, final zzeii zzeiiVar, final zzeih zzeihVar, final String str6) {
        if (!((Boolean) com.google.android.gms.ads.internal.client.zzba.zzc().zza(zzbgc.zzeU)).booleanValue() || !zzfob.zzb()) {
            return null;
        }
        final String str7 = "";
        final String str8 = "javascript";
        return (zzfod) zzn(new zzeie(str5, str, str8, str4, zzeihVar, webView, str6, str7, zzeiiVar) { // from class: com.google.android.gms.internal.ads.zzehy
            public final /* synthetic */ String zza;
            public final /* synthetic */ String zzb;
            public final /* synthetic */ String zzd;
            public final /* synthetic */ zzeih zze;
            public final /* synthetic */ WebView zzf;
            public final /* synthetic */ String zzg;
            public final /* synthetic */ zzeii zzi;
            public final /* synthetic */ String zzc = "javascript";
            public final /* synthetic */ String zzh = "";

            {
                this.zzd = str4;
                this.zze = zzeihVar;
                this.zzf = webView;
                this.zzg = str6;
                this.zzi = zzeiiVar;
            }

            @Override // com.google.android.gms.internal.ads.zzeie
            public final Object zza() {
                return zzeif.zzd(this.zza, this.zzb, this.zzc, this.zzd, this.zze, this.zzf, this.zzg, this.zzh, this.zzi);
            }
        });
    }

    @Override // com.google.android.gms.internal.ads.zzeig
    public final String zze(Context context) {
        if (((Boolean) com.google.android.gms.ads.internal.client.zzba.zzc().zza(zzbgc.zzeU)).booleanValue()) {
            return (String) zzn(new zzeie() { // from class: com.google.android.gms.internal.ads.zzeic
                @Override // com.google.android.gms.internal.ads.zzeie
                public final Object zza() {
                    return "a.1.4.8-google_20230803";
                }
            });
        }
        return null;
    }

    @Override // com.google.android.gms.internal.ads.zzeig
    public final void zzf(final zzfod zzfodVar, final View view) {
        zzo(new Runnable() { // from class: com.google.android.gms.internal.ads.zzehw
            @Override // java.lang.Runnable
            public final void run() {
                if (((Boolean) com.google.android.gms.ads.internal.client.zzba.zzc().zza(zzbgc.zzeU)).booleanValue() && zzfob.zzb()) {
                    zzfodVar.zzb(view, zzfok.NOT_VISIBLE, "Ad overlay");
                }
            }
        });
    }

    @Override // com.google.android.gms.internal.ads.zzeig
    public final void zzg(final zzfod zzfodVar) {
        zzo(new Runnable() { // from class: com.google.android.gms.internal.ads.zzeid
            @Override // java.lang.Runnable
            public final void run() {
                if (((Boolean) com.google.android.gms.ads.internal.client.zzba.zzc().zza(zzbgc.zzeU)).booleanValue() && zzfob.zzb()) {
                    zzfodVar.zzc();
                }
            }
        });
    }

    @Override // com.google.android.gms.internal.ads.zzeig
    public final void zzh(final zzfod zzfodVar, final View view) {
        zzo(new Runnable() { // from class: com.google.android.gms.internal.ads.zzehx
            @Override // java.lang.Runnable
            public final void run() {
                if (((Boolean) com.google.android.gms.ads.internal.client.zzba.zzc().zza(zzbgc.zzeU)).booleanValue() && zzfob.zzb()) {
                    zzfodVar.zzd(view);
                }
            }
        });
    }

    @Override // com.google.android.gms.internal.ads.zzeig
    public final void zzi(final zzfod zzfodVar) {
        if (((Boolean) com.google.android.gms.ads.internal.client.zzba.zzc().zza(zzbgc.zzeU)).booleanValue() && zzfob.zzb()) {
            Objects.requireNonNull(zzfodVar);
            zzo(new Runnable() { // from class: com.google.android.gms.internal.ads.zzehz
                @Override // java.lang.Runnable
                public final void run() {
                    zzfodVar.zze();
                }
            });
        }
    }

    @Override // com.google.android.gms.internal.ads.zzeig
    public final boolean zzj(final Context context) {
        if (((Boolean) com.google.android.gms.ads.internal.client.zzba.zzc().zza(zzbgc.zzeU)).booleanValue()) {
            Boolean bool = (Boolean) zzn(new zzeie() { // from class: com.google.android.gms.internal.ads.zzeia
                @Override // com.google.android.gms.internal.ads.zzeie
                public final Object zza() {
                    if (zzfob.zzb()) {
                        return true;
                    }
                    zzfob.zza(context);
                    return Boolean.valueOf(zzfob.zzb());
                }
            });
            return bool != null && bool.booleanValue();
        }
        zzcec.zzj("Omid flag is disabled");
        return false;
    }
}
