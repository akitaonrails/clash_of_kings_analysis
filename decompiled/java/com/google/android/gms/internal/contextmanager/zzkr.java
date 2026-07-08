package com.google.android.gms.internal.contextmanager;

import com.google.common.base.Ascii;
import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzkr {
    static int zza(byte[] bArr, int i, zzkq zzkqVar) throws zzmp {
        int iZzj = zzj(bArr, i, zzkqVar);
        int i2 = zzkqVar.zza;
        if (i2 < 0) {
            throw zzmp.zzd();
        }
        if (i2 > bArr.length - iZzj) {
            throw zzmp.zzg();
        }
        if (i2 == 0) {
            zzkqVar.zzc = zzld.zzb;
            return iZzj;
        }
        zzkqVar.zzc = zzld.zzn(bArr, iZzj, i2);
        return iZzj + i2;
    }

    static int zzb(byte[] bArr, int i) {
        return ((bArr[i + 3] & 255) << 24) | (bArr[i] & 255) | ((bArr[i + 1] & 255) << 8) | ((bArr[i + 2] & 255) << 16);
    }

    static int zzc(zznz zznzVar, byte[] bArr, int i, int i2, int i3, zzkq zzkqVar) throws IOException {
        zznq zznqVar = (zznq) zznzVar;
        Object objZze = zznqVar.zze();
        int iZzc = zznqVar.zzc(objZze, bArr, i, i2, i3, zzkqVar);
        zznqVar.zzf(objZze);
        zzkqVar.zzc = objZze;
        return iZzc;
    }

    static int zzd(zznz zznzVar, byte[] bArr, int i, int i2, zzkq zzkqVar) throws IOException {
        int iZzk = i + 1;
        int i3 = bArr[i];
        if (i3 < 0) {
            iZzk = zzk(i3, bArr, iZzk, zzkqVar);
            i3 = zzkqVar.zza;
        }
        int i4 = iZzk;
        if (i3 < 0 || i3 > i2 - i4) {
            throw zzmp.zzg();
        }
        Object objZze = zznzVar.zze();
        int i5 = i3 + i4;
        zznzVar.zzh(objZze, bArr, i4, i5, zzkqVar);
        zznzVar.zzf(objZze);
        zzkqVar.zzc = objZze;
        return i5;
    }

    static int zze(zznz<?> zznzVar, int i, byte[] bArr, int i2, int i3, zzmm<?> zzmmVar, zzkq zzkqVar) throws IOException {
        int iZzd = zzd(zznzVar, bArr, i2, i3, zzkqVar);
        zzmmVar.add(zzkqVar.zzc);
        while (iZzd < i3) {
            int iZzj = zzj(bArr, iZzd, zzkqVar);
            if (i != zzkqVar.zza) {
                break;
            }
            iZzd = zzd(zznzVar, bArr, iZzj, i3, zzkqVar);
            zzmmVar.add(zzkqVar.zzc);
        }
        return iZzd;
    }

    static int zzf(byte[] bArr, int i, zzmm<?> zzmmVar, zzkq zzkqVar) throws IOException {
        zzmg zzmgVar = (zzmg) zzmmVar;
        int iZzj = zzj(bArr, i, zzkqVar);
        int i2 = zzkqVar.zza + iZzj;
        while (iZzj < i2) {
            iZzj = zzj(bArr, iZzj, zzkqVar);
            zzmgVar.zzh(zzkqVar.zza);
        }
        if (iZzj == i2) {
            return iZzj;
        }
        throw zzmp.zzg();
    }

    static int zzg(byte[] bArr, int i, zzkq zzkqVar) throws zzmp {
        int iZzj = zzj(bArr, i, zzkqVar);
        int i2 = zzkqVar.zza;
        if (i2 < 0) {
            throw zzmp.zzd();
        }
        if (i2 == 0) {
            zzkqVar.zzc = "";
            return iZzj;
        }
        zzkqVar.zzc = new String(bArr, iZzj, i2, zzmn.zza);
        return iZzj + i2;
    }

    static int zzh(byte[] bArr, int i, zzkq zzkqVar) throws zzmp {
        int iZzj = zzj(bArr, i, zzkqVar);
        int i2 = zzkqVar.zza;
        if (i2 < 0) {
            throw zzmp.zzd();
        }
        if (i2 == 0) {
            zzkqVar.zzc = "";
            return iZzj;
        }
        zzkqVar.zzc = zzpc.zzd(bArr, iZzj, i2);
        return iZzj + i2;
    }

    static int zzi(int i, byte[] bArr, int i2, int i3, zzoo zzooVar, zzkq zzkqVar) throws zzmp {
        if ((i >>> 3) == 0) {
            throw zzmp.zzb();
        }
        int i4 = i & 7;
        if (i4 == 0) {
            int iZzm = zzm(bArr, i2, zzkqVar);
            zzooVar.zzh(i, Long.valueOf(zzkqVar.zzb));
            return iZzm;
        }
        if (i4 == 1) {
            zzooVar.zzh(i, Long.valueOf(zzo(bArr, i2)));
            return i2 + 8;
        }
        if (i4 == 2) {
            int iZzj = zzj(bArr, i2, zzkqVar);
            int i5 = zzkqVar.zza;
            if (i5 < 0) {
                throw zzmp.zzd();
            }
            if (i5 > bArr.length - iZzj) {
                throw zzmp.zzg();
            }
            if (i5 == 0) {
                zzooVar.zzh(i, zzld.zzb);
            } else {
                zzooVar.zzh(i, zzld.zzn(bArr, iZzj, i5));
            }
            return iZzj + i5;
        }
        if (i4 != 3) {
            if (i4 != 5) {
                throw zzmp.zzb();
            }
            zzooVar.zzh(i, Integer.valueOf(zzb(bArr, i2)));
            return i2 + 4;
        }
        int i6 = (i & (-8)) | 4;
        zzoo zzooVarZze = zzoo.zze();
        int i7 = 0;
        while (true) {
            if (i2 >= i3) {
                break;
            }
            int iZzj2 = zzj(bArr, i2, zzkqVar);
            int i8 = zzkqVar.zza;
            if (i8 == i6) {
                i7 = i8;
                i2 = iZzj2;
                break;
            }
            i7 = i8;
            i2 = zzi(i8, bArr, iZzj2, i3, zzooVarZze, zzkqVar);
        }
        if (i2 > i3 || i7 != i6) {
            throw zzmp.zze();
        }
        zzooVar.zzh(i, zzooVarZze);
        return i2;
    }

    static int zzj(byte[] bArr, int i, zzkq zzkqVar) {
        int i2 = i + 1;
        byte b = bArr[i];
        if (b < 0) {
            return zzk(b, bArr, i2, zzkqVar);
        }
        zzkqVar.zza = b;
        return i2;
    }

    static int zzk(int i, byte[] bArr, int i2, zzkq zzkqVar) {
        int i3 = i & 127;
        int i4 = i2 + 1;
        byte b = bArr[i2];
        if (b >= 0) {
            zzkqVar.zza = i3 | (b << 7);
            return i4;
        }
        int i5 = i3 | ((b & 127) << 7);
        int i6 = i2 + 2;
        byte b2 = bArr[i4];
        if (b2 >= 0) {
            zzkqVar.zza = i5 | (b2 << 14);
            return i6;
        }
        int i7 = i5 | ((b2 & 127) << 14);
        int i8 = i2 + 3;
        byte b3 = bArr[i6];
        if (b3 >= 0) {
            zzkqVar.zza = i7 | (b3 << Ascii.NAK);
            return i8;
        }
        int i9 = i7 | ((b3 & 127) << 21);
        int i10 = i2 + 4;
        byte b4 = bArr[i8];
        if (b4 >= 0) {
            zzkqVar.zza = i9 | (b4 << Ascii.FS);
            return i10;
        }
        int i11 = i9 | ((b4 & 127) << 28);
        while (true) {
            int i12 = i10 + 1;
            if (bArr[i10] >= 0) {
                zzkqVar.zza = i11;
                return i12;
            }
            i10 = i12;
        }
    }

    static int zzl(int i, byte[] bArr, int i2, int i3, zzmm<?> zzmmVar, zzkq zzkqVar) {
        zzmg zzmgVar = (zzmg) zzmmVar;
        int iZzj = zzj(bArr, i2, zzkqVar);
        zzmgVar.zzh(zzkqVar.zza);
        while (iZzj < i3) {
            int iZzj2 = zzj(bArr, iZzj, zzkqVar);
            if (i != zzkqVar.zza) {
                break;
            }
            iZzj = zzj(bArr, iZzj2, zzkqVar);
            zzmgVar.zzh(zzkqVar.zza);
        }
        return iZzj;
    }

    static int zzm(byte[] bArr, int i, zzkq zzkqVar) {
        int i2 = i + 1;
        long j = bArr[i];
        if (j >= 0) {
            zzkqVar.zzb = j;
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
        zzkqVar.zzb = j2;
        return i3;
    }

    static long zzo(byte[] bArr, int i) {
        return ((((long) bArr[i + 7]) & 255) << 56) | (((long) bArr[i]) & 255) | ((((long) bArr[i + 1]) & 255) << 8) | ((((long) bArr[i + 2]) & 255) << 16) | ((((long) bArr[i + 3]) & 255) << 24) | ((((long) bArr[i + 4]) & 255) << 32) | ((((long) bArr[i + 5]) & 255) << 40) | ((((long) bArr[i + 6]) & 255) << 48);
    }

    static int zzn(int i, byte[] bArr, int i2, int i3, zzkq zzkqVar) throws zzmp {
        if ((i >>> 3) == 0) {
            throw zzmp.zzb();
        }
        int i4 = i & 7;
        if (i4 == 0) {
            return zzm(bArr, i2, zzkqVar);
        }
        if (i4 == 1) {
            return i2 + 8;
        }
        if (i4 == 2) {
            return zzj(bArr, i2, zzkqVar) + zzkqVar.zza;
        }
        if (i4 != 3) {
            if (i4 == 5) {
                return i2 + 4;
            }
            throw zzmp.zzb();
        }
        int i5 = (i & (-8)) | 4;
        int i6 = 0;
        while (i2 < i3) {
            i2 = zzj(bArr, i2, zzkqVar);
            i6 = zzkqVar.zza;
            if (i6 == i5) {
                break;
            }
            i2 = zzn(i6, bArr, i2, i3, zzkqVar);
        }
        if (i2 > i3 || i6 != i5) {
            throw zzmp.zze();
        }
        return i2;
    }
}
