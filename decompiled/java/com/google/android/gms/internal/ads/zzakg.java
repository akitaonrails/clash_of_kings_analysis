package com.google.android.gms.internal.ads;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import org.checkerframework.checker.nullness.qual.EnsuresNonNullIf;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzakg extends zzake {
    private zzakf zza;
    private int zzb;
    private boolean zzc;
    private zzaef zzd;
    private zzaed zze;

    zzakg() {
    }

    @Override // com.google.android.gms.internal.ads.zzake
    protected final long zza(zzfp zzfpVar) {
        if ((zzfpVar.zzM()[0] & 1) == 1) {
            return -1L;
        }
        byte b = zzfpVar.zzM()[0];
        zzakf zzakfVar = this.zza;
        zzek.zzb(zzakfVar);
        int i = !zzakfVar.zzd[(b >> 1) & (255 >>> (8 - zzakfVar.zze))].zza ? zzakfVar.zza.zze : zzakfVar.zza.zzf;
        int i2 = this.zzc ? (this.zzb + i) / 4 : 0;
        if (zzfpVar.zzc() < zzfpVar.zze() + 4) {
            byte[] bArrCopyOf = Arrays.copyOf(zzfpVar.zzM(), zzfpVar.zze() + 4);
            zzfpVar.zzI(bArrCopyOf, bArrCopyOf.length);
        } else {
            zzfpVar.zzJ(zzfpVar.zze() + 4);
        }
        long j = i2;
        byte[] bArrZzM = zzfpVar.zzM();
        bArrZzM[zzfpVar.zze() - 4] = (byte) (j & 255);
        bArrZzM[zzfpVar.zze() - 3] = (byte) ((j >>> 8) & 255);
        bArrZzM[zzfpVar.zze() - 2] = (byte) ((j >>> 16) & 255);
        bArrZzM[zzfpVar.zze() - 1] = (byte) ((j >>> 24) & 255);
        this.zzc = true;
        this.zzb = i;
        return j;
    }

    @Override // com.google.android.gms.internal.ads.zzake
    protected final void zzb(boolean z) {
        super.zzb(z);
        if (z) {
            this.zza = null;
            this.zzd = null;
            this.zze = null;
        }
        this.zzb = 0;
        this.zzc = false;
    }

    @Override // com.google.android.gms.internal.ads.zzake
    protected final void zzi(long j) {
        super.zzi(j);
        this.zzc = j != 0;
        zzaef zzaefVar = this.zzd;
        this.zzb = zzaefVar != null ? zzaefVar.zze : 0;
    }

    @Override // com.google.android.gms.internal.ads.zzake
    @EnsuresNonNullIf(expression = {"#3.format"}, result = false)
    protected final boolean zzc(zzfp zzfpVar, long j, zzakb zzakbVar) throws IOException {
        zzakf zzakfVar;
        int i;
        int iZzb;
        int i2;
        int i3;
        zzaef zzaefVar;
        long jFloor;
        if (this.zza != null) {
            zzakbVar.zza.getClass();
            return false;
        }
        zzaef zzaefVar2 = this.zzd;
        int i4 = 4;
        if (zzaefVar2 == null) {
            zzaeg.zzd(1, zzfpVar, false);
            int iZzj = zzfpVar.zzj();
            int iZzm = zzfpVar.zzm();
            int iZzj2 = zzfpVar.zzj();
            int iZzi = zzfpVar.zzi();
            int i5 = iZzi <= 0 ? -1 : iZzi;
            int iZzi2 = zzfpVar.zzi();
            int i6 = iZzi2 <= 0 ? -1 : iZzi2;
            int iZzi3 = zzfpVar.zzi();
            int i7 = iZzi3 <= 0 ? -1 : iZzi3;
            int iZzm2 = zzfpVar.zzm();
            this.zzd = new zzaef(iZzj, iZzm, iZzj2, i5, i6, i7, (int) Math.pow(2.0d, iZzm2 & 15), (int) Math.pow(2.0d, (iZzm2 & 240) >> 4), 1 == (zzfpVar.zzm() & 1), Arrays.copyOf(zzfpVar.zzM(), zzfpVar.zze()));
        } else {
            zzaed zzaedVar = this.zze;
            if (zzaedVar == null) {
                this.zze = zzaeg.zzc(zzfpVar, true, true);
            } else {
                byte[] bArr = new byte[zzfpVar.zze()];
                System.arraycopy(zzfpVar.zzM(), 0, bArr, 0, zzfpVar.zze());
                int i8 = zzaefVar2.zza;
                int i9 = 5;
                zzaeg.zzd(5, zzfpVar, false);
                int iZzm3 = zzfpVar.zzm() + 1;
                zzaec zzaecVar = new zzaec(zzfpVar.zzM());
                zzaecVar.zzc(zzfpVar.zzd() * 8);
                int i10 = 0;
                while (true) {
                    int i11 = 2;
                    int i12 = 16;
                    if (i10 >= iZzm3) {
                        zzaef zzaefVar3 = zzaefVar2;
                        int i13 = 6;
                        int iZzb2 = zzaecVar.zzb(6) + 1;
                        for (int i14 = 0; i14 < iZzb2; i14++) {
                            if (zzaecVar.zzb(16) != 0) {
                                throw zzcc.zza("placeholder of time domain transforms not zeroed out", null);
                            }
                        }
                        int i15 = 1;
                        int iZzb3 = zzaecVar.zzb(6) + 1;
                        int i16 = 0;
                        while (true) {
                            int i17 = 3;
                            if (i16 < iZzb3) {
                                int iZzb4 = zzaecVar.zzb(i12);
                                if (iZzb4 == 0) {
                                    i2 = iZzb3;
                                    int i18 = 8;
                                    zzaecVar.zzc(8);
                                    zzaecVar.zzc(16);
                                    zzaecVar.zzc(16);
                                    zzaecVar.zzc(6);
                                    zzaecVar.zzc(8);
                                    int iZzb5 = zzaecVar.zzb(4) + 1;
                                    int i19 = 0;
                                    while (i19 < iZzb5) {
                                        zzaecVar.zzc(i18);
                                        i19++;
                                        i18 = 8;
                                    }
                                } else {
                                    if (iZzb4 != i15) {
                                        throw zzcc.zza("floor type greater than 1 not decodable: " + iZzb4, null);
                                    }
                                    int iZzb6 = zzaecVar.zzb(i9);
                                    int[] iArr = new int[iZzb6];
                                    int i20 = -1;
                                    for (int i21 = 0; i21 < iZzb6; i21++) {
                                        int iZzb7 = zzaecVar.zzb(4);
                                        iArr[i21] = iZzb7;
                                        if (iZzb7 > i20) {
                                            i20 = iZzb7;
                                        }
                                    }
                                    int i22 = i20 + 1;
                                    int[] iArr2 = new int[i22];
                                    int i23 = 0;
                                    while (i23 < i22) {
                                        iArr2[i23] = zzaecVar.zzb(i17) + 1;
                                        int iZzb8 = zzaecVar.zzb(i11);
                                        if (iZzb8 > 0) {
                                            i3 = 8;
                                            zzaecVar.zzc(8);
                                        } else {
                                            i3 = 8;
                                        }
                                        int i24 = iZzb3;
                                        int i25 = 0;
                                        for (int i26 = 1; i25 < (i26 << iZzb8); i26 = 1) {
                                            zzaecVar.zzc(i3);
                                            i25++;
                                            i3 = 8;
                                        }
                                        i23++;
                                        iZzb3 = i24;
                                        i11 = 2;
                                        i17 = 3;
                                    }
                                    i2 = iZzb3;
                                    zzaecVar.zzc(i11);
                                    int iZzb9 = zzaecVar.zzb(4);
                                    int i27 = 0;
                                    int i28 = 0;
                                    for (int i29 = 0; i29 < iZzb6; i29++) {
                                        i27 += iArr2[iArr[i29]];
                                        while (i28 < i27) {
                                            zzaecVar.zzc(iZzb9);
                                            i28++;
                                        }
                                    }
                                }
                                i16++;
                                iZzb3 = i2;
                                i13 = 6;
                                i11 = 2;
                                i12 = 16;
                                i15 = 1;
                                i9 = 5;
                            } else {
                                int i30 = 1;
                                int iZzb10 = zzaecVar.zzb(i13) + 1;
                                int i31 = 0;
                                while (i31 < iZzb10) {
                                    if (zzaecVar.zzb(16) > 2) {
                                        throw zzcc.zza("residueType greater than 2 is not decodable", null);
                                    }
                                    zzaecVar.zzc(24);
                                    zzaecVar.zzc(24);
                                    zzaecVar.zzc(24);
                                    int iZzb11 = zzaecVar.zzb(i13) + i30;
                                    int i32 = 8;
                                    zzaecVar.zzc(8);
                                    int[] iArr3 = new int[iZzb11];
                                    for (int i33 = 0; i33 < iZzb11; i33++) {
                                        iArr3[i33] = ((zzaecVar.zzd() ? zzaecVar.zzb(5) : 0) * 8) + zzaecVar.zzb(3);
                                    }
                                    int i34 = 0;
                                    while (i34 < iZzb11) {
                                        int i35 = 0;
                                        while (i35 < i32) {
                                            if ((iArr3[i34] & (1 << i35)) != 0) {
                                                zzaecVar.zzc(i32);
                                            }
                                            i35++;
                                            i32 = 8;
                                        }
                                        i34++;
                                        i32 = 8;
                                    }
                                    i31++;
                                    i13 = 6;
                                    i30 = 1;
                                }
                                int iZzb12 = zzaecVar.zzb(i13) + 1;
                                for (int i36 = 0; i36 < iZzb12; i36++) {
                                    int iZzb13 = zzaecVar.zzb(16);
                                    if (iZzb13 != 0) {
                                        zzff.zzc("VorbisUtil", "mapping type other than 0 not supported: " + iZzb13);
                                    } else {
                                        if (zzaecVar.zzd()) {
                                            i = 1;
                                            iZzb = zzaecVar.zzb(4) + 1;
                                        } else {
                                            i = 1;
                                            iZzb = 1;
                                        }
                                        if (zzaecVar.zzd()) {
                                            int iZzb14 = zzaecVar.zzb(8) + i;
                                            for (int i37 = 0; i37 < iZzb14; i37++) {
                                                int i38 = i8 - 1;
                                                zzaecVar.zzc(zzaeg.zza(i38));
                                                zzaecVar.zzc(zzaeg.zza(i38));
                                            }
                                        }
                                        if (zzaecVar.zzb(2) != 0) {
                                            throw zzcc.zza("to reserved bits must be zero after mapping coupling steps", null);
                                        }
                                        if (iZzb > 1) {
                                            for (int i39 = 0; i39 < i8; i39++) {
                                                zzaecVar.zzc(4);
                                            }
                                        }
                                        for (int i40 = 0; i40 < iZzb; i40++) {
                                            zzaecVar.zzc(8);
                                            zzaecVar.zzc(8);
                                            zzaecVar.zzc(8);
                                        }
                                    }
                                }
                                int iZzb15 = zzaecVar.zzb(6);
                                int i41 = iZzb15 + 1;
                                zzaee[] zzaeeVarArr = new zzaee[i41];
                                for (int i42 = 0; i42 < i41; i42++) {
                                    zzaeeVarArr[i42] = new zzaee(zzaecVar.zzd(), zzaecVar.zzb(16), zzaecVar.zzb(16), zzaecVar.zzb(8));
                                }
                                if (!zzaecVar.zzd()) {
                                    throw zzcc.zza("framing bit after modes not set as expected", null);
                                }
                                zzakfVar = new zzakf(zzaefVar3, zzaedVar, bArr, zzaeeVarArr, zzaeg.zza(iZzb15));
                            }
                        }
                    } else {
                        if (zzaecVar.zzb(24) != 5653314) {
                            throw zzcc.zza("expected code book to start with [0x56, 0x43, 0x42] at " + zzaecVar.zza(), null);
                        }
                        int iZzb16 = zzaecVar.zzb(16);
                        int iZzb17 = zzaecVar.zzb(24);
                        if (zzaecVar.zzd()) {
                            zzaecVar.zzc(5);
                            for (int iZzb18 = 0; iZzb18 < iZzb17; iZzb18 += zzaecVar.zzb(zzaeg.zza(iZzb17 - iZzb18))) {
                            }
                        } else {
                            boolean zZzd = zzaecVar.zzd();
                            for (int i43 = 0; i43 < iZzb17; i43++) {
                                if (!zZzd) {
                                    zzaecVar.zzc(5);
                                } else if (zzaecVar.zzd()) {
                                    zzaecVar.zzc(5);
                                }
                            }
                        }
                        int iZzb19 = zzaecVar.zzb(i4);
                        if (iZzb19 > 2) {
                            throw zzcc.zza("lookup type greater than 2 not decodable: " + iZzb19, null);
                        }
                        if (iZzb19 != 1) {
                            if (iZzb19 != 2) {
                                zzaefVar = zzaefVar2;
                            }
                            i10++;
                            zzaefVar2 = zzaefVar;
                            i4 = 4;
                        } else {
                            i11 = iZzb19;
                        }
                        zzaecVar.zzc(32);
                        zzaecVar.zzc(32);
                        int iZzb20 = zzaecVar.zzb(i4) + 1;
                        zzaecVar.zzc(1);
                        if (i11 != 1) {
                            zzaefVar = zzaefVar2;
                            jFloor = ((long) iZzb16) * ((long) iZzb17);
                        } else if (iZzb16 != 0) {
                            zzaefVar = zzaefVar2;
                            jFloor = (long) Math.floor(Math.pow(iZzb17, 1.0d / ((double) iZzb16)));
                        } else {
                            zzaefVar = zzaefVar2;
                            jFloor = 0;
                        }
                        zzaecVar.zzc((int) (jFloor * ((long) iZzb20)));
                        i10++;
                        zzaefVar2 = zzaefVar;
                        i4 = 4;
                    }
                }
            }
        }
        zzakfVar = null;
        this.zza = zzakfVar;
        if (zzakfVar == null) {
            return true;
        }
        ArrayList arrayList = new ArrayList();
        zzaef zzaefVar4 = zzakfVar.zza;
        arrayList.add(zzaefVar4.zzg);
        arrayList.add(zzakfVar.zzc);
        zzby zzbyVarZzb = zzaeg.zzb(zzgaa.zzk(zzakfVar.zzb.zzb));
        zzak zzakVar = new zzak();
        zzakVar.zzW("audio/vorbis");
        zzakVar.zzx(zzaefVar4.zzd);
        zzakVar.zzR(zzaefVar4.zzc);
        zzakVar.zzy(zzaefVar4.zza);
        zzakVar.zzX(zzaefVar4.zzb);
        zzakVar.zzL(arrayList);
        zzakVar.zzP(zzbyVarZzb);
        zzakbVar.zza = zzakVar.zzac();
        return true;
    }
}
