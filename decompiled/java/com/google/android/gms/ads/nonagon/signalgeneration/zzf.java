package com.google.android.gms.ads.nonagon.signalgeneration;

import android.os.Bundle;
import android.text.TextUtils;
import android.util.Pair;
import com.google.android.gms.ads.internal.client.zzba;
import com.google.android.gms.internal.ads.zzbgc;
import com.google.android.gms.internal.ads.zzcep;
import com.google.android.gms.internal.ads.zzdwa;
import com.google.android.gms.internal.ads.zzdwk;
import com.google.android.gms.internal.ads.zzfhh;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes3.dex */
public final class zzf {
    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Removed duplicated region for block: B:36:0x006d  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String zza(java.lang.String r1) {
        /*
            boolean r0 = android.text.TextUtils.isEmpty(r1)
            if (r0 == 0) goto La
            java.lang.String r1 = "unspecified"
            return r1
        La:
            int r0 = r1.hashCode()
            switch(r0) {
                case 1743582862: goto L63;
                case 1743582863: goto L59;
                case 1743582864: goto L4f;
                case 1743582865: goto L45;
                case 1743582866: goto L3b;
                case 1743582867: goto L31;
                case 1743582868: goto L27;
                case 1743582869: goto L1d;
                case 1743582870: goto L12;
                default: goto L11;
            }
        L11:
            goto L6d
        L12:
            java.lang.String r0 = "requester_type_8"
            boolean r0 = r1.equals(r0)
            if (r0 == 0) goto L6d
            r0 = 8
            goto L6e
        L1d:
            java.lang.String r0 = "requester_type_7"
            boolean r0 = r1.equals(r0)
            if (r0 == 0) goto L6d
            r0 = 7
            goto L6e
        L27:
            java.lang.String r0 = "requester_type_6"
            boolean r0 = r1.equals(r0)
            if (r0 == 0) goto L6d
            r0 = 6
            goto L6e
        L31:
            java.lang.String r0 = "requester_type_5"
            boolean r0 = r1.equals(r0)
            if (r0 == 0) goto L6d
            r0 = 5
            goto L6e
        L3b:
            java.lang.String r0 = "requester_type_4"
            boolean r0 = r1.equals(r0)
            if (r0 == 0) goto L6d
            r0 = 4
            goto L6e
        L45:
            java.lang.String r0 = "requester_type_3"
            boolean r0 = r1.equals(r0)
            if (r0 == 0) goto L6d
            r0 = 3
            goto L6e
        L4f:
            java.lang.String r0 = "requester_type_2"
            boolean r0 = r1.equals(r0)
            if (r0 == 0) goto L6d
            r0 = 2
            goto L6e
        L59:
            java.lang.String r0 = "requester_type_1"
            boolean r0 = r1.equals(r0)
            if (r0 == 0) goto L6d
            r0 = 1
            goto L6e
        L63:
            java.lang.String r0 = "requester_type_0"
            boolean r0 = r1.equals(r0)
            if (r0 == 0) goto L6d
            r0 = 0
            goto L6e
        L6d:
            r0 = -1
        L6e:
            switch(r0) {
                case 0: goto L8a;
                case 1: goto L87;
                case 2: goto L84;
                case 3: goto L81;
                case 4: goto L7e;
                case 5: goto L7b;
                case 6: goto L78;
                case 7: goto L75;
                case 8: goto L72;
                default: goto L71;
            }
        L71:
            return r1
        L72:
            java.lang.String r1 = "8"
            return r1
        L75:
            java.lang.String r1 = "7"
            return r1
        L78:
            java.lang.String r1 = "6"
            return r1
        L7b:
            java.lang.String r1 = "5"
            return r1
        L7e:
            java.lang.String r1 = "4"
            return r1
        L81:
            java.lang.String r1 = "3"
            return r1
        L84:
            java.lang.String r1 = "2"
            return r1
        L87:
            java.lang.String r1 = "1"
            return r1
        L8a:
            java.lang.String r1 = "0"
            return r1
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.ads.nonagon.signalgeneration.zzf.zza(java.lang.String):java.lang.String");
    }

    public static String zzb(com.google.android.gms.ads.internal.client.zzl zzlVar) {
        Bundle bundle;
        return (zzlVar == null || (bundle = zzlVar.zzc) == null) ? "unspecified" : bundle.getString("query_info_type");
    }

    public static void zzc(final zzdwk zzdwkVar, final zzdwa zzdwaVar, final String str, final Pair... pairArr) {
        if (((Boolean) zzba.zzc().zza(zzbgc.zzha)).booleanValue()) {
            zzcep.zza.execute(new Runnable() { // from class: com.google.android.gms.ads.nonagon.signalgeneration.zze
                @Override // java.lang.Runnable
                public final void run() {
                    zzf.zzd(zzdwkVar, zzdwaVar, str, pairArr);
                }
            });
        }
    }

    static void zzd(zzdwk zzdwkVar, zzdwa zzdwaVar, String str, Pair... pairArr) {
        Map mapZzc = zzdwaVar == null ? zzdwkVar.zzc() : zzdwaVar.zza();
        zzf(mapZzc, "action", str);
        for (Pair pair : pairArr) {
            zzf(mapZzc, (String) pair.first, (String) pair.second);
        }
        zzdwkVar.zzf(mapZzc);
    }

    public static int zze(zzfhh zzfhhVar) {
        if (zzfhhVar.zzq) {
            return 2;
        }
        com.google.android.gms.ads.internal.client.zzl zzlVar = zzfhhVar.zzd;
        com.google.android.gms.ads.internal.client.zzc zzcVar = zzlVar.zzs;
        if (zzcVar == null && zzlVar.zzx == null) {
            return 1;
        }
        if (zzcVar == null || zzlVar.zzx == null) {
            return zzcVar != null ? 3 : 4;
        }
        return 5;
    }

    private static void zzf(Map map, String str, String str2) {
        if (TextUtils.isEmpty(str) || TextUtils.isEmpty(str2)) {
            return;
        }
        map.put(str, str2);
    }
}
