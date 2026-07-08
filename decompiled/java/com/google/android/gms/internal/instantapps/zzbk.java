package com.google.android.gms.internal.instantapps;

import com.google.common.base.Ascii;
import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzbk {
    static int zza(byte[] bArr, int i, zzbj zzbjVar) throws zzdc {
        int iZzj = zzj(bArr, i, zzbjVar);
        int i2 = zzbjVar.zza;
        if (i2 < 0) {
            throw zzdc.zzd();
        }
        if (i2 > bArr.length - iZzj) {
            throw zzdc.zzf();
        }
        if (i2 == 0) {
            zzbjVar.zzc = zzbw.zzb;
            return iZzj;
        }
        zzbjVar.zzc = zzbw.zzl(bArr, iZzj, i2);
        return iZzj + i2;
    }

    static int zzb(byte[] bArr, int i) {
        return ((bArr[i + 3] & 255) << 24) | (bArr[i] & 255) | ((bArr[i + 1] & 255) << 8) | ((bArr[i + 2] & 255) << 16);
    }

    static int zzc(zzei zzeiVar, byte[] bArr, int i, int i2, int i3, zzbj zzbjVar) throws IOException {
        zzea zzeaVar = (zzea) zzeiVar;
        Object objZze = zzeaVar.zze();
        int iZzc = zzeaVar.zzc(objZze, bArr, i, i2, i3, zzbjVar);
        zzeaVar.zzf(objZze);
        zzbjVar.zzc = objZze;
        return iZzc;
    }

    static int zzd(zzei zzeiVar, byte[] bArr, int i, int i2, zzbj zzbjVar) throws IOException {
        int iZzk = i + 1;
        int i3 = bArr[i];
        if (i3 < 0) {
            iZzk = zzk(i3, bArr, iZzk, zzbjVar);
            i3 = zzbjVar.zza;
        }
        int i4 = iZzk;
        if (i3 < 0 || i3 > i2 - i4) {
            throw zzdc.zzf();
        }
        Object objZze = zzeiVar.zze();
        int i5 = i3 + i4;
        zzeiVar.zzh(objZze, bArr, i4, i5, zzbjVar);
        zzeiVar.zzf(objZze);
        zzbjVar.zzc = objZze;
        return i5;
    }

    static int zze(zzei<?> zzeiVar, int i, byte[] bArr, int i2, int i3, zzcz<?> zzczVar, zzbj zzbjVar) throws IOException {
        int iZzd = zzd(zzeiVar, bArr, i2, i3, zzbjVar);
        zzczVar.add(zzbjVar.zzc);
        while (iZzd < i3) {
            int iZzj = zzj(bArr, iZzd, zzbjVar);
            if (i != zzbjVar.zza) {
                break;
            }
            iZzd = zzd(zzeiVar, bArr, iZzj, i3, zzbjVar);
            zzczVar.add(zzbjVar.zzc);
        }
        return iZzd;
    }

    static int zzf(byte[] bArr, int i, zzcz<?> zzczVar, zzbj zzbjVar) throws IOException {
        zzcv zzcvVar = (zzcv) zzczVar;
        int iZzj = zzj(bArr, i, zzbjVar);
        int i2 = zzbjVar.zza + iZzj;
        while (iZzj < i2) {
            iZzj = zzj(bArr, iZzj, zzbjVar);
            zzcvVar.zzf(zzbjVar.zza);
        }
        if (iZzj == i2) {
            return iZzj;
        }
        throw zzdc.zzf();
    }

    static int zzg(byte[] bArr, int i, zzbj zzbjVar) throws zzdc {
        int iZzj = zzj(bArr, i, zzbjVar);
        int i2 = zzbjVar.zza;
        if (i2 < 0) {
            throw zzdc.zzd();
        }
        if (i2 == 0) {
            zzbjVar.zzc = "";
            return iZzj;
        }
        zzbjVar.zzc = new String(bArr, iZzj, i2, zzda.zza);
        return iZzj + i2;
    }

    static int zzh(byte[] bArr, int i, zzbj zzbjVar) throws zzdc {
        int iZzj = zzj(bArr, i, zzbjVar);
        int i2 = zzbjVar.zza;
        if (i2 < 0) {
            throw zzdc.zzd();
        }
        if (i2 == 0) {
            zzbjVar.zzc = "";
            return iZzj;
        }
        zzbjVar.zzc = zzfl.zzd(bArr, iZzj, i2);
        return iZzj + i2;
    }

    static int zzi(int i, byte[] bArr, int i2, int i3, zzex zzexVar, zzbj zzbjVar) throws zzdc {
        if ((i >>> 3) == 0) {
            throw zzdc.zzb();
        }
        int i4 = i & 7;
        if (i4 == 0) {
            int iZzm = zzm(bArr, i2, zzbjVar);
            zzexVar.zzh(i, Long.valueOf(zzbjVar.zzb));
            return iZzm;
        }
        if (i4 == 1) {
            zzexVar.zzh(i, Long.valueOf(zzn(bArr, i2)));
            return i2 + 8;
        }
        if (i4 == 2) {
            int iZzj = zzj(bArr, i2, zzbjVar);
            int i5 = zzbjVar.zza;
            if (i5 < 0) {
                throw zzdc.zzd();
            }
            if (i5 > bArr.length - iZzj) {
                throw zzdc.zzf();
            }
            if (i5 == 0) {
                zzexVar.zzh(i, zzbw.zzb);
            } else {
                zzexVar.zzh(i, zzbw.zzl(bArr, iZzj, i5));
            }
            return iZzj + i5;
        }
        if (i4 != 3) {
            if (i4 != 5) {
                throw zzdc.zzb();
            }
            zzexVar.zzh(i, Integer.valueOf(zzb(bArr, i2)));
            return i2 + 4;
        }
        int i6 = (i & (-8)) | 4;
        zzex zzexVarZze = zzex.zze();
        int i7 = 0;
        while (true) {
            if (i2 >= i3) {
                break;
            }
            int iZzj2 = zzj(bArr, i2, zzbjVar);
            int i8 = zzbjVar.zza;
            if (i8 == i6) {
                i7 = i8;
                i2 = iZzj2;
                break;
            }
            i7 = i8;
            i2 = zzi(i8, bArr, iZzj2, i3, zzexVarZze, zzbjVar);
        }
        if (i2 > i3 || i7 != i6) {
            throw zzdc.zze();
        }
        zzexVar.zzh(i, zzexVarZze);
        return i2;
    }

    static int zzj(byte[] bArr, int i, zzbj zzbjVar) {
        int i2 = i + 1;
        byte b = bArr[i];
        if (b < 0) {
            return zzk(b, bArr, i2, zzbjVar);
        }
        zzbjVar.zza = b;
        return i2;
    }

    static int zzk(int i, byte[] bArr, int i2, zzbj zzbjVar) {
        int i3 = i & 127;
        int i4 = i2 + 1;
        byte b = bArr[i2];
        if (b >= 0) {
            zzbjVar.zza = i3 | (b << 7);
            return i4;
        }
        int i5 = i3 | ((b & 127) << 7);
        int i6 = i2 + 2;
        byte b2 = bArr[i4];
        if (b2 >= 0) {
            zzbjVar.zza = i5 | (b2 << 14);
            return i6;
        }
        int i7 = i5 | ((b2 & 127) << 14);
        int i8 = i2 + 3;
        byte b3 = bArr[i6];
        if (b3 >= 0) {
            zzbjVar.zza = i7 | (b3 << Ascii.NAK);
            return i8;
        }
        int i9 = i7 | ((b3 & 127) << 21);
        int i10 = i2 + 4;
        byte b4 = bArr[i8];
        if (b4 >= 0) {
            zzbjVar.zza = i9 | (b4 << Ascii.FS);
            return i10;
        }
        int i11 = i9 | ((b4 & 127) << 28);
        while (true) {
            int i12 = i10 + 1;
            if (bArr[i10] >= 0) {
                zzbjVar.zza = i11;
                return i12;
            }
            i10 = i12;
        }
    }

    static int zzl(int i, byte[] bArr, int i2, int i3, zzcz<?> zzczVar, zzbj zzbjVar) {
        zzcv zzcvVar = (zzcv) zzczVar;
        int iZzj = zzj(bArr, i2, zzbjVar);
        zzcvVar.zzf(zzbjVar.zza);
        while (iZzj < i3) {
            int iZzj2 = zzj(bArr, iZzj, zzbjVar);
            if (i != zzbjVar.zza) {
                break;
            }
            iZzj = zzj(bArr, iZzj2, zzbjVar);
            zzcvVar.zzf(zzbjVar.zza);
        }
        return iZzj;
    }

    static int zzm(byte[] bArr, int i, zzbj zzbjVar) {
        int i2 = i + 1;
        long j = bArr[i];
        if (j >= 0) {
            zzbjVar.zzb = j;
            return i2;
        }
        int i3 = i + 2;
        byte b = bArr[i2];
        long j2 = (j & 127) | (((long) (b & 127)) << 7);
        int i4 = 7;
        while (b < 0) {
            int i5 = i3 + 1;
            byte b2 = bArr[i3];
            i4 += 7;
            j2 |= ((long) (b2 & 127)) << i4;
            b = b2;
            i3 = i5;
        }
        zzbjVar.zzb = j2;
        return i3;
    }

    static long zzn(byte[] bArr, int i) {
        return ((((long) bArr[i + 7]) & 255) << 56) | (((long) bArr[i]) & 255) | ((((long) bArr[i + 1]) & 255) << 8) | ((((long) bArr[i + 2]) & 255) << 16) | ((((long) bArr[i + 3]) & 255) << 24) | ((((long) bArr[i + 4]) & 255) << 32) | ((((long) bArr[i + 5]) & 255) << 40) | ((((long) bArr[i + 6]) & 255) << 48);
    }
}
