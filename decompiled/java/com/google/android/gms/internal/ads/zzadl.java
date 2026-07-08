package com.google.android.gms.internal.ads;

import java.util.Collections;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzadl {
    public final List zza;
    public final int zzb;
    public final int zzc;
    public final int zzd;
    public final int zze;
    public final int zzf;
    public final int zzg;
    public final float zzh;
    public final String zzi;

    private zzadl(List list, int i, int i2, int i3, int i4, int i5, int i6, int i7, int i8, float f, String str) {
        this.zza = list;
        this.zzb = i;
        this.zzc = i4;
        this.zzd = i5;
        this.zze = i6;
        this.zzf = i7;
        this.zzg = i8;
        this.zzh = f;
        this.zzi = str;
    }

    public static zzadl zza(zzfp zzfpVar) throws zzcc {
        int i;
        int i2;
        int i3;
        try {
            zzfpVar.zzL(21);
            int iZzm = zzfpVar.zzm() & 3;
            int iZzm2 = zzfpVar.zzm();
            int iZzd = zzfpVar.zzd();
            int i4 = 0;
            int i5 = 0;
            for (int i6 = 0; i6 < iZzm2; i6++) {
                zzfpVar.zzL(1);
                int iZzq = zzfpVar.zzq();
                for (int i7 = 0; i7 < iZzq; i7++) {
                    int iZzq2 = zzfpVar.zzq();
                    i5 += iZzq2 + 4;
                    zzfpVar.zzL(iZzq2);
                }
            }
            zzfpVar.zzK(iZzd);
            byte[] bArr = new byte[i5];
            String strZzb = null;
            int i8 = 0;
            int i9 = 0;
            int i10 = -1;
            int i11 = -1;
            int i12 = -1;
            int i13 = -1;
            int i14 = -1;
            int i15 = -1;
            int i16 = -1;
            float f = 1.0f;
            while (i8 < iZzm2) {
                int iZzm3 = zzfpVar.zzm() & 63;
                int iZzq3 = zzfpVar.zzq();
                int i17 = 0;
                while (i17 < iZzq3) {
                    int iZzq4 = zzfpVar.zzq();
                    int i18 = iZzm2;
                    System.arraycopy(zzgm.zza, i4, bArr, i9, 4);
                    int i19 = i9 + 4;
                    System.arraycopy(zzfpVar.zzM(), zzfpVar.zzd(), bArr, i19, iZzq4);
                    int i20 = i19 + iZzq4;
                    if (iZzm3 == 33 && i17 == 0) {
                        zzgj zzgjVarZzc = zzgm.zzc(bArr, i9 + 6, i20);
                        i10 = zzgjVarZzc.zzi;
                        i11 = zzgjVarZzc.zzj;
                        i12 = zzgjVarZzc.zze + 8;
                        i13 = zzgjVarZzc.zzf + 8;
                        int i21 = zzgjVarZzc.zzl;
                        int i22 = zzgjVarZzc.zzm;
                        int i23 = zzgjVarZzc.zzn;
                        i = i20;
                        float f2 = zzgjVarZzc.zzk;
                        i2 = iZzm3;
                        i3 = iZzq3;
                        strZzb = zzem.zzb(zzgjVarZzc.zza, zzgjVarZzc.zzb, zzgjVarZzc.zzc, zzgjVarZzc.zzd, zzgjVarZzc.zzg, zzgjVarZzc.zzh);
                        f = f2;
                        i14 = i21;
                        i15 = i22;
                        i16 = i23;
                        i17 = 0;
                    } else {
                        i = i20;
                        i2 = iZzm3;
                        i3 = iZzq3;
                    }
                    zzfpVar.zzL(iZzq4);
                    i17++;
                    iZzm2 = i18;
                    i9 = i;
                    iZzm3 = i2;
                    iZzq3 = i3;
                    i4 = 0;
                }
                i8++;
                i4 = 0;
            }
            return new zzadl(i5 == 0 ? Collections.emptyList() : Collections.singletonList(bArr), iZzm + 1, i10, i11, i12, i13, i14, i15, i16, f, strZzb);
        } catch (ArrayIndexOutOfBoundsException e) {
            throw zzcc.zza("Error parsing HEVC config", e);
        }
    }
}
