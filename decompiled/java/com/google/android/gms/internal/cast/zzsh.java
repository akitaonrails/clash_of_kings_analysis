package com.google.android.gms.internal.cast;

import java.io.IOException;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzsh {
    private static final Class zza;
    private static final zzsw zzb;
    private static final zzsw zzc;
    private static final zzsw zzd;

    static {
        Class<?> cls;
        try {
            cls = Class.forName("com.google.protobuf.GeneratedMessage");
        } catch (Throwable unused) {
            cls = null;
        }
        zza = cls;
        zzb = zzZ(false);
        zzc = zzZ(true);
        zzd = new zzsy();
    }

    public static zzsw zzA() {
        return zzc;
    }

    public static zzsw zzB() {
        return zzd;
    }

    static void zzC(zzqc zzqcVar, Object obj, Object obj2) {
        zzqcVar.zza(obj2);
        throw null;
    }

    static void zzD(zzsw zzswVar, Object obj, Object obj2) {
        zzswVar.zzf(obj, zzswVar.zzd(zzswVar.zzc(obj), zzswVar.zzc(obj2)));
    }

    public static void zzE(Class cls) {
        Class cls2;
        if (!zzqm.class.isAssignableFrom(cls) && (cls2 = zza) != null && !cls2.isAssignableFrom(cls)) {
            throw new IllegalArgumentException("Message classes must extend GeneratedMessage or GeneratedMessageLite");
        }
    }

    public static void zzF(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzc(i, list, z);
    }

    public static void zzG(int i, List list, zztn zztnVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zze(i, list);
    }

    public static void zzH(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzg(i, list, z);
    }

    public static void zzI(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzi(i, list, z);
    }

    public static void zzJ(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzk(i, list, z);
    }

    public static void zzK(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzm(i, list, z);
    }

    public static void zzL(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzo(i, list, z);
    }

    public static void zzM(int i, List list, zztn zztnVar, zzsf zzsfVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        for (int i2 = 0; i2 < list.size(); i2++) {
            ((zzqa) zztnVar).zzp(i, list.get(i2), zzsfVar);
        }
    }

    public static void zzN(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzr(i, list, z);
    }

    public static void zzO(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzt(i, list, z);
    }

    public static void zzP(int i, List list, zztn zztnVar, zzsf zzsfVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        for (int i2 = 0; i2 < list.size(); i2++) {
            ((zzqa) zztnVar).zzu(i, list.get(i2), zzsfVar);
        }
    }

    public static void zzQ(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzw(i, list, z);
    }

    public static void zzR(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzy(i, list, z);
    }

    public static void zzS(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzA(i, list, z);
    }

    public static void zzT(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzC(i, list, z);
    }

    public static void zzU(int i, List list, zztn zztnVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzE(i, list);
    }

    public static void zzV(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzG(i, list, z);
    }

    public static void zzW(int i, List list, zztn zztnVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zztnVar.zzI(i, list, z);
    }

    static boolean zzX(Object obj, Object obj2) {
        if (obj != obj2) {
            return obj != null && obj.equals(obj2);
        }
        return true;
    }

    static void zzY(zzrp zzrpVar, Object obj, Object obj2, long j) {
        zzro zzroVarZza = (zzro) zztg.zzf(obj, j);
        zzro zzroVar = (zzro) zztg.zzf(obj2, j);
        if (!zzroVar.isEmpty()) {
            if (!zzroVarZza.zzd()) {
                zzroVarZza = zzroVarZza.zza();
            }
            zzroVarZza.zzc(zzroVar);
        }
        zztg.zzs(obj, j, zzroVarZza);
    }

    private static zzsw zzZ(boolean z) {
        Class<?> cls;
        try {
            cls = Class.forName("com.google.protobuf.UnknownFieldSetSchema");
        } catch (Throwable unused) {
            cls = null;
        }
        if (cls == null) {
            return null;
        }
        try {
            return (zzsw) cls.getConstructor(Boolean.TYPE).newInstance(Boolean.valueOf(z));
        } catch (Throwable unused2) {
            return null;
        }
    }

    static int zza(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzpz.zzA(i << 3) + 1);
    }

    static int zzb(List list) {
        return list.size();
    }

    static int zzc(int i, List list) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzz = size * zzpz.zzz(i);
        for (int i2 = 0; i2 < list.size(); i2++) {
            iZzz += zzpz.zzt((zzpr) list.get(i2));
        }
        return iZzz;
    }

    static int zzd(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zze(list) + (size * zzpz.zzz(i));
    }

    static int zze(List list) {
        int iZzv;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzqn) {
            zzqn zzqnVar = (zzqn) list;
            iZzv = 0;
            while (i < size) {
                iZzv += zzpz.zzv(zzqnVar.zzd(i));
                i++;
            }
        } else {
            iZzv = 0;
            while (i < size) {
                iZzv += zzpz.zzv(((Integer) list.get(i)).intValue());
                i++;
            }
        }
        return iZzv;
    }

    static int zzf(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzpz.zzA(i << 3) + 4);
    }

    static int zzg(List list) {
        return list.size() * 4;
    }

    static int zzh(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzpz.zzA(i << 3) + 8);
    }

    static int zzi(List list) {
        return list.size() * 8;
    }

    static int zzj(int i, List list, zzsf zzsfVar) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzu = 0;
        for (int i2 = 0; i2 < size; i2++) {
            iZzu += zzpz.zzu(i, (zzru) list.get(i2), zzsfVar);
        }
        return iZzu;
    }

    static int zzk(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzl(list) + (size * zzpz.zzz(i));
    }

    static int zzl(List list) {
        int iZzv;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzqn) {
            zzqn zzqnVar = (zzqn) list;
            iZzv = 0;
            while (i < size) {
                iZzv += zzpz.zzv(zzqnVar.zzd(i));
                i++;
            }
        } else {
            iZzv = 0;
            while (i < size) {
                iZzv += zzpz.zzv(((Integer) list.get(i)).intValue());
                i++;
            }
        }
        return iZzv;
    }

    static int zzm(int i, List list, boolean z) {
        if (list.size() == 0) {
            return 0;
        }
        return zzn(list) + (list.size() * zzpz.zzz(i));
    }

    static int zzn(List list) {
        int iZzB;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzrj) {
            zzrj zzrjVar = (zzrj) list;
            iZzB = 0;
            while (i < size) {
                iZzB += zzpz.zzB(zzrjVar.zzd(i));
                i++;
            }
        } else {
            iZzB = 0;
            while (i < size) {
                iZzB += zzpz.zzB(((Long) list.get(i)).longValue());
                i++;
            }
        }
        return iZzB;
    }

    static int zzo(int i, Object obj, zzsf zzsfVar) {
        if (!(obj instanceof zzra)) {
            return zzpz.zzA(i << 3) + zzpz.zzx((zzru) obj, zzsfVar);
        }
        int iZzA = zzpz.zzA(i << 3);
        int iZza = ((zzra) obj).zza();
        return iZzA + zzpz.zzA(iZza) + iZza;
    }

    static int zzp(int i, List list, zzsf zzsfVar) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzz = zzpz.zzz(i) * size;
        for (int i2 = 0; i2 < size; i2++) {
            Object obj = list.get(i2);
            iZzz += obj instanceof zzra ? zzpz.zzw((zzra) obj) : zzpz.zzx((zzru) obj, zzsfVar);
        }
        return iZzz;
    }

    static int zzq(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzr(list) + (size * zzpz.zzz(i));
    }

    static int zzr(List list) {
        int iZzA;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzqn) {
            zzqn zzqnVar = (zzqn) list;
            iZzA = 0;
            while (i < size) {
                int iZzd = zzqnVar.zzd(i);
                iZzA += zzpz.zzA((iZzd >> 31) ^ (iZzd + iZzd));
                i++;
            }
        } else {
            iZzA = 0;
            while (i < size) {
                int iIntValue = ((Integer) list.get(i)).intValue();
                iZzA += zzpz.zzA((iIntValue >> 31) ^ (iIntValue + iIntValue));
                i++;
            }
        }
        return iZzA;
    }

    static int zzs(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzt(list) + (size * zzpz.zzz(i));
    }

    static int zzt(List list) {
        int iZzB;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzrj) {
            zzrj zzrjVar = (zzrj) list;
            iZzB = 0;
            while (i < size) {
                long jZzd = zzrjVar.zzd(i);
                iZzB += zzpz.zzB((jZzd >> 63) ^ (jZzd + jZzd));
                i++;
            }
        } else {
            iZzB = 0;
            while (i < size) {
                long jLongValue = ((Long) list.get(i)).longValue();
                iZzB += zzpz.zzB((jLongValue >> 63) ^ (jLongValue + jLongValue));
                i++;
            }
        }
        return iZzB;
    }

    static int zzu(int i, List list) {
        int size = list.size();
        int i2 = 0;
        if (size == 0) {
            return 0;
        }
        int iZzz = zzpz.zzz(i) * size;
        if (list instanceof zzrc) {
            zzrc zzrcVar = (zzrc) list;
            while (i2 < size) {
                Object objZze = zzrcVar.zze(i2);
                iZzz += objZze instanceof zzpr ? zzpz.zzt((zzpr) objZze) : zzpz.zzy((String) objZze);
                i2++;
            }
        } else {
            while (i2 < size) {
                Object obj = list.get(i2);
                iZzz += obj instanceof zzpr ? zzpz.zzt((zzpr) obj) : zzpz.zzy((String) obj);
                i2++;
            }
        }
        return iZzz;
    }

    static int zzv(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzw(list) + (size * zzpz.zzz(i));
    }

    static int zzw(List list) {
        int iZzA;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzqn) {
            zzqn zzqnVar = (zzqn) list;
            iZzA = 0;
            while (i < size) {
                iZzA += zzpz.zzA(zzqnVar.zzd(i));
                i++;
            }
        } else {
            iZzA = 0;
            while (i < size) {
                iZzA += zzpz.zzA(((Integer) list.get(i)).intValue());
                i++;
            }
        }
        return iZzA;
    }

    static int zzx(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzy(list) + (size * zzpz.zzz(i));
    }

    static int zzy(List list) {
        int iZzB;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzrj) {
            zzrj zzrjVar = (zzrj) list;
            iZzB = 0;
            while (i < size) {
                iZzB += zzpz.zzB(zzrjVar.zzd(i));
                i++;
            }
        } else {
            iZzB = 0;
            while (i < size) {
                iZzB += zzpz.zzB(((Long) list.get(i)).longValue());
                i++;
            }
        }
        return iZzB;
    }

    public static zzsw zzz() {
        return zzb;
    }
}
