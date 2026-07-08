package com.google.android.gms.internal.cast;

import com.google.android.gms.location.places.Place;
import java.io.IOException;
import java.lang.reflect.Field;
import java.util.Arrays;
import java.util.List;
import sun.misc.Unsafe;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzrx<T> implements zzsf<T> {
    private static final int[] zza = new int[0];
    private static final Unsafe zzb = zztg.zzg();
    private final int[] zzc;
    private final Object[] zzd;
    private final zzru zze;
    private final boolean zzf;
    private final boolean zzg;
    private final int[] zzh;
    private final int zzi;
    private final zzri zzj;
    private final zzsw zzk;
    private final zzqc zzl;
    private final zzrz zzm;
    private final zzrp zzn;

    private zzrx(int[] iArr, Object[] objArr, int i, int i2, zzru zzruVar, boolean z, boolean z2, int[] iArr2, int i3, int i4, zzrz zzrzVar, zzri zzriVar, zzsw zzswVar, zzqc zzqcVar, zzrp zzrpVar, byte[] bArr) {
        this.zzc = iArr;
        this.zzd = objArr;
        this.zzg = z;
        boolean z3 = false;
        if (zzqcVar != null && zzqcVar.zzc(zzruVar)) {
            z3 = true;
        }
        this.zzf = z3;
        this.zzh = iArr2;
        this.zzi = i3;
        this.zzm = zzrzVar;
        this.zzj = zzriVar;
        this.zzk = zzswVar;
        this.zzl = zzqcVar;
        this.zze = zzruVar;
        this.zzn = zzrpVar;
    }

    private final void zzA(Object obj, zztn zztnVar) throws IOException {
        int i;
        if (this.zzf) {
            this.zzl.zza(obj);
            throw null;
        }
        int length = this.zzc.length;
        Unsafe unsafe = zzb;
        int i2 = 1048575;
        int i3 = 0;
        int i4 = 0;
        int i5 = 1048575;
        while (i3 < length) {
            int iZzr = zzr(i3);
            int[] iArr = this.zzc;
            int i6 = iArr[i3];
            int iZzq = zzq(iZzr);
            if (iZzq <= 17) {
                int i7 = iArr[i3 + 2];
                int i8 = i7 & i2;
                if (i8 != i5) {
                    i4 = unsafe.getInt(obj, i8);
                    i5 = i8;
                }
                i = 1 << (i7 >>> 20);
            } else {
                i = 0;
            }
            long j = iZzr & i2;
            switch (iZzq) {
                case 0:
                    if ((i4 & i) != 0) {
                        zztnVar.zzf(i6, zztg.zza(obj, j));
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 1:
                    if ((i4 & i) != 0) {
                        zztnVar.zzn(i6, zztg.zzb(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 2:
                    if ((i4 & i) != 0) {
                        zztnVar.zzs(i6, unsafe.getLong(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 3:
                    if ((i4 & i) != 0) {
                        zztnVar.zzH(i6, unsafe.getLong(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 4:
                    if ((i4 & i) != 0) {
                        zztnVar.zzq(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 5:
                    if ((i4 & i) != 0) {
                        zztnVar.zzl(i6, unsafe.getLong(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 6:
                    if ((i4 & i) != 0) {
                        zztnVar.zzj(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 7:
                    if ((i4 & i) != 0) {
                        zztnVar.zzb(i6, zztg.zzw(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 8:
                    if ((i4 & i) != 0) {
                        zzJ(i6, unsafe.getObject(obj, j), zztnVar);
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 9:
                    if ((i4 & i) != 0) {
                        zztnVar.zzu(i6, unsafe.getObject(obj, j), zzt(i3));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 10:
                    if ((i4 & i) != 0) {
                        zztnVar.zzd(i6, (zzpr) unsafe.getObject(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 11:
                    if ((i4 & i) != 0) {
                        zztnVar.zzF(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 12:
                    if ((i4 & i) != 0) {
                        zztnVar.zzh(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 13:
                    if ((i4 & i) != 0) {
                        zztnVar.zzv(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 14:
                    if ((i4 & i) != 0) {
                        zztnVar.zzx(i6, unsafe.getLong(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 15:
                    if ((i4 & i) != 0) {
                        zztnVar.zzz(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 16:
                    if ((i4 & i) != 0) {
                        zztnVar.zzB(i6, unsafe.getLong(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 17:
                    if ((i4 & i) != 0) {
                        zztnVar.zzp(i6, unsafe.getObject(obj, j), zzt(i3));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 18:
                    zzsh.zzH(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 19:
                    zzsh.zzL(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 20:
                    zzsh.zzO(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 21:
                    zzsh.zzW(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 22:
                    zzsh.zzN(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 23:
                    zzsh.zzK(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 24:
                    zzsh.zzJ(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 25:
                    zzsh.zzF(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 26:
                    zzsh.zzU(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar);
                    break;
                case 27:
                    zzsh.zzP(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, zzt(i3));
                    break;
                case 28:
                    zzsh.zzG(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar);
                    break;
                case 29:
                    zzsh.zzV(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    break;
                case 30:
                    zzsh.zzI(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    break;
                case 31:
                    zzsh.zzQ(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    break;
                case 32:
                    zzsh.zzR(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    break;
                case 33:
                    zzsh.zzS(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    break;
                case 34:
                    zzsh.zzT(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, false);
                    break;
                case 35:
                    zzsh.zzH(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 36:
                    zzsh.zzL(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 37:
                    zzsh.zzO(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 38:
                    zzsh.zzW(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 39:
                    zzsh.zzN(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 40:
                    zzsh.zzK(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 41:
                    zzsh.zzJ(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 42:
                    zzsh.zzF(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 43:
                    zzsh.zzV(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 44:
                    zzsh.zzI(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 45:
                    zzsh.zzQ(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 46:
                    zzsh.zzR(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 47:
                    zzsh.zzS(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 48:
                    zzsh.zzT(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, true);
                    break;
                case 49:
                    zzsh.zzM(this.zzc[i3], (List) unsafe.getObject(obj, j), zztnVar, zzt(i3));
                    break;
                case 50:
                    zzB(zztnVar, i6, unsafe.getObject(obj, j), i3);
                    break;
                case 51:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzf(i6, zzk(obj, j));
                    }
                    break;
                case 52:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzn(i6, zzl(obj, j));
                    }
                    break;
                case 53:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzs(i6, zzs(obj, j));
                    }
                    break;
                case 54:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzH(i6, zzs(obj, j));
                    }
                    break;
                case 55:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzq(i6, zzo(obj, j));
                    }
                    break;
                case 56:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzl(i6, zzs(obj, j));
                    }
                    break;
                case 57:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzj(i6, zzo(obj, j));
                    }
                    break;
                case 58:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzb(i6, zzI(obj, j));
                    }
                    break;
                case 59:
                    if (zzH(obj, i6, i3)) {
                        zzJ(i6, unsafe.getObject(obj, j), zztnVar);
                    }
                    break;
                case 60:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzu(i6, unsafe.getObject(obj, j), zzt(i3));
                    }
                    break;
                case 61:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzd(i6, (zzpr) unsafe.getObject(obj, j));
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzF(i6, zzo(obj, j));
                    }
                    break;
                case 63:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzh(i6, zzo(obj, j));
                    }
                    break;
                case 64:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzv(i6, zzo(obj, j));
                    }
                    break;
                case 65:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzx(i6, zzs(obj, j));
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzz(i6, zzo(obj, j));
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzB(i6, zzs(obj, j));
                    }
                    break;
                case 68:
                    if (zzH(obj, i6, i3)) {
                        zztnVar.zzp(i6, unsafe.getObject(obj, j), zzt(i3));
                    }
                    break;
            }
            i3 += 3;
            i2 = 1048575;
        }
        zzsw zzswVar = this.zzk;
        zzswVar.zzg(zzswVar.zzc(obj), zztnVar);
    }

    private final void zzB(zztn zztnVar, int i, Object obj, int i2) throws IOException {
        if (obj == null) {
            return;
        }
        throw null;
    }

    private final boolean zzC(Object obj, Object obj2, int i) {
        return zzD(obj, i) == zzD(obj2, i);
    }

    private final boolean zzD(Object obj, int i) {
        int iZzp = zzp(i);
        long j = iZzp & 1048575;
        if (j != 1048575) {
            return (zztg.zzc(obj, j) & (1 << (iZzp >>> 20))) != 0;
        }
        int iZzr = zzr(i);
        long j2 = iZzr & 1048575;
        switch (zzq(iZzr)) {
            case 0:
                return Double.doubleToRawLongBits(zztg.zza(obj, j2)) != 0;
            case 1:
                return Float.floatToRawIntBits(zztg.zzb(obj, j2)) != 0;
            case 2:
                return zztg.zzd(obj, j2) != 0;
            case 3:
                return zztg.zzd(obj, j2) != 0;
            case 4:
                return zztg.zzc(obj, j2) != 0;
            case 5:
                return zztg.zzd(obj, j2) != 0;
            case 6:
                return zztg.zzc(obj, j2) != 0;
            case 7:
                return zztg.zzw(obj, j2);
            case 8:
                Object objZzf = zztg.zzf(obj, j2);
                if (objZzf instanceof String) {
                    return !((String) objZzf).isEmpty();
                }
                if (objZzf instanceof zzpr) {
                    return !zzpr.zzb.equals(objZzf);
                }
                throw new IllegalArgumentException();
            case 9:
                return zztg.zzf(obj, j2) != null;
            case 10:
                return !zzpr.zzb.equals(zztg.zzf(obj, j2));
            case 11:
                return zztg.zzc(obj, j2) != 0;
            case 12:
                return zztg.zzc(obj, j2) != 0;
            case 13:
                return zztg.zzc(obj, j2) != 0;
            case 14:
                return zztg.zzd(obj, j2) != 0;
            case 15:
                return zztg.zzc(obj, j2) != 0;
            case 16:
                return zztg.zzd(obj, j2) != 0;
            case 17:
                return zztg.zzf(obj, j2) != null;
            default:
                throw new IllegalArgumentException();
        }
    }

    private final boolean zzE(Object obj, int i, int i2, int i3, int i4) {
        return i2 == 1048575 ? zzD(obj, i) : (i3 & i4) != 0;
    }

    private static boolean zzF(Object obj, int i, zzsf zzsfVar) {
        return zzsfVar.zzh(zztg.zzf(obj, i & 1048575));
    }

    private static boolean zzG(Object obj) {
        if (obj == null) {
            return false;
        }
        if (obj instanceof zzqm) {
            return ((zzqm) obj).zzK();
        }
        return true;
    }

    private final boolean zzH(Object obj, int i, int i2) {
        return zztg.zzc(obj, (long) (zzp(i2) & 1048575)) == i;
    }

    private static boolean zzI(Object obj, long j) {
        return ((Boolean) zztg.zzf(obj, j)).booleanValue();
    }

    private static final void zzJ(int i, Object obj, zztn zztnVar) throws IOException {
        if (obj instanceof String) {
            zztnVar.zzD(i, (String) obj);
        } else {
            zztnVar.zzd(i, (zzpr) obj);
        }
    }

    static zzrx zzi(Class cls, zzrr zzrrVar, zzrz zzrzVar, zzri zzriVar, zzsw zzswVar, zzqc zzqcVar, zzrp zzrpVar) {
        if (zzrrVar instanceof zzse) {
            return zzj((zzse) zzrrVar, zzrzVar, zzriVar, zzswVar, zzqcVar, zzrpVar);
        }
        throw null;
    }

    /* JADX WARN: Removed duplicated region for block: B:123:0x025d  */
    /* JADX WARN: Removed duplicated region for block: B:124:0x0260  */
    /* JADX WARN: Removed duplicated region for block: B:127:0x0278  */
    /* JADX WARN: Removed duplicated region for block: B:128:0x027b  */
    /* JADX WARN: Removed duplicated region for block: B:162:0x0330  */
    /* JADX WARN: Removed duplicated region for block: B:177:0x037f  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    static com.google.android.gms.internal.cast.zzrx zzj(com.google.android.gms.internal.cast.zzse r34, com.google.android.gms.internal.cast.zzrz r35, com.google.android.gms.internal.cast.zzri r36, com.google.android.gms.internal.cast.zzsw r37, com.google.android.gms.internal.cast.zzqc r38, com.google.android.gms.internal.cast.zzrp r39) {
        /*
            Method dump skipped, instruction units count: 1021
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.cast.zzrx.zzj(com.google.android.gms.internal.cast.zzse, com.google.android.gms.internal.cast.zzrz, com.google.android.gms.internal.cast.zzri, com.google.android.gms.internal.cast.zzsw, com.google.android.gms.internal.cast.zzqc, com.google.android.gms.internal.cast.zzrp):com.google.android.gms.internal.cast.zzrx");
    }

    private static double zzk(Object obj, long j) {
        return ((Double) zztg.zzf(obj, j)).doubleValue();
    }

    private static float zzl(Object obj, long j) {
        return ((Float) zztg.zzf(obj, j)).floatValue();
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    private final int zzm(Object obj) {
        int i;
        int iZzA;
        int iZzA2;
        int iZzA3;
        int iZzB;
        int iZzA4;
        int iZzv;
        int iZzA5;
        int iZzA6;
        int iZzd;
        int iZzA7;
        int i2;
        int iZzu;
        int iZzi;
        int iZzz;
        int iZzA8;
        int iZzA9;
        int iZzA10;
        int iZzA11;
        int iZzA12;
        int iZzB2;
        int iZzA13;
        int iZzd2;
        int iZzA14;
        int i3;
        Unsafe unsafe = zzb;
        int i4 = 1048575;
        int i5 = 0;
        int iZzA15 = 0;
        int i6 = 0;
        int i7 = 1048575;
        while (i5 < this.zzc.length) {
            int iZzr = zzr(i5);
            int[] iArr = this.zzc;
            int i8 = iArr[i5];
            int iZzq = zzq(iZzr);
            if (iZzq <= 17) {
                int i9 = iArr[i5 + 2];
                int i10 = i9 & i4;
                i = 1 << (i9 >>> 20);
                if (i10 != i7) {
                    i6 = unsafe.getInt(obj, i10);
                    i7 = i10;
                }
            } else {
                i = 0;
            }
            long j = iZzr & i4;
            switch (iZzq) {
                case 0:
                    if ((i6 & i) != 0) {
                        iZzA = zzpz.zzA(i8 << 3);
                        iZzA5 = iZzA + 8;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 1:
                    if ((i6 & i) != 0) {
                        iZzA2 = zzpz.zzA(i8 << 3);
                        iZzA5 = iZzA2 + 4;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 2:
                    if ((i6 & i) != 0) {
                        long j2 = unsafe.getLong(obj, j);
                        iZzA3 = zzpz.zzA(i8 << 3);
                        iZzB = zzpz.zzB(j2);
                        iZzA15 += iZzA3 + iZzB;
                    }
                    break;
                case 3:
                    if ((i6 & i) != 0) {
                        long j3 = unsafe.getLong(obj, j);
                        iZzA3 = zzpz.zzA(i8 << 3);
                        iZzB = zzpz.zzB(j3);
                        iZzA15 += iZzA3 + iZzB;
                    }
                    break;
                case 4:
                    if ((i6 & i) != 0) {
                        int i11 = unsafe.getInt(obj, j);
                        iZzA4 = zzpz.zzA(i8 << 3);
                        iZzv = zzpz.zzv(i11);
                        i2 = iZzA4 + iZzv;
                        iZzA15 += i2;
                    }
                    break;
                case 5:
                    if ((i6 & i) != 0) {
                        iZzA = zzpz.zzA(i8 << 3);
                        iZzA5 = iZzA + 8;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 6:
                    if ((i6 & i) != 0) {
                        iZzA2 = zzpz.zzA(i8 << 3);
                        iZzA5 = iZzA2 + 4;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 7:
                    if ((i6 & i) != 0) {
                        iZzA5 = zzpz.zzA(i8 << 3) + 1;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 8:
                    if ((i6 & i) != 0) {
                        Object object = unsafe.getObject(obj, j);
                        if (!(object instanceof zzpr)) {
                            iZzA4 = zzpz.zzA(i8 << 3);
                            iZzv = zzpz.zzy((String) object);
                            i2 = iZzA4 + iZzv;
                            iZzA15 += i2;
                        } else {
                            iZzA6 = zzpz.zzA(i8 << 3);
                            iZzd = ((zzpr) object).zzd();
                            iZzA7 = zzpz.zzA(iZzd);
                            i2 = iZzA6 + iZzA7 + iZzd;
                            iZzA15 += i2;
                        }
                    }
                    break;
                case 9:
                    if ((i6 & i) != 0) {
                        iZzA5 = zzsh.zzo(i8, unsafe.getObject(obj, j), zzt(i5));
                        iZzA15 += iZzA5;
                    }
                    break;
                case 10:
                    if ((i6 & i) != 0) {
                        zzpr zzprVar = (zzpr) unsafe.getObject(obj, j);
                        iZzA6 = zzpz.zzA(i8 << 3);
                        iZzd = zzprVar.zzd();
                        iZzA7 = zzpz.zzA(iZzd);
                        i2 = iZzA6 + iZzA7 + iZzd;
                        iZzA15 += i2;
                    }
                    break;
                case 11:
                    if ((i6 & i) != 0) {
                        int i12 = unsafe.getInt(obj, j);
                        iZzA4 = zzpz.zzA(i8 << 3);
                        iZzv = zzpz.zzA(i12);
                        i2 = iZzA4 + iZzv;
                        iZzA15 += i2;
                    }
                    break;
                case 12:
                    if ((i6 & i) != 0) {
                        int i13 = unsafe.getInt(obj, j);
                        iZzA4 = zzpz.zzA(i8 << 3);
                        iZzv = zzpz.zzv(i13);
                        i2 = iZzA4 + iZzv;
                        iZzA15 += i2;
                    }
                    break;
                case 13:
                    if ((i6 & i) != 0) {
                        iZzA2 = zzpz.zzA(i8 << 3);
                        iZzA5 = iZzA2 + 4;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 14:
                    if ((i6 & i) != 0) {
                        iZzA = zzpz.zzA(i8 << 3);
                        iZzA5 = iZzA + 8;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 15:
                    if ((i6 & i) != 0) {
                        int i14 = unsafe.getInt(obj, j);
                        iZzA4 = zzpz.zzA(i8 << 3);
                        iZzv = zzpz.zzA((i14 >> 31) ^ (i14 + i14));
                        i2 = iZzA4 + iZzv;
                        iZzA15 += i2;
                    }
                    break;
                case 16:
                    if ((i & i6) != 0) {
                        long j4 = unsafe.getLong(obj, j);
                        iZzA15 += zzpz.zzA(i8 << 3) + zzpz.zzB((j4 >> 63) ^ (j4 + j4));
                    }
                    break;
                case 17:
                    if ((i6 & i) != 0) {
                        iZzA5 = zzpz.zzu(i8, (zzru) unsafe.getObject(obj, j), zzt(i5));
                        iZzA15 += iZzA5;
                    }
                    break;
                case 18:
                    iZzA5 = zzsh.zzh(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 19:
                    iZzA5 = zzsh.zzf(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 20:
                    iZzA5 = zzsh.zzm(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 21:
                    iZzA5 = zzsh.zzx(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 22:
                    iZzA5 = zzsh.zzk(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 23:
                    iZzA5 = zzsh.zzh(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 24:
                    iZzA5 = zzsh.zzf(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 25:
                    iZzA5 = zzsh.zza(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 26:
                    iZzu = zzsh.zzu(i8, (List) unsafe.getObject(obj, j));
                    iZzA15 += iZzu;
                    break;
                case 27:
                    iZzu = zzsh.zzp(i8, (List) unsafe.getObject(obj, j), zzt(i5));
                    iZzA15 += iZzu;
                    break;
                case 28:
                    iZzu = zzsh.zzc(i8, (List) unsafe.getObject(obj, j));
                    iZzA15 += iZzu;
                    break;
                case 29:
                    iZzu = zzsh.zzv(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 30:
                    iZzu = zzsh.zzd(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 31:
                    iZzu = zzsh.zzf(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 32:
                    iZzu = zzsh.zzh(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 33:
                    iZzu = zzsh.zzq(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 34:
                    iZzu = zzsh.zzs(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 35:
                    iZzi = zzsh.zzi((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 36:
                    iZzi = zzsh.zzg((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 37:
                    iZzi = zzsh.zzn((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 38:
                    iZzi = zzsh.zzy((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 39:
                    iZzi = zzsh.zzl((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 40:
                    iZzi = zzsh.zzi((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 41:
                    iZzi = zzsh.zzg((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 42:
                    iZzi = zzsh.zzb((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 43:
                    iZzi = zzsh.zzw((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 44:
                    iZzi = zzsh.zze((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 45:
                    iZzi = zzsh.zzg((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 46:
                    iZzi = zzsh.zzi((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 47:
                    iZzi = zzsh.zzr((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 48:
                    iZzi = zzsh.zzt((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzpz.zzz(i8);
                        iZzA8 = zzpz.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 49:
                    iZzu = zzsh.zzj(i8, (List) unsafe.getObject(obj, j), zzt(i5));
                    iZzA15 += iZzu;
                    break;
                case 50:
                    zzrp.zza(i8, unsafe.getObject(obj, j), zzu(i5));
                    break;
                case 51:
                    if (zzH(obj, i8, i5)) {
                        iZzA10 = zzpz.zzA(i8 << 3);
                        iZzu = iZzA10 + 8;
                        iZzA15 += iZzu;
                    }
                    break;
                case 52:
                    if (zzH(obj, i8, i5)) {
                        iZzA11 = zzpz.zzA(i8 << 3);
                        iZzu = iZzA11 + 4;
                        iZzA15 += iZzu;
                    }
                    break;
                case 53:
                    if (zzH(obj, i8, i5)) {
                        long jZzs = zzs(obj, j);
                        iZzA12 = zzpz.zzA(i8 << 3);
                        iZzB2 = zzpz.zzB(jZzs);
                        iZzA15 += iZzA12 + iZzB2;
                    }
                    break;
                case 54:
                    if (zzH(obj, i8, i5)) {
                        long jZzs2 = zzs(obj, j);
                        iZzA12 = zzpz.zzA(i8 << 3);
                        iZzB2 = zzpz.zzB(jZzs2);
                        iZzA15 += iZzA12 + iZzB2;
                    }
                    break;
                case 55:
                    if (zzH(obj, i8, i5)) {
                        int iZzo = zzo(obj, j);
                        iZzA9 = zzpz.zzA(i8 << 3);
                        iZzi = zzpz.zzv(iZzo);
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 56:
                    if (zzH(obj, i8, i5)) {
                        iZzA10 = zzpz.zzA(i8 << 3);
                        iZzu = iZzA10 + 8;
                        iZzA15 += iZzu;
                    }
                    break;
                case 57:
                    if (zzH(obj, i8, i5)) {
                        iZzA11 = zzpz.zzA(i8 << 3);
                        iZzu = iZzA11 + 4;
                        iZzA15 += iZzu;
                    }
                    break;
                case 58:
                    if (zzH(obj, i8, i5)) {
                        iZzu = zzpz.zzA(i8 << 3) + 1;
                        iZzA15 += iZzu;
                    }
                    break;
                case 59:
                    if (zzH(obj, i8, i5)) {
                        Object object2 = unsafe.getObject(obj, j);
                        if (object2 instanceof zzpr) {
                            iZzA13 = zzpz.zzA(i8 << 3);
                            iZzd2 = ((zzpr) object2).zzd();
                            iZzA14 = zzpz.zzA(iZzd2);
                            i3 = iZzA13 + iZzA14 + iZzd2;
                            iZzA15 += i3;
                        } else {
                            iZzA9 = zzpz.zzA(i8 << 3);
                            iZzi = zzpz.zzy((String) object2);
                            i3 = iZzA9 + iZzi;
                            iZzA15 += i3;
                        }
                    }
                    break;
                case 60:
                    if (zzH(obj, i8, i5)) {
                        iZzu = zzsh.zzo(i8, unsafe.getObject(obj, j), zzt(i5));
                        iZzA15 += iZzu;
                    }
                    break;
                case 61:
                    if (zzH(obj, i8, i5)) {
                        zzpr zzprVar2 = (zzpr) unsafe.getObject(obj, j);
                        iZzA13 = zzpz.zzA(i8 << 3);
                        iZzd2 = zzprVar2.zzd();
                        iZzA14 = zzpz.zzA(iZzd2);
                        i3 = iZzA13 + iZzA14 + iZzd2;
                        iZzA15 += i3;
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzH(obj, i8, i5)) {
                        int iZzo2 = zzo(obj, j);
                        iZzA9 = zzpz.zzA(i8 << 3);
                        iZzi = zzpz.zzA(iZzo2);
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 63:
                    if (zzH(obj, i8, i5)) {
                        int iZzo3 = zzo(obj, j);
                        iZzA9 = zzpz.zzA(i8 << 3);
                        iZzi = zzpz.zzv(iZzo3);
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 64:
                    if (zzH(obj, i8, i5)) {
                        iZzA11 = zzpz.zzA(i8 << 3);
                        iZzu = iZzA11 + 4;
                        iZzA15 += iZzu;
                    }
                    break;
                case 65:
                    if (zzH(obj, i8, i5)) {
                        iZzA10 = zzpz.zzA(i8 << 3);
                        iZzu = iZzA10 + 8;
                        iZzA15 += iZzu;
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzH(obj, i8, i5)) {
                        int iZzo4 = zzo(obj, j);
                        iZzA9 = zzpz.zzA(i8 << 3);
                        iZzi = zzpz.zzA((iZzo4 >> 31) ^ (iZzo4 + iZzo4));
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzH(obj, i8, i5)) {
                        long jZzs3 = zzs(obj, j);
                        iZzA15 += zzpz.zzA(i8 << 3) + zzpz.zzB((jZzs3 >> 63) ^ (jZzs3 + jZzs3));
                    }
                    break;
                case 68:
                    if (zzH(obj, i8, i5)) {
                        iZzu = zzpz.zzu(i8, (zzru) unsafe.getObject(obj, j), zzt(i5));
                        iZzA15 += iZzu;
                    }
                    break;
            }
            i5 += 3;
            i4 = 1048575;
        }
        zzsw zzswVar = this.zzk;
        int iZza = iZzA15 + zzswVar.zza(zzswVar.zzc(obj));
        if (!this.zzf) {
            return iZza;
        }
        this.zzl.zza(obj);
        throw null;
    }

    private final int zzn(Object obj) {
        int iZzA;
        int iZzA2;
        int iZzA3;
        int iZzB;
        int iZzA4;
        int iZzv;
        int iZzA5;
        int iZzA6;
        int iZzd;
        int iZzA7;
        int iZzo;
        int iZzz;
        int iZzA8;
        int i;
        Unsafe unsafe = zzb;
        int i2 = 0;
        for (int i3 = 0; i3 < this.zzc.length; i3 += 3) {
            int iZzr = zzr(i3);
            int iZzq = zzq(iZzr);
            int i4 = this.zzc[i3];
            long j = iZzr & 1048575;
            if (iZzq >= zzqh.DOUBLE_LIST_PACKED.zza() && iZzq <= zzqh.SINT64_LIST_PACKED.zza()) {
                int i5 = this.zzc[i3 + 2];
            }
            switch (iZzq) {
                case 0:
                    if (zzD(obj, i3)) {
                        iZzA = zzpz.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case 1:
                    if (zzD(obj, i3)) {
                        iZzA2 = zzpz.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 2:
                    if (zzD(obj, i3)) {
                        long jZzd = zztg.zzd(obj, j);
                        iZzA3 = zzpz.zzA(i4 << 3);
                        iZzB = zzpz.zzB(jZzd);
                        i2 += iZzA3 + iZzB;
                    }
                    break;
                case 3:
                    if (zzD(obj, i3)) {
                        long jZzd2 = zztg.zzd(obj, j);
                        iZzA3 = zzpz.zzA(i4 << 3);
                        iZzB = zzpz.zzB(jZzd2);
                        i2 += iZzA3 + iZzB;
                    }
                    break;
                case 4:
                    if (zzD(obj, i3)) {
                        int iZzc = zztg.zzc(obj, j);
                        iZzA4 = zzpz.zzA(i4 << 3);
                        iZzv = zzpz.zzv(iZzc);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 5:
                    if (zzD(obj, i3)) {
                        iZzA = zzpz.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case 6:
                    if (zzD(obj, i3)) {
                        iZzA2 = zzpz.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 7:
                    if (zzD(obj, i3)) {
                        iZzA5 = zzpz.zzA(i4 << 3);
                        iZzo = iZzA5 + 1;
                        i2 += iZzo;
                    }
                    break;
                case 8:
                    if (zzD(obj, i3)) {
                        Object objZzf = zztg.zzf(obj, j);
                        if (objZzf instanceof zzpr) {
                            iZzA6 = zzpz.zzA(i4 << 3);
                            iZzd = ((zzpr) objZzf).zzd();
                            iZzA7 = zzpz.zzA(iZzd);
                            i = iZzA6 + iZzA7 + iZzd;
                            i2 += i;
                        } else {
                            iZzA4 = zzpz.zzA(i4 << 3);
                            iZzv = zzpz.zzy((String) objZzf);
                            i = iZzA4 + iZzv;
                            i2 += i;
                        }
                    }
                    break;
                case 9:
                    if (zzD(obj, i3)) {
                        iZzo = zzsh.zzo(i4, zztg.zzf(obj, j), zzt(i3));
                        i2 += iZzo;
                    }
                    break;
                case 10:
                    if (zzD(obj, i3)) {
                        zzpr zzprVar = (zzpr) zztg.zzf(obj, j);
                        iZzA6 = zzpz.zzA(i4 << 3);
                        iZzd = zzprVar.zzd();
                        iZzA7 = zzpz.zzA(iZzd);
                        i = iZzA6 + iZzA7 + iZzd;
                        i2 += i;
                    }
                    break;
                case 11:
                    if (zzD(obj, i3)) {
                        int iZzc2 = zztg.zzc(obj, j);
                        iZzA4 = zzpz.zzA(i4 << 3);
                        iZzv = zzpz.zzA(iZzc2);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 12:
                    if (zzD(obj, i3)) {
                        int iZzc3 = zztg.zzc(obj, j);
                        iZzA4 = zzpz.zzA(i4 << 3);
                        iZzv = zzpz.zzv(iZzc3);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 13:
                    if (zzD(obj, i3)) {
                        iZzA2 = zzpz.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 14:
                    if (zzD(obj, i3)) {
                        iZzA = zzpz.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case 15:
                    if (zzD(obj, i3)) {
                        int iZzc4 = zztg.zzc(obj, j);
                        iZzA4 = zzpz.zzA(i4 << 3);
                        iZzv = zzpz.zzA((iZzc4 >> 31) ^ (iZzc4 + iZzc4));
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 16:
                    if (zzD(obj, i3)) {
                        long jZzd3 = zztg.zzd(obj, j);
                        iZzA4 = zzpz.zzA(i4 << 3);
                        iZzv = zzpz.zzB((jZzd3 >> 63) ^ (jZzd3 + jZzd3));
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 17:
                    if (zzD(obj, i3)) {
                        iZzo = zzpz.zzu(i4, (zzru) zztg.zzf(obj, j), zzt(i3));
                        i2 += iZzo;
                    }
                    break;
                case 18:
                    iZzo = zzsh.zzh(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 19:
                    iZzo = zzsh.zzf(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 20:
                    iZzo = zzsh.zzm(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 21:
                    iZzo = zzsh.zzx(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 22:
                    iZzo = zzsh.zzk(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 23:
                    iZzo = zzsh.zzh(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 24:
                    iZzo = zzsh.zzf(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 25:
                    iZzo = zzsh.zza(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 26:
                    iZzo = zzsh.zzu(i4, (List) zztg.zzf(obj, j));
                    i2 += iZzo;
                    break;
                case 27:
                    iZzo = zzsh.zzp(i4, (List) zztg.zzf(obj, j), zzt(i3));
                    i2 += iZzo;
                    break;
                case 28:
                    iZzo = zzsh.zzc(i4, (List) zztg.zzf(obj, j));
                    i2 += iZzo;
                    break;
                case 29:
                    iZzo = zzsh.zzv(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 30:
                    iZzo = zzsh.zzd(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 31:
                    iZzo = zzsh.zzf(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 32:
                    iZzo = zzsh.zzh(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 33:
                    iZzo = zzsh.zzq(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 34:
                    iZzo = zzsh.zzs(i4, (List) zztg.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 35:
                    iZzv = zzsh.zzi((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 36:
                    iZzv = zzsh.zzg((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 37:
                    iZzv = zzsh.zzn((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 38:
                    iZzv = zzsh.zzy((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 39:
                    iZzv = zzsh.zzl((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 40:
                    iZzv = zzsh.zzi((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 41:
                    iZzv = zzsh.zzg((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 42:
                    iZzv = zzsh.zzb((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 43:
                    iZzv = zzsh.zzw((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 44:
                    iZzv = zzsh.zze((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 45:
                    iZzv = zzsh.zzg((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 46:
                    iZzv = zzsh.zzi((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 47:
                    iZzv = zzsh.zzr((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 48:
                    iZzv = zzsh.zzt((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzpz.zzz(i4);
                        iZzA8 = zzpz.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 49:
                    iZzo = zzsh.zzj(i4, (List) zztg.zzf(obj, j), zzt(i3));
                    i2 += iZzo;
                    break;
                case 50:
                    zzrp.zza(i4, zztg.zzf(obj, j), zzu(i3));
                    break;
                case 51:
                    if (zzH(obj, i4, i3)) {
                        iZzA = zzpz.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case 52:
                    if (zzH(obj, i4, i3)) {
                        iZzA2 = zzpz.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 53:
                    if (zzH(obj, i4, i3)) {
                        long jZzs = zzs(obj, j);
                        iZzA3 = zzpz.zzA(i4 << 3);
                        iZzB = zzpz.zzB(jZzs);
                        i2 += iZzA3 + iZzB;
                    }
                    break;
                case 54:
                    if (zzH(obj, i4, i3)) {
                        long jZzs2 = zzs(obj, j);
                        iZzA3 = zzpz.zzA(i4 << 3);
                        iZzB = zzpz.zzB(jZzs2);
                        i2 += iZzA3 + iZzB;
                    }
                    break;
                case 55:
                    if (zzH(obj, i4, i3)) {
                        int iZzo2 = zzo(obj, j);
                        iZzA4 = zzpz.zzA(i4 << 3);
                        iZzv = zzpz.zzv(iZzo2);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 56:
                    if (zzH(obj, i4, i3)) {
                        iZzA = zzpz.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case 57:
                    if (zzH(obj, i4, i3)) {
                        iZzA2 = zzpz.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 58:
                    if (zzH(obj, i4, i3)) {
                        iZzA5 = zzpz.zzA(i4 << 3);
                        iZzo = iZzA5 + 1;
                        i2 += iZzo;
                    }
                    break;
                case 59:
                    if (zzH(obj, i4, i3)) {
                        Object objZzf2 = zztg.zzf(obj, j);
                        if (objZzf2 instanceof zzpr) {
                            iZzA6 = zzpz.zzA(i4 << 3);
                            iZzd = ((zzpr) objZzf2).zzd();
                            iZzA7 = zzpz.zzA(iZzd);
                            i = iZzA6 + iZzA7 + iZzd;
                            i2 += i;
                        } else {
                            iZzA4 = zzpz.zzA(i4 << 3);
                            iZzv = zzpz.zzy((String) objZzf2);
                            i = iZzA4 + iZzv;
                            i2 += i;
                        }
                    }
                    break;
                case 60:
                    if (zzH(obj, i4, i3)) {
                        iZzo = zzsh.zzo(i4, zztg.zzf(obj, j), zzt(i3));
                        i2 += iZzo;
                    }
                    break;
                case 61:
                    if (zzH(obj, i4, i3)) {
                        zzpr zzprVar2 = (zzpr) zztg.zzf(obj, j);
                        iZzA6 = zzpz.zzA(i4 << 3);
                        iZzd = zzprVar2.zzd();
                        iZzA7 = zzpz.zzA(iZzd);
                        i = iZzA6 + iZzA7 + iZzd;
                        i2 += i;
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzH(obj, i4, i3)) {
                        int iZzo3 = zzo(obj, j);
                        iZzA4 = zzpz.zzA(i4 << 3);
                        iZzv = zzpz.zzA(iZzo3);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 63:
                    if (zzH(obj, i4, i3)) {
                        int iZzo4 = zzo(obj, j);
                        iZzA4 = zzpz.zzA(i4 << 3);
                        iZzv = zzpz.zzv(iZzo4);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 64:
                    if (zzH(obj, i4, i3)) {
                        iZzA2 = zzpz.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 65:
                    if (zzH(obj, i4, i3)) {
                        iZzA = zzpz.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzH(obj, i4, i3)) {
                        int iZzo5 = zzo(obj, j);
                        iZzA4 = zzpz.zzA(i4 << 3);
                        iZzv = zzpz.zzA((iZzo5 >> 31) ^ (iZzo5 + iZzo5));
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzH(obj, i4, i3)) {
                        long jZzs3 = zzs(obj, j);
                        iZzA4 = zzpz.zzA(i4 << 3);
                        iZzv = zzpz.zzB((jZzs3 >> 63) ^ (jZzs3 + jZzs3));
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 68:
                    if (zzH(obj, i4, i3)) {
                        iZzo = zzpz.zzu(i4, (zzru) zztg.zzf(obj, j), zzt(i3));
                        i2 += iZzo;
                    }
                    break;
            }
        }
        zzsw zzswVar = this.zzk;
        return i2 + zzswVar.zza(zzswVar.zzc(obj));
    }

    private static int zzo(Object obj, long j) {
        return ((Integer) zztg.zzf(obj, j)).intValue();
    }

    private final int zzp(int i) {
        return this.zzc[i + 2];
    }

    private static int zzq(int i) {
        return (i >>> 20) & 255;
    }

    private final int zzr(int i) {
        return this.zzc[i + 1];
    }

    private static long zzs(Object obj, long j) {
        return ((Long) zztg.zzf(obj, j)).longValue();
    }

    private final zzsf zzt(int i) {
        int i2 = i / 3;
        int i3 = i2 + i2;
        zzsf zzsfVar = (zzsf) this.zzd[i3];
        if (zzsfVar != null) {
            return zzsfVar;
        }
        zzsf zzsfVarZzb = zzsc.zza().zzb((Class) this.zzd[i3 + 1]);
        this.zzd[i3] = zzsfVarZzb;
        return zzsfVarZzb;
    }

    private final Object zzu(int i) {
        int i2 = i / 3;
        return this.zzd[i2 + i2];
    }

    private static Field zzv(Class cls, String str) {
        try {
            return cls.getDeclaredField(str);
        } catch (NoSuchFieldException unused) {
            Field[] declaredFields = cls.getDeclaredFields();
            for (Field field : declaredFields) {
                if (str.equals(field.getName())) {
                    return field;
                }
            }
            throw new RuntimeException("Field " + str + " for " + cls.getName() + " not found. Known fields are " + Arrays.toString(declaredFields));
        }
    }

    private final void zzw(Object obj, Object obj2, int i) {
        if (zzD(obj2, i)) {
            long jZzr = zzr(i) & 1048575;
            Unsafe unsafe = zzb;
            Object object = unsafe.getObject(obj2, jZzr);
            if (object == null) {
                throw new IllegalStateException("Source subfield " + this.zzc[i] + " is present but null: " + obj2.toString());
            }
            zzsf zzsfVarZzt = zzt(i);
            if (!zzD(obj, i)) {
                if (zzG(object)) {
                    Object objZzc = zzsfVarZzt.zzc();
                    zzsfVarZzt.zze(objZzc, object);
                    unsafe.putObject(obj, jZzr, objZzc);
                } else {
                    unsafe.putObject(obj, jZzr, object);
                }
                zzy(obj, i);
                return;
            }
            Object object2 = unsafe.getObject(obj, jZzr);
            if (!zzG(object2)) {
                Object objZzc2 = zzsfVarZzt.zzc();
                zzsfVarZzt.zze(objZzc2, object2);
                unsafe.putObject(obj, jZzr, objZzc2);
                object2 = objZzc2;
            }
            zzsfVarZzt.zze(object2, object);
        }
    }

    private final void zzx(Object obj, Object obj2, int i) {
        int i2 = this.zzc[i];
        if (zzH(obj2, i2, i)) {
            long jZzr = zzr(i) & 1048575;
            Unsafe unsafe = zzb;
            Object object = unsafe.getObject(obj2, jZzr);
            if (object == null) {
                throw new IllegalStateException("Source subfield " + this.zzc[i] + " is present but null: " + obj2.toString());
            }
            zzsf zzsfVarZzt = zzt(i);
            if (!zzH(obj, i2, i)) {
                if (zzG(object)) {
                    Object objZzc = zzsfVarZzt.zzc();
                    zzsfVarZzt.zze(objZzc, object);
                    unsafe.putObject(obj, jZzr, objZzc);
                } else {
                    unsafe.putObject(obj, jZzr, object);
                }
                zzz(obj, i2, i);
                return;
            }
            Object object2 = unsafe.getObject(obj, jZzr);
            if (!zzG(object2)) {
                Object objZzc2 = zzsfVarZzt.zzc();
                zzsfVarZzt.zze(objZzc2, object2);
                unsafe.putObject(obj, jZzr, objZzc2);
                object2 = objZzc2;
            }
            zzsfVarZzt.zze(object2, object);
        }
    }

    private final void zzy(Object obj, int i) {
        int iZzp = zzp(i);
        long j = 1048575 & iZzp;
        if (j == 1048575) {
            return;
        }
        zztg.zzq(obj, j, (1 << (iZzp >>> 20)) | zztg.zzc(obj, j));
    }

    private final void zzz(Object obj, int i, int i2) {
        zztg.zzq(obj, zzp(i2) & 1048575, i);
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final int zza(Object obj) {
        return this.zzg ? zzn(obj) : zzm(obj);
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final int zzb(Object obj) {
        int i;
        int iZzc;
        int length = this.zzc.length;
        int i2 = 0;
        for (int i3 = 0; i3 < length; i3 += 3) {
            int iZzr = zzr(i3);
            int i4 = this.zzc[i3];
            long j = 1048575 & iZzr;
            int iHashCode = 37;
            switch (zzq(iZzr)) {
                case 0:
                    i = i2 * 53;
                    iZzc = zzqv.zzc(Double.doubleToLongBits(zztg.zza(obj, j)));
                    i2 = i + iZzc;
                    break;
                case 1:
                    i = i2 * 53;
                    iZzc = Float.floatToIntBits(zztg.zzb(obj, j));
                    i2 = i + iZzc;
                    break;
                case 2:
                    i = i2 * 53;
                    iZzc = zzqv.zzc(zztg.zzd(obj, j));
                    i2 = i + iZzc;
                    break;
                case 3:
                    i = i2 * 53;
                    iZzc = zzqv.zzc(zztg.zzd(obj, j));
                    i2 = i + iZzc;
                    break;
                case 4:
                    i = i2 * 53;
                    iZzc = zztg.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 5:
                    i = i2 * 53;
                    iZzc = zzqv.zzc(zztg.zzd(obj, j));
                    i2 = i + iZzc;
                    break;
                case 6:
                    i = i2 * 53;
                    iZzc = zztg.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 7:
                    i = i2 * 53;
                    iZzc = zzqv.zza(zztg.zzw(obj, j));
                    i2 = i + iZzc;
                    break;
                case 8:
                    i = i2 * 53;
                    iZzc = ((String) zztg.zzf(obj, j)).hashCode();
                    i2 = i + iZzc;
                    break;
                case 9:
                    Object objZzf = zztg.zzf(obj, j);
                    if (objZzf != null) {
                        iHashCode = objZzf.hashCode();
                    }
                    i2 = (i2 * 53) + iHashCode;
                    break;
                case 10:
                    i = i2 * 53;
                    iZzc = zztg.zzf(obj, j).hashCode();
                    i2 = i + iZzc;
                    break;
                case 11:
                    i = i2 * 53;
                    iZzc = zztg.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 12:
                    i = i2 * 53;
                    iZzc = zztg.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 13:
                    i = i2 * 53;
                    iZzc = zztg.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 14:
                    i = i2 * 53;
                    iZzc = zzqv.zzc(zztg.zzd(obj, j));
                    i2 = i + iZzc;
                    break;
                case 15:
                    i = i2 * 53;
                    iZzc = zztg.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 16:
                    i = i2 * 53;
                    iZzc = zzqv.zzc(zztg.zzd(obj, j));
                    i2 = i + iZzc;
                    break;
                case 17:
                    Object objZzf2 = zztg.zzf(obj, j);
                    if (objZzf2 != null) {
                        iHashCode = objZzf2.hashCode();
                    }
                    i2 = (i2 * 53) + iHashCode;
                    break;
                case 18:
                case 19:
                case 20:
                case 21:
                case 22:
                case 23:
                case 24:
                case 25:
                case 26:
                case 27:
                case 28:
                case 29:
                case 30:
                case 31:
                case 32:
                case 33:
                case 34:
                case 35:
                case 36:
                case 37:
                case 38:
                case 39:
                case 40:
                case 41:
                case 42:
                case 43:
                case 44:
                case 45:
                case 46:
                case 47:
                case 48:
                case 49:
                    i = i2 * 53;
                    iZzc = zztg.zzf(obj, j).hashCode();
                    i2 = i + iZzc;
                    break;
                case 50:
                    i = i2 * 53;
                    iZzc = zztg.zzf(obj, j).hashCode();
                    i2 = i + iZzc;
                    break;
                case 51:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzqv.zzc(Double.doubleToLongBits(zzk(obj, j)));
                        i2 = i + iZzc;
                    }
                    break;
                case 52:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = Float.floatToIntBits(zzl(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 53:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzqv.zzc(zzs(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 54:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzqv.zzc(zzs(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 55:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzo(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 56:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzqv.zzc(zzs(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 57:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzo(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 58:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzqv.zza(zzI(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 59:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = ((String) zztg.zzf(obj, j)).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
                case 60:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zztg.zzf(obj, j).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
                case 61:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zztg.zzf(obj, j).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzo(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 63:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzo(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 64:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzo(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 65:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzqv.zzc(zzs(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzo(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzqv.zzc(zzs(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 68:
                    if (zzH(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zztg.zzf(obj, j).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
            }
        }
        int iHashCode2 = (i2 * 53) + this.zzk.zzc(obj).hashCode();
        if (!this.zzf) {
            return iHashCode2;
        }
        this.zzl.zza(obj);
        throw null;
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final Object zzc() {
        return ((zzqm) this.zze).zzx();
    }

    /* JADX WARN: Removed duplicated region for block: B:18:0x004c  */
    @Override // com.google.android.gms.internal.cast.zzsf
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final void zzd(java.lang.Object r8) {
        /*
            r7 = this;
            boolean r0 = zzG(r8)
            if (r0 != 0) goto L7
            return
        L7:
            boolean r0 = r8 instanceof com.google.android.gms.internal.cast.zzqm
            r1 = 0
            if (r0 == 0) goto L1a
            r0 = r8
            com.google.android.gms.internal.cast.zzqm r0 = (com.google.android.gms.internal.cast.zzqm) r0
            r2 = 2147483647(0x7fffffff, float:NaN)
            r0.zzI(r2)
            r0.zza = r1
            r0.zzG()
        L1a:
            int[] r0 = r7.zzc
            int r0 = r0.length
        L1d:
            if (r1 >= r0) goto L62
            int r2 = r7.zzr(r1)
            r3 = 1048575(0xfffff, float:1.469367E-39)
            r3 = r3 & r2
            long r3 = (long) r3
            int r2 = zzq(r2)
            r5 = 9
            if (r2 == r5) goto L4c
            switch(r2) {
                case 17: goto L4c;
                case 18: goto L46;
                case 19: goto L46;
                case 20: goto L46;
                case 21: goto L46;
                case 22: goto L46;
                case 23: goto L46;
                case 24: goto L46;
                case 25: goto L46;
                case 26: goto L46;
                case 27: goto L46;
                case 28: goto L46;
                case 29: goto L46;
                case 30: goto L46;
                case 31: goto L46;
                case 32: goto L46;
                case 33: goto L46;
                case 34: goto L46;
                case 35: goto L46;
                case 36: goto L46;
                case 37: goto L46;
                case 38: goto L46;
                case 39: goto L46;
                case 40: goto L46;
                case 41: goto L46;
                case 42: goto L46;
                case 43: goto L46;
                case 44: goto L46;
                case 45: goto L46;
                case 46: goto L46;
                case 47: goto L46;
                case 48: goto L46;
                case 49: goto L46;
                case 50: goto L34;
                default: goto L33;
            }
        L33:
            goto L5f
        L34:
            sun.misc.Unsafe r2 = com.google.android.gms.internal.cast.zzrx.zzb
            java.lang.Object r5 = r2.getObject(r8, r3)
            if (r5 == 0) goto L5f
            r6 = r5
            com.google.android.gms.internal.cast.zzro r6 = (com.google.android.gms.internal.cast.zzro) r6
            r6.zzb()
            r2.putObject(r8, r3, r5)
            goto L5f
        L46:
            com.google.android.gms.internal.cast.zzri r2 = r7.zzj
            r2.zza(r8, r3)
            goto L5f
        L4c:
            boolean r2 = r7.zzD(r8, r1)
            if (r2 == 0) goto L5f
            com.google.android.gms.internal.cast.zzsf r2 = r7.zzt(r1)
            sun.misc.Unsafe r5 = com.google.android.gms.internal.cast.zzrx.zzb
            java.lang.Object r3 = r5.getObject(r8, r3)
            r2.zzd(r3)
        L5f:
            int r1 = r1 + 3
            goto L1d
        L62:
            com.google.android.gms.internal.cast.zzsw r0 = r7.zzk
            r0.zze(r8)
            boolean r0 = r7.zzf
            if (r0 == 0) goto L70
            com.google.android.gms.internal.cast.zzqc r0 = r7.zzl
            r0.zzb(r8)
        L70:
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.cast.zzrx.zzd(java.lang.Object):void");
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final void zze(Object obj, Object obj2) {
        if (!zzG(obj)) {
            throw new IllegalArgumentException("Mutating immutable message: ".concat(String.valueOf(String.valueOf(obj))));
        }
        obj2.getClass();
        for (int i = 0; i < this.zzc.length; i += 3) {
            int iZzr = zzr(i);
            long j = 1048575 & iZzr;
            int i2 = this.zzc[i];
            switch (zzq(iZzr)) {
                case 0:
                    if (zzD(obj2, i)) {
                        zztg.zzo(obj, j, zztg.zza(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 1:
                    if (zzD(obj2, i)) {
                        zztg.zzp(obj, j, zztg.zzb(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 2:
                    if (zzD(obj2, i)) {
                        zztg.zzr(obj, j, zztg.zzd(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 3:
                    if (zzD(obj2, i)) {
                        zztg.zzr(obj, j, zztg.zzd(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 4:
                    if (zzD(obj2, i)) {
                        zztg.zzq(obj, j, zztg.zzc(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 5:
                    if (zzD(obj2, i)) {
                        zztg.zzr(obj, j, zztg.zzd(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 6:
                    if (zzD(obj2, i)) {
                        zztg.zzq(obj, j, zztg.zzc(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 7:
                    if (zzD(obj2, i)) {
                        zztg.zzm(obj, j, zztg.zzw(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 8:
                    if (zzD(obj2, i)) {
                        zztg.zzs(obj, j, zztg.zzf(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 9:
                    zzw(obj, obj2, i);
                    break;
                case 10:
                    if (zzD(obj2, i)) {
                        zztg.zzs(obj, j, zztg.zzf(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 11:
                    if (zzD(obj2, i)) {
                        zztg.zzq(obj, j, zztg.zzc(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 12:
                    if (zzD(obj2, i)) {
                        zztg.zzq(obj, j, zztg.zzc(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 13:
                    if (zzD(obj2, i)) {
                        zztg.zzq(obj, j, zztg.zzc(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 14:
                    if (zzD(obj2, i)) {
                        zztg.zzr(obj, j, zztg.zzd(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 15:
                    if (zzD(obj2, i)) {
                        zztg.zzq(obj, j, zztg.zzc(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 16:
                    if (zzD(obj2, i)) {
                        zztg.zzr(obj, j, zztg.zzd(obj2, j));
                        zzy(obj, i);
                    }
                    break;
                case 17:
                    zzw(obj, obj2, i);
                    break;
                case 18:
                case 19:
                case 20:
                case 21:
                case 22:
                case 23:
                case 24:
                case 25:
                case 26:
                case 27:
                case 28:
                case 29:
                case 30:
                case 31:
                case 32:
                case 33:
                case 34:
                case 35:
                case 36:
                case 37:
                case 38:
                case 39:
                case 40:
                case 41:
                case 42:
                case 43:
                case 44:
                case 45:
                case 46:
                case 47:
                case 48:
                case 49:
                    this.zzj.zzb(obj, obj2, j);
                    break;
                case 50:
                    zzsh.zzY(this.zzn, obj, obj2, j);
                    break;
                case 51:
                case 52:
                case 53:
                case 54:
                case 55:
                case 56:
                case 57:
                case 58:
                case 59:
                    if (zzH(obj2, i2, i)) {
                        zztg.zzs(obj, j, zztg.zzf(obj2, j));
                        zzz(obj, i2, i);
                    }
                    break;
                case 60:
                    zzx(obj, obj2, i);
                    break;
                case 61:
                case Place.TYPE_MOSQUE /* 62 */:
                case 63:
                case 64:
                case 65:
                case Place.TYPE_MUSEUM /* 66 */:
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzH(obj2, i2, i)) {
                        zztg.zzs(obj, j, zztg.zzf(obj2, j));
                        zzz(obj, i2, i);
                    }
                    break;
                case 68:
                    zzx(obj, obj2, i);
                    break;
            }
        }
        zzsh.zzD(this.zzk, obj, obj2);
        if (this.zzf) {
            zzsh.zzC(this.zzl, obj, obj2);
        }
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final void zzf(Object obj, zztn zztnVar) throws IOException {
        if (!this.zzg) {
            zzA(obj, zztnVar);
            return;
        }
        if (this.zzf) {
            this.zzl.zza(obj);
            throw null;
        }
        int length = this.zzc.length;
        for (int i = 0; i < length; i += 3) {
            int iZzr = zzr(i);
            int i2 = this.zzc[i];
            switch (zzq(iZzr)) {
                case 0:
                    if (zzD(obj, i)) {
                        zztnVar.zzf(i2, zztg.zza(obj, iZzr & 1048575));
                    }
                    break;
                case 1:
                    if (zzD(obj, i)) {
                        zztnVar.zzn(i2, zztg.zzb(obj, iZzr & 1048575));
                    }
                    break;
                case 2:
                    if (zzD(obj, i)) {
                        zztnVar.zzs(i2, zztg.zzd(obj, iZzr & 1048575));
                    }
                    break;
                case 3:
                    if (zzD(obj, i)) {
                        zztnVar.zzH(i2, zztg.zzd(obj, iZzr & 1048575));
                    }
                    break;
                case 4:
                    if (zzD(obj, i)) {
                        zztnVar.zzq(i2, zztg.zzc(obj, iZzr & 1048575));
                    }
                    break;
                case 5:
                    if (zzD(obj, i)) {
                        zztnVar.zzl(i2, zztg.zzd(obj, iZzr & 1048575));
                    }
                    break;
                case 6:
                    if (zzD(obj, i)) {
                        zztnVar.zzj(i2, zztg.zzc(obj, iZzr & 1048575));
                    }
                    break;
                case 7:
                    if (zzD(obj, i)) {
                        zztnVar.zzb(i2, zztg.zzw(obj, iZzr & 1048575));
                    }
                    break;
                case 8:
                    if (zzD(obj, i)) {
                        zzJ(i2, zztg.zzf(obj, iZzr & 1048575), zztnVar);
                    }
                    break;
                case 9:
                    if (zzD(obj, i)) {
                        zztnVar.zzu(i2, zztg.zzf(obj, iZzr & 1048575), zzt(i));
                    }
                    break;
                case 10:
                    if (zzD(obj, i)) {
                        zztnVar.zzd(i2, (zzpr) zztg.zzf(obj, iZzr & 1048575));
                    }
                    break;
                case 11:
                    if (zzD(obj, i)) {
                        zztnVar.zzF(i2, zztg.zzc(obj, iZzr & 1048575));
                    }
                    break;
                case 12:
                    if (zzD(obj, i)) {
                        zztnVar.zzh(i2, zztg.zzc(obj, iZzr & 1048575));
                    }
                    break;
                case 13:
                    if (zzD(obj, i)) {
                        zztnVar.zzv(i2, zztg.zzc(obj, iZzr & 1048575));
                    }
                    break;
                case 14:
                    if (zzD(obj, i)) {
                        zztnVar.zzx(i2, zztg.zzd(obj, iZzr & 1048575));
                    }
                    break;
                case 15:
                    if (zzD(obj, i)) {
                        zztnVar.zzz(i2, zztg.zzc(obj, iZzr & 1048575));
                    }
                    break;
                case 16:
                    if (zzD(obj, i)) {
                        zztnVar.zzB(i2, zztg.zzd(obj, iZzr & 1048575));
                    }
                    break;
                case 17:
                    if (zzD(obj, i)) {
                        zztnVar.zzp(i2, zztg.zzf(obj, iZzr & 1048575), zzt(i));
                    }
                    break;
                case 18:
                    zzsh.zzH(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 19:
                    zzsh.zzL(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 20:
                    zzsh.zzO(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 21:
                    zzsh.zzW(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 22:
                    zzsh.zzN(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 23:
                    zzsh.zzK(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 24:
                    zzsh.zzJ(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 25:
                    zzsh.zzF(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 26:
                    zzsh.zzU(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar);
                    break;
                case 27:
                    zzsh.zzP(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, zzt(i));
                    break;
                case 28:
                    zzsh.zzG(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar);
                    break;
                case 29:
                    zzsh.zzV(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 30:
                    zzsh.zzI(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 31:
                    zzsh.zzQ(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 32:
                    zzsh.zzR(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 33:
                    zzsh.zzS(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 34:
                    zzsh.zzT(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, false);
                    break;
                case 35:
                    zzsh.zzH(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 36:
                    zzsh.zzL(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 37:
                    zzsh.zzO(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 38:
                    zzsh.zzW(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 39:
                    zzsh.zzN(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 40:
                    zzsh.zzK(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 41:
                    zzsh.zzJ(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 42:
                    zzsh.zzF(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 43:
                    zzsh.zzV(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 44:
                    zzsh.zzI(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 45:
                    zzsh.zzQ(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 46:
                    zzsh.zzR(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 47:
                    zzsh.zzS(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 48:
                    zzsh.zzT(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, true);
                    break;
                case 49:
                    zzsh.zzM(i2, (List) zztg.zzf(obj, iZzr & 1048575), zztnVar, zzt(i));
                    break;
                case 50:
                    zzB(zztnVar, i2, zztg.zzf(obj, iZzr & 1048575), i);
                    break;
                case 51:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzf(i2, zzk(obj, iZzr & 1048575));
                    }
                    break;
                case 52:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzn(i2, zzl(obj, iZzr & 1048575));
                    }
                    break;
                case 53:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzs(i2, zzs(obj, iZzr & 1048575));
                    }
                    break;
                case 54:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzH(i2, zzs(obj, iZzr & 1048575));
                    }
                    break;
                case 55:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzq(i2, zzo(obj, iZzr & 1048575));
                    }
                    break;
                case 56:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzl(i2, zzs(obj, iZzr & 1048575));
                    }
                    break;
                case 57:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzj(i2, zzo(obj, iZzr & 1048575));
                    }
                    break;
                case 58:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzb(i2, zzI(obj, iZzr & 1048575));
                    }
                    break;
                case 59:
                    if (zzH(obj, i2, i)) {
                        zzJ(i2, zztg.zzf(obj, iZzr & 1048575), zztnVar);
                    }
                    break;
                case 60:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzu(i2, zztg.zzf(obj, iZzr & 1048575), zzt(i));
                    }
                    break;
                case 61:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzd(i2, (zzpr) zztg.zzf(obj, iZzr & 1048575));
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzF(i2, zzo(obj, iZzr & 1048575));
                    }
                    break;
                case 63:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzh(i2, zzo(obj, iZzr & 1048575));
                    }
                    break;
                case 64:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzv(i2, zzo(obj, iZzr & 1048575));
                    }
                    break;
                case 65:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzx(i2, zzs(obj, iZzr & 1048575));
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzz(i2, zzo(obj, iZzr & 1048575));
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzB(i2, zzs(obj, iZzr & 1048575));
                    }
                    break;
                case 68:
                    if (zzH(obj, i2, i)) {
                        zztnVar.zzp(i2, zztg.zzf(obj, iZzr & 1048575), zzt(i));
                    }
                    break;
            }
        }
        zzsw zzswVar = this.zzk;
        zzswVar.zzg(zzswVar.zzc(obj), zztnVar);
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final boolean zzg(Object obj, Object obj2) {
        boolean zZzX;
        int length = this.zzc.length;
        for (int i = 0; i < length; i += 3) {
            int iZzr = zzr(i);
            long j = iZzr & 1048575;
            switch (zzq(iZzr)) {
                case 0:
                    if (!zzC(obj, obj2, i) || Double.doubleToLongBits(zztg.zza(obj, j)) != Double.doubleToLongBits(zztg.zza(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 1:
                    if (!zzC(obj, obj2, i) || Float.floatToIntBits(zztg.zzb(obj, j)) != Float.floatToIntBits(zztg.zzb(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 2:
                    if (!zzC(obj, obj2, i) || zztg.zzd(obj, j) != zztg.zzd(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 3:
                    if (!zzC(obj, obj2, i) || zztg.zzd(obj, j) != zztg.zzd(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 4:
                    if (!zzC(obj, obj2, i) || zztg.zzc(obj, j) != zztg.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 5:
                    if (!zzC(obj, obj2, i) || zztg.zzd(obj, j) != zztg.zzd(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 6:
                    if (!zzC(obj, obj2, i) || zztg.zzc(obj, j) != zztg.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 7:
                    if (!zzC(obj, obj2, i) || zztg.zzw(obj, j) != zztg.zzw(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 8:
                    if (!zzC(obj, obj2, i) || !zzsh.zzX(zztg.zzf(obj, j), zztg.zzf(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 9:
                    if (!zzC(obj, obj2, i) || !zzsh.zzX(zztg.zzf(obj, j), zztg.zzf(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 10:
                    if (!zzC(obj, obj2, i) || !zzsh.zzX(zztg.zzf(obj, j), zztg.zzf(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 11:
                    if (!zzC(obj, obj2, i) || zztg.zzc(obj, j) != zztg.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 12:
                    if (!zzC(obj, obj2, i) || zztg.zzc(obj, j) != zztg.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 13:
                    if (!zzC(obj, obj2, i) || zztg.zzc(obj, j) != zztg.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 14:
                    if (!zzC(obj, obj2, i) || zztg.zzd(obj, j) != zztg.zzd(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 15:
                    if (!zzC(obj, obj2, i) || zztg.zzc(obj, j) != zztg.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 16:
                    if (!zzC(obj, obj2, i) || zztg.zzd(obj, j) != zztg.zzd(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 17:
                    if (!zzC(obj, obj2, i) || !zzsh.zzX(zztg.zzf(obj, j), zztg.zzf(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 18:
                case 19:
                case 20:
                case 21:
                case 22:
                case 23:
                case 24:
                case 25:
                case 26:
                case 27:
                case 28:
                case 29:
                case 30:
                case 31:
                case 32:
                case 33:
                case 34:
                case 35:
                case 36:
                case 37:
                case 38:
                case 39:
                case 40:
                case 41:
                case 42:
                case 43:
                case 44:
                case 45:
                case 46:
                case 47:
                case 48:
                case 49:
                    zZzX = zzsh.zzX(zztg.zzf(obj, j), zztg.zzf(obj2, j));
                    break;
                case 50:
                    zZzX = zzsh.zzX(zztg.zzf(obj, j), zztg.zzf(obj2, j));
                    break;
                case 51:
                case 52:
                case 53:
                case 54:
                case 55:
                case 56:
                case 57:
                case 58:
                case 59:
                case 60:
                case 61:
                case Place.TYPE_MOSQUE /* 62 */:
                case 63:
                case 64:
                case 65:
                case Place.TYPE_MUSEUM /* 66 */:
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                case 68:
                    long jZzp = zzp(i) & 1048575;
                    if (zztg.zzc(obj, jZzp) != zztg.zzc(obj2, jZzp) || !zzsh.zzX(zztg.zzf(obj, j), zztg.zzf(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                default:
                    break;
            }
            if (!zZzX) {
                return false;
            }
        }
        if (!this.zzk.zzc(obj).equals(this.zzk.zzc(obj2))) {
            return false;
        }
        if (!this.zzf) {
            return true;
        }
        this.zzl.zza(obj);
        this.zzl.zza(obj2);
        throw null;
    }

    /* JADX WARN: Removed duplicated region for block: B:42:0x00a0  */
    @Override // com.google.android.gms.internal.cast.zzsf
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final boolean zzh(java.lang.Object r19) {
        /*
            Method dump skipped, instruction units count: 246
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.cast.zzrx.zzh(java.lang.Object):boolean");
    }
}
