package com.google.android.gms.internal.ads;

import android.content.Context;
import android.content.SharedPreferences;
import android.text.TextUtils;
import com.google.android.gms.common.util.Hex;
import java.io.File;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzfsg {
    final File zza;
    private final File zzb;
    private final SharedPreferences zzc;
    private final int zzd;

    public zzfsg(Context context, int i) {
        this.zzc = context.getSharedPreferences("pcvmspf", 0);
        File dir = context.getDir("pccache", 0);
        zzfsh.zza(dir, false);
        this.zzb = dir;
        File dir2 = context.getDir("tmppccache", 0);
        zzfsh.zza(dir2, true);
        this.zza = dir2;
        this.zzd = i;
    }

    private final File zzd() {
        File file = new File(this.zzb, Integer.toString(this.zzd - 1));
        if (!file.exists()) {
            file.mkdir();
        }
        return file;
    }

    private final String zze() {
        StringBuilder sb = new StringBuilder("FBAMTD");
        sb.append(this.zzd - 1);
        return sb.toString();
    }

    private final String zzf() {
        StringBuilder sb = new StringBuilder("LATMTD");
        sb.append(this.zzd - 1);
        return sb.toString();
    }

    /* JADX WARN: Removed duplicated region for block: B:25:0x0087  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final boolean zza(com.google.android.gms.internal.ads.zzayc r8, com.google.android.gms.internal.ads.zzfsm r9) {
        /*
            Method dump skipped, instruction units count: 390
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzfsg.zza(com.google.android.gms.internal.ads.zzayc, com.google.android.gms.internal.ads.zzfsm):boolean");
    }

    final zzayf zzb(int i) {
        String string = i == 1 ? this.zzc.getString(zzf(), null) : this.zzc.getString(zze(), null);
        if (TextUtils.isEmpty(string)) {
            return null;
        }
        try {
            byte[] bArrStringToBytes = Hex.stringToBytes(string);
            zzgyl zzgylVar = zzgyl.zzb;
            zzayf zzayfVarZzh = zzayf.zzh(zzgyl.zzv(bArrStringToBytes, 0, bArrStringToBytes.length));
            String strZzk = zzayfVarZzh.zzk();
            File fileZzb = zzfsh.zzb(strZzk, "pcam.jar", zzd());
            if (!fileZzb.exists()) {
                fileZzb = zzfsh.zzb(strZzk, "pcam", zzd());
            }
            File fileZzb2 = zzfsh.zzb(strZzk, "pcbc", zzd());
            if (fileZzb.exists()) {
                if (fileZzb2.exists()) {
                    return zzayfVarZzh;
                }
            }
        } catch (zzhag unused) {
        }
        return null;
    }

    public final zzfsf zzc(int i) {
        zzayf zzayfVarZzb = zzb(1);
        if (zzayfVarZzb == null) {
            return null;
        }
        String strZzk = zzayfVarZzb.zzk();
        File fileZzb = zzfsh.zzb(strZzk, "pcam.jar", zzd());
        if (!fileZzb.exists()) {
            fileZzb = zzfsh.zzb(strZzk, "pcam", zzd());
        }
        return new zzfsf(zzayfVarZzb, fileZzb, zzfsh.zzb(strZzk, "pcbc", zzd()), zzfsh.zzb(strZzk, "pcopt", zzd()));
    }
}
