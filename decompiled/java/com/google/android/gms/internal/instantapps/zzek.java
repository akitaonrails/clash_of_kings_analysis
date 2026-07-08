package com.google.android.gms.internal.instantapps;

import java.io.IOException;
import java.util.Iterator;
import java.util.List;
import java.util.RandomAccess;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzek {
    private static final Class<?> zza;
    private static final zzew<?, ?> zzb;
    private static final zzew<?, ?> zzc;
    private static final zzew<?, ?> zzd;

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
        zzd = new zzey();
    }

    public static zzew<?, ?> zzA() {
        return zzc;
    }

    public static zzew<?, ?> zzB() {
        return zzd;
    }

    static <UT, UB> UB zzC(int i, List<Integer> list, zzcy zzcyVar, UB ub, zzew<UT, UB> zzewVar) {
        if (zzcyVar == null) {
            return ub;
        }
        if (list instanceof RandomAccess) {
            int size = list.size();
            int i2 = 0;
            for (int i3 = 0; i3 < size; i3++) {
                Integer num = list.get(i3);
                int iIntValue = num.intValue();
                if (zzcyVar.zza(iIntValue)) {
                    if (i3 != i2) {
                        list.set(i2, num);
                    }
                    i2++;
                } else {
                    ub = (UB) zzD(i, iIntValue, ub, zzewVar);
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
                if (!zzcyVar.zza(iIntValue2)) {
                    ub = (UB) zzD(i, iIntValue2, ub, zzewVar);
                    it.remove();
                }
            }
        }
        return ub;
    }

    static <UT, UB> UB zzD(int i, int i2, UB ub, zzew<UT, UB> zzewVar) {
        if (ub == null) {
            ub = zzewVar.zze();
        }
        zzewVar.zzf(ub, i, i2);
        return ub;
    }

    static <T, FT extends zzcm<FT>> void zzE(zzcj<FT> zzcjVar, T t, T t2) {
        zzcjVar.zza(t2);
        throw null;
    }

    static <T, UT, UB> void zzF(zzew<UT, UB> zzewVar, T t, T t2) {
        zzewVar.zzh(t, zzewVar.zzd(zzewVar.zzc(t), zzewVar.zzc(t2)));
    }

    public static void zzG(Class<?> cls) {
        Class<?> cls2;
        if (!zzcu.class.isAssignableFrom(cls) && (cls2 = zza) != null && !cls2.isAssignableFrom(cls)) {
            throw new IllegalArgumentException("Message classes must extend GeneratedMessage or GeneratedMessageLite");
        }
    }

    static boolean zzH(Object obj, Object obj2) {
        if (obj != obj2) {
            return obj != null && obj.equals(obj2);
        }
        return true;
    }

    static <T> void zzI(zzds zzdsVar, T t, T t2, long j) {
        zzfg.zzs(t, j, zzds.zzb(zzfg.zzf(t, j), zzfg.zzf(t2, j)));
    }

    public static void zzJ(int i, List<Boolean> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzc(i, list, z);
    }

    public static void zzK(int i, List<zzbw> list, zzce zzceVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zze(i, list);
    }

    public static void zzL(int i, List<Double> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzg(i, list, z);
    }

    public static void zzM(int i, List<Integer> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzj(i, list, z);
    }

    public static void zzN(int i, List<Integer> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzl(i, list, z);
    }

    public static void zzO(int i, List<Long> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzn(i, list, z);
    }

    public static void zzP(int i, List<Float> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzp(i, list, z);
    }

    public static void zzQ(int i, List<?> list, zzce zzceVar, zzei zzeiVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        for (int i2 = 0; i2 < list.size(); i2++) {
            zzceVar.zzq(i, list.get(i2), zzeiVar);
        }
    }

    public static void zzR(int i, List<Integer> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzs(i, list, z);
    }

    public static void zzS(int i, List<Long> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzu(i, list, z);
    }

    public static void zzT(int i, List<?> list, zzce zzceVar, zzei zzeiVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        for (int i2 = 0; i2 < list.size(); i2++) {
            zzceVar.zzv(i, list.get(i2), zzeiVar);
        }
    }

    public static void zzU(int i, List<Integer> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzx(i, list, z);
    }

    public static void zzV(int i, List<Long> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzz(i, list, z);
    }

    public static void zzW(int i, List<Integer> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzB(i, list, z);
    }

    public static void zzX(int i, List<Long> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzD(i, list, z);
    }

    public static void zzY(int i, List<String> list, zzce zzceVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzG(i, list);
    }

    public static void zzZ(int i, List<Integer> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzI(i, list, z);
    }

    static int zza(int i, List<?> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzcd.zzA(i << 3) + 1);
    }

    public static void zzaa(int i, List<Long> list, zzce zzceVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzceVar.zzK(i, list, z);
    }

    private static zzew<?, ?> zzab(boolean z) {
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
            return (zzew) cls.getConstructor(Boolean.TYPE).newInstance(Boolean.valueOf(z));
        } catch (Throwable unused2) {
            return null;
        }
    }

    static int zzb(List<?> list) {
        return list.size();
    }

    static int zzc(int i, List<zzbw> list) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzz = size * zzcd.zzz(i);
        for (int i2 = 0; i2 < list.size(); i2++) {
            iZzz += zzcd.zzt(list.get(i2));
        }
        return iZzz;
    }

    static int zzd(int i, List<Integer> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zze(list) + (size * zzcd.zzz(i));
    }

    static int zze(List<Integer> list) {
        int iZzv;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzcv) {
            zzcv zzcvVar = (zzcv) list;
            iZzv = 0;
            while (i < size) {
                iZzv += zzcd.zzv(zzcvVar.zze(i));
                i++;
            }
        } else {
            iZzv = 0;
            while (i < size) {
                iZzv += zzcd.zzv(list.get(i).intValue());
                i++;
            }
        }
        return iZzv;
    }

    static int zzf(int i, List<?> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzcd.zzA(i << 3) + 4);
    }

    static int zzg(List<?> list) {
        return list.size() * 4;
    }

    static int zzh(int i, List<?> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzcd.zzA(i << 3) + 8);
    }

    static int zzi(List<?> list) {
        return list.size() * 8;
    }

    static int zzj(int i, List<zzdx> list, zzei zzeiVar) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzu = 0;
        for (int i2 = 0; i2 < size; i2++) {
            iZzu += zzcd.zzu(i, list.get(i2), zzeiVar);
        }
        return iZzu;
    }

    static int zzk(int i, List<Integer> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzl(list) + (size * zzcd.zzz(i));
    }

    static int zzl(List<Integer> list) {
        int iZzv;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzcv) {
            zzcv zzcvVar = (zzcv) list;
            iZzv = 0;
            while (i < size) {
                iZzv += zzcd.zzv(zzcvVar.zze(i));
                i++;
            }
        } else {
            iZzv = 0;
            while (i < size) {
                iZzv += zzcd.zzv(list.get(i).intValue());
                i++;
            }
        }
        return iZzv;
    }

    static int zzm(int i, List<Long> list, boolean z) {
        if (list.size() == 0) {
            return 0;
        }
        return zzn(list) + (list.size() * zzcd.zzz(i));
    }

    static int zzn(List<Long> list) {
        int iZzB;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzdm) {
            zzdm zzdmVar = (zzdm) list;
            iZzB = 0;
            while (i < size) {
                iZzB += zzcd.zzB(zzdmVar.zze(i));
                i++;
            }
        } else {
            iZzB = 0;
            while (i < size) {
                iZzB += zzcd.zzB(list.get(i).longValue());
                i++;
            }
        }
        return iZzB;
    }

    static int zzo(int i, Object obj, zzei zzeiVar) {
        if (!(obj instanceof zzdf)) {
            return zzcd.zzA(i << 3) + zzcd.zzx((zzdx) obj, zzeiVar);
        }
        int iZzA = zzcd.zzA(i << 3);
        int iZza = ((zzdf) obj).zza();
        return iZzA + zzcd.zzA(iZza) + iZza;
    }

    static int zzp(int i, List<?> list, zzei zzeiVar) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzz = zzcd.zzz(i) * size;
        for (int i2 = 0; i2 < size; i2++) {
            Object obj = list.get(i2);
            iZzz += obj instanceof zzdf ? zzcd.zzw((zzdf) obj) : zzcd.zzx((zzdx) obj, zzeiVar);
        }
        return iZzz;
    }

    static int zzq(int i, List<Integer> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzr(list) + (size * zzcd.zzz(i));
    }

    static int zzr(List<Integer> list) {
        int iZzA;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzcv) {
            zzcv zzcvVar = (zzcv) list;
            iZzA = 0;
            while (i < size) {
                int iZze = zzcvVar.zze(i);
                iZzA += zzcd.zzA((iZze >> 31) ^ (iZze + iZze));
                i++;
            }
        } else {
            iZzA = 0;
            while (i < size) {
                int iIntValue = list.get(i).intValue();
                iZzA += zzcd.zzA((iIntValue >> 31) ^ (iIntValue + iIntValue));
                i++;
            }
        }
        return iZzA;
    }

    static int zzs(int i, List<Long> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzt(list) + (size * zzcd.zzz(i));
    }

    static int zzt(List<Long> list) {
        int iZzB;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzdm) {
            zzdm zzdmVar = (zzdm) list;
            iZzB = 0;
            while (i < size) {
                long jZze = zzdmVar.zze(i);
                iZzB += zzcd.zzB((jZze >> 63) ^ (jZze + jZze));
                i++;
            }
        } else {
            iZzB = 0;
            while (i < size) {
                long jLongValue = list.get(i).longValue();
                iZzB += zzcd.zzB((jLongValue >> 63) ^ (jLongValue + jLongValue));
                i++;
            }
        }
        return iZzB;
    }

    static int zzu(int i, List<?> list) {
        int size = list.size();
        int i2 = 0;
        if (size == 0) {
            return 0;
        }
        int iZzz = zzcd.zzz(i) * size;
        if (list instanceof zzdh) {
            zzdh zzdhVar = (zzdh) list;
            while (i2 < size) {
                Object objZzf = zzdhVar.zzf(i2);
                iZzz += objZzf instanceof zzbw ? zzcd.zzt((zzbw) objZzf) : zzcd.zzy((String) objZzf);
                i2++;
            }
        } else {
            while (i2 < size) {
                Object obj = list.get(i2);
                iZzz += obj instanceof zzbw ? zzcd.zzt((zzbw) obj) : zzcd.zzy((String) obj);
                i2++;
            }
        }
        return iZzz;
    }

    static int zzv(int i, List<Integer> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzw(list) + (size * zzcd.zzz(i));
    }

    static int zzw(List<Integer> list) {
        int iZzA;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzcv) {
            zzcv zzcvVar = (zzcv) list;
            iZzA = 0;
            while (i < size) {
                iZzA += zzcd.zzA(zzcvVar.zze(i));
                i++;
            }
        } else {
            iZzA = 0;
            while (i < size) {
                iZzA += zzcd.zzA(list.get(i).intValue());
                i++;
            }
        }
        return iZzA;
    }

    static int zzx(int i, List<Long> list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzy(list) + (size * zzcd.zzz(i));
    }

    static int zzy(List<Long> list) {
        int iZzB;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzdm) {
            zzdm zzdmVar = (zzdm) list;
            iZzB = 0;
            while (i < size) {
                iZzB += zzcd.zzB(zzdmVar.zze(i));
                i++;
            }
        } else {
            iZzB = 0;
            while (i < size) {
                iZzB += zzcd.zzB(list.get(i).longValue());
                i++;
            }
        }
        return iZzB;
    }

    public static zzew<?, ?> zzz() {
        return zzb;
    }
}
