package com.google.android.gms.internal.contextmanager;

import java.io.IOException;
import java.util.Iterator;
import java.util.List;
import java.util.RandomAccess;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzob {
    private static final Class<?> zza;
    private static final zzon<?, ?> zzb;
    private static final zzon<?, ?> zzc;
    private static final zzon<?, ?> zzd;

    static {
        Class<?> cls;
        try {
            cls = Class.forName("com.google.protobuf.GeneratedMessage");
        } catch (Throwable unused) {
            cls = null;
        }
        zza = cls;
        zzb = zzab(false);
        zzc = zzab(true);
        zzd = new zzop();
    }

    public static zzon<?, ?> zzA() {
        return zzc;
    }

    public static zzon<?, ?> zzB() {
        return zzd;
    }

    static <UT, UB> UB zzC(int i, List<Integer> list, zzmj zzmjVar, UB ub, zzon<UT, UB> zzonVar) {
        if (zzmjVar == null) {
            return ub;
        }
        if (list instanceof RandomAccess) {
            int size = list.size();
            int i2 = 0;
            for (int i3 = 0; i3 < size; i3++) {
                Integer num = list.get(i3);
                int iIntValue = num.intValue();
                if (zzmjVar.zza(iIntValue)) {
                    if (i3 != i2) {
                        list.set(i2, num);
                    }
                    i2++;
                } else {
                    ub = (UB) zzD(i, iIntValue, ub, zzonVar);
                }
            }
            if (i2 != size) {
                list.subList(i2, size).clear();
                return ub;
            }
        } else {
            Iterator<Integer> it = list.iterator();
            while (it.hasNext()) {
                int iIntValue2 = it.next().intValue();
                if (!zzmjVar.zza(iIntValue2)) {
                    ub = (UB) zzD(i, iIntValue2, ub, zzonVar);
                    it.remove();
                }
            }
        }
        return ub;
    }

    static <UT, UB> UB zzD(int i, int i2, UB ub, zzon<UT, UB> zzonVar) {
        if (ub == null) {
            ub = zzonVar.zze();
        }
        zzonVar.zzf(ub, i, i2);
        return ub;
    }

    static <T, FT extends zzlt<FT>> void zzE(zzlq<FT> zzlqVar, T t, T t2) {
        zzlu<T> zzluVarZzb = zzlqVar.zzb(t2);
        if (zzluVarZzb.zza.isEmpty()) {
            return;
        }
        zzlqVar.zzc(t).zzh(zzluVarZzb);
    }

    static <T, UT, UB> void zzF(zzon<UT, UB> zzonVar, T t, T t2) {
        zzonVar.zzh(t, zzonVar.zzd(zzonVar.zzc(t), zzonVar.zzc(t2)));
    }

    public static void zzG(Class<?> cls) {
        Class<?> cls2;
        if (!zzmf.class.isAssignableFrom(cls) && (cls2 = zza) != null && !cls2.isAssignableFrom(cls)) {
            throw new IllegalArgumentException("Message classes must extend GeneratedMessage or GeneratedMessageLite");
        }
    }

    static boolean zzH(Object obj, Object obj2) {
        if (obj != obj2) {
            return obj != null && obj.equals(obj2);
        }
        return true;
    }

    static <T> void zzI(zzni zzniVar, T t, T t2, long j) {
        zzox.zzs(t, j, zzni.zzb(zzox.zzf(t, j), zzox.zzf(t2, j)));
    }

    public static void zzJ(int i, List<Boolean> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzc(i, list, z);
    }

    public static void zzK(int i, List<zzld> list, zzll zzllVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zze(i, list);
    }

    public static void zzL(int i, List<Double> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzg(i, list, z);
    }

    public static void zzM(int i, List<Integer> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzj(i, list, z);
    }

    public static void zzN(int i, List<Integer> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzl(i, list, z);
    }

    public static void zzO(int i, List<Long> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzn(i, list, z);
    }

    public static void zzP(int i, List<Float> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzp(i, list, z);
    }

    public static void zzQ(int i, List<?> list, zzll zzllVar, zznz zznzVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        for (int i2 = 0; i2 < list.size(); i2++) {
            zzllVar.zzq(i, list.get(i2), zznzVar);
        }
    }

    public static void zzR(int i, List<Integer> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzs(i, list, z);
    }

    public static void zzS(int i, List<Long> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzu(i, list, z);
    }

    public static void zzT(int i, List<?> list, zzll zzllVar, zznz zznzVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        for (int i2 = 0; i2 < list.size(); i2++) {
            zzllVar.zzv(i, list.get(i2), zznzVar);
        }
    }

    public static void zzU(int i, List<Integer> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzy(i, list, z);
    }

    public static void zzV(int i, List<Long> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzA(i, list, z);
    }

    public static void zzW(int i, List<Integer> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzC(i, list, z);
    }

    public static void zzX(int i, List<Long> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzE(i, list, z);
    }

    public static void zzY(int i, List<String> list, zzll zzllVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzH(i, list);
    }

    public static void zzZ(int i, List<Integer> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzJ(i, list, z);
    }

    static int zza(int i, List<?> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzlk.zzD(i << 3) + 1);
    }

    public static void zzaa(int i, List<Long> list, zzll zzllVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzllVar.zzL(i, list, z);
    }

    private static zzon<?, ?> zzab(boolean z) {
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
            return (zzon) cls.getConstructor(Boolean.TYPE).newInstance(Boolean.valueOf(z));
        } catch (Throwable unused2) {
            return null;
        }
    }

    static int zzb(List<?> list) {
        return list.size();
    }

    static int zzc(int i, List<zzld> list) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzC = size * zzlk.zzC(i);
        for (int i2 = 0; i2 < list.size(); i2++) {
            iZzC += zzlk.zzu(list.get(i2));
        }
        return iZzC;
    }

    static int zzd(int i, List<Integer> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zze(list) + (size * zzlk.zzC(i));
    }

    static int zze(List<Integer> list) {
        int iZzx;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzmg) {
            zzmg zzmgVar = (zzmg) list;
            iZzx = 0;
            while (i < size) {
                iZzx += zzlk.zzx(zzmgVar.zze(i));
                i++;
            }
        } else {
            iZzx = 0;
            while (i < size) {
                iZzx += zzlk.zzx(list.get(i).intValue());
                i++;
            }
        }
        return iZzx;
    }

    static int zzf(int i, List<?> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzlk.zzD(i << 3) + 4);
    }

    static int zzg(List<?> list) {
        return list.size() * 4;
    }

    static int zzh(int i, List<?> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzlk.zzD(i << 3) + 8);
    }

    static int zzi(List<?> list) {
        return list.size() * 8;
    }

    static int zzj(int i, List<zznn> list, zznz zznzVar) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzv = 0;
        for (int i2 = 0; i2 < size; i2++) {
            iZzv += zzlk.zzv(i, list.get(i2), zznzVar);
        }
        return iZzv;
    }

    static int zzk(int i, List<Integer> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzl(list) + (size * zzlk.zzC(i));
    }

    static int zzl(List<Integer> list) {
        int iZzx;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzmg) {
            zzmg zzmgVar = (zzmg) list;
            iZzx = 0;
            while (i < size) {
                iZzx += zzlk.zzx(zzmgVar.zze(i));
                i++;
            }
        } else {
            iZzx = 0;
            while (i < size) {
                iZzx += zzlk.zzx(list.get(i).intValue());
                i++;
            }
        }
        return iZzx;
    }

    static int zzm(int i, List<Long> list, boolean z) {
        if (list.size() == 0) {
            return 0;
        }
        return zzn(list) + (list.size() * zzlk.zzC(i));
    }

    static int zzn(List<Long> list) {
        int iZzE;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zznc) {
            zznc zzncVar = (zznc) list;
            iZzE = 0;
            while (i < size) {
                iZzE += zzlk.zzE(zzncVar.zze(i));
                i++;
            }
        } else {
            iZzE = 0;
            while (i < size) {
                iZzE += zzlk.zzE(list.get(i).longValue());
                i++;
            }
        }
        return iZzE;
    }

    static int zzo(int i, Object obj, zznz zznzVar) {
        if (!(obj instanceof zzmv)) {
            return zzlk.zzD(i << 3) + zzlk.zzA((zznn) obj, zznzVar);
        }
        int iZzD = zzlk.zzD(i << 3);
        int iZza = ((zzmv) obj).zza();
        return iZzD + zzlk.zzD(iZza) + iZza;
    }

    static int zzp(int i, List<?> list, zznz zznzVar) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzC = zzlk.zzC(i) * size;
        for (int i2 = 0; i2 < size; i2++) {
            Object obj = list.get(i2);
            iZzC += obj instanceof zzmv ? zzlk.zzy((zzmv) obj) : zzlk.zzA((zznn) obj, zznzVar);
        }
        return iZzC;
    }

    static int zzq(int i, List<Integer> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzr(list) + (size * zzlk.zzC(i));
    }

    static int zzr(List<Integer> list) {
        int iZzD;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzmg) {
            zzmg zzmgVar = (zzmg) list;
            iZzD = 0;
            while (i < size) {
                int iZze = zzmgVar.zze(i);
                iZzD += zzlk.zzD((iZze >> 31) ^ (iZze + iZze));
                i++;
            }
        } else {
            iZzD = 0;
            while (i < size) {
                int iIntValue = list.get(i).intValue();
                iZzD += zzlk.zzD((iIntValue >> 31) ^ (iIntValue + iIntValue));
                i++;
            }
        }
        return iZzD;
    }

    static int zzs(int i, List<Long> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzt(list) + (size * zzlk.zzC(i));
    }

    static int zzt(List<Long> list) {
        int iZzE;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zznc) {
            zznc zzncVar = (zznc) list;
            iZzE = 0;
            while (i < size) {
                long jZze = zzncVar.zze(i);
                iZzE += zzlk.zzE((jZze >> 63) ^ (jZze + jZze));
                i++;
            }
        } else {
            iZzE = 0;
            while (i < size) {
                long jLongValue = list.get(i).longValue();
                iZzE += zzlk.zzE((jLongValue >> 63) ^ (jLongValue + jLongValue));
                i++;
            }
        }
        return iZzE;
    }

    static int zzu(int i, List<?> list) {
        int size = list.size();
        int i2 = 0;
        if (size == 0) {
            return 0;
        }
        int iZzC = zzlk.zzC(i) * size;
        if (list instanceof zzmx) {
            zzmx zzmxVar = (zzmx) list;
            while (i2 < size) {
                Object objZzf = zzmxVar.zzf(i2);
                iZzC += objZzf instanceof zzld ? zzlk.zzu((zzld) objZzf) : zzlk.zzB((String) objZzf);
                i2++;
            }
        } else {
            while (i2 < size) {
                Object obj = list.get(i2);
                iZzC += obj instanceof zzld ? zzlk.zzu((zzld) obj) : zzlk.zzB((String) obj);
                i2++;
            }
        }
        return iZzC;
    }

    static int zzv(int i, List<Integer> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzw(list) + (size * zzlk.zzC(i));
    }

    static int zzw(List<Integer> list) {
        int iZzD;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzmg) {
            zzmg zzmgVar = (zzmg) list;
            iZzD = 0;
            while (i < size) {
                iZzD += zzlk.zzD(zzmgVar.zze(i));
                i++;
            }
        } else {
            iZzD = 0;
            while (i < size) {
                iZzD += zzlk.zzD(list.get(i).intValue());
                i++;
            }
        }
        return iZzD;
    }

    static int zzx(int i, List<Long> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzy(list) + (size * zzlk.zzC(i));
    }

    static int zzy(List<Long> list) {
        int iZzE;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zznc) {
            zznc zzncVar = (zznc) list;
            iZzE = 0;
            while (i < size) {
                iZzE += zzlk.zzE(zzncVar.zze(i));
                i++;
            }
        } else {
            iZzE = 0;
            while (i < size) {
                iZzE += zzlk.zzE(list.get(i).longValue());
                i++;
            }
        }
        return iZzE;
    }

    public static zzon<?, ?> zzz() {
        return zzb;
    }
}
