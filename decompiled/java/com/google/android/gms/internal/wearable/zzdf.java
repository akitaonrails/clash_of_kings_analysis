package com.google.android.gms.internal.wearable;

import com.google.android.gms.drive.DriveFile;
import com.google.android.gms.location.places.Place;
import java.io.IOException;
import java.lang.reflect.Field;
import java.util.Arrays;
import java.util.List;
import sun.misc.Unsafe;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdf<T> implements zzdn<T> {
    private static final int[] zza = new int[0];
    private static final Unsafe zzb = zzeo.zzg();
    private final int[] zzc;
    private final Object[] zzd;
    private final int zze;
    private final int zzf;
    private final zzdc zzg;
    private final boolean zzh;
    private final boolean zzi;
    private final int[] zzj;
    private final int zzk;
    private final int zzl;
    private final zzcq zzm;
    private final zzee zzn;
    private final zzbk zzo;
    private final zzdh zzp;
    private final zzcx zzq;

    private zzdf(int[] iArr, Object[] objArr, int i, int i2, zzdc zzdcVar, boolean z, boolean z2, int[] iArr2, int i3, int i4, zzdh zzdhVar, zzcq zzcqVar, zzee zzeeVar, zzbk zzbkVar, zzcx zzcxVar, byte[] bArr) {
        this.zzc = iArr;
        this.zzd = objArr;
        this.zze = i;
        this.zzf = i2;
        this.zzi = z;
        boolean z3 = false;
        if (zzbkVar != null && zzbkVar.zzc(zzdcVar)) {
            z3 = true;
        }
        this.zzh = z3;
        this.zzj = iArr2;
        this.zzk = i3;
        this.zzl = i4;
        this.zzp = zzdhVar;
        this.zzm = zzcqVar;
        this.zzn = zzeeVar;
        this.zzo = zzbkVar;
        this.zzg = zzdcVar;
        this.zzq = zzcxVar;
    }

    private static int zzA(int i) {
        return (i >>> 20) & 255;
    }

    private final int zzB(int i) {
        return this.zzc[i + 1];
    }

    private static long zzC(Object obj, long j) {
        return ((Long) zzeo.zzf(obj, j)).longValue();
    }

    private final zzbz zzD(int i) {
        int i2 = i / 3;
        return (zzbz) this.zzd[i2 + i2 + 1];
    }

    private final zzdn zzE(int i) {
        int i2 = i / 3;
        int i3 = i2 + i2;
        zzdn zzdnVar = (zzdn) this.zzd[i3];
        if (zzdnVar != null) {
            return zzdnVar;
        }
        zzdn zzdnVarZzb = zzdk.zza().zzb((Class) this.zzd[i3 + 1]);
        this.zzd[i3] = zzdnVarZzb;
        return zzdnVarZzb;
    }

    private final Object zzF(int i) {
        int i2 = i / 3;
        return this.zzd[i2 + i2];
    }

    private static Field zzG(Class cls, String str) {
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

    private final void zzH(Object obj, Object obj2, int i) {
        long jZzB = zzB(i) & 1048575;
        if (zzO(obj2, i)) {
            Object objZzf = zzeo.zzf(obj, jZzB);
            Object objZzf2 = zzeo.zzf(obj2, jZzB);
            if (objZzf != null && objZzf2 != null) {
                zzeo.zzs(obj, jZzB, zzcd.zzg(objZzf, objZzf2));
                zzJ(obj, i);
            } else if (objZzf2 != null) {
                zzeo.zzs(obj, jZzB, objZzf2);
                zzJ(obj, i);
            }
        }
    }

    private final void zzI(Object obj, Object obj2, int i) {
        int iZzB = zzB(i);
        int i2 = this.zzc[i];
        long j = iZzB & 1048575;
        if (zzR(obj2, i2, i)) {
            Object objZzf = zzR(obj, i2, i) ? zzeo.zzf(obj, j) : null;
            Object objZzf2 = zzeo.zzf(obj2, j);
            if (objZzf != null && objZzf2 != null) {
                zzeo.zzs(obj, j, zzcd.zzg(objZzf, objZzf2));
                zzK(obj, i2, i);
            } else if (objZzf2 != null) {
                zzeo.zzs(obj, j, objZzf2);
                zzK(obj, i2, i);
            }
        }
    }

    private final void zzJ(Object obj, int i) {
        int iZzy = zzy(i);
        long j = 1048575 & iZzy;
        if (j == 1048575) {
            return;
        }
        zzeo.zzq(obj, j, (1 << (iZzy >>> 20)) | zzeo.zzc(obj, j));
    }

    private final void zzK(Object obj, int i, int i2) {
        zzeo.zzq(obj, zzy(i2) & 1048575, i);
    }

    private final void zzL(Object obj, zzew zzewVar) throws IOException {
        int i;
        if (this.zzh) {
            this.zzo.zza(obj);
            throw null;
        }
        int length = this.zzc.length;
        Unsafe unsafe = zzb;
        int i2 = 1048575;
        int i3 = 0;
        int i4 = 0;
        int i5 = 1048575;
        while (i3 < length) {
            int iZzB = zzB(i3);
            int[] iArr = this.zzc;
            int i6 = iArr[i3];
            int iZzA = zzA(iZzB);
            if (iZzA <= 17) {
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
            long j = iZzB & i2;
            switch (iZzA) {
                case 0:
                    if ((i4 & i) != 0) {
                        zzewVar.zzf(i6, zzeo.zza(obj, j));
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 1:
                    if ((i4 & i) != 0) {
                        zzewVar.zzo(i6, zzeo.zzb(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 2:
                    if ((i4 & i) != 0) {
                        zzewVar.zzt(i6, unsafe.getLong(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 3:
                    if ((i4 & i) != 0) {
                        zzewVar.zzJ(i6, unsafe.getLong(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 4:
                    if ((i4 & i) != 0) {
                        zzewVar.zzr(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 5:
                    if ((i4 & i) != 0) {
                        zzewVar.zzm(i6, unsafe.getLong(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 6:
                    if ((i4 & i) != 0) {
                        zzewVar.zzk(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 7:
                    if ((i4 & i) != 0) {
                        zzewVar.zzb(i6, zzeo.zzw(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 8:
                    if ((i4 & i) != 0) {
                        zzT(i6, unsafe.getObject(obj, j), zzewVar);
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 9:
                    if ((i4 & i) != 0) {
                        zzewVar.zzv(i6, unsafe.getObject(obj, j), zzE(i3));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 10:
                    if ((i4 & i) != 0) {
                        zzewVar.zzd(i6, (zzaw) unsafe.getObject(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 11:
                    if ((i4 & i) != 0) {
                        zzewVar.zzH(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 12:
                    if ((i4 & i) != 0) {
                        zzewVar.zzi(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 13:
                    if ((i4 & i) != 0) {
                        zzewVar.zzw(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 14:
                    if ((i4 & i) != 0) {
                        zzewVar.zzy(i6, unsafe.getLong(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 15:
                    if ((i4 & i) != 0) {
                        zzewVar.zzA(i6, unsafe.getInt(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 16:
                    if ((i4 & i) != 0) {
                        zzewVar.zzC(i6, unsafe.getLong(obj, j));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 17:
                    if ((i4 & i) != 0) {
                        zzewVar.zzq(i6, unsafe.getObject(obj, j), zzE(i3));
                    } else {
                        continue;
                    }
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 18:
                    zzdp.zzJ(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 19:
                    zzdp.zzN(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 20:
                    zzdp.zzQ(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 21:
                    zzdp.zzY(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 22:
                    zzdp.zzP(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 23:
                    zzdp.zzM(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 24:
                    zzdp.zzL(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 25:
                    zzdp.zzH(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    continue;
                    i3 += 3;
                    i2 = 1048575;
                    break;
                case 26:
                    zzdp.zzW(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar);
                    break;
                case 27:
                    zzdp.zzR(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, zzE(i3));
                    break;
                case 28:
                    zzdp.zzI(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar);
                    break;
                case 29:
                    zzdp.zzX(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    break;
                case 30:
                    zzdp.zzK(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    break;
                case 31:
                    zzdp.zzS(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    break;
                case 32:
                    zzdp.zzT(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    break;
                case 33:
                    zzdp.zzU(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    break;
                case 34:
                    zzdp.zzV(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, false);
                    break;
                case 35:
                    zzdp.zzJ(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 36:
                    zzdp.zzN(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 37:
                    zzdp.zzQ(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 38:
                    zzdp.zzY(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 39:
                    zzdp.zzP(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 40:
                    zzdp.zzM(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 41:
                    zzdp.zzL(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 42:
                    zzdp.zzH(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 43:
                    zzdp.zzX(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 44:
                    zzdp.zzK(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 45:
                    zzdp.zzS(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 46:
                    zzdp.zzT(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 47:
                    zzdp.zzU(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 48:
                    zzdp.zzV(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, true);
                    break;
                case 49:
                    zzdp.zzO(this.zzc[i3], (List) unsafe.getObject(obj, j), zzewVar, zzE(i3));
                    break;
                case 50:
                    zzM(zzewVar, i6, unsafe.getObject(obj, j), i3);
                    break;
                case 51:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzf(i6, zzn(obj, j));
                    }
                    break;
                case 52:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzo(i6, zzo(obj, j));
                    }
                    break;
                case 53:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzt(i6, zzC(obj, j));
                    }
                    break;
                case 54:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzJ(i6, zzC(obj, j));
                    }
                    break;
                case 55:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzr(i6, zzr(obj, j));
                    }
                    break;
                case 56:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzm(i6, zzC(obj, j));
                    }
                    break;
                case 57:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzk(i6, zzr(obj, j));
                    }
                    break;
                case 58:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzb(i6, zzS(obj, j));
                    }
                    break;
                case 59:
                    if (zzR(obj, i6, i3)) {
                        zzT(i6, unsafe.getObject(obj, j), zzewVar);
                    }
                    break;
                case 60:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzv(i6, unsafe.getObject(obj, j), zzE(i3));
                    }
                    break;
                case 61:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzd(i6, (zzaw) unsafe.getObject(obj, j));
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzH(i6, zzr(obj, j));
                    }
                    break;
                case 63:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzi(i6, zzr(obj, j));
                    }
                    break;
                case 64:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzw(i6, zzr(obj, j));
                    }
                    break;
                case 65:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzy(i6, zzC(obj, j));
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzA(i6, zzr(obj, j));
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzC(i6, zzC(obj, j));
                    }
                    break;
                case 68:
                    if (zzR(obj, i6, i3)) {
                        zzewVar.zzq(i6, unsafe.getObject(obj, j), zzE(i3));
                    }
                    break;
            }
            i3 += 3;
            i2 = 1048575;
        }
        zzee zzeeVar = this.zzn;
        zzeeVar.zzi(zzeeVar.zzc(obj), zzewVar);
    }

    private final void zzM(zzew zzewVar, int i, Object obj, int i2) throws IOException {
        if (obj == null) {
            return;
        }
        throw null;
    }

    private final boolean zzN(Object obj, Object obj2, int i) {
        return zzO(obj, i) == zzO(obj2, i);
    }

    private final boolean zzO(Object obj, int i) {
        int iZzy = zzy(i);
        long j = iZzy & 1048575;
        if (j != 1048575) {
            return (zzeo.zzc(obj, j) & (1 << (iZzy >>> 20))) != 0;
        }
        int iZzB = zzB(i);
        long j2 = iZzB & 1048575;
        switch (zzA(iZzB)) {
            case 0:
                return Double.doubleToRawLongBits(zzeo.zza(obj, j2)) != 0;
            case 1:
                return Float.floatToRawIntBits(zzeo.zzb(obj, j2)) != 0;
            case 2:
                return zzeo.zzd(obj, j2) != 0;
            case 3:
                return zzeo.zzd(obj, j2) != 0;
            case 4:
                return zzeo.zzc(obj, j2) != 0;
            case 5:
                return zzeo.zzd(obj, j2) != 0;
            case 6:
                return zzeo.zzc(obj, j2) != 0;
            case 7:
                return zzeo.zzw(obj, j2);
            case 8:
                Object objZzf = zzeo.zzf(obj, j2);
                if (objZzf instanceof String) {
                    return !((String) objZzf).isEmpty();
                }
                if (objZzf instanceof zzaw) {
                    return !zzaw.zzb.equals(objZzf);
                }
                throw new IllegalArgumentException();
            case 9:
                return zzeo.zzf(obj, j2) != null;
            case 10:
                return !zzaw.zzb.equals(zzeo.zzf(obj, j2));
            case 11:
                return zzeo.zzc(obj, j2) != 0;
            case 12:
                return zzeo.zzc(obj, j2) != 0;
            case 13:
                return zzeo.zzc(obj, j2) != 0;
            case 14:
                return zzeo.zzd(obj, j2) != 0;
            case 15:
                return zzeo.zzc(obj, j2) != 0;
            case 16:
                return zzeo.zzd(obj, j2) != 0;
            case 17:
                return zzeo.zzf(obj, j2) != null;
            default:
                throw new IllegalArgumentException();
        }
    }

    private final boolean zzP(Object obj, int i, int i2, int i3, int i4) {
        return i2 == 1048575 ? zzO(obj, i) : (i3 & i4) != 0;
    }

    private static boolean zzQ(Object obj, int i, zzdn zzdnVar) {
        return zzdnVar.zzk(zzeo.zzf(obj, i & 1048575));
    }

    private final boolean zzR(Object obj, int i, int i2) {
        return zzeo.zzc(obj, (long) (zzy(i2) & 1048575)) == i;
    }

    private static boolean zzS(Object obj, long j) {
        return ((Boolean) zzeo.zzf(obj, j)).booleanValue();
    }

    private static final void zzT(int i, Object obj, zzew zzewVar) throws IOException {
        if (obj instanceof String) {
            zzewVar.zzF(i, (String) obj);
        } else {
            zzewVar.zzd(i, (zzaw) obj);
        }
    }

    static zzef zzd(Object obj) {
        zzbv zzbvVar = (zzbv) obj;
        zzef zzefVar = zzbvVar.zzc;
        if (zzefVar != zzef.zzc()) {
            return zzefVar;
        }
        zzef zzefVarZze = zzef.zze();
        zzbvVar.zzc = zzefVarZze;
        return zzefVarZze;
    }

    static zzdf zzl(Class cls, zzcz zzczVar, zzdh zzdhVar, zzcq zzcqVar, zzee zzeeVar, zzbk zzbkVar, zzcx zzcxVar) {
        if (zzczVar instanceof zzdm) {
            return zzm((zzdm) zzczVar, zzdhVar, zzcqVar, zzeeVar, zzbkVar, zzcxVar);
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
    static com.google.android.gms.internal.wearable.zzdf zzm(com.google.android.gms.internal.wearable.zzdm r34, com.google.android.gms.internal.wearable.zzdh r35, com.google.android.gms.internal.wearable.zzcq r36, com.google.android.gms.internal.wearable.zzee r37, com.google.android.gms.internal.wearable.zzbk r38, com.google.android.gms.internal.wearable.zzcx r39) {
        /*
            Method dump skipped, instruction units count: 1021
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.wearable.zzdf.zzm(com.google.android.gms.internal.wearable.zzdm, com.google.android.gms.internal.wearable.zzdh, com.google.android.gms.internal.wearable.zzcq, com.google.android.gms.internal.wearable.zzee, com.google.android.gms.internal.wearable.zzbk, com.google.android.gms.internal.wearable.zzcx):com.google.android.gms.internal.wearable.zzdf");
    }

    private static double zzn(Object obj, long j) {
        return ((Double) zzeo.zzf(obj, j)).doubleValue();
    }

    private static float zzo(Object obj, long j) {
        return ((Float) zzeo.zzf(obj, j)).floatValue();
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    private final int zzp(Object obj) {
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
            int iZzB3 = zzB(i5);
            int[] iArr = this.zzc;
            int i8 = iArr[i5];
            int iZzA16 = zzA(iZzB3);
            if (iZzA16 <= 17) {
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
            long j = iZzB3 & i4;
            switch (iZzA16) {
                case 0:
                    if ((i6 & i) != 0) {
                        iZzA = zzbe.zzA(i8 << 3);
                        iZzA5 = iZzA + 8;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 1:
                    if ((i6 & i) != 0) {
                        iZzA2 = zzbe.zzA(i8 << 3);
                        iZzA5 = iZzA2 + 4;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 2:
                    if ((i6 & i) != 0) {
                        long j2 = unsafe.getLong(obj, j);
                        iZzA3 = zzbe.zzA(i8 << 3);
                        iZzB = zzbe.zzB(j2);
                        iZzA15 += iZzA3 + iZzB;
                    }
                    break;
                case 3:
                    if ((i6 & i) != 0) {
                        long j3 = unsafe.getLong(obj, j);
                        iZzA3 = zzbe.zzA(i8 << 3);
                        iZzB = zzbe.zzB(j3);
                        iZzA15 += iZzA3 + iZzB;
                    }
                    break;
                case 4:
                    if ((i6 & i) != 0) {
                        int i11 = unsafe.getInt(obj, j);
                        iZzA4 = zzbe.zzA(i8 << 3);
                        iZzv = zzbe.zzv(i11);
                        i2 = iZzA4 + iZzv;
                        iZzA15 += i2;
                    }
                    break;
                case 5:
                    if ((i6 & i) != 0) {
                        iZzA = zzbe.zzA(i8 << 3);
                        iZzA5 = iZzA + 8;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 6:
                    if ((i6 & i) != 0) {
                        iZzA2 = zzbe.zzA(i8 << 3);
                        iZzA5 = iZzA2 + 4;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 7:
                    if ((i6 & i) != 0) {
                        iZzA5 = zzbe.zzA(i8 << 3) + 1;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 8:
                    if ((i6 & i) != 0) {
                        Object object = unsafe.getObject(obj, j);
                        if (!(object instanceof zzaw)) {
                            iZzA4 = zzbe.zzA(i8 << 3);
                            iZzv = zzbe.zzy((String) object);
                            i2 = iZzA4 + iZzv;
                            iZzA15 += i2;
                        } else {
                            iZzA6 = zzbe.zzA(i8 << 3);
                            iZzd = ((zzaw) object).zzd();
                            iZzA7 = zzbe.zzA(iZzd);
                            i2 = iZzA6 + iZzA7 + iZzd;
                            iZzA15 += i2;
                        }
                    }
                    break;
                case 9:
                    if ((i6 & i) != 0) {
                        iZzA5 = zzdp.zzo(i8, unsafe.getObject(obj, j), zzE(i5));
                        iZzA15 += iZzA5;
                    }
                    break;
                case 10:
                    if ((i6 & i) != 0) {
                        zzaw zzawVar = (zzaw) unsafe.getObject(obj, j);
                        iZzA6 = zzbe.zzA(i8 << 3);
                        iZzd = zzawVar.zzd();
                        iZzA7 = zzbe.zzA(iZzd);
                        i2 = iZzA6 + iZzA7 + iZzd;
                        iZzA15 += i2;
                    }
                    break;
                case 11:
                    if ((i6 & i) != 0) {
                        int i12 = unsafe.getInt(obj, j);
                        iZzA4 = zzbe.zzA(i8 << 3);
                        iZzv = zzbe.zzA(i12);
                        i2 = iZzA4 + iZzv;
                        iZzA15 += i2;
                    }
                    break;
                case 12:
                    if ((i6 & i) != 0) {
                        int i13 = unsafe.getInt(obj, j);
                        iZzA4 = zzbe.zzA(i8 << 3);
                        iZzv = zzbe.zzv(i13);
                        i2 = iZzA4 + iZzv;
                        iZzA15 += i2;
                    }
                    break;
                case 13:
                    if ((i6 & i) != 0) {
                        iZzA2 = zzbe.zzA(i8 << 3);
                        iZzA5 = iZzA2 + 4;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 14:
                    if ((i6 & i) != 0) {
                        iZzA = zzbe.zzA(i8 << 3);
                        iZzA5 = iZzA + 8;
                        iZzA15 += iZzA5;
                    }
                    break;
                case 15:
                    if ((i6 & i) != 0) {
                        int i14 = unsafe.getInt(obj, j);
                        iZzA4 = zzbe.zzA(i8 << 3);
                        iZzv = zzbe.zzA((i14 >> 31) ^ (i14 + i14));
                        i2 = iZzA4 + iZzv;
                        iZzA15 += i2;
                    }
                    break;
                case 16:
                    if ((i & i6) != 0) {
                        long j4 = unsafe.getLong(obj, j);
                        iZzA15 += zzbe.zzA(i8 << 3) + zzbe.zzB((j4 >> 63) ^ (j4 + j4));
                    }
                    break;
                case 17:
                    if ((i6 & i) != 0) {
                        iZzA5 = zzbe.zzu(i8, (zzdc) unsafe.getObject(obj, j), zzE(i5));
                        iZzA15 += iZzA5;
                    }
                    break;
                case 18:
                    iZzA5 = zzdp.zzh(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 19:
                    iZzA5 = zzdp.zzf(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 20:
                    iZzA5 = zzdp.zzm(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 21:
                    iZzA5 = zzdp.zzx(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 22:
                    iZzA5 = zzdp.zzk(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 23:
                    iZzA5 = zzdp.zzh(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 24:
                    iZzA5 = zzdp.zzf(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 25:
                    iZzA5 = zzdp.zza(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzA5;
                    break;
                case 26:
                    iZzu = zzdp.zzu(i8, (List) unsafe.getObject(obj, j));
                    iZzA15 += iZzu;
                    break;
                case 27:
                    iZzu = zzdp.zzp(i8, (List) unsafe.getObject(obj, j), zzE(i5));
                    iZzA15 += iZzu;
                    break;
                case 28:
                    iZzu = zzdp.zzc(i8, (List) unsafe.getObject(obj, j));
                    iZzA15 += iZzu;
                    break;
                case 29:
                    iZzu = zzdp.zzv(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 30:
                    iZzu = zzdp.zzd(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 31:
                    iZzu = zzdp.zzf(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 32:
                    iZzu = zzdp.zzh(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 33:
                    iZzu = zzdp.zzq(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 34:
                    iZzu = zzdp.zzs(i8, (List) unsafe.getObject(obj, j), false);
                    iZzA15 += iZzu;
                    break;
                case 35:
                    iZzi = zzdp.zzi((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 36:
                    iZzi = zzdp.zzg((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 37:
                    iZzi = zzdp.zzn((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 38:
                    iZzi = zzdp.zzy((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 39:
                    iZzi = zzdp.zzl((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 40:
                    iZzi = zzdp.zzi((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 41:
                    iZzi = zzdp.zzg((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 42:
                    iZzi = zzdp.zzb((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 43:
                    iZzi = zzdp.zzw((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 44:
                    iZzi = zzdp.zze((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 45:
                    iZzi = zzdp.zzg((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 46:
                    iZzi = zzdp.zzi((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 47:
                    iZzi = zzdp.zzr((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 48:
                    iZzi = zzdp.zzt((List) unsafe.getObject(obj, j));
                    if (iZzi > 0) {
                        iZzz = zzbe.zzz(i8);
                        iZzA8 = zzbe.zzA(iZzi);
                        iZzA9 = iZzz + iZzA8;
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 49:
                    iZzu = zzdp.zzj(i8, (List) unsafe.getObject(obj, j), zzE(i5));
                    iZzA15 += iZzu;
                    break;
                case 50:
                    zzcx.zza(i8, unsafe.getObject(obj, j), zzF(i5));
                    break;
                case 51:
                    if (zzR(obj, i8, i5)) {
                        iZzA10 = zzbe.zzA(i8 << 3);
                        iZzu = iZzA10 + 8;
                        iZzA15 += iZzu;
                    }
                    break;
                case 52:
                    if (zzR(obj, i8, i5)) {
                        iZzA11 = zzbe.zzA(i8 << 3);
                        iZzu = iZzA11 + 4;
                        iZzA15 += iZzu;
                    }
                    break;
                case 53:
                    if (zzR(obj, i8, i5)) {
                        long jZzC = zzC(obj, j);
                        iZzA12 = zzbe.zzA(i8 << 3);
                        iZzB2 = zzbe.zzB(jZzC);
                        iZzA15 += iZzA12 + iZzB2;
                    }
                    break;
                case 54:
                    if (zzR(obj, i8, i5)) {
                        long jZzC2 = zzC(obj, j);
                        iZzA12 = zzbe.zzA(i8 << 3);
                        iZzB2 = zzbe.zzB(jZzC2);
                        iZzA15 += iZzA12 + iZzB2;
                    }
                    break;
                case 55:
                    if (zzR(obj, i8, i5)) {
                        int iZzr = zzr(obj, j);
                        iZzA9 = zzbe.zzA(i8 << 3);
                        iZzi = zzbe.zzv(iZzr);
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 56:
                    if (zzR(obj, i8, i5)) {
                        iZzA10 = zzbe.zzA(i8 << 3);
                        iZzu = iZzA10 + 8;
                        iZzA15 += iZzu;
                    }
                    break;
                case 57:
                    if (zzR(obj, i8, i5)) {
                        iZzA11 = zzbe.zzA(i8 << 3);
                        iZzu = iZzA11 + 4;
                        iZzA15 += iZzu;
                    }
                    break;
                case 58:
                    if (zzR(obj, i8, i5)) {
                        iZzu = zzbe.zzA(i8 << 3) + 1;
                        iZzA15 += iZzu;
                    }
                    break;
                case 59:
                    if (zzR(obj, i8, i5)) {
                        Object object2 = unsafe.getObject(obj, j);
                        if (object2 instanceof zzaw) {
                            iZzA13 = zzbe.zzA(i8 << 3);
                            iZzd2 = ((zzaw) object2).zzd();
                            iZzA14 = zzbe.zzA(iZzd2);
                            i3 = iZzA13 + iZzA14 + iZzd2;
                            iZzA15 += i3;
                        } else {
                            iZzA9 = zzbe.zzA(i8 << 3);
                            iZzi = zzbe.zzy((String) object2);
                            i3 = iZzA9 + iZzi;
                            iZzA15 += i3;
                        }
                    }
                    break;
                case 60:
                    if (zzR(obj, i8, i5)) {
                        iZzu = zzdp.zzo(i8, unsafe.getObject(obj, j), zzE(i5));
                        iZzA15 += iZzu;
                    }
                    break;
                case 61:
                    if (zzR(obj, i8, i5)) {
                        zzaw zzawVar2 = (zzaw) unsafe.getObject(obj, j);
                        iZzA13 = zzbe.zzA(i8 << 3);
                        iZzd2 = zzawVar2.zzd();
                        iZzA14 = zzbe.zzA(iZzd2);
                        i3 = iZzA13 + iZzA14 + iZzd2;
                        iZzA15 += i3;
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzR(obj, i8, i5)) {
                        int iZzr2 = zzr(obj, j);
                        iZzA9 = zzbe.zzA(i8 << 3);
                        iZzi = zzbe.zzA(iZzr2);
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 63:
                    if (zzR(obj, i8, i5)) {
                        int iZzr3 = zzr(obj, j);
                        iZzA9 = zzbe.zzA(i8 << 3);
                        iZzi = zzbe.zzv(iZzr3);
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case 64:
                    if (zzR(obj, i8, i5)) {
                        iZzA11 = zzbe.zzA(i8 << 3);
                        iZzu = iZzA11 + 4;
                        iZzA15 += iZzu;
                    }
                    break;
                case 65:
                    if (zzR(obj, i8, i5)) {
                        iZzA10 = zzbe.zzA(i8 << 3);
                        iZzu = iZzA10 + 8;
                        iZzA15 += iZzu;
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzR(obj, i8, i5)) {
                        int iZzr4 = zzr(obj, j);
                        iZzA9 = zzbe.zzA(i8 << 3);
                        iZzi = zzbe.zzA((iZzr4 >> 31) ^ (iZzr4 + iZzr4));
                        i3 = iZzA9 + iZzi;
                        iZzA15 += i3;
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzR(obj, i8, i5)) {
                        long jZzC3 = zzC(obj, j);
                        iZzA15 += zzbe.zzA(i8 << 3) + zzbe.zzB((jZzC3 >> 63) ^ (jZzC3 + jZzC3));
                    }
                    break;
                case 68:
                    if (zzR(obj, i8, i5)) {
                        iZzu = zzbe.zzu(i8, (zzdc) unsafe.getObject(obj, j), zzE(i5));
                        iZzA15 += iZzu;
                    }
                    break;
            }
            i5 += 3;
            i4 = 1048575;
        }
        zzee zzeeVar = this.zzn;
        int iZza = iZzA15 + zzeeVar.zza(zzeeVar.zzc(obj));
        if (!this.zzh) {
            return iZza;
        }
        this.zzo.zza(obj);
        throw null;
    }

    private final int zzq(Object obj) {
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
            int iZzB2 = zzB(i3);
            int iZzA9 = zzA(iZzB2);
            int i4 = this.zzc[i3];
            long j = iZzB2 & 1048575;
            if (iZzA9 >= zzbp.DOUBLE_LIST_PACKED.zza() && iZzA9 <= zzbp.SINT64_LIST_PACKED.zza()) {
                int i5 = this.zzc[i3 + 2];
            }
            switch (iZzA9) {
                case 0:
                    if (zzO(obj, i3)) {
                        iZzA = zzbe.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case 1:
                    if (zzO(obj, i3)) {
                        iZzA2 = zzbe.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 2:
                    if (zzO(obj, i3)) {
                        long jZzd = zzeo.zzd(obj, j);
                        iZzA3 = zzbe.zzA(i4 << 3);
                        iZzB = zzbe.zzB(jZzd);
                        i2 += iZzA3 + iZzB;
                    }
                    break;
                case 3:
                    if (zzO(obj, i3)) {
                        long jZzd2 = zzeo.zzd(obj, j);
                        iZzA3 = zzbe.zzA(i4 << 3);
                        iZzB = zzbe.zzB(jZzd2);
                        i2 += iZzA3 + iZzB;
                    }
                    break;
                case 4:
                    if (zzO(obj, i3)) {
                        int iZzc = zzeo.zzc(obj, j);
                        iZzA4 = zzbe.zzA(i4 << 3);
                        iZzv = zzbe.zzv(iZzc);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 5:
                    if (zzO(obj, i3)) {
                        iZzA = zzbe.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case 6:
                    if (zzO(obj, i3)) {
                        iZzA2 = zzbe.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 7:
                    if (zzO(obj, i3)) {
                        iZzA5 = zzbe.zzA(i4 << 3);
                        iZzo = iZzA5 + 1;
                        i2 += iZzo;
                    }
                    break;
                case 8:
                    if (zzO(obj, i3)) {
                        Object objZzf = zzeo.zzf(obj, j);
                        if (objZzf instanceof zzaw) {
                            iZzA6 = zzbe.zzA(i4 << 3);
                            iZzd = ((zzaw) objZzf).zzd();
                            iZzA7 = zzbe.zzA(iZzd);
                            i = iZzA6 + iZzA7 + iZzd;
                            i2 += i;
                        } else {
                            iZzA4 = zzbe.zzA(i4 << 3);
                            iZzv = zzbe.zzy((String) objZzf);
                            i = iZzA4 + iZzv;
                            i2 += i;
                        }
                    }
                    break;
                case 9:
                    if (zzO(obj, i3)) {
                        iZzo = zzdp.zzo(i4, zzeo.zzf(obj, j), zzE(i3));
                        i2 += iZzo;
                    }
                    break;
                case 10:
                    if (zzO(obj, i3)) {
                        zzaw zzawVar = (zzaw) zzeo.zzf(obj, j);
                        iZzA6 = zzbe.zzA(i4 << 3);
                        iZzd = zzawVar.zzd();
                        iZzA7 = zzbe.zzA(iZzd);
                        i = iZzA6 + iZzA7 + iZzd;
                        i2 += i;
                    }
                    break;
                case 11:
                    if (zzO(obj, i3)) {
                        int iZzc2 = zzeo.zzc(obj, j);
                        iZzA4 = zzbe.zzA(i4 << 3);
                        iZzv = zzbe.zzA(iZzc2);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 12:
                    if (zzO(obj, i3)) {
                        int iZzc3 = zzeo.zzc(obj, j);
                        iZzA4 = zzbe.zzA(i4 << 3);
                        iZzv = zzbe.zzv(iZzc3);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 13:
                    if (zzO(obj, i3)) {
                        iZzA2 = zzbe.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 14:
                    if (zzO(obj, i3)) {
                        iZzA = zzbe.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case 15:
                    if (zzO(obj, i3)) {
                        int iZzc4 = zzeo.zzc(obj, j);
                        iZzA4 = zzbe.zzA(i4 << 3);
                        iZzv = zzbe.zzA((iZzc4 >> 31) ^ (iZzc4 + iZzc4));
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 16:
                    if (zzO(obj, i3)) {
                        long jZzd3 = zzeo.zzd(obj, j);
                        iZzA4 = zzbe.zzA(i4 << 3);
                        iZzv = zzbe.zzB((jZzd3 >> 63) ^ (jZzd3 + jZzd3));
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 17:
                    if (zzO(obj, i3)) {
                        iZzo = zzbe.zzu(i4, (zzdc) zzeo.zzf(obj, j), zzE(i3));
                        i2 += iZzo;
                    }
                    break;
                case 18:
                    iZzo = zzdp.zzh(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 19:
                    iZzo = zzdp.zzf(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 20:
                    iZzo = zzdp.zzm(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 21:
                    iZzo = zzdp.zzx(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 22:
                    iZzo = zzdp.zzk(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 23:
                    iZzo = zzdp.zzh(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 24:
                    iZzo = zzdp.zzf(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 25:
                    iZzo = zzdp.zza(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 26:
                    iZzo = zzdp.zzu(i4, (List) zzeo.zzf(obj, j));
                    i2 += iZzo;
                    break;
                case 27:
                    iZzo = zzdp.zzp(i4, (List) zzeo.zzf(obj, j), zzE(i3));
                    i2 += iZzo;
                    break;
                case 28:
                    iZzo = zzdp.zzc(i4, (List) zzeo.zzf(obj, j));
                    i2 += iZzo;
                    break;
                case 29:
                    iZzo = zzdp.zzv(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 30:
                    iZzo = zzdp.zzd(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 31:
                    iZzo = zzdp.zzf(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 32:
                    iZzo = zzdp.zzh(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 33:
                    iZzo = zzdp.zzq(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 34:
                    iZzo = zzdp.zzs(i4, (List) zzeo.zzf(obj, j), false);
                    i2 += iZzo;
                    break;
                case 35:
                    iZzv = zzdp.zzi((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 36:
                    iZzv = zzdp.zzg((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 37:
                    iZzv = zzdp.zzn((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 38:
                    iZzv = zzdp.zzy((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 39:
                    iZzv = zzdp.zzl((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 40:
                    iZzv = zzdp.zzi((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 41:
                    iZzv = zzdp.zzg((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 42:
                    iZzv = zzdp.zzb((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 43:
                    iZzv = zzdp.zzw((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 44:
                    iZzv = zzdp.zze((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 45:
                    iZzv = zzdp.zzg((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 46:
                    iZzv = zzdp.zzi((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 47:
                    iZzv = zzdp.zzr((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 48:
                    iZzv = zzdp.zzt((List) unsafe.getObject(obj, j));
                    if (iZzv > 0) {
                        iZzz = zzbe.zzz(i4);
                        iZzA8 = zzbe.zzA(iZzv);
                        iZzA4 = iZzz + iZzA8;
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 49:
                    iZzo = zzdp.zzj(i4, (List) zzeo.zzf(obj, j), zzE(i3));
                    i2 += iZzo;
                    break;
                case 50:
                    zzcx.zza(i4, zzeo.zzf(obj, j), zzF(i3));
                    break;
                case 51:
                    if (zzR(obj, i4, i3)) {
                        iZzA = zzbe.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case 52:
                    if (zzR(obj, i4, i3)) {
                        iZzA2 = zzbe.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 53:
                    if (zzR(obj, i4, i3)) {
                        long jZzC = zzC(obj, j);
                        iZzA3 = zzbe.zzA(i4 << 3);
                        iZzB = zzbe.zzB(jZzC);
                        i2 += iZzA3 + iZzB;
                    }
                    break;
                case 54:
                    if (zzR(obj, i4, i3)) {
                        long jZzC2 = zzC(obj, j);
                        iZzA3 = zzbe.zzA(i4 << 3);
                        iZzB = zzbe.zzB(jZzC2);
                        i2 += iZzA3 + iZzB;
                    }
                    break;
                case 55:
                    if (zzR(obj, i4, i3)) {
                        int iZzr = zzr(obj, j);
                        iZzA4 = zzbe.zzA(i4 << 3);
                        iZzv = zzbe.zzv(iZzr);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 56:
                    if (zzR(obj, i4, i3)) {
                        iZzA = zzbe.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case 57:
                    if (zzR(obj, i4, i3)) {
                        iZzA2 = zzbe.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 58:
                    if (zzR(obj, i4, i3)) {
                        iZzA5 = zzbe.zzA(i4 << 3);
                        iZzo = iZzA5 + 1;
                        i2 += iZzo;
                    }
                    break;
                case 59:
                    if (zzR(obj, i4, i3)) {
                        Object objZzf2 = zzeo.zzf(obj, j);
                        if (objZzf2 instanceof zzaw) {
                            iZzA6 = zzbe.zzA(i4 << 3);
                            iZzd = ((zzaw) objZzf2).zzd();
                            iZzA7 = zzbe.zzA(iZzd);
                            i = iZzA6 + iZzA7 + iZzd;
                            i2 += i;
                        } else {
                            iZzA4 = zzbe.zzA(i4 << 3);
                            iZzv = zzbe.zzy((String) objZzf2);
                            i = iZzA4 + iZzv;
                            i2 += i;
                        }
                    }
                    break;
                case 60:
                    if (zzR(obj, i4, i3)) {
                        iZzo = zzdp.zzo(i4, zzeo.zzf(obj, j), zzE(i3));
                        i2 += iZzo;
                    }
                    break;
                case 61:
                    if (zzR(obj, i4, i3)) {
                        zzaw zzawVar2 = (zzaw) zzeo.zzf(obj, j);
                        iZzA6 = zzbe.zzA(i4 << 3);
                        iZzd = zzawVar2.zzd();
                        iZzA7 = zzbe.zzA(iZzd);
                        i = iZzA6 + iZzA7 + iZzd;
                        i2 += i;
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzR(obj, i4, i3)) {
                        int iZzr2 = zzr(obj, j);
                        iZzA4 = zzbe.zzA(i4 << 3);
                        iZzv = zzbe.zzA(iZzr2);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 63:
                    if (zzR(obj, i4, i3)) {
                        int iZzr3 = zzr(obj, j);
                        iZzA4 = zzbe.zzA(i4 << 3);
                        iZzv = zzbe.zzv(iZzr3);
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 64:
                    if (zzR(obj, i4, i3)) {
                        iZzA2 = zzbe.zzA(i4 << 3);
                        iZzo = iZzA2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 65:
                    if (zzR(obj, i4, i3)) {
                        iZzA = zzbe.zzA(i4 << 3);
                        iZzo = iZzA + 8;
                        i2 += iZzo;
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzR(obj, i4, i3)) {
                        int iZzr4 = zzr(obj, j);
                        iZzA4 = zzbe.zzA(i4 << 3);
                        iZzv = zzbe.zzA((iZzr4 >> 31) ^ (iZzr4 + iZzr4));
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzR(obj, i4, i3)) {
                        long jZzC3 = zzC(obj, j);
                        iZzA4 = zzbe.zzA(i4 << 3);
                        iZzv = zzbe.zzB((jZzC3 >> 63) ^ (jZzC3 + jZzC3));
                        i = iZzA4 + iZzv;
                        i2 += i;
                    }
                    break;
                case 68:
                    if (zzR(obj, i4, i3)) {
                        iZzo = zzbe.zzu(i4, (zzdc) zzeo.zzf(obj, j), zzE(i3));
                        i2 += iZzo;
                    }
                    break;
            }
        }
        zzee zzeeVar = this.zzn;
        return i2 + zzeeVar.zza(zzeeVar.zzc(obj));
    }

    private static int zzr(Object obj, long j) {
        return ((Integer) zzeo.zzf(obj, j)).intValue();
    }

    private final int zzs(Object obj, byte[] bArr, int i, int i2, int i3, long j, zzaj zzajVar) throws IOException {
        Unsafe unsafe = zzb;
        Object objZzF = zzF(i3);
        Object object = unsafe.getObject(obj, j);
        if (!((zzcw) object).zze()) {
            zzcw zzcwVarZzb = zzcw.zza().zzb();
            zzcx.zzb(zzcwVarZzb, object);
            unsafe.putObject(obj, j, zzcwVarZzb);
        }
        throw null;
    }

    private final int zzt(Object obj, byte[] bArr, int i, int i2, int i3, int i4, int i5, int i6, int i7, long j, int i8, zzaj zzajVar) throws IOException {
        Unsafe unsafe = zzb;
        long j2 = this.zzc[i8 + 2] & 1048575;
        switch (i7) {
            case 51:
                if (i5 != 1) {
                    return i;
                }
                unsafe.putObject(obj, j, Double.valueOf(Double.longBitsToDouble(zzak.zzn(bArr, i))));
                unsafe.putInt(obj, j2, i4);
                return i + 8;
            case 52:
                if (i5 != 5) {
                    return i;
                }
                unsafe.putObject(obj, j, Float.valueOf(Float.intBitsToFloat(zzak.zzb(bArr, i))));
                unsafe.putInt(obj, j2, i4);
                return i + 4;
            case 53:
            case 54:
                if (i5 != 0) {
                    return i;
                }
                int iZzm = zzak.zzm(bArr, i, zzajVar);
                unsafe.putObject(obj, j, Long.valueOf(zzajVar.zzb));
                unsafe.putInt(obj, j2, i4);
                return iZzm;
            case 55:
            case Place.TYPE_MOSQUE /* 62 */:
                if (i5 != 0) {
                    return i;
                }
                int iZzj = zzak.zzj(bArr, i, zzajVar);
                unsafe.putObject(obj, j, Integer.valueOf(zzajVar.zza));
                unsafe.putInt(obj, j2, i4);
                return iZzj;
            case 56:
            case 65:
                if (i5 != 1) {
                    return i;
                }
                unsafe.putObject(obj, j, Long.valueOf(zzak.zzn(bArr, i)));
                unsafe.putInt(obj, j2, i4);
                return i + 8;
            case 57:
            case 64:
                if (i5 != 5) {
                    return i;
                }
                unsafe.putObject(obj, j, Integer.valueOf(zzak.zzb(bArr, i)));
                unsafe.putInt(obj, j2, i4);
                return i + 4;
            case 58:
                if (i5 != 0) {
                    return i;
                }
                int iZzm2 = zzak.zzm(bArr, i, zzajVar);
                unsafe.putObject(obj, j, Boolean.valueOf(zzajVar.zzb != 0));
                unsafe.putInt(obj, j2, i4);
                return iZzm2;
            case 59:
                if (i5 != 2) {
                    return i;
                }
                int iZzj2 = zzak.zzj(bArr, i, zzajVar);
                int i9 = zzajVar.zza;
                if (i9 == 0) {
                    unsafe.putObject(obj, j, "");
                } else {
                    if ((i6 & DriveFile.MODE_WRITE_ONLY) != 0 && !zzet.zzf(bArr, iZzj2, iZzj2 + i9)) {
                        throw zzcf.zzc();
                    }
                    unsafe.putObject(obj, j, new String(bArr, iZzj2, i9, zzcd.zzb));
                    iZzj2 += i9;
                }
                unsafe.putInt(obj, j2, i4);
                return iZzj2;
            case 60:
                if (i5 != 2) {
                    return i;
                }
                int iZzd = zzak.zzd(zzE(i8), bArr, i, i2, zzajVar);
                Object object = unsafe.getInt(obj, j2) == i4 ? unsafe.getObject(obj, j) : null;
                if (object == null) {
                    unsafe.putObject(obj, j, zzajVar.zzc);
                } else {
                    unsafe.putObject(obj, j, zzcd.zzg(object, zzajVar.zzc));
                }
                unsafe.putInt(obj, j2, i4);
                return iZzd;
            case 61:
                if (i5 != 2) {
                    return i;
                }
                int iZza = zzak.zza(bArr, i, zzajVar);
                unsafe.putObject(obj, j, zzajVar.zzc);
                unsafe.putInt(obj, j2, i4);
                return iZza;
            case 63:
                if (i5 != 0) {
                    return i;
                }
                int iZzj3 = zzak.zzj(bArr, i, zzajVar);
                int i10 = zzajVar.zza;
                zzbz zzbzVarZzD = zzD(i8);
                if (zzbzVarZzD == null || zzbzVarZzD.zza(i10)) {
                    unsafe.putObject(obj, j, Integer.valueOf(i10));
                    unsafe.putInt(obj, j2, i4);
                } else {
                    zzd(obj).zzh(i3, Long.valueOf(i10));
                }
                return iZzj3;
            case Place.TYPE_MUSEUM /* 66 */:
                if (i5 != 0) {
                    return i;
                }
                int iZzj4 = zzak.zzj(bArr, i, zzajVar);
                unsafe.putObject(obj, j, Integer.valueOf(zzba.zzb(zzajVar.zza)));
                unsafe.putInt(obj, j2, i4);
                return iZzj4;
            case Place.TYPE_NIGHT_CLUB /* 67 */:
                if (i5 != 0) {
                    return i;
                }
                int iZzm3 = zzak.zzm(bArr, i, zzajVar);
                unsafe.putObject(obj, j, Long.valueOf(zzba.zzc(zzajVar.zzb)));
                unsafe.putInt(obj, j2, i4);
                return iZzm3;
            case 68:
                if (i5 != 3) {
                    return i;
                }
                int iZzc = zzak.zzc(zzE(i8), bArr, i, i2, (i3 & (-8)) | 4, zzajVar);
                Object object2 = unsafe.getInt(obj, j2) == i4 ? unsafe.getObject(obj, j) : null;
                if (object2 == null) {
                    unsafe.putObject(obj, j, zzajVar.zzc);
                } else {
                    unsafe.putObject(obj, j, zzcd.zzg(object2, zzajVar.zzc));
                }
                unsafe.putInt(obj, j2, i4);
                return iZzc;
            default:
                return i;
        }
    }

    /* JADX WARN: Failed to find 'out' block for switch in B:25:0x0081. Please report as an issue. */
    private final int zzu(Object obj, byte[] bArr, int i, int i2, zzaj zzajVar) throws IOException {
        int i3;
        int iZzk;
        int i4;
        int i5;
        Unsafe unsafe;
        int i6;
        int i7;
        int i8;
        int iZzm;
        int iZzd;
        int i9;
        int i10;
        int i11;
        zzdf<T> zzdfVar = this;
        Object obj2 = obj;
        byte[] bArr2 = bArr;
        int i12 = i2;
        zzaj zzajVar2 = zzajVar;
        Unsafe unsafe2 = zzb;
        int i13 = 1048575;
        int i14 = -1;
        int iZzi = i;
        int i15 = -1;
        int i16 = 0;
        int i17 = 0;
        int i18 = 1048575;
        while (iZzi < i12) {
            int i19 = iZzi + 1;
            byte b = bArr2[iZzi];
            if (b < 0) {
                iZzk = zzak.zzk(b, bArr2, i19, zzajVar2);
                i3 = zzajVar2.zza;
            } else {
                i3 = b;
                iZzk = i19;
            }
            int i20 = i3 >>> 3;
            int i21 = i3 & 7;
            int iZzx = i20 > i15 ? zzdfVar.zzx(i20, i16 / 3) : zzdfVar.zzw(i20);
            if (iZzx == i14) {
                i4 = iZzk;
                i5 = i20;
                unsafe = unsafe2;
                i6 = 0;
            } else {
                int[] iArr = zzdfVar.zzc;
                int i22 = iArr[iZzx + 1];
                int iZzA = zzA(i22);
                long j = i22 & i13;
                if (iZzA <= 17) {
                    int i23 = iArr[iZzx + 2];
                    int i24 = 1 << (i23 >>> 20);
                    int i25 = i23 & 1048575;
                    if (i25 != i18) {
                        if (i18 != 1048575) {
                            unsafe2.putInt(obj2, i18, i17);
                        }
                        if (i25 != 1048575) {
                            i17 = unsafe2.getInt(obj2, i25);
                        }
                        i18 = i25;
                    }
                    switch (iZzA) {
                        case 0:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i8 = iZzk;
                            i5 = i20;
                            if (i21 == 1) {
                                zzeo.zzo(obj2, j, Double.longBitsToDouble(zzak.zzn(bArr2, i8)));
                                iZzi = i8 + 8;
                                i17 |= i24;
                                i16 = i7;
                                i15 = i5;
                            }
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 1:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i8 = iZzk;
                            i5 = i20;
                            if (i21 == 5) {
                                zzeo.zzp(obj2, j, Float.intBitsToFloat(zzak.zzb(bArr2, i8)));
                                iZzi = i8 + 4;
                                i17 |= i24;
                                i16 = i7;
                                i15 = i5;
                            }
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 2:
                        case 3:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i8 = iZzk;
                            i5 = i20;
                            if (i21 == 0) {
                                iZzm = zzak.zzm(bArr2, i8, zzajVar2);
                                unsafe2.putLong(obj, j, zzajVar2.zzb);
                                i17 |= i24;
                                iZzi = iZzm;
                                i16 = i7;
                                i15 = i5;
                            }
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 4:
                        case 11:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i8 = iZzk;
                            i5 = i20;
                            if (i21 == 0) {
                                iZzi = zzak.zzj(bArr2, i8, zzajVar2);
                                unsafe2.putInt(obj2, j, zzajVar2.zza);
                                i17 |= i24;
                                i16 = i7;
                                i15 = i5;
                            }
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 5:
                        case 14:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i5 = i20;
                            if (i21 == 1) {
                                i8 = iZzk;
                                unsafe2.putLong(obj, j, zzak.zzn(bArr2, iZzk));
                                iZzi = i8 + 8;
                                i17 |= i24;
                                i16 = i7;
                                i15 = i5;
                            }
                            i8 = iZzk;
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 6:
                        case 13:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i5 = i20;
                            if (i21 == 5) {
                                unsafe2.putInt(obj2, j, zzak.zzb(bArr2, iZzk));
                                iZzi = iZzk + 4;
                                i17 |= i24;
                                i16 = i7;
                                i15 = i5;
                            }
                            i8 = iZzk;
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 7:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i5 = i20;
                            if (i21 == 0) {
                                iZzi = zzak.zzm(bArr2, iZzk, zzajVar2);
                                zzeo.zzm(obj2, j, zzajVar2.zzb != 0);
                                i17 |= i24;
                                i16 = i7;
                                i15 = i5;
                            }
                            i8 = iZzk;
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 8:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i5 = i20;
                            if (i21 == 2) {
                                iZzi = (536870912 & i22) == 0 ? zzak.zzg(bArr2, iZzk, zzajVar2) : zzak.zzh(bArr2, iZzk, zzajVar2);
                                unsafe2.putObject(obj2, j, zzajVar2.zzc);
                                i17 |= i24;
                                i16 = i7;
                                i15 = i5;
                            }
                            i8 = iZzk;
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 9:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i5 = i20;
                            if (i21 == 2) {
                                iZzd = zzak.zzd(zzdfVar.zzE(i7), bArr2, iZzk, i12, zzajVar2);
                                Object object = unsafe2.getObject(obj2, j);
                                if (object == null) {
                                    unsafe2.putObject(obj2, j, zzajVar2.zzc);
                                } else {
                                    unsafe2.putObject(obj2, j, zzcd.zzg(object, zzajVar2.zzc));
                                }
                                i17 |= i24;
                                iZzi = iZzd;
                                i16 = i7;
                                i15 = i5;
                            }
                            i8 = iZzk;
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 10:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i5 = i20;
                            if (i21 == 2) {
                                iZzd = zzak.zza(bArr2, iZzk, zzajVar2);
                                unsafe2.putObject(obj2, j, zzajVar2.zzc);
                                i17 |= i24;
                                iZzi = iZzd;
                                i16 = i7;
                                i15 = i5;
                            }
                            i8 = iZzk;
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 12:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i5 = i20;
                            if (i21 == 0) {
                                iZzd = zzak.zzj(bArr2, iZzk, zzajVar2);
                                unsafe2.putInt(obj2, j, zzajVar2.zza);
                                i17 |= i24;
                                iZzi = iZzd;
                                i16 = i7;
                                i15 = i5;
                            }
                            i8 = iZzk;
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 15:
                            zzajVar2 = zzajVar;
                            i7 = iZzx;
                            i5 = i20;
                            if (i21 == 0) {
                                iZzd = zzak.zzj(bArr2, iZzk, zzajVar2);
                                unsafe2.putInt(obj2, j, zzba.zzb(zzajVar2.zza));
                                i17 |= i24;
                                iZzi = iZzd;
                                i16 = i7;
                                i15 = i5;
                            }
                            i8 = iZzk;
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                        case 16:
                            if (i21 != 0) {
                                i5 = i20;
                                i7 = iZzx;
                                i8 = iZzk;
                                i4 = i8;
                                unsafe = unsafe2;
                                i6 = i7;
                            } else {
                                zzajVar2 = zzajVar;
                                iZzm = zzak.zzm(bArr2, iZzk, zzajVar2);
                                i7 = iZzx;
                                i5 = i20;
                                unsafe2.putLong(obj, j, zzba.zzc(zzajVar2.zzb));
                                i17 |= i24;
                                iZzi = iZzm;
                                i16 = i7;
                                i15 = i5;
                            }
                            break;
                        default:
                            i5 = i20;
                            i7 = iZzx;
                            i8 = iZzk;
                            i4 = i8;
                            unsafe = unsafe2;
                            i6 = i7;
                            break;
                    }
                } else {
                    zzajVar2 = zzajVar;
                    i7 = iZzx;
                    int i26 = iZzk;
                    i5 = i20;
                    if (iZzA == 27) {
                        if (i21 == 2) {
                            zzcc zzccVarZzd = (zzcc) unsafe2.getObject(obj2, j);
                            if (!zzccVarZzd.zzc()) {
                                int size = zzccVarZzd.size();
                                zzccVarZzd = zzccVarZzd.zzd(size == 0 ? 10 : size + size);
                                unsafe2.putObject(obj2, j, zzccVarZzd);
                            }
                            iZzi = zzak.zze(zzdfVar.zzE(i7), i3, bArr, i26, i2, zzccVarZzd, zzajVar);
                            i17 = i17;
                            i16 = i7;
                            i15 = i5;
                        } else {
                            i9 = i26;
                            i10 = i17;
                            i11 = i18;
                            unsafe = unsafe2;
                            i6 = i7;
                        }
                    } else if (iZzA <= 49) {
                        i10 = i17;
                        i11 = i18;
                        unsafe = unsafe2;
                        i6 = i7;
                        iZzi = zzv(obj, bArr, i26, i2, i3, i5, i21, i7, i22, iZzA, j, zzajVar);
                        if (iZzi != i26) {
                            obj2 = obj;
                            bArr2 = bArr;
                            i12 = i2;
                            zzajVar2 = zzajVar;
                            i18 = i11;
                            i15 = i5;
                            i17 = i10;
                            i16 = i6;
                            unsafe2 = unsafe;
                            i14 = -1;
                            i13 = 1048575;
                            zzdfVar = this;
                        } else {
                            i4 = iZzi;
                            i18 = i11;
                            i17 = i10;
                        }
                    } else {
                        i9 = i26;
                        i10 = i17;
                        i11 = i18;
                        unsafe = unsafe2;
                        i6 = i7;
                        if (iZzA != 50) {
                            iZzi = zzt(obj, bArr, i9, i2, i3, i5, i21, i22, iZzA, j, i6, zzajVar);
                            if (iZzi != i9) {
                                obj2 = obj;
                                bArr2 = bArr;
                                i12 = i2;
                                zzajVar2 = zzajVar;
                                i18 = i11;
                                i15 = i5;
                                i17 = i10;
                                i16 = i6;
                                unsafe2 = unsafe;
                                i14 = -1;
                                i13 = 1048575;
                                zzdfVar = this;
                            } else {
                                i4 = iZzi;
                                i18 = i11;
                                i17 = i10;
                            }
                        } else if (i21 == 2) {
                            iZzi = zzs(obj, bArr, i9, i2, i6, j, zzajVar);
                            if (iZzi != i9) {
                                obj2 = obj;
                                bArr2 = bArr;
                                i12 = i2;
                                zzajVar2 = zzajVar;
                                i18 = i11;
                                i15 = i5;
                                i17 = i10;
                                i16 = i6;
                                unsafe2 = unsafe;
                                i14 = -1;
                                i13 = 1048575;
                                zzdfVar = this;
                            } else {
                                i4 = iZzi;
                                i18 = i11;
                                i17 = i10;
                            }
                        }
                    }
                    i4 = i9;
                    i18 = i11;
                    i17 = i10;
                }
                i14 = -1;
                i13 = 1048575;
            }
            iZzi = zzak.zzi(i3, bArr, i4, i2, zzd(obj), zzajVar);
            zzdfVar = this;
            obj2 = obj;
            bArr2 = bArr;
            i12 = i2;
            zzajVar2 = zzajVar;
            i15 = i5;
            i16 = i6;
            unsafe2 = unsafe;
            i14 = -1;
            i13 = 1048575;
        }
        int i27 = i17;
        int i28 = i18;
        Unsafe unsafe3 = unsafe2;
        if (i28 != 1048575) {
            unsafe3.putInt(obj, i28, i27);
        }
        if (iZzi == i2) {
            return iZzi;
        }
        throw zzcf.zze();
    }

    private final int zzv(Object obj, byte[] bArr, int i, int i2, int i3, int i4, int i5, int i6, long j, int i7, long j2, zzaj zzajVar) throws IOException {
        int i8;
        int i9;
        int i10;
        int i11;
        int iZzj;
        int iZzj2 = i;
        Unsafe unsafe = zzb;
        zzcc zzccVarZzd = (zzcc) unsafe.getObject(obj, j2);
        if (!zzccVarZzd.zzc()) {
            int size = zzccVarZzd.size();
            zzccVarZzd = zzccVarZzd.zzd(size == 0 ? 10 : size + size);
            unsafe.putObject(obj, j2, zzccVarZzd);
        }
        switch (i7) {
            case 18:
            case 35:
                if (i5 == 2) {
                    zzbg zzbgVar = (zzbg) zzccVarZzd;
                    int iZzj3 = zzak.zzj(bArr, iZzj2, zzajVar);
                    int i12 = zzajVar.zza + iZzj3;
                    while (iZzj3 < i12) {
                        zzbgVar.zze(Double.longBitsToDouble(zzak.zzn(bArr, iZzj3)));
                        iZzj3 += 8;
                    }
                    if (iZzj3 == i12) {
                        return iZzj3;
                    }
                    throw zzcf.zzg();
                }
                if (i5 == 1) {
                    zzbg zzbgVar2 = (zzbg) zzccVarZzd;
                    zzbgVar2.zze(Double.longBitsToDouble(zzak.zzn(bArr, i)));
                    while (true) {
                        i8 = iZzj2 + 8;
                        if (i8 < i2) {
                            iZzj2 = zzak.zzj(bArr, i8, zzajVar);
                            if (i3 == zzajVar.zza) {
                                zzbgVar2.zze(Double.longBitsToDouble(zzak.zzn(bArr, iZzj2)));
                            }
                        }
                    }
                    return i8;
                }
                return iZzj2;
            case 19:
            case 36:
                if (i5 == 2) {
                    zzbq zzbqVar = (zzbq) zzccVarZzd;
                    int iZzj4 = zzak.zzj(bArr, iZzj2, zzajVar);
                    int i13 = zzajVar.zza + iZzj4;
                    while (iZzj4 < i13) {
                        zzbqVar.zzg(Float.intBitsToFloat(zzak.zzb(bArr, iZzj4)));
                        iZzj4 += 4;
                    }
                    if (iZzj4 == i13) {
                        return iZzj4;
                    }
                    throw zzcf.zzg();
                }
                if (i5 == 5) {
                    zzbq zzbqVar2 = (zzbq) zzccVarZzd;
                    zzbqVar2.zzg(Float.intBitsToFloat(zzak.zzb(bArr, i)));
                    while (true) {
                        i9 = iZzj2 + 4;
                        if (i9 < i2) {
                            iZzj2 = zzak.zzj(bArr, i9, zzajVar);
                            if (i3 == zzajVar.zza) {
                                zzbqVar2.zzg(Float.intBitsToFloat(zzak.zzb(bArr, iZzj2)));
                            }
                        }
                    }
                    return i9;
                }
                return iZzj2;
            case 20:
            case 21:
            case 37:
            case 38:
                if (i5 == 2) {
                    zzcr zzcrVar = (zzcr) zzccVarZzd;
                    int iZzj5 = zzak.zzj(bArr, iZzj2, zzajVar);
                    int i14 = zzajVar.zza + iZzj5;
                    while (iZzj5 < i14) {
                        iZzj5 = zzak.zzm(bArr, iZzj5, zzajVar);
                        zzcrVar.zzg(zzajVar.zzb);
                    }
                    if (iZzj5 == i14) {
                        return iZzj5;
                    }
                    throw zzcf.zzg();
                }
                if (i5 == 0) {
                    zzcr zzcrVar2 = (zzcr) zzccVarZzd;
                    int iZzm = zzak.zzm(bArr, iZzj2, zzajVar);
                    zzcrVar2.zzg(zzajVar.zzb);
                    while (iZzm < i2) {
                        int iZzj6 = zzak.zzj(bArr, iZzm, zzajVar);
                        if (i3 != zzajVar.zza) {
                            return iZzm;
                        }
                        iZzm = zzak.zzm(bArr, iZzj6, zzajVar);
                        zzcrVar2.zzg(zzajVar.zzb);
                    }
                    return iZzm;
                }
                return iZzj2;
            case 22:
            case 29:
            case 39:
            case 43:
                if (i5 == 2) {
                    return zzak.zzf(bArr, iZzj2, zzccVarZzd, zzajVar);
                }
                if (i5 == 0) {
                    return zzak.zzl(i3, bArr, i, i2, zzccVarZzd, zzajVar);
                }
                return iZzj2;
            case 23:
            case 32:
            case 40:
            case 46:
                if (i5 == 2) {
                    zzcr zzcrVar3 = (zzcr) zzccVarZzd;
                    int iZzj7 = zzak.zzj(bArr, iZzj2, zzajVar);
                    int i15 = zzajVar.zza + iZzj7;
                    while (iZzj7 < i15) {
                        zzcrVar3.zzg(zzak.zzn(bArr, iZzj7));
                        iZzj7 += 8;
                    }
                    if (iZzj7 == i15) {
                        return iZzj7;
                    }
                    throw zzcf.zzg();
                }
                if (i5 == 1) {
                    zzcr zzcrVar4 = (zzcr) zzccVarZzd;
                    zzcrVar4.zzg(zzak.zzn(bArr, i));
                    while (true) {
                        i10 = iZzj2 + 8;
                        if (i10 < i2) {
                            iZzj2 = zzak.zzj(bArr, i10, zzajVar);
                            if (i3 == zzajVar.zza) {
                                zzcrVar4.zzg(zzak.zzn(bArr, iZzj2));
                            }
                        }
                    }
                    return i10;
                }
                return iZzj2;
            case 24:
            case 31:
            case 41:
            case 45:
                if (i5 == 2) {
                    zzbw zzbwVar = (zzbw) zzccVarZzd;
                    int iZzj8 = zzak.zzj(bArr, iZzj2, zzajVar);
                    int i16 = zzajVar.zza + iZzj8;
                    while (iZzj8 < i16) {
                        zzbwVar.zzf(zzak.zzb(bArr, iZzj8));
                        iZzj8 += 4;
                    }
                    if (iZzj8 == i16) {
                        return iZzj8;
                    }
                    throw zzcf.zzg();
                }
                if (i5 == 5) {
                    zzbw zzbwVar2 = (zzbw) zzccVarZzd;
                    zzbwVar2.zzf(zzak.zzb(bArr, i));
                    while (true) {
                        i11 = iZzj2 + 4;
                        if (i11 < i2) {
                            iZzj2 = zzak.zzj(bArr, i11, zzajVar);
                            if (i3 == zzajVar.zza) {
                                zzbwVar2.zzf(zzak.zzb(bArr, iZzj2));
                            }
                        }
                    }
                    return i11;
                }
                return iZzj2;
            case 25:
            case 42:
                if (i5 == 2) {
                    zzal zzalVar = (zzal) zzccVarZzd;
                    iZzj = zzak.zzj(bArr, iZzj2, zzajVar);
                    int i17 = zzajVar.zza + iZzj;
                    while (iZzj < i17) {
                        iZzj = zzak.zzm(bArr, iZzj, zzajVar);
                        zzalVar.zze(zzajVar.zzb != 0);
                    }
                    if (iZzj != i17) {
                        throw zzcf.zzg();
                    }
                    return iZzj;
                }
                if (i5 == 0) {
                    zzal zzalVar2 = (zzal) zzccVarZzd;
                    int iZzm2 = zzak.zzm(bArr, iZzj2, zzajVar);
                    zzalVar2.zze(zzajVar.zzb != 0);
                    while (iZzm2 < i2) {
                        int iZzj9 = zzak.zzj(bArr, iZzm2, zzajVar);
                        if (i3 != zzajVar.zza) {
                            return iZzm2;
                        }
                        iZzm2 = zzak.zzm(bArr, iZzj9, zzajVar);
                        zzalVar2.zze(zzajVar.zzb != 0);
                    }
                    return iZzm2;
                }
                return iZzj2;
            case 26:
                if (i5 == 2) {
                    if ((j & 536870912) == 0) {
                        iZzj2 = zzak.zzj(bArr, iZzj2, zzajVar);
                        int i18 = zzajVar.zza;
                        if (i18 < 0) {
                            throw zzcf.zzd();
                        }
                        if (i18 == 0) {
                            zzccVarZzd.add("");
                        } else {
                            zzccVarZzd.add(new String(bArr, iZzj2, i18, zzcd.zzb));
                            iZzj2 += i18;
                        }
                        while (iZzj2 < i2) {
                            int iZzj10 = zzak.zzj(bArr, iZzj2, zzajVar);
                            if (i3 == zzajVar.zza) {
                                iZzj2 = zzak.zzj(bArr, iZzj10, zzajVar);
                                int i19 = zzajVar.zza;
                                if (i19 < 0) {
                                    throw zzcf.zzd();
                                }
                                if (i19 == 0) {
                                    zzccVarZzd.add("");
                                } else {
                                    zzccVarZzd.add(new String(bArr, iZzj2, i19, zzcd.zzb));
                                    iZzj2 += i19;
                                }
                            }
                        }
                    } else {
                        iZzj2 = zzak.zzj(bArr, iZzj2, zzajVar);
                        int i20 = zzajVar.zza;
                        if (i20 < 0) {
                            throw zzcf.zzd();
                        }
                        if (i20 == 0) {
                            zzccVarZzd.add("");
                        } else {
                            int i21 = iZzj2 + i20;
                            if (!zzet.zzf(bArr, iZzj2, i21)) {
                                throw zzcf.zzc();
                            }
                            zzccVarZzd.add(new String(bArr, iZzj2, i20, zzcd.zzb));
                            iZzj2 = i21;
                        }
                        while (iZzj2 < i2) {
                            int iZzj11 = zzak.zzj(bArr, iZzj2, zzajVar);
                            if (i3 == zzajVar.zza) {
                                iZzj2 = zzak.zzj(bArr, iZzj11, zzajVar);
                                int i22 = zzajVar.zza;
                                if (i22 < 0) {
                                    throw zzcf.zzd();
                                }
                                if (i22 == 0) {
                                    zzccVarZzd.add("");
                                } else {
                                    int i23 = iZzj2 + i22;
                                    if (!zzet.zzf(bArr, iZzj2, i23)) {
                                        throw zzcf.zzc();
                                    }
                                    zzccVarZzd.add(new String(bArr, iZzj2, i22, zzcd.zzb));
                                    iZzj2 = i23;
                                }
                            }
                        }
                    }
                }
                return iZzj2;
            case 27:
                if (i5 == 2) {
                    return zzak.zze(zzE(i6), i3, bArr, i, i2, zzccVarZzd, zzajVar);
                }
                return iZzj2;
            case 28:
                if (i5 == 2) {
                    int iZzj12 = zzak.zzj(bArr, iZzj2, zzajVar);
                    int i24 = zzajVar.zza;
                    if (i24 < 0) {
                        throw zzcf.zzd();
                    }
                    if (i24 > bArr.length - iZzj12) {
                        throw zzcf.zzg();
                    }
                    if (i24 == 0) {
                        zzccVarZzd.add(zzaw.zzb);
                    } else {
                        zzccVarZzd.add(zzaw.zzn(bArr, iZzj12, i24));
                        iZzj12 += i24;
                    }
                    while (iZzj12 < i2) {
                        int iZzj13 = zzak.zzj(bArr, iZzj12, zzajVar);
                        if (i3 != zzajVar.zza) {
                            return iZzj12;
                        }
                        iZzj12 = zzak.zzj(bArr, iZzj13, zzajVar);
                        int i25 = zzajVar.zza;
                        if (i25 < 0) {
                            throw zzcf.zzd();
                        }
                        if (i25 > bArr.length - iZzj12) {
                            throw zzcf.zzg();
                        }
                        if (i25 == 0) {
                            zzccVarZzd.add(zzaw.zzb);
                        } else {
                            zzccVarZzd.add(zzaw.zzn(bArr, iZzj12, i25));
                            iZzj12 += i25;
                        }
                    }
                    return iZzj12;
                }
                return iZzj2;
            case 30:
            case 44:
                if (i5 != 2) {
                    if (i5 == 0) {
                        iZzj = zzak.zzl(i3, bArr, i, i2, zzccVarZzd, zzajVar);
                    }
                    return iZzj2;
                }
                iZzj = zzak.zzf(bArr, iZzj2, zzccVarZzd, zzajVar);
                zzbv zzbvVar = (zzbv) obj;
                zzef zzefVar = zzbvVar.zzc;
                if (zzefVar == zzef.zzc()) {
                    zzefVar = null;
                }
                Object objZzC = zzdp.zzC(i4, zzccVarZzd, zzD(i6), zzefVar, this.zzn);
                if (objZzC != null) {
                    zzbvVar.zzc = (zzef) objZzC;
                    return iZzj;
                }
                return iZzj;
            case 33:
            case 47:
                if (i5 == 2) {
                    zzbw zzbwVar3 = (zzbw) zzccVarZzd;
                    int iZzj14 = zzak.zzj(bArr, iZzj2, zzajVar);
                    int i26 = zzajVar.zza + iZzj14;
                    while (iZzj14 < i26) {
                        iZzj14 = zzak.zzj(bArr, iZzj14, zzajVar);
                        zzbwVar3.zzf(zzba.zzb(zzajVar.zza));
                    }
                    if (iZzj14 == i26) {
                        return iZzj14;
                    }
                    throw zzcf.zzg();
                }
                if (i5 == 0) {
                    zzbw zzbwVar4 = (zzbw) zzccVarZzd;
                    int iZzj15 = zzak.zzj(bArr, iZzj2, zzajVar);
                    zzbwVar4.zzf(zzba.zzb(zzajVar.zza));
                    while (iZzj15 < i2) {
                        int iZzj16 = zzak.zzj(bArr, iZzj15, zzajVar);
                        if (i3 != zzajVar.zza) {
                            return iZzj15;
                        }
                        iZzj15 = zzak.zzj(bArr, iZzj16, zzajVar);
                        zzbwVar4.zzf(zzba.zzb(zzajVar.zza));
                    }
                    return iZzj15;
                }
                return iZzj2;
            case 34:
            case 48:
                if (i5 == 2) {
                    zzcr zzcrVar5 = (zzcr) zzccVarZzd;
                    int iZzj17 = zzak.zzj(bArr, iZzj2, zzajVar);
                    int i27 = zzajVar.zza + iZzj17;
                    while (iZzj17 < i27) {
                        iZzj17 = zzak.zzm(bArr, iZzj17, zzajVar);
                        zzcrVar5.zzg(zzba.zzc(zzajVar.zzb));
                    }
                    if (iZzj17 == i27) {
                        return iZzj17;
                    }
                    throw zzcf.zzg();
                }
                if (i5 == 0) {
                    zzcr zzcrVar6 = (zzcr) zzccVarZzd;
                    int iZzm3 = zzak.zzm(bArr, iZzj2, zzajVar);
                    zzcrVar6.zzg(zzba.zzc(zzajVar.zzb));
                    while (iZzm3 < i2) {
                        int iZzj18 = zzak.zzj(bArr, iZzm3, zzajVar);
                        if (i3 != zzajVar.zza) {
                            return iZzm3;
                        }
                        iZzm3 = zzak.zzm(bArr, iZzj18, zzajVar);
                        zzcrVar6.zzg(zzba.zzc(zzajVar.zzb));
                    }
                    return iZzm3;
                }
                return iZzj2;
            default:
                if (i5 == 3) {
                    zzdn zzdnVarZzE = zzE(i6);
                    int i28 = (i3 & (-8)) | 4;
                    int iZzc = zzak.zzc(zzdnVarZzE, bArr, i, i2, i28, zzajVar);
                    zzccVarZzd.add(zzajVar.zzc);
                    while (iZzc < i2) {
                        int iZzj19 = zzak.zzj(bArr, iZzc, zzajVar);
                        if (i3 != zzajVar.zza) {
                            return iZzc;
                        }
                        iZzc = zzak.zzc(zzdnVarZzE, bArr, iZzj19, i2, i28, zzajVar);
                        zzccVarZzd.add(zzajVar.zzc);
                    }
                    return iZzc;
                }
                return iZzj2;
        }
    }

    private final int zzw(int i) {
        if (i < this.zze || i > this.zzf) {
            return -1;
        }
        return zzz(i, 0);
    }

    private final int zzx(int i, int i2) {
        if (i < this.zze || i > this.zzf) {
            return -1;
        }
        return zzz(i, i2);
    }

    private final int zzy(int i) {
        return this.zzc[i + 2];
    }

    private final int zzz(int i, int i2) {
        int length = (this.zzc.length / 3) - 1;
        while (i2 <= length) {
            int i3 = (length + i2) >>> 1;
            int i4 = i3 * 3;
            int i5 = this.zzc[i4];
            if (i == i5) {
                return i4;
            }
            if (i < i5) {
                length = i3 - 1;
            } else {
                i2 = i3 + 1;
            }
        }
        return -1;
    }

    @Override // com.google.android.gms.internal.wearable.zzdn
    public final int zza(Object obj) {
        return this.zzi ? zzq(obj) : zzp(obj);
    }

    @Override // com.google.android.gms.internal.wearable.zzdn
    public final int zzb(Object obj) {
        int i;
        int iZzc;
        int length = this.zzc.length;
        int i2 = 0;
        for (int i3 = 0; i3 < length; i3 += 3) {
            int iZzB = zzB(i3);
            int i4 = this.zzc[i3];
            long j = 1048575 & iZzB;
            int iHashCode = 37;
            switch (zzA(iZzB)) {
                case 0:
                    i = i2 * 53;
                    iZzc = zzcd.zzc(Double.doubleToLongBits(zzeo.zza(obj, j)));
                    i2 = i + iZzc;
                    break;
                case 1:
                    i = i2 * 53;
                    iZzc = Float.floatToIntBits(zzeo.zzb(obj, j));
                    i2 = i + iZzc;
                    break;
                case 2:
                    i = i2 * 53;
                    iZzc = zzcd.zzc(zzeo.zzd(obj, j));
                    i2 = i + iZzc;
                    break;
                case 3:
                    i = i2 * 53;
                    iZzc = zzcd.zzc(zzeo.zzd(obj, j));
                    i2 = i + iZzc;
                    break;
                case 4:
                    i = i2 * 53;
                    iZzc = zzeo.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 5:
                    i = i2 * 53;
                    iZzc = zzcd.zzc(zzeo.zzd(obj, j));
                    i2 = i + iZzc;
                    break;
                case 6:
                    i = i2 * 53;
                    iZzc = zzeo.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 7:
                    i = i2 * 53;
                    iZzc = zzcd.zza(zzeo.zzw(obj, j));
                    i2 = i + iZzc;
                    break;
                case 8:
                    i = i2 * 53;
                    iZzc = ((String) zzeo.zzf(obj, j)).hashCode();
                    i2 = i + iZzc;
                    break;
                case 9:
                    Object objZzf = zzeo.zzf(obj, j);
                    if (objZzf != null) {
                        iHashCode = objZzf.hashCode();
                    }
                    i2 = (i2 * 53) + iHashCode;
                    break;
                case 10:
                    i = i2 * 53;
                    iZzc = zzeo.zzf(obj, j).hashCode();
                    i2 = i + iZzc;
                    break;
                case 11:
                    i = i2 * 53;
                    iZzc = zzeo.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 12:
                    i = i2 * 53;
                    iZzc = zzeo.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 13:
                    i = i2 * 53;
                    iZzc = zzeo.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 14:
                    i = i2 * 53;
                    iZzc = zzcd.zzc(zzeo.zzd(obj, j));
                    i2 = i + iZzc;
                    break;
                case 15:
                    i = i2 * 53;
                    iZzc = zzeo.zzc(obj, j);
                    i2 = i + iZzc;
                    break;
                case 16:
                    i = i2 * 53;
                    iZzc = zzcd.zzc(zzeo.zzd(obj, j));
                    i2 = i + iZzc;
                    break;
                case 17:
                    Object objZzf2 = zzeo.zzf(obj, j);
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
                    iZzc = zzeo.zzf(obj, j).hashCode();
                    i2 = i + iZzc;
                    break;
                case 50:
                    i = i2 * 53;
                    iZzc = zzeo.zzf(obj, j).hashCode();
                    i2 = i + iZzc;
                    break;
                case 51:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzcd.zzc(Double.doubleToLongBits(zzn(obj, j)));
                        i2 = i + iZzc;
                    }
                    break;
                case 52:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = Float.floatToIntBits(zzo(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 53:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzcd.zzc(zzC(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 54:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzcd.zzc(zzC(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 55:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 56:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzcd.zzc(zzC(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 57:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 58:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzcd.zza(zzS(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 59:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = ((String) zzeo.zzf(obj, j)).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
                case 60:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzeo.zzf(obj, j).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
                case 61:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzeo.zzf(obj, j).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 63:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 64:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 65:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzcd.zzc(zzC(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(obj, j);
                        i2 = i + iZzc;
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzcd.zzc(zzC(obj, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 68:
                    if (zzR(obj, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzeo.zzf(obj, j).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
            }
        }
        int iHashCode2 = (i2 * 53) + this.zzn.zzc(obj).hashCode();
        if (!this.zzh) {
            return iHashCode2;
        }
        this.zzo.zza(obj);
        throw null;
    }

    /* JADX WARN: Code restructure failed: missing block: B:116:0x0368, code lost:
    
        if (r0 != r21) goto L117;
     */
    /* JADX WARN: Code restructure failed: missing block: B:117:0x036a, code lost:
    
        r15 = r29;
        r14 = r30;
        r12 = r31;
        r13 = r33;
        r11 = r34;
        r9 = r35;
        r1 = r18;
        r3 = r19;
        r5 = r21;
        r2 = r24;
        r6 = r25;
     */
    /* JADX WARN: Code restructure failed: missing block: B:119:0x0384, code lost:
    
        r2 = r0;
        r7 = r18;
        r6 = r25;
        r0 = r34;
     */
    /* JADX WARN: Code restructure failed: missing block: B:125:0x03b4, code lost:
    
        if (r0 != r15) goto L117;
     */
    /* JADX WARN: Code restructure failed: missing block: B:130:0x03d9, code lost:
    
        if (r0 != r15) goto L117;
     */
    /* JADX WARN: Code restructure failed: missing block: B:150:0x0454, code lost:
    
        if (r6 == 1048575) goto L152;
     */
    /* JADX WARN: Code restructure failed: missing block: B:151:0x0456, code lost:
    
        r28.putInt(r12, r6, r5);
     */
    /* JADX WARN: Code restructure failed: missing block: B:152:0x045c, code lost:
    
        r3 = r8.zzk;
     */
    /* JADX WARN: Code restructure failed: missing block: B:154:0x0460, code lost:
    
        if (r3 >= r8.zzl) goto L229;
     */
    /* JADX WARN: Code restructure failed: missing block: B:155:0x0462, code lost:
    
        r4 = r8.zzj[r3];
        r5 = r8.zzc[r4];
        r5 = com.google.android.gms.internal.wearable.zzeo.zzf(r12, r8.zzB(r4) & 1048575);
     */
    /* JADX WARN: Code restructure failed: missing block: B:156:0x0474, code lost:
    
        if (r5 != null) goto L158;
     */
    /* JADX WARN: Code restructure failed: missing block: B:159:0x047b, code lost:
    
        if (r8.zzD(r4) != null) goto L230;
     */
    /* JADX WARN: Code restructure failed: missing block: B:160:0x047d, code lost:
    
        r3 = r3 + 1;
     */
    /* JADX WARN: Code restructure failed: missing block: B:161:0x0480, code lost:
    
        r5 = (com.google.android.gms.internal.wearable.zzcw) r5;
        r0 = (com.google.android.gms.internal.wearable.zzcv) r8.zzF(r4);
     */
    /* JADX WARN: Code restructure failed: missing block: B:162:0x0488, code lost:
    
        throw null;
     */
    /* JADX WARN: Code restructure failed: missing block: B:163:0x0489, code lost:
    
        if (r9 != 0) goto L169;
     */
    /* JADX WARN: Code restructure failed: missing block: B:165:0x048d, code lost:
    
        if (r0 != r33) goto L167;
     */
    /* JADX WARN: Code restructure failed: missing block: B:168:0x0494, code lost:
    
        throw com.google.android.gms.internal.wearable.zzcf.zze();
     */
    /* JADX WARN: Code restructure failed: missing block: B:170:0x0497, code lost:
    
        if (r0 > r33) goto L173;
     */
    /* JADX WARN: Code restructure failed: missing block: B:171:0x0499, code lost:
    
        if (r1 != r9) goto L173;
     */
    /* JADX WARN: Code restructure failed: missing block: B:172:0x049b, code lost:
    
        return r0;
     */
    /* JADX WARN: Code restructure failed: missing block: B:174:0x04a0, code lost:
    
        throw com.google.android.gms.internal.wearable.zzcf.zze();
     */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    final int zzc(java.lang.Object r30, byte[] r31, int r32, int r33, int r34, com.google.android.gms.internal.wearable.zzaj r35) throws java.io.IOException {
        /*
            Method dump skipped, instruction units count: 1224
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.wearable.zzdf.zzc(java.lang.Object, byte[], int, int, int, com.google.android.gms.internal.wearable.zzaj):int");
    }

    @Override // com.google.android.gms.internal.wearable.zzdn
    public final Object zze() {
        return ((zzbv) this.zzg).zzG(4, null, null);
    }

    @Override // com.google.android.gms.internal.wearable.zzdn
    public final void zzf(Object obj) {
        int i;
        int i2 = this.zzk;
        while (true) {
            i = this.zzl;
            if (i2 >= i) {
                break;
            }
            long jZzB = zzB(this.zzj[i2]) & 1048575;
            Object objZzf = zzeo.zzf(obj, jZzB);
            if (objZzf != null) {
                ((zzcw) objZzf).zzc();
                zzeo.zzs(obj, jZzB, objZzf);
            }
            i2++;
        }
        int length = this.zzj.length;
        while (i < length) {
            this.zzm.zza(obj, this.zzj[i]);
            i++;
        }
        this.zzn.zzg(obj);
        if (this.zzh) {
            this.zzo.zzb(obj);
        }
    }

    @Override // com.google.android.gms.internal.wearable.zzdn
    public final void zzh(Object obj, byte[] bArr, int i, int i2, zzaj zzajVar) throws IOException {
        if (this.zzi) {
            zzu(obj, bArr, i, i2, zzajVar);
        } else {
            zzc(obj, bArr, i, i2, 0, zzajVar);
        }
    }

    @Override // com.google.android.gms.internal.wearable.zzdn
    public final void zzi(Object obj, zzew zzewVar) throws IOException {
        if (!this.zzi) {
            zzL(obj, zzewVar);
            return;
        }
        if (this.zzh) {
            this.zzo.zza(obj);
            throw null;
        }
        int length = this.zzc.length;
        for (int i = 0; i < length; i += 3) {
            int iZzB = zzB(i);
            int i2 = this.zzc[i];
            switch (zzA(iZzB)) {
                case 0:
                    if (zzO(obj, i)) {
                        zzewVar.zzf(i2, zzeo.zza(obj, iZzB & 1048575));
                    }
                    break;
                case 1:
                    if (zzO(obj, i)) {
                        zzewVar.zzo(i2, zzeo.zzb(obj, iZzB & 1048575));
                    }
                    break;
                case 2:
                    if (zzO(obj, i)) {
                        zzewVar.zzt(i2, zzeo.zzd(obj, iZzB & 1048575));
                    }
                    break;
                case 3:
                    if (zzO(obj, i)) {
                        zzewVar.zzJ(i2, zzeo.zzd(obj, iZzB & 1048575));
                    }
                    break;
                case 4:
                    if (zzO(obj, i)) {
                        zzewVar.zzr(i2, zzeo.zzc(obj, iZzB & 1048575));
                    }
                    break;
                case 5:
                    if (zzO(obj, i)) {
                        zzewVar.zzm(i2, zzeo.zzd(obj, iZzB & 1048575));
                    }
                    break;
                case 6:
                    if (zzO(obj, i)) {
                        zzewVar.zzk(i2, zzeo.zzc(obj, iZzB & 1048575));
                    }
                    break;
                case 7:
                    if (zzO(obj, i)) {
                        zzewVar.zzb(i2, zzeo.zzw(obj, iZzB & 1048575));
                    }
                    break;
                case 8:
                    if (zzO(obj, i)) {
                        zzT(i2, zzeo.zzf(obj, iZzB & 1048575), zzewVar);
                    }
                    break;
                case 9:
                    if (zzO(obj, i)) {
                        zzewVar.zzv(i2, zzeo.zzf(obj, iZzB & 1048575), zzE(i));
                    }
                    break;
                case 10:
                    if (zzO(obj, i)) {
                        zzewVar.zzd(i2, (zzaw) zzeo.zzf(obj, iZzB & 1048575));
                    }
                    break;
                case 11:
                    if (zzO(obj, i)) {
                        zzewVar.zzH(i2, zzeo.zzc(obj, iZzB & 1048575));
                    }
                    break;
                case 12:
                    if (zzO(obj, i)) {
                        zzewVar.zzi(i2, zzeo.zzc(obj, iZzB & 1048575));
                    }
                    break;
                case 13:
                    if (zzO(obj, i)) {
                        zzewVar.zzw(i2, zzeo.zzc(obj, iZzB & 1048575));
                    }
                    break;
                case 14:
                    if (zzO(obj, i)) {
                        zzewVar.zzy(i2, zzeo.zzd(obj, iZzB & 1048575));
                    }
                    break;
                case 15:
                    if (zzO(obj, i)) {
                        zzewVar.zzA(i2, zzeo.zzc(obj, iZzB & 1048575));
                    }
                    break;
                case 16:
                    if (zzO(obj, i)) {
                        zzewVar.zzC(i2, zzeo.zzd(obj, iZzB & 1048575));
                    }
                    break;
                case 17:
                    if (zzO(obj, i)) {
                        zzewVar.zzq(i2, zzeo.zzf(obj, iZzB & 1048575), zzE(i));
                    }
                    break;
                case 18:
                    zzdp.zzJ(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 19:
                    zzdp.zzN(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 20:
                    zzdp.zzQ(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 21:
                    zzdp.zzY(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 22:
                    zzdp.zzP(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 23:
                    zzdp.zzM(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 24:
                    zzdp.zzL(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 25:
                    zzdp.zzH(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 26:
                    zzdp.zzW(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar);
                    break;
                case 27:
                    zzdp.zzR(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, zzE(i));
                    break;
                case 28:
                    zzdp.zzI(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar);
                    break;
                case 29:
                    zzdp.zzX(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 30:
                    zzdp.zzK(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 31:
                    zzdp.zzS(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 32:
                    zzdp.zzT(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 33:
                    zzdp.zzU(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 34:
                    zzdp.zzV(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, false);
                    break;
                case 35:
                    zzdp.zzJ(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 36:
                    zzdp.zzN(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 37:
                    zzdp.zzQ(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 38:
                    zzdp.zzY(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 39:
                    zzdp.zzP(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 40:
                    zzdp.zzM(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 41:
                    zzdp.zzL(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 42:
                    zzdp.zzH(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 43:
                    zzdp.zzX(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 44:
                    zzdp.zzK(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 45:
                    zzdp.zzS(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 46:
                    zzdp.zzT(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 47:
                    zzdp.zzU(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 48:
                    zzdp.zzV(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, true);
                    break;
                case 49:
                    zzdp.zzO(i2, (List) zzeo.zzf(obj, iZzB & 1048575), zzewVar, zzE(i));
                    break;
                case 50:
                    zzM(zzewVar, i2, zzeo.zzf(obj, iZzB & 1048575), i);
                    break;
                case 51:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzf(i2, zzn(obj, iZzB & 1048575));
                    }
                    break;
                case 52:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzo(i2, zzo(obj, iZzB & 1048575));
                    }
                    break;
                case 53:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzt(i2, zzC(obj, iZzB & 1048575));
                    }
                    break;
                case 54:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzJ(i2, zzC(obj, iZzB & 1048575));
                    }
                    break;
                case 55:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzr(i2, zzr(obj, iZzB & 1048575));
                    }
                    break;
                case 56:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzm(i2, zzC(obj, iZzB & 1048575));
                    }
                    break;
                case 57:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzk(i2, zzr(obj, iZzB & 1048575));
                    }
                    break;
                case 58:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzb(i2, zzS(obj, iZzB & 1048575));
                    }
                    break;
                case 59:
                    if (zzR(obj, i2, i)) {
                        zzT(i2, zzeo.zzf(obj, iZzB & 1048575), zzewVar);
                    }
                    break;
                case 60:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzv(i2, zzeo.zzf(obj, iZzB & 1048575), zzE(i));
                    }
                    break;
                case 61:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzd(i2, (zzaw) zzeo.zzf(obj, iZzB & 1048575));
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzH(i2, zzr(obj, iZzB & 1048575));
                    }
                    break;
                case 63:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzi(i2, zzr(obj, iZzB & 1048575));
                    }
                    break;
                case 64:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzw(i2, zzr(obj, iZzB & 1048575));
                    }
                    break;
                case 65:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzy(i2, zzC(obj, iZzB & 1048575));
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzA(i2, zzr(obj, iZzB & 1048575));
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzC(i2, zzC(obj, iZzB & 1048575));
                    }
                    break;
                case 68:
                    if (zzR(obj, i2, i)) {
                        zzewVar.zzq(i2, zzeo.zzf(obj, iZzB & 1048575), zzE(i));
                    }
                    break;
            }
        }
        zzee zzeeVar = this.zzn;
        zzeeVar.zzi(zzeeVar.zzc(obj), zzewVar);
    }

    @Override // com.google.android.gms.internal.wearable.zzdn
    public final boolean zzj(Object obj, Object obj2) {
        boolean zZzZ;
        int length = this.zzc.length;
        for (int i = 0; i < length; i += 3) {
            int iZzB = zzB(i);
            long j = iZzB & 1048575;
            switch (zzA(iZzB)) {
                case 0:
                    if (!zzN(obj, obj2, i) || Double.doubleToLongBits(zzeo.zza(obj, j)) != Double.doubleToLongBits(zzeo.zza(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 1:
                    if (!zzN(obj, obj2, i) || Float.floatToIntBits(zzeo.zzb(obj, j)) != Float.floatToIntBits(zzeo.zzb(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 2:
                    if (!zzN(obj, obj2, i) || zzeo.zzd(obj, j) != zzeo.zzd(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 3:
                    if (!zzN(obj, obj2, i) || zzeo.zzd(obj, j) != zzeo.zzd(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 4:
                    if (!zzN(obj, obj2, i) || zzeo.zzc(obj, j) != zzeo.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 5:
                    if (!zzN(obj, obj2, i) || zzeo.zzd(obj, j) != zzeo.zzd(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 6:
                    if (!zzN(obj, obj2, i) || zzeo.zzc(obj, j) != zzeo.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 7:
                    if (!zzN(obj, obj2, i) || zzeo.zzw(obj, j) != zzeo.zzw(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 8:
                    if (!zzN(obj, obj2, i) || !zzdp.zzZ(zzeo.zzf(obj, j), zzeo.zzf(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 9:
                    if (!zzN(obj, obj2, i) || !zzdp.zzZ(zzeo.zzf(obj, j), zzeo.zzf(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 10:
                    if (!zzN(obj, obj2, i) || !zzdp.zzZ(zzeo.zzf(obj, j), zzeo.zzf(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 11:
                    if (!zzN(obj, obj2, i) || zzeo.zzc(obj, j) != zzeo.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 12:
                    if (!zzN(obj, obj2, i) || zzeo.zzc(obj, j) != zzeo.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 13:
                    if (!zzN(obj, obj2, i) || zzeo.zzc(obj, j) != zzeo.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 14:
                    if (!zzN(obj, obj2, i) || zzeo.zzd(obj, j) != zzeo.zzd(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 15:
                    if (!zzN(obj, obj2, i) || zzeo.zzc(obj, j) != zzeo.zzc(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 16:
                    if (!zzN(obj, obj2, i) || zzeo.zzd(obj, j) != zzeo.zzd(obj2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 17:
                    if (!zzN(obj, obj2, i) || !zzdp.zzZ(zzeo.zzf(obj, j), zzeo.zzf(obj2, j))) {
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
                    zZzZ = zzdp.zzZ(zzeo.zzf(obj, j), zzeo.zzf(obj2, j));
                    break;
                case 50:
                    zZzZ = zzdp.zzZ(zzeo.zzf(obj, j), zzeo.zzf(obj2, j));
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
                    long jZzy = zzy(i) & 1048575;
                    if (zzeo.zzc(obj, jZzy) != zzeo.zzc(obj2, jZzy) || !zzdp.zzZ(zzeo.zzf(obj, j), zzeo.zzf(obj2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                default:
                    break;
            }
            if (!zZzZ) {
                return false;
            }
        }
        if (!this.zzn.zzc(obj).equals(this.zzn.zzc(obj2))) {
            return false;
        }
        if (!this.zzh) {
            return true;
        }
        this.zzo.zza(obj);
        this.zzo.zza(obj2);
        throw null;
    }

    /* JADX WARN: Removed duplicated region for block: B:42:0x00a0  */
    @Override // com.google.android.gms.internal.wearable.zzdn
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final boolean zzk(java.lang.Object r19) {
        /*
            Method dump skipped, instruction units count: 246
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.wearable.zzdf.zzk(java.lang.Object):boolean");
    }

    @Override // com.google.android.gms.internal.wearable.zzdn
    public final void zzg(Object obj, Object obj2) {
        obj2.getClass();
        for (int i = 0; i < this.zzc.length; i += 3) {
            int iZzB = zzB(i);
            long j = 1048575 & iZzB;
            int i2 = this.zzc[i];
            switch (zzA(iZzB)) {
                case 0:
                    if (zzO(obj2, i)) {
                        zzeo.zzo(obj, j, zzeo.zza(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 1:
                    if (zzO(obj2, i)) {
                        zzeo.zzp(obj, j, zzeo.zzb(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 2:
                    if (zzO(obj2, i)) {
                        zzeo.zzr(obj, j, zzeo.zzd(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 3:
                    if (zzO(obj2, i)) {
                        zzeo.zzr(obj, j, zzeo.zzd(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 4:
                    if (zzO(obj2, i)) {
                        zzeo.zzq(obj, j, zzeo.zzc(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 5:
                    if (zzO(obj2, i)) {
                        zzeo.zzr(obj, j, zzeo.zzd(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 6:
                    if (zzO(obj2, i)) {
                        zzeo.zzq(obj, j, zzeo.zzc(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 7:
                    if (zzO(obj2, i)) {
                        zzeo.zzm(obj, j, zzeo.zzw(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 8:
                    if (zzO(obj2, i)) {
                        zzeo.zzs(obj, j, zzeo.zzf(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 9:
                    zzH(obj, obj2, i);
                    break;
                case 10:
                    if (zzO(obj2, i)) {
                        zzeo.zzs(obj, j, zzeo.zzf(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 11:
                    if (zzO(obj2, i)) {
                        zzeo.zzq(obj, j, zzeo.zzc(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 12:
                    if (zzO(obj2, i)) {
                        zzeo.zzq(obj, j, zzeo.zzc(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 13:
                    if (zzO(obj2, i)) {
                        zzeo.zzq(obj, j, zzeo.zzc(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 14:
                    if (zzO(obj2, i)) {
                        zzeo.zzr(obj, j, zzeo.zzd(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 15:
                    if (zzO(obj2, i)) {
                        zzeo.zzq(obj, j, zzeo.zzc(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 16:
                    if (zzO(obj2, i)) {
                        zzeo.zzr(obj, j, zzeo.zzd(obj2, j));
                        zzJ(obj, i);
                    }
                    break;
                case 17:
                    zzH(obj, obj2, i);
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
                    this.zzm.zzb(obj, obj2, j);
                    break;
                case 50:
                    zzdp.zzaa(this.zzq, obj, obj2, j);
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
                    if (zzR(obj2, i2, i)) {
                        zzeo.zzs(obj, j, zzeo.zzf(obj2, j));
                        zzK(obj, i2, i);
                    }
                    break;
                case 60:
                    zzI(obj, obj2, i);
                    break;
                case 61:
                case Place.TYPE_MOSQUE /* 62 */:
                case 63:
                case 64:
                case 65:
                case Place.TYPE_MUSEUM /* 66 */:
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzR(obj2, i2, i)) {
                        zzeo.zzs(obj, j, zzeo.zzf(obj2, j));
                        zzK(obj, i2, i);
                    }
                    break;
                case 68:
                    zzI(obj, obj2, i);
                    break;
            }
        }
        zzdp.zzF(this.zzn, obj, obj2);
        if (this.zzh) {
            zzdp.zzE(this.zzo, obj, obj2);
        }
    }
}
