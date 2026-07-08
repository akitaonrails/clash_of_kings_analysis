package com.google.android.gms.internal.ads;

import android.util.Pair;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.ArrayList;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzaiw {
    private static final byte[] zza;

    static {
        int i = zzfy.zza;
        zza = "OpusHead".getBytes(zzfwq.zzc);
    }

    public static zzby zza(zzaim zzaimVar) {
        zzgc zzgcVar;
        zzain zzainVarZzb = zzaimVar.zzb(1751411826);
        zzain zzainVarZzb2 = zzaimVar.zzb(1801812339);
        zzain zzainVarZzb3 = zzaimVar.zzb(1768715124);
        if (zzainVarZzb != null && zzainVarZzb2 != null && zzainVarZzb3 != null && zzg(zzainVarZzb.zza) == 1835299937) {
            zzfp zzfpVar = zzainVarZzb2.zza;
            zzfpVar.zzK(12);
            int iZzg = zzfpVar.zzg();
            String[] strArr = new String[iZzg];
            for (int i = 0; i < iZzg; i++) {
                int iZzg2 = zzfpVar.zzg();
                zzfpVar.zzL(4);
                strArr[i] = zzfpVar.zzA(iZzg2 - 8, zzfwq.zzc);
            }
            zzfp zzfpVar2 = zzainVarZzb3.zza;
            zzfpVar2.zzK(8);
            ArrayList arrayList = new ArrayList();
            while (zzfpVar2.zzb() > 8) {
                int iZzd = zzfpVar2.zzd() + zzfpVar2.zzg();
                int iZzg3 = zzfpVar2.zzg() - 1;
                if (iZzg3 < 0 || iZzg3 >= iZzg) {
                    zzff.zzf("AtomParsers", "Skipped metadata with unknown key index: " + iZzg3);
                } else {
                    String str = strArr[iZzg3];
                    int i2 = zzajd.zzb;
                    while (true) {
                        int iZzd2 = zzfpVar2.zzd();
                        if (iZzd2 >= iZzd) {
                            zzgcVar = null;
                            break;
                        }
                        int iZzg4 = zzfpVar2.zzg();
                        if (zzfpVar2.zzg() == 1684108385) {
                            int iZzg5 = zzfpVar2.zzg();
                            int iZzg6 = zzfpVar2.zzg();
                            int i3 = iZzg4 - 16;
                            byte[] bArr = new byte[i3];
                            zzfpVar2.zzG(bArr, 0, i3);
                            zzgcVar = new zzgc(str, bArr, iZzg6, iZzg5);
                            break;
                        }
                        zzfpVar2.zzK(iZzd2 + iZzg4);
                    }
                    if (zzgcVar != null) {
                        arrayList.add(zzgcVar);
                    }
                }
                zzfpVar2.zzK(iZzd);
            }
            if (!arrayList.isEmpty()) {
                return new zzby(arrayList);
            }
        }
        return null;
    }

    /* JADX WARN: Removed duplicated region for block: B:51:0x00da  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static com.google.android.gms.internal.ads.zzby zzb(com.google.android.gms.internal.ads.zzain r14) {
        /*
            Method dump skipped, instruction units count: 305
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzaiw.zzb(com.google.android.gms.internal.ads.zzain):com.google.android.gms.internal.ads.zzby");
    }

    public static zzgi zzc(zzfp zzfpVar) {
        long jZzt;
        long jZzt2;
        zzfpVar.zzK(8);
        if (zzaio.zze(zzfpVar.zzg()) == 0) {
            jZzt = zzfpVar.zzu();
            jZzt2 = zzfpVar.zzu();
        } else {
            jZzt = zzfpVar.zzt();
            jZzt2 = zzfpVar.zzt();
        }
        return new zzgi(jZzt, jZzt2, zzfpVar.zzu());
    }

    /* JADX WARN: Removed duplicated region for block: B:309:0x0627  */
    /* JADX WARN: Removed duplicated region for block: B:315:0x0643  */
    /* JADX WARN: Removed duplicated region for block: B:317:0x065b  */
    /* JADX WARN: Removed duplicated region for block: B:355:0x0720  */
    /* JADX WARN: Removed duplicated region for block: B:356:0x0725  */
    /* JADX WARN: Removed duplicated region for block: B:359:0x0730  */
    /* JADX WARN: Removed duplicated region for block: B:361:0x0736  */
    /* JADX WARN: Removed duplicated region for block: B:363:0x0739  */
    /* JADX WARN: Removed duplicated region for block: B:366:0x0741  */
    /* JADX WARN: Removed duplicated region for block: B:369:0x0748  */
    /* JADX WARN: Removed duplicated region for block: B:383:0x0777  */
    /* JADX WARN: Removed duplicated region for block: B:384:0x0779  */
    /* JADX WARN: Removed duplicated region for block: B:465:0x096e  */
    /* JADX WARN: Removed duplicated region for block: B:466:0x0970  */
    /* JADX WARN: Removed duplicated region for block: B:518:0x0b06  */
    /* JADX WARN: Removed duplicated region for block: B:519:0x0b0a  */
    /* JADX WARN: Removed duplicated region for block: B:530:0x0b70 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:62:0x0121  */
    /* JADX WARN: Removed duplicated region for block: B:69:0x0132  */
    /* JADX WARN: Removed duplicated region for block: B:75:0x013e  */
    /* JADX WARN: Removed duplicated region for block: B:78:0x0148  */
    /* JADX WARN: Removed duplicated region for block: B:79:0x014f  */
    /* JADX WARN: Removed duplicated region for block: B:83:0x015e  */
    /* JADX WARN: Removed duplicated region for block: B:86:0x019a  */
    /* JADX WARN: Removed duplicated region for block: B:87:0x019d  */
    /* JADX WARN: Removed duplicated region for block: B:90:0x01a4  */
    /* JADX WARN: Removed duplicated region for block: B:91:0x01a6  */
    /* JADX WARN: Removed duplicated region for block: B:94:0x01e9  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.util.List zzd(com.google.android.gms.internal.ads.zzaim r56, com.google.android.gms.internal.ads.zzadk r57, long r58, com.google.android.gms.internal.ads.zzae r60, boolean r61, boolean r62, com.google.android.gms.internal.ads.zzfws r63) throws com.google.android.gms.internal.ads.zzcc {
        /*
            Method dump skipped, instruction units count: 2938
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzaiw.zzd(com.google.android.gms.internal.ads.zzaim, com.google.android.gms.internal.ads.zzadk, long, com.google.android.gms.internal.ads.zzae, boolean, boolean, com.google.android.gms.internal.ads.zzfws):java.util.List");
    }

    public static void zze(zzfp zzfpVar) {
        int iZzd = zzfpVar.zzd();
        zzfpVar.zzL(4);
        if (zzfpVar.zzg() != 1751411826) {
            iZzd += 4;
        }
        zzfpVar.zzK(iZzd);
    }

    private static int zzf(zzfp zzfpVar) {
        int iZzm = zzfpVar.zzm();
        int i = iZzm & 127;
        while ((iZzm & 128) == 128) {
            iZzm = zzfpVar.zzm();
            i = (i << 7) | (iZzm & 127);
        }
        return i;
    }

    private static int zzg(zzfp zzfpVar) {
        zzfpVar.zzK(16);
        return zzfpVar.zzg();
    }

    private static Pair zzh(zzfp zzfpVar, int i, int i2) throws zzcc {
        Integer num;
        zzajn zzajnVar;
        Pair pairCreate;
        int i3;
        int i4;
        byte[] bArr;
        int iZzd = zzfpVar.zzd();
        while (iZzd - i < i2) {
            zzfpVar.zzK(iZzd);
            int iZzg = zzfpVar.zzg();
            zzacy.zzb(iZzg > 0, "childAtomSize must be positive");
            if (zzfpVar.zzg() == 1936289382) {
                int i5 = iZzd + 8;
                int i6 = -1;
                int i7 = 0;
                String strZzA = null;
                Integer numValueOf = null;
                while (i5 - iZzd < iZzg) {
                    zzfpVar.zzK(i5);
                    int iZzg2 = zzfpVar.zzg();
                    int iZzg3 = zzfpVar.zzg();
                    if (iZzg3 == 1718775137) {
                        numValueOf = Integer.valueOf(zzfpVar.zzg());
                    } else if (iZzg3 == 1935894637) {
                        zzfpVar.zzL(4);
                        strZzA = zzfpVar.zzA(4, zzfwq.zzc);
                    } else if (iZzg3 == 1935894633) {
                        i6 = i5;
                        i7 = iZzg2;
                    }
                    i5 += iZzg2;
                }
                if ("cenc".equals(strZzA) || "cbc1".equals(strZzA) || "cens".equals(strZzA) || "cbcs".equals(strZzA)) {
                    zzacy.zzb(numValueOf != null, "frma atom is mandatory");
                    zzacy.zzb(i6 != -1, "schi atom is mandatory");
                    int i8 = i6 + 8;
                    while (true) {
                        if (i8 - i6 >= i7) {
                            num = numValueOf;
                            zzajnVar = null;
                            break;
                        }
                        zzfpVar.zzK(i8);
                        int iZzg4 = zzfpVar.zzg();
                        if (zzfpVar.zzg() == 1952804451) {
                            int iZze = zzaio.zze(zzfpVar.zzg());
                            zzfpVar.zzL(1);
                            if (iZze == 0) {
                                zzfpVar.zzL(1);
                                i3 = 0;
                                i4 = 0;
                            } else {
                                int iZzm = zzfpVar.zzm();
                                int i9 = (iZzm & 240) >> 4;
                                i3 = iZzm & 15;
                                i4 = i9;
                            }
                            boolean z = zzfpVar.zzm() == 1;
                            int iZzm2 = zzfpVar.zzm();
                            byte[] bArr2 = new byte[16];
                            zzfpVar.zzG(bArr2, 0, 16);
                            if (z && iZzm2 == 0) {
                                int iZzm3 = zzfpVar.zzm();
                                byte[] bArr3 = new byte[iZzm3];
                                zzfpVar.zzG(bArr3, 0, iZzm3);
                                bArr = bArr3;
                            } else {
                                bArr = null;
                            }
                            num = numValueOf;
                            zzajnVar = new zzajn(z, strZzA, iZzm2, bArr2, i4, i3, bArr);
                        } else {
                            i8 += iZzg4;
                        }
                    }
                    zzacy.zzb(zzajnVar != null, "tenc atom is mandatory");
                    int i10 = zzfy.zza;
                    pairCreate = Pair.create(num, zzajnVar);
                } else {
                    pairCreate = null;
                }
                if (pairCreate != null) {
                    return pairCreate;
                }
            }
            iZzd += iZzg;
        }
        return null;
    }

    private static zzby zzi(zzfp zzfpVar) {
        short sZzD = zzfpVar.zzD();
        zzfpVar.zzL(2);
        String strZzA = zzfpVar.zzA(sZzD, zzfwq.zzc);
        int iMax = Math.max(strZzA.lastIndexOf(43), strZzA.lastIndexOf(45));
        try {
            return new zzby(-9223372036854775807L, new zzgf(Float.parseFloat(strZzA.substring(0, iMax)), Float.parseFloat(strZzA.substring(iMax, strZzA.length() - 1))));
        } catch (IndexOutOfBoundsException | NumberFormatException unused) {
            return null;
        }
    }

    private static zzaiq zzj(zzfp zzfpVar, int i) {
        zzfpVar.zzK(i + 12);
        zzfpVar.zzL(1);
        zzf(zzfpVar);
        zzfpVar.zzL(2);
        int iZzm = zzfpVar.zzm();
        if ((iZzm & 128) != 0) {
            zzfpVar.zzL(2);
        }
        if ((iZzm & 64) != 0) {
            zzfpVar.zzL(zzfpVar.zzm());
        }
        if ((iZzm & 32) != 0) {
            zzfpVar.zzL(2);
        }
        zzfpVar.zzL(1);
        zzf(zzfpVar);
        String strZzd = zzcb.zzd(zzfpVar.zzm());
        if ("audio/mpeg".equals(strZzd) || "audio/vnd.dts".equals(strZzd) || "audio/vnd.dts.hd".equals(strZzd)) {
            return new zzaiq(strZzd, null, -1L, -1L);
        }
        zzfpVar.zzL(4);
        long jZzu = zzfpVar.zzu();
        long jZzu2 = zzfpVar.zzu();
        zzfpVar.zzL(1);
        int iZzf = zzf(zzfpVar);
        byte[] bArr = new byte[iZzf];
        zzfpVar.zzG(bArr, 0, iZzf);
        return new zzaiq(strZzd, bArr, jZzu2 <= 0 ? -1L : jZzu2, jZzu > 0 ? jZzu : -1L);
    }

    /* JADX WARN: Removed duplicated region for block: B:102:0x0274 A[ADDED_TO_REGION, LOOP:12: B:102:0x0274->B:106:0x027e, LOOP_START, PHI: r16
      0x0274: PHI (r16v6 int) = (r16v2 int), (r16v7 int) binds: [B:101:0x0272, B:106:0x027e] A[DONT_GENERATE, DONT_INLINE]] */
    /* JADX WARN: Removed duplicated region for block: B:107:0x0284  */
    /* JADX WARN: Removed duplicated region for block: B:109:0x0287  */
    /* JADX WARN: Removed duplicated region for block: B:123:0x02d3  */
    /* JADX WARN: Removed duplicated region for block: B:126:0x031c  */
    /* JADX WARN: Removed duplicated region for block: B:127:0x031f  */
    /* JADX WARN: Removed duplicated region for block: B:253:0x0262 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:63:0x0191  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static com.google.android.gms.internal.ads.zzajp zzk(com.google.android.gms.internal.ads.zzajm r40, com.google.android.gms.internal.ads.zzaim r41, com.google.android.gms.internal.ads.zzadk r42) throws com.google.android.gms.internal.ads.zzcc {
        /*
            Method dump skipped, instruction units count: 1505
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzaiw.zzk(com.google.android.gms.internal.ads.zzajm, com.google.android.gms.internal.ads.zzaim, com.google.android.gms.internal.ads.zzadk):com.google.android.gms.internal.ads.zzajp");
    }

    private static ByteBuffer zzl() {
        return ByteBuffer.allocate(25).order(ByteOrder.LITTLE_ENDIAN);
    }

    /* JADX WARN: Removed duplicated region for block: B:127:0x01bf  */
    /* JADX WARN: Removed duplicated region for block: B:32:0x0083  */
    /* JADX WARN: Removed duplicated region for block: B:82:0x013b  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static void zzm(com.google.android.gms.internal.ads.zzfp r26, int r27, int r28, int r29, int r30, java.lang.String r31, boolean r32, com.google.android.gms.internal.ads.zzae r33, com.google.android.gms.internal.ads.zzais r34, int r35) throws com.google.android.gms.internal.ads.zzcc {
        /*
            Method dump skipped, instruction units count: 1338
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzaiw.zzm(com.google.android.gms.internal.ads.zzfp, int, int, int, int, java.lang.String, boolean, com.google.android.gms.internal.ads.zzae, com.google.android.gms.internal.ads.zzais, int):void");
    }
}
