package com.google.android.gms.internal.wearable;

import com.google.common.base.Ascii;
import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzak {
    static int zza(byte[] bArr, int i, zzaj zzajVar) throws zzcf {
        int iZzj = zzj(bArr, i, zzajVar);
        int i2 = zzajVar.zza;
        if (i2 < 0) {
            throw zzcf.zzd();
        }
        if (i2 > bArr.length - iZzj) {
            throw zzcf.zzg();
        }
        if (i2 == 0) {
            zzajVar.zzc = zzaw.zzb;
            return iZzj;
        }
        zzajVar.zzc = zzaw.zzn(bArr, iZzj, i2);
        return iZzj + i2;
    }

    static int zzb(byte[] bArr, int i) {
        return ((bArr[i + 3] & 255) << 24) | (bArr[i] & 255) | ((bArr[i + 1] & 255) << 8) | ((bArr[i + 2] & 255) << 16);
    }

    static int zzc(zzdn zzdnVar, byte[] bArr, int i, int i2, int i3, zzaj zzajVar) throws IOException {
        zzdf zzdfVar = (zzdf) zzdnVar;
        Object objZze = zzdfVar.zze();
        int iZzc = zzdfVar.zzc(objZze, bArr, i, i2, i3, zzajVar);
        zzdfVar.zzf(objZze);
        zzajVar.zzc = objZze;
        return iZzc;
    }

    static int zzd(zzdn zzdnVar, byte[] bArr, int i, int i2, zzaj zzajVar) throws IOException {
        int iZzk = i + 1;
        int i3 = bArr[i];
        if (i3 < 0) {
            iZzk = zzk(i3, bArr, iZzk, zzajVar);
            i3 = zzajVar.zza;
        }
        int i4 = iZzk;
        if (i3 < 0 || i3 > i2 - i4) {
            throw zzcf.zzg();
        }
        Object objZze = zzdnVar.zze();
        int i5 = i3 + i4;
        zzdnVar.zzh(objZze, bArr, i4, i5, zzajVar);
        zzdnVar.zzf(objZze);
        zzajVar.zzc = objZze;
        return i5;
    }

    static int zze(zzdn zzdnVar, int i, byte[] bArr, int i2, int i3, zzcc zzccVar, zzaj zzajVar) throws IOException {
        int iZzd = zzd(zzdnVar, bArr, i2, i3, zzajVar);
        zzccVar.add(zzajVar.zzc);
        while (iZzd < i3) {
            int iZzj = zzj(bArr, iZzd, zzajVar);
            if (i != zzajVar.zza) {
                break;
            }
            iZzd = zzd(zzdnVar, bArr, iZzj, i3, zzajVar);
            zzccVar.add(zzajVar.zzc);
        }
        return iZzd;
    }

    static int zzf(byte[] bArr, int i, zzcc zzccVar, zzaj zzajVar) throws IOException {
        zzbw zzbwVar = (zzbw) zzccVar;
        int iZzj = zzj(bArr, i, zzajVar);
        int i2 = zzajVar.zza + iZzj;
        while (iZzj < i2) {
            iZzj = zzj(bArr, iZzj, zzajVar);
            zzbwVar.zzf(zzajVar.zza);
        }
        if (iZzj == i2) {
            return iZzj;
        }
        throw zzcf.zzg();
    }

    static int zzg(byte[] bArr, int i, zzaj zzajVar) throws zzcf {
        int iZzj = zzj(bArr, i, zzajVar);
        int i2 = zzajVar.zza;
        if (i2 < 0) {
            throw zzcf.zzd();
        }
        if (i2 == 0) {
            zzajVar.zzc = "";
            return iZzj;
        }
        zzajVar.zzc = new String(bArr, iZzj, i2, zzcd.zzb);
        return iZzj + i2;
    }

    static int zzh(byte[] bArr, int i, zzaj zzajVar) throws zzcf {
        int iZzj = zzj(bArr, i, zzajVar);
        int i2 = zzajVar.zza;
        if (i2 < 0) {
            throw zzcf.zzd();
        }
        if (i2 == 0) {
            zzajVar.zzc = "";
            return iZzj;
        }
        zzajVar.zzc = zzet.zzd(bArr, iZzj, i2);
        return iZzj + i2;
    }

    static int zzi(int i, byte[] bArr, int i2, int i3, zzef zzefVar, zzaj zzajVar) throws zzcf {
        if ((i >>> 3) == 0) {
            throw zzcf.zzb();
        }
        int i4 = i & 7;
        if (i4 == 0) {
            int iZzm = zzm(bArr, i2, zzajVar);
            zzefVar.zzh(i, Long.valueOf(zzajVar.zzb));
            return iZzm;
        }
        if (i4 == 1) {
            zzefVar.zzh(i, Long.valueOf(zzn(bArr, i2)));
            return i2 + 8;
        }
        if (i4 == 2) {
            int iZzj = zzj(bArr, i2, zzajVar);
            int i5 = zzajVar.zza;
            if (i5 < 0) {
                throw zzcf.zzd();
            }
            if (i5 > bArr.length - iZzj) {
                throw zzcf.zzg();
            }
            if (i5 == 0) {
                zzefVar.zzh(i, zzaw.zzb);
            } else {
                zzefVar.zzh(i, zzaw.zzn(bArr, iZzj, i5));
            }
            return iZzj + i5;
        }
        if (i4 != 3) {
            if (i4 != 5) {
                throw zzcf.zzb();
            }
            zzefVar.zzh(i, Integer.valueOf(zzb(bArr, i2)));
            return i2 + 4;
        }
        int i6 = (i & (-8)) | 4;
        zzef zzefVarZze = zzef.zze();
        int i7 = 0;
        while (true) {
            if (i2 >= i3) {
                break;
            }
            int iZzj2 = zzj(bArr, i2, zzajVar);
            int i8 = zzajVar.zza;
            if (i8 == i6) {
                i7 = i8;
                i2 = iZzj2;
                break;
            }
            i7 = i8;
            i2 = zzi(i8, bArr, iZzj2, i3, zzefVarZze, zzajVar);
        }
        if (i2 > i3 || i7 != i6) {
            throw zzcf.zze();
        }
        zzefVar.zzh(i, zzefVarZze);
        return i2;
    }

    static int zzj(byte[] bArr, int i, zzaj zzajVar) {
        int i2 = i + 1;
        byte b = bArr[i];
        if (b < 0) {
            return zzk(b, bArr, i2, zzajVar);
        }
        zzajVar.zza = b;
        return i2;
    }

    static int zzk(int i, byte[] bArr, int i2, zzaj zzajVar) {
        int i3 = i & 127;
        int i4 = i2 + 1;
        byte b = bArr[i2];
        if (b >= 0) {
            zzajVar.zza = i3 | (b << 7);
            return i4;
        }
        int i5 = i3 | ((b & 127) << 7);
        int i6 = i2 + 2;
        byte b2 = bArr[i4];
        if (b2 >= 0) {
            zzajVar.zza = i5 | (b2 << 14);
            return i6;
        }
        int i7 = i5 | ((b2 & 127) << 14);
        int i8 = i2 + 3;
        byte b3 = bArr[i6];
        if (b3 >= 0) {
            zzajVar.zza = i7 | (b3 << Ascii.NAK);
            return i8;
        }
        int i9 = i7 | ((b3 & 127) << 21);
        int i10 = i2 + 4;
        byte b4 = bArr[i8];
        if (b4 >= 0) {
            zzajVar.zza = i9 | (b4 << Ascii.FS);
            return i10;
        }
        int i11 = i9 | ((b4 & 127) << 28);
        while (true) {
            int i12 = i10 + 1;
            if (bArr[i10] >= 0) {
                zzajVar.zza = i11;
                return i12;
            }
            i10 = i12;
        }
    }

    static int zzl(int i, byte[] bArr, int i2, int i3, zzcc zzccVar, zzaj zzajVar) {
        zzbw zzbwVar = (zzbw) zzccVar;
        int iZzj = zzj(bArr, i2, zzajVar);
        zzbwVar.zzf(zzajVar.zza);
        while (iZzj < i3) {
            int iZzj2 = zzj(bArr, iZzj, zzajVar);
            if (i != zzajVar.zza) {
                break;
            }
            iZzj = zzj(bArr, iZzj2, zzajVar);
            zzbwVar.zzf(zzajVar.zza);
        }
        return iZzj;
    }

    static int zzm(byte[] bArr, int i, zzaj zzajVar) {
        int i2 = i + 1;
        long j = bArr[i];
        if (j >= 0) {
            zzajVar.zzb = j;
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
        zzajVar.zzb = j2;
        return i3;
    }

    static long zzn(byte[] bArr, int i) {
        return ((((long) bArr[i + 7]) & 255) << 56) | (((long) bArr[i]) & 255) | ((((long) bArr[i + 1]) & 255) << 8) | ((((long) bArr[i + 2]) & 255) << 16) | ((((long) bArr[i + 3]) & 255) << 24) | ((((long) bArr[i + 4]) & 255) << 32) | ((((long) bArr[i + 5]) & 255) << 40) | ((((long) bArr[i + 6]) & 255) << 48);
    }
}
