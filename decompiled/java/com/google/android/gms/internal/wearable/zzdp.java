package com.google.android.gms.internal.wearable;

import java.io.IOException;
import java.util.Iterator;
import java.util.List;
import java.util.RandomAccess;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdp {
    private static final Class zza;
    private static final zzee zzb;
    private static final zzee zzc;
    private static final zzee zzd;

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
        zzd = new zzeg();
    }

    public static zzee zzA() {
        return zzc;
    }

    public static zzee zzB() {
        return zzd;
    }

    static Object zzC(int i, List list, zzbz zzbzVar, Object obj, zzee zzeeVar) {
        if (zzbzVar == null) {
            return obj;
        }
        if (list instanceof RandomAccess) {
            int size = list.size();
            int i2 = 0;
            for (int i3 = 0; i3 < size; i3++) {
                Integer num = (Integer) list.get(i3);
                int iIntValue = num.intValue();
                if (zzbzVar.zza(iIntValue)) {
                    if (i3 != i2) {
                        list.set(i2, num);
                    }
                    i2++;
                } else {
                    obj = zzD(i, iIntValue, obj, zzeeVar);
                }
            }
            if (i2 != size) {
                list.subList(i2, size).clear();
                return obj;
            }
        } else {
            Iterator it = list.iterator();
            while (it.hasNext()) {
                int iIntValue2 = ((Integer) it.next()).intValue();
                if (!zzbzVar.zza(iIntValue2)) {
                    obj = zzD(i, iIntValue2, obj, zzeeVar);
                    it.remove();
                }
            }
        }
        return obj;
    }

    static Object zzD(int i, int i2, Object obj, zzee zzeeVar) {
        if (obj == null) {
            obj = zzeeVar.zze();
        }
        zzeeVar.zzf(obj, i, i2);
        return obj;
    }

    static void zzE(zzbk zzbkVar, Object obj, Object obj2) {
        zzbkVar.zza(obj2);
        throw null;
    }

    static void zzF(zzee zzeeVar, Object obj, Object obj2) {
        zzeeVar.zzh(obj, zzeeVar.zzd(zzeeVar.zzc(obj), zzeeVar.zzc(obj2)));
    }

    public static void zzG(Class cls) {
        Class cls2;
        if (!zzbv.class.isAssignableFrom(cls) && (cls2 = zza) != null && !cls2.isAssignableFrom(cls)) {
            throw new IllegalArgumentException("Message classes must extend GeneratedMessage or GeneratedMessageLite");
        }
    }

    public static void zzH(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzc(i, list, z);
    }

    public static void zzI(int i, List list, zzew zzewVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zze(i, list);
    }

    public static void zzJ(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzg(i, list, z);
    }

    public static void zzK(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzj(i, list, z);
    }

    public static void zzL(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzl(i, list, z);
    }

    public static void zzM(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzn(i, list, z);
    }

    public static void zzN(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzp(i, list, z);
    }

    public static void zzO(int i, List list, zzew zzewVar, zzdn zzdnVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        for (int i2 = 0; i2 < list.size(); i2++) {
            ((zzbf) zzewVar).zzq(i, list.get(i2), zzdnVar);
        }
    }

    public static void zzP(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzs(i, list, z);
    }

    public static void zzQ(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzu(i, list, z);
    }

    public static void zzR(int i, List list, zzew zzewVar, zzdn zzdnVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        for (int i2 = 0; i2 < list.size(); i2++) {
            ((zzbf) zzewVar).zzv(i, list.get(i2), zzdnVar);
        }
    }

    public static void zzS(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzx(i, list, z);
    }

    public static void zzT(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzz(i, list, z);
    }

    public static void zzU(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzB(i, list, z);
    }

    public static void zzV(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzD(i, list, z);
    }

    public static void zzW(int i, List list, zzew zzewVar) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzG(i, list);
    }

    public static void zzX(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzI(i, list, z);
    }

    public static void zzY(int i, List list, zzew zzewVar, boolean z) throws IOException {
        if (list == null || list.isEmpty()) {
            return;
        }
        zzewVar.zzK(i, list, z);
    }

    static boolean zzZ(Object obj, Object obj2) {
        if (obj != obj2) {
            return obj != null && obj.equals(obj2);
        }
        return true;
    }

    static int zza(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzbe.zzA(i << 3) + 1);
    }

    static void zzaa(zzcx zzcxVar, Object obj, Object obj2, long j) {
        zzeo.zzs(obj, j, zzcx.zzb(zzeo.zzf(obj, j), zzeo.zzf(obj2, j)));
    }

    private static zzee zzab(boolean z) {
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
            return (zzee) cls.getConstructor(Boolean.TYPE).newInstance(Boolean.valueOf(z));
        } catch (Throwable unused2) {
            return null;
        }
    }

    static int zzb(List list) {
        return list.size();
    }

    static int zzc(int i, List list) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzz = size * zzbe.zzz(i);
        for (int i2 = 0; i2 < list.size(); i2++) {
            iZzz += zzbe.zzt((zzaw) list.get(i2));
        }
        return iZzz;
    }

    static int zzd(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zze(list) + (size * zzbe.zzz(i));
    }

    static int zze(List list) {
        int iZzv;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzbw) {
            zzbw zzbwVar = (zzbw) list;
            iZzv = 0;
            while (i < size) {
                iZzv += zzbe.zzv(zzbwVar.zze(i));
                i++;
            }
        } else {
            iZzv = 0;
            while (i < size) {
                iZzv += zzbe.zzv(((Integer) list.get(i)).intValue());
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
        return size * (zzbe.zzA(i << 3) + 4);
    }

    static int zzg(List list) {
        return list.size() * 4;
    }

    static int zzh(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return size * (zzbe.zzA(i << 3) + 8);
    }

    static int zzi(List list) {
        return list.size() * 8;
    }

    static int zzj(int i, List list, zzdn zzdnVar) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzu = 0;
        for (int i2 = 0; i2 < size; i2++) {
            iZzu += zzbe.zzu(i, (zzdc) list.get(i2), zzdnVar);
        }
        return iZzu;
    }

    static int zzk(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzl(list) + (size * zzbe.zzz(i));
    }

    static int zzl(List list) {
        int iZzv;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzbw) {
            zzbw zzbwVar = (zzbw) list;
            iZzv = 0;
            while (i < size) {
                iZzv += zzbe.zzv(zzbwVar.zze(i));
                i++;
            }
        } else {
            iZzv = 0;
            while (i < size) {
                iZzv += zzbe.zzv(((Integer) list.get(i)).intValue());
                i++;
            }
        }
        return iZzv;
    }

    static int zzm(int i, List list, boolean z) {
        if (list.size() == 0) {
            return 0;
        }
        return zzn(list) + (list.size() * zzbe.zzz(i));
    }

    static int zzn(List list) {
        int iZzB;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzcr) {
            zzcr zzcrVar = (zzcr) list;
            iZzB = 0;
            while (i < size) {
                iZzB += zzbe.zzB(zzcrVar.zze(i));
                i++;
            }
        } else {
            iZzB = 0;
            while (i < size) {
                iZzB += zzbe.zzB(((Long) list.get(i)).longValue());
                i++;
            }
        }
        return iZzB;
    }

    static int zzo(int i, Object obj, zzdn zzdnVar) {
        if (!(obj instanceof zzci)) {
            return zzbe.zzA(i << 3) + zzbe.zzx((zzdc) obj, zzdnVar);
        }
        int iZzA = zzbe.zzA(i << 3);
        int iZza = ((zzci) obj).zza();
        return iZzA + zzbe.zzA(iZza) + iZza;
    }

    static int zzp(int i, List list, zzdn zzdnVar) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        int iZzz = zzbe.zzz(i) * size;
        for (int i2 = 0; i2 < size; i2++) {
            Object obj = list.get(i2);
            iZzz += obj instanceof zzci ? zzbe.zzw((zzci) obj) : zzbe.zzx((zzdc) obj, zzdnVar);
        }
        return iZzz;
    }

    static int zzq(int i, List list, boolean z) {
        int size = list.size();
        if (size == 0) {
            return 0;
        }
        return zzr(list) + (size * zzbe.zzz(i));
    }

    static int zzr(List list) {
        int iZzA;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzbw) {
            zzbw zzbwVar = (zzbw) list;
            iZzA = 0;
            while (i < size) {
                int iZze = zzbwVar.zze(i);
                iZzA += zzbe.zzA((iZze >> 31) ^ (iZze + iZze));
                i++;
            }
        } else {
            iZzA = 0;
            while (i < size) {
                int iIntValue = ((Integer) list.get(i)).intValue();
                iZzA += zzbe.zzA((iIntValue >> 31) ^ (iIntValue + iIntValue));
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
        return zzt(list) + (size * zzbe.zzz(i));
    }

    static int zzt(List list) {
        int iZzB;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzcr) {
            zzcr zzcrVar = (zzcr) list;
            iZzB = 0;
            while (i < size) {
                long jZze = zzcrVar.zze(i);
                iZzB += zzbe.zzB((jZze >> 63) ^ (jZze + jZze));
                i++;
            }
        } else {
            iZzB = 0;
            while (i < size) {
                long jLongValue = ((Long) list.get(i)).longValue();
                iZzB += zzbe.zzB((jLongValue >> 63) ^ (jLongValue + jLongValue));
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
        int iZzz = zzbe.zzz(i) * size;
        if (list instanceof zzck) {
            zzck zzckVar = (zzck) list;
            while (i2 < size) {
                Object objZzf = zzckVar.zzf(i2);
                iZzz += objZzf instanceof zzaw ? zzbe.zzt((zzaw) objZzf) : zzbe.zzy((String) objZzf);
                i2++;
            }
        } else {
            while (i2 < size) {
                Object obj = list.get(i2);
                iZzz += obj instanceof zzaw ? zzbe.zzt((zzaw) obj) : zzbe.zzy((String) obj);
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
        return zzw(list) + (size * zzbe.zzz(i));
    }

    static int zzw(List list) {
        int iZzA;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzbw) {
            zzbw zzbwVar = (zzbw) list;
            iZzA = 0;
            while (i < size) {
                iZzA += zzbe.zzA(zzbwVar.zze(i));
                i++;
            }
        } else {
            iZzA = 0;
            while (i < size) {
                iZzA += zzbe.zzA(((Integer) list.get(i)).intValue());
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
        return zzy(list) + (size * zzbe.zzz(i));
    }

    static int zzy(List list) {
        int iZzB;
        int size = list.size();
        int i = 0;
        if (size == 0) {
            return 0;
        }
        if (list instanceof zzcr) {
            zzcr zzcrVar = (zzcr) list;
            iZzB = 0;
            while (i < size) {
                iZzB += zzbe.zzB(zzcrVar.zze(i));
                i++;
            }
        } else {
            iZzB = 0;
            while (i < size) {
                iZzB += zzbe.zzB(((Long) list.get(i)).longValue());
                i++;
            }
        }
        return iZzB;
    }

    public static zzee zzz() {
        return zzb;
    }
}
