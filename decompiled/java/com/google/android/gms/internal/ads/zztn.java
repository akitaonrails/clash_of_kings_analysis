package com.google.android.gms.internal.ads;

import android.media.MediaCodecInfo;
import android.util.Pair;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.regex.Pattern;
import org.checkerframework.checker.nullness.qual.RequiresNonNull;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zztn {
    public static final /* synthetic */ int zza = 0;
    private static final Pattern zzb = Pattern.compile("^\\D?(\\d+)$");
    private static final HashMap zzc = new HashMap();

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Failed to restore switch over string. Please report as a decompilation issue */
    /* JADX WARN: Removed duplicated region for block: B:111:0x01e4  */
    /* JADX WARN: Removed duplicated region for block: B:112:0x01f3  */
    /* JADX WARN: Removed duplicated region for block: B:137:0x024b  */
    /* JADX WARN: Removed duplicated region for block: B:15:0x0064  */
    /* JADX WARN: Removed duplicated region for block: B:173:0x02c4 A[Catch: NumberFormatException -> 0x02d5, TRY_LEAVE, TryCatch #0 {NumberFormatException -> 0x02d5, blocks: (B:144:0x0269, B:146:0x027b, B:157:0x0297, B:173:0x02c4), top: B:476:0x0269 }] */
    /* JADX WARN: Removed duplicated region for block: B:244:0x0437  */
    /* JADX WARN: Removed duplicated region for block: B:326:0x0569  */
    /* JADX WARN: Removed duplicated region for block: B:356:0x0621  */
    /* JADX WARN: Removed duplicated region for block: B:357:0x0630  */
    /* JADX WARN: Removed duplicated region for block: B:49:0x00d6  */
    /* JADX WARN: Removed duplicated region for block: B:63:0x010e  */
    /* JADX WARN: Removed duplicated region for block: B:64:0x011d  */
    /* JADX WARN: Removed duplicated region for block: B:66:0x0121  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static android.util.Pair zza(com.google.android.gms.internal.ads.zzam r19) {
        /*
            Method dump skipped, instruction units count: 2540
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zztn.zza(com.google.android.gms.internal.ads.zzam):android.util.Pair");
    }

    public static zzsv zzb() throws zzth {
        List listZze = zze("audio/raw", false, false);
        if (listZze.isEmpty()) {
            return null;
        }
        return (zzsv) listZze.get(0);
    }

    public static String zzc(zzam zzamVar) {
        Pair pairZza;
        if ("audio/eac3-joc".equals(zzamVar.zzm)) {
            return "audio/eac3";
        }
        if (!"video/dolby-vision".equals(zzamVar.zzm) || (pairZza = zza(zzamVar)) == null) {
            return null;
        }
        int iIntValue = ((Integer) pairZza.first).intValue();
        if (iIntValue == 16 || iIntValue == 256) {
            return "video/hevc";
        }
        if (iIntValue == 512) {
            return "video/avc";
        }
        return null;
    }

    public static List zzd(zztb zztbVar, zzam zzamVar, boolean z, boolean z2) throws zzth {
        String strZzc = zzc(zzamVar);
        return strZzc == null ? zzgaa.zzl() : zze(strZzc, z, z2);
    }

    public static synchronized List zze(String str, boolean z, boolean z2) throws zzth {
        zztf zztfVar = new zztf(str, z, z2);
        HashMap map = zzc;
        List list = (List) map.get(zztfVar);
        if (list != null) {
            return list;
        }
        int i = zzfy.zza;
        ArrayList arrayListZzh = zzh(zztfVar, new zztl(z, z2));
        if (z && arrayListZzh.isEmpty() && zzfy.zza <= 23) {
            arrayListZzh = zzh(zztfVar, new zztk(null));
            if (!arrayListZzh.isEmpty()) {
                zzff.zzf("MediaCodecUtil", "MediaCodecList API didn't list secure decoder for: " + str + ". Assuming: " + ((zzsv) arrayListZzh.get(0)).zza);
            }
        }
        if ("audio/raw".equals(str)) {
            if (zzfy.zza < 26 && zzfy.zzb.equals("R9") && arrayListZzh.size() == 1 && ((zzsv) arrayListZzh.get(0)).zza.equals("OMX.MTK.AUDIO.DECODER.RAW")) {
                arrayListZzh.add(zzsv.zzc("OMX.google.raw.decoder", "audio/raw", "audio/raw", null, false, true, false, false, false));
            }
            zzi(arrayListZzh, new zztm() { // from class: com.google.android.gms.internal.ads.zztd
                @Override // com.google.android.gms.internal.ads.zztm
                public final int zza(Object obj) {
                    int i2 = zztn.zza;
                    String str2 = ((zzsv) obj).zza;
                    if (str2.startsWith("OMX.google") || str2.startsWith("c2.android")) {
                        return 1;
                    }
                    return (zzfy.zza >= 26 || !str2.equals("OMX.MTK.AUDIO.DECODER.RAW")) ? 0 : -1;
                }
            });
        }
        if (zzfy.zza < 32 && arrayListZzh.size() > 1 && "OMX.qti.audio.decoder.flac".equals(((zzsv) arrayListZzh.get(0)).zza)) {
            arrayListZzh.add((zzsv) arrayListZzh.remove(0));
        }
        zzgaa zzgaaVarZzj = zzgaa.zzj(arrayListZzh);
        map.put(zztfVar, zzgaaVarZzj);
        return zzgaaVarZzj;
    }

    @RequiresNonNull({"#2.sampleMimeType"})
    public static List zzf(zztb zztbVar, zzam zzamVar, boolean z, boolean z2) throws zzth {
        List listZze = zze(zzamVar.zzm, z, z2);
        List listZzd = zzd(zztbVar, zzamVar, z, z2);
        zzfzx zzfzxVar = new zzfzx();
        zzfzxVar.zzh(listZze);
        zzfzxVar.zzh(listZzd);
        return zzfzxVar.zzi();
    }

    public static List zzg(List list, final zzam zzamVar) {
        ArrayList arrayList = new ArrayList(list);
        zzi(arrayList, new zztm() { // from class: com.google.android.gms.internal.ads.zzte
            @Override // com.google.android.gms.internal.ads.zztm
            public final int zza(Object obj) {
                int i = zztn.zza;
                return ((zzsv) obj).zzd(zzamVar) ? 1 : 0;
            }
        });
        return arrayList;
    }

    /* JADX WARN: Removed duplicated region for block: B:101:0x018d A[Catch: Exception -> 0x021e, TryCatch #1 {Exception -> 0x021e, blocks: (B:80:0x0143, B:86:0x015a, B:92:0x016e, B:94:0x0174, B:99:0x0183, B:101:0x018d, B:111:0x01b7, B:102:0x0192, B:104:0x01a2, B:106:0x01aa, B:95:0x017a), top: B:153:0x0143 }] */
    /* JADX WARN: Removed duplicated region for block: B:102:0x0192 A[Catch: Exception -> 0x021e, TryCatch #1 {Exception -> 0x021e, blocks: (B:80:0x0143, B:86:0x015a, B:92:0x016e, B:94:0x0174, B:99:0x0183, B:101:0x018d, B:111:0x01b7, B:102:0x0192, B:104:0x01a2, B:106:0x01aa, B:95:0x017a), top: B:153:0x0143 }] */
    /* JADX WARN: Removed duplicated region for block: B:113:0x01bb  */
    /* JADX WARN: Removed duplicated region for block: B:116:0x01c1  */
    /* JADX WARN: Removed duplicated region for block: B:141:0x022d A[Catch: Exception -> 0x027b, TRY_ENTER, TryCatch #4 {Exception -> 0x027b, blocks: (B:3:0x0008, B:5:0x001c, B:7:0x0026, B:10:0x0033, B:14:0x0041, B:16:0x0047, B:18:0x004d, B:20:0x0055, B:22:0x005d, B:24:0x0067, B:26:0x0071, B:28:0x007b, B:30:0x0085, B:32:0x008f, B:34:0x0099, B:36:0x00a3, B:38:0x00ad, B:40:0x00b7, B:42:0x00bd, B:44:0x00c5, B:46:0x00cd, B:48:0x00d5, B:138:0x0225, B:141:0x022d, B:143:0x0233, B:144:0x024d, B:145:0x026e, B:51:0x00de, B:52:0x00e1, B:54:0x00e9, B:57:0x00f4, B:59:0x00fc, B:62:0x0107, B:64:0x010f, B:67:0x011a, B:69:0x0122, B:72:0x012d, B:74:0x0135), top: B:159:0x0008 }] */
    /* JADX WARN: Removed duplicated region for block: B:151:0x01bd A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:165:0x024d A[ADDED_TO_REGION, REMOVE, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:78:0x0140  */
    /* JADX WARN: Removed duplicated region for block: B:88:0x0168  */
    /* JADX WARN: Removed duplicated region for block: B:90:0x016b  */
    /* JADX WARN: Removed duplicated region for block: B:94:0x0174 A[Catch: Exception -> 0x021e, TryCatch #1 {Exception -> 0x021e, blocks: (B:80:0x0143, B:86:0x015a, B:92:0x016e, B:94:0x0174, B:99:0x0183, B:101:0x018d, B:111:0x01b7, B:102:0x0192, B:104:0x01a2, B:106:0x01aa, B:95:0x017a), top: B:153:0x0143 }] */
    /* JADX WARN: Removed duplicated region for block: B:95:0x017a A[Catch: Exception -> 0x021e, TryCatch #1 {Exception -> 0x021e, blocks: (B:80:0x0143, B:86:0x015a, B:92:0x016e, B:94:0x0174, B:99:0x0183, B:101:0x018d, B:111:0x01b7, B:102:0x0192, B:104:0x01a2, B:106:0x01aa, B:95:0x017a), top: B:153:0x0143 }] */
    /* JADX WARN: Removed duplicated region for block: B:9:0x002c  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static java.util.ArrayList zzh(com.google.android.gms.internal.ads.zztf r23, com.google.android.gms.internal.ads.zzti r24) throws com.google.android.gms.internal.ads.zzth {
        /*
            Method dump skipped, instruction units count: 643
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zztn.zzh(com.google.android.gms.internal.ads.zztf, com.google.android.gms.internal.ads.zzti):java.util.ArrayList");
    }

    private static void zzi(List list, final zztm zztmVar) {
        Collections.sort(list, new Comparator() { // from class: com.google.android.gms.internal.ads.zztc
            @Override // java.util.Comparator
            public final int compare(Object obj, Object obj2) {
                int i = zztn.zza;
                zztm zztmVar2 = zztmVar;
                return zztmVar2.zza(obj2) - zztmVar2.zza(obj);
            }
        });
    }

    private static boolean zzj(MediaCodecInfo mediaCodecInfo, String str) {
        if (zzfy.zza >= 29) {
            return mediaCodecInfo.isSoftwareOnly();
        }
        if (zzcb.zzg(str)) {
            return true;
        }
        String strZza = zzfwk.zza(mediaCodecInfo.getName());
        if (strZza.startsWith("arc.")) {
            return false;
        }
        if (strZza.startsWith("omx.google.") || strZza.startsWith("omx.ffmpeg.")) {
            return true;
        }
        if ((strZza.startsWith("omx.sec.") && strZza.contains(".sw.")) || strZza.equals("omx.qcom.video.decoder.hevcswvdec") || strZza.startsWith("c2.android.") || strZza.startsWith("c2.google.")) {
            return true;
        }
        return (strZza.startsWith("omx.") || strZza.startsWith("c2.")) ? false : true;
    }
}
