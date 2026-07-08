package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.drive.DriveFile;
import com.google.android.gms.location.places.Place;
import java.io.IOException;
import java.lang.reflect.Field;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import sun.misc.Unsafe;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zznq<T> implements zznz<T> {
    private static final int[] zza = new int[0];
    private static final Unsafe zzb = zzox.zzg();
    private final int[] zzc;
    private final Object[] zzd;
    private final int zze;
    private final int zzf;
    private final zznn zzg;
    private final boolean zzh;
    private final boolean zzi;
    private final int[] zzj;
    private final int zzk;
    private final int zzl;
    private final zznb zzm;
    private final zzon<?, ?> zzn;
    private final zzlq<?> zzo;
    private final zznt zzp;
    private final zzni zzq;

    /* JADX WARN: Multi-variable type inference failed */
    private zznq(int[] iArr, int[] iArr2, Object[] objArr, int i, int i2, zznn zznnVar, boolean z, boolean z2, int[] iArr3, int i3, int i4, zznt zzntVar, zznb zznbVar, zzon<?, ?> zzonVar, zzlq<?> zzlqVar, zzni zzniVar) {
        this.zzc = iArr;
        this.zzd = iArr2;
        this.zze = objArr;
        this.zzf = i;
        this.zzi = zznnVar;
        boolean z3 = false;
        if (zzonVar != 0 && zzonVar.zzf(i2)) {
            z3 = true;
        }
        this.zzh = z3;
        this.zzj = z2;
        this.zzk = iArr3;
        this.zzl = i3;
        this.zzp = i4;
        this.zzm = zzntVar;
        this.zzn = zznbVar;
        this.zzo = zzonVar;
        this.zzg = i2;
        this.zzq = zzlqVar;
    }

    private static int zzA(int i) {
        return (i >>> 20) & 255;
    }

    private final int zzB(int i) {
        return this.zzc[i + 1];
    }

    private static <T> long zzC(T t, long j) {
        return ((Long) zzox.zzf(t, j)).longValue();
    }

    private final zzmj zzD(int i) {
        int i2 = i / 3;
        return (zzmj) this.zzd[i2 + i2 + 1];
    }

    private final zznz zzE(int i) {
        int i2 = i / 3;
        int i3 = i2 + i2;
        zznz zznzVar = (zznz) this.zzd[i3];
        if (zznzVar != null) {
            return zznzVar;
        }
        zznz<T> zznzVarZzb = zznw.zza().zzb((Class) this.zzd[i3 + 1]);
        this.zzd[i3] = zznzVarZzb;
        return zznzVarZzb;
    }

    private final Object zzF(int i) {
        int i2 = i / 3;
        return this.zzd[i2 + i2];
    }

    private static Field zzG(Class<?> cls, String str) {
        try {
            return cls.getDeclaredField(str);
        } catch (NoSuchFieldException unused) {
            Field[] declaredFields = cls.getDeclaredFields();
            for (Field field : declaredFields) {
                if (str.equals(field.getName())) {
                    return field;
                }
            }
            String name = cls.getName();
            String string = Arrays.toString(declaredFields);
            StringBuilder sb = new StringBuilder(String.valueOf(str).length() + 40 + String.valueOf(name).length() + String.valueOf(string).length());
            sb.append("Field ");
            sb.append(str);
            sb.append(" for ");
            sb.append(name);
            sb.append(" not found. Known fields are ");
            sb.append(string);
            throw new RuntimeException(sb.toString());
        }
    }

    private final void zzH(T t, T t2, int i) {
        long jZzB = zzB(i) & 1048575;
        if (zzM(t2, i)) {
            Object objZzf = zzox.zzf(t, jZzB);
            Object objZzf2 = zzox.zzf(t2, jZzB);
            if (objZzf != null && objZzf2 != null) {
                zzox.zzs(t, jZzB, zzmn.zzg(objZzf, objZzf2));
                zzJ(t, i);
            } else if (objZzf2 != null) {
                zzox.zzs(t, jZzB, objZzf2);
                zzJ(t, i);
            }
        }
    }

    private final void zzI(T t, T t2, int i) {
        int iZzB = zzB(i);
        int i2 = this.zzc[i];
        long j = iZzB & 1048575;
        if (zzP(t2, i2, i)) {
            Object objZzf = zzP(t, i2, i) ? zzox.zzf(t, j) : null;
            Object objZzf2 = zzox.zzf(t2, j);
            if (objZzf != null && objZzf2 != null) {
                zzox.zzs(t, j, zzmn.zzg(objZzf, objZzf2));
                zzK(t, i2, i);
            } else if (objZzf2 != null) {
                zzox.zzs(t, j, objZzf2);
                zzK(t, i2, i);
            }
        }
    }

    private final void zzJ(T t, int i) {
        int iZzy = zzy(i);
        long j = 1048575 & iZzy;
        if (j == 1048575) {
            return;
        }
        zzox.zzq(t, j, (1 << (iZzy >>> 20)) | zzox.zzc(t, j));
    }

    private final void zzK(T t, int i, int i2) {
        zzox.zzq(t, zzy(i2) & 1048575, i);
    }

    private final boolean zzL(T t, T t2, int i) {
        return zzM(t, i) == zzM(t2, i);
    }

    private final boolean zzM(T t, int i) {
        int iZzy = zzy(i);
        long j = iZzy & 1048575;
        if (j != 1048575) {
            return (zzox.zzc(t, j) & (1 << (iZzy >>> 20))) != 0;
        }
        int iZzB = zzB(i);
        long j2 = iZzB & 1048575;
        switch (zzA(iZzB)) {
            case 0:
                return zzox.zza(t, j2) != 0.0d;
            case 1:
                return zzox.zzb(t, j2) != 0.0f;
            case 2:
                return zzox.zzd(t, j2) != 0;
            case 3:
                return zzox.zzd(t, j2) != 0;
            case 4:
                return zzox.zzc(t, j2) != 0;
            case 5:
                return zzox.zzd(t, j2) != 0;
            case 6:
                return zzox.zzc(t, j2) != 0;
            case 7:
                return zzox.zzw(t, j2);
            case 8:
                Object objZzf = zzox.zzf(t, j2);
                if (objZzf instanceof String) {
                    return !((String) objZzf).isEmpty();
                }
                if (objZzf instanceof zzld) {
                    return !zzld.zzb.equals(objZzf);
                }
                throw new IllegalArgumentException();
            case 9:
                return zzox.zzf(t, j2) != null;
            case 10:
                return !zzld.zzb.equals(zzox.zzf(t, j2));
            case 11:
                return zzox.zzc(t, j2) != 0;
            case 12:
                return zzox.zzc(t, j2) != 0;
            case 13:
                return zzox.zzc(t, j2) != 0;
            case 14:
                return zzox.zzd(t, j2) != 0;
            case 15:
                return zzox.zzc(t, j2) != 0;
            case 16:
                return zzox.zzd(t, j2) != 0;
            case 17:
                return zzox.zzf(t, j2) != null;
            default:
                throw new IllegalArgumentException();
        }
    }

    private final boolean zzN(T t, int i, int i2, int i3, int i4) {
        return i2 == 1048575 ? zzM(t, i) : (i3 & i4) != 0;
    }

    /* JADX WARN: Multi-variable type inference failed */
    private static boolean zzO(Object obj, int i, zznz zznzVar) {
        return zznzVar.zzj(zzox.zzf(obj, i & 1048575));
    }

    private final boolean zzP(T t, int i, int i2) {
        return zzox.zzc(t, (long) (zzy(i2) & 1048575)) == i;
    }

    private static <T> boolean zzQ(T t, long j) {
        return ((Boolean) zzox.zzf(t, j)).booleanValue();
    }

    /* JADX WARN: Removed duplicated region for block: B:100:0x02c0  */
    /* JADX WARN: Removed duplicated region for block: B:101:0x02d0  */
    /* JADX WARN: Removed duplicated region for block: B:102:0x02e0  */
    /* JADX WARN: Removed duplicated region for block: B:103:0x02f0  */
    /* JADX WARN: Removed duplicated region for block: B:104:0x02ff  */
    /* JADX WARN: Removed duplicated region for block: B:105:0x0312  */
    /* JADX WARN: Removed duplicated region for block: B:106:0x0321  */
    /* JADX WARN: Removed duplicated region for block: B:107:0x0331  */
    /* JADX WARN: Removed duplicated region for block: B:108:0x0341  */
    /* JADX WARN: Removed duplicated region for block: B:109:0x0351  */
    /* JADX WARN: Removed duplicated region for block: B:110:0x0361  */
    /* JADX WARN: Removed duplicated region for block: B:111:0x0371  */
    /* JADX WARN: Removed duplicated region for block: B:112:0x0381  */
    /* JADX WARN: Removed duplicated region for block: B:113:0x0391  */
    /* JADX WARN: Removed duplicated region for block: B:114:0x03a1  */
    /* JADX WARN: Removed duplicated region for block: B:117:0x03b2  */
    /* JADX WARN: Removed duplicated region for block: B:120:0x03bf  */
    /* JADX WARN: Removed duplicated region for block: B:123:0x03cc  */
    /* JADX WARN: Removed duplicated region for block: B:126:0x03d9  */
    /* JADX WARN: Removed duplicated region for block: B:129:0x03e6  */
    /* JADX WARN: Removed duplicated region for block: B:132:0x03f3  */
    /* JADX WARN: Removed duplicated region for block: B:135:0x0400  */
    /* JADX WARN: Removed duplicated region for block: B:138:0x040f  */
    /* JADX WARN: Removed duplicated region for block: B:141:0x0420  */
    /* JADX WARN: Removed duplicated region for block: B:144:0x042c  */
    /* JADX WARN: Removed duplicated region for block: B:147:0x0438  */
    /* JADX WARN: Removed duplicated region for block: B:150:0x0444  */
    /* JADX WARN: Removed duplicated region for block: B:153:0x0450  */
    /* JADX WARN: Removed duplicated region for block: B:156:0x045c  */
    /* JADX WARN: Removed duplicated region for block: B:159:0x0468  */
    /* JADX WARN: Removed duplicated region for block: B:162:0x0474  */
    /* JADX WARN: Removed duplicated region for block: B:165:0x0480  */
    /* JADX WARN: Removed duplicated region for block: B:27:0x0084  */
    /* JADX WARN: Removed duplicated region for block: B:30:0x0096  */
    /* JADX WARN: Removed duplicated region for block: B:33:0x00a4  */
    /* JADX WARN: Removed duplicated region for block: B:36:0x00b2  */
    /* JADX WARN: Removed duplicated region for block: B:39:0x00c0  */
    /* JADX WARN: Removed duplicated region for block: B:42:0x00ce  */
    /* JADX WARN: Removed duplicated region for block: B:45:0x00dc  */
    /* JADX WARN: Removed duplicated region for block: B:48:0x00ea  */
    /* JADX WARN: Removed duplicated region for block: B:51:0x00fa  */
    /* JADX WARN: Removed duplicated region for block: B:54:0x010d  */
    /* JADX WARN: Removed duplicated region for block: B:57:0x011c  */
    /* JADX WARN: Removed duplicated region for block: B:60:0x012b  */
    /* JADX WARN: Removed duplicated region for block: B:63:0x013a  */
    /* JADX WARN: Removed duplicated region for block: B:66:0x0149  */
    /* JADX WARN: Removed duplicated region for block: B:69:0x0158  */
    /* JADX WARN: Removed duplicated region for block: B:72:0x0167  */
    /* JADX WARN: Removed duplicated region for block: B:75:0x0176  */
    /* JADX WARN: Removed duplicated region for block: B:78:0x0185  */
    /* JADX WARN: Removed duplicated region for block: B:7:0x0023  */
    /* JADX WARN: Removed duplicated region for block: B:81:0x0194  */
    /* JADX WARN: Removed duplicated region for block: B:82:0x019d  */
    /* JADX WARN: Removed duplicated region for block: B:83:0x01b0  */
    /* JADX WARN: Removed duplicated region for block: B:84:0x01c0  */
    /* JADX WARN: Removed duplicated region for block: B:85:0x01d0  */
    /* JADX WARN: Removed duplicated region for block: B:86:0x01e0  */
    /* JADX WARN: Removed duplicated region for block: B:87:0x01f0  */
    /* JADX WARN: Removed duplicated region for block: B:88:0x0200  */
    /* JADX WARN: Removed duplicated region for block: B:89:0x0210  */
    /* JADX WARN: Removed duplicated region for block: B:90:0x0220  */
    /* JADX WARN: Removed duplicated region for block: B:91:0x0230  */
    /* JADX WARN: Removed duplicated region for block: B:92:0x0240  */
    /* JADX WARN: Removed duplicated region for block: B:93:0x0250  */
    /* JADX WARN: Removed duplicated region for block: B:94:0x0260  */
    /* JADX WARN: Removed duplicated region for block: B:95:0x0270  */
    /* JADX WARN: Removed duplicated region for block: B:96:0x0280  */
    /* JADX WARN: Removed duplicated region for block: B:97:0x0290  */
    /* JADX WARN: Removed duplicated region for block: B:98:0x02a0  */
    /* JADX WARN: Removed duplicated region for block: B:99:0x02b0  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private final void zzR(T r18, com.google.android.gms.internal.contextmanager.zzll r19) throws java.io.IOException {
        /*
            Method dump skipped, instruction units count: 1346
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.contextmanager.zznq.zzR(java.lang.Object, com.google.android.gms.internal.contextmanager.zzll):void");
    }

    private final <K, V> void zzS(zzll zzllVar, int i, Object obj, int i2) throws IOException {
        if (obj == null) {
            return;
        }
        throw null;
    }

    private static final void zzT(int i, Object obj, zzll zzllVar) throws IOException {
        if (obj instanceof String) {
            zzllVar.zzG(i, (String) obj);
        } else {
            zzllVar.zzd(i, (zzld) obj);
        }
    }

    static zzoo zzd(Object obj) {
        zzmf zzmfVar = (zzmf) obj;
        zzoo zzooVar = zzmfVar.zzc;
        if (zzooVar != zzoo.zzc()) {
            return zzooVar;
        }
        zzoo zzooVarZze = zzoo.zze();
        zzmfVar.zzc = zzooVarZze;
        return zzooVarZze;
    }

    static <T> zznq<T> zzk(Class<T> cls, zznk zznkVar, zznt zzntVar, zznb zznbVar, zzon<?, ?> zzonVar, zzlq<?> zzlqVar, zzni zzniVar) {
        if (zznkVar instanceof zzny) {
            return zzl((zzny) zznkVar, zzntVar, zznbVar, zzonVar, zzlqVar, zzniVar);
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
    static <T> com.google.android.gms.internal.contextmanager.zznq<T> zzl(com.google.android.gms.internal.contextmanager.zzny r34, com.google.android.gms.internal.contextmanager.zznt r35, com.google.android.gms.internal.contextmanager.zznb r36, com.google.android.gms.internal.contextmanager.zzon<?, ?> r37, com.google.android.gms.internal.contextmanager.zzlq<?> r38, com.google.android.gms.internal.contextmanager.zzni r39) {
        /*
            Method dump skipped, instruction units count: 1021
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.contextmanager.zznq.zzl(com.google.android.gms.internal.contextmanager.zzny, com.google.android.gms.internal.contextmanager.zznt, com.google.android.gms.internal.contextmanager.zznb, com.google.android.gms.internal.contextmanager.zzon, com.google.android.gms.internal.contextmanager.zzlq, com.google.android.gms.internal.contextmanager.zzni):com.google.android.gms.internal.contextmanager.zznq");
    }

    private static <T> double zzn(T t, long j) {
        return ((Double) zzox.zzf(t, j)).doubleValue();
    }

    private static <T> float zzo(T t, long j) {
        return ((Float) zzox.zzf(t, j)).floatValue();
    }

    /* JADX WARN: Type inference fix 'apply assigned field type' failed
    java.lang.UnsupportedOperationException: ArgType.getObject(), call class: class jadx.core.dex.instructions.args.ArgType$PrimitiveArg
    	at jadx.core.dex.instructions.args.ArgType.getObject(ArgType.java:593)
    	at jadx.core.dex.attributes.nodes.ClassTypeVarsAttr.getTypeVarsMapFor(ClassTypeVarsAttr.java:35)
    	at jadx.core.dex.nodes.utils.TypeUtils.replaceClassGenerics(TypeUtils.java:177)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.insertExplicitUseCast(FixTypesVisitor.java:397)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.tryFieldTypeWithNewCasts(FixTypesVisitor.java:359)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.applyFieldType(FixTypesVisitor.java:309)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.visit(FixTypesVisitor.java:94)
     */
    private final int zzp(T t) {
        int i;
        int iZzD;
        int iZzD2;
        int iZzD3;
        int iZzE;
        int iZzD4;
        int iZzx;
        int iZzD5;
        int iZzD6;
        int iZzd;
        int iZzD7;
        int iZzo;
        int iZzC;
        int iZzD8;
        int i2;
        Unsafe unsafe = zzb;
        int i3 = 0;
        int i4 = 0;
        int i5 = 1048575;
        for (int i6 = 0; i6 < this.zzc.length; i6 += 3) {
            int iZzB = zzB(i6);
            int i7 = this.zzc[i6];
            int iZzA = zzA(iZzB);
            if (iZzA <= 17) {
                int i8 = this.zzc[i6 + 2];
                int i9 = i8 & 1048575;
                i = 1 << (i8 >>> 20);
                if (i9 != i5) {
                    i4 = unsafe.getInt(t, i9);
                    i5 = i9;
                }
            } else {
                i = 0;
            }
            long j = iZzB & 1048575;
            switch (iZzA) {
                case 0:
                    if ((i4 & i) != 0) {
                        iZzD = zzlk.zzD(i7 << 3);
                        iZzo = iZzD + 8;
                        i3 += iZzo;
                    }
                    break;
                case 1:
                    if ((i4 & i) != 0) {
                        iZzD2 = zzlk.zzD(i7 << 3);
                        iZzo = iZzD2 + 4;
                        i3 += iZzo;
                    }
                    break;
                case 2:
                    if ((i4 & i) != 0) {
                        long j2 = unsafe.getLong(t, j);
                        iZzD3 = zzlk.zzD(i7 << 3);
                        iZzE = zzlk.zzE(j2);
                        iZzo = iZzD3 + iZzE;
                        i3 += iZzo;
                    }
                    break;
                case 3:
                    if ((i4 & i) != 0) {
                        long j3 = unsafe.getLong(t, j);
                        iZzD3 = zzlk.zzD(i7 << 3);
                        iZzE = zzlk.zzE(j3);
                        iZzo = iZzD3 + iZzE;
                        i3 += iZzo;
                    }
                    break;
                case 4:
                    if ((i4 & i) != 0) {
                        int i10 = unsafe.getInt(t, j);
                        iZzD4 = zzlk.zzD(i7 << 3);
                        iZzx = zzlk.zzx(i10);
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 5:
                    if ((i4 & i) != 0) {
                        iZzD = zzlk.zzD(i7 << 3);
                        iZzo = iZzD + 8;
                        i3 += iZzo;
                    }
                    break;
                case 6:
                    if ((i4 & i) != 0) {
                        iZzD2 = zzlk.zzD(i7 << 3);
                        iZzo = iZzD2 + 4;
                        i3 += iZzo;
                    }
                    break;
                case 7:
                    if ((i4 & i) != 0) {
                        iZzD5 = zzlk.zzD(i7 << 3);
                        iZzo = iZzD5 + 1;
                        i3 += iZzo;
                    }
                    break;
                case 8:
                    if ((i4 & i) != 0) {
                        Object object = unsafe.getObject(t, j);
                        if (object instanceof zzld) {
                            iZzD6 = zzlk.zzD(i7 << 3);
                            iZzd = ((zzld) object).zzd();
                            iZzD7 = zzlk.zzD(iZzd);
                            i2 = iZzD6 + iZzD7 + iZzd;
                            i3 += i2;
                        } else {
                            iZzD4 = zzlk.zzD(i7 << 3);
                            iZzx = zzlk.zzB((String) object);
                            i2 = iZzD4 + iZzx;
                            i3 += i2;
                        }
                    }
                    break;
                case 9:
                    if ((i4 & i) != 0) {
                        iZzo = zzob.zzo(i7, unsafe.getObject(t, j), zzE(i6));
                        i3 += iZzo;
                    }
                    break;
                case 10:
                    if ((i4 & i) != 0) {
                        zzld zzldVar = (zzld) unsafe.getObject(t, j);
                        iZzD6 = zzlk.zzD(i7 << 3);
                        iZzd = zzldVar.zzd();
                        iZzD7 = zzlk.zzD(iZzd);
                        i2 = iZzD6 + iZzD7 + iZzd;
                        i3 += i2;
                    }
                    break;
                case 11:
                    if ((i4 & i) != 0) {
                        int i11 = unsafe.getInt(t, j);
                        iZzD4 = zzlk.zzD(i7 << 3);
                        iZzx = zzlk.zzD(i11);
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 12:
                    if ((i4 & i) != 0) {
                        int i12 = unsafe.getInt(t, j);
                        iZzD4 = zzlk.zzD(i7 << 3);
                        iZzx = zzlk.zzx(i12);
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 13:
                    if ((i4 & i) != 0) {
                        iZzD2 = zzlk.zzD(i7 << 3);
                        iZzo = iZzD2 + 4;
                        i3 += iZzo;
                    }
                    break;
                case 14:
                    if ((i4 & i) != 0) {
                        iZzD = zzlk.zzD(i7 << 3);
                        iZzo = iZzD + 8;
                        i3 += iZzo;
                    }
                    break;
                case 15:
                    if ((i4 & i) != 0) {
                        int i13 = unsafe.getInt(t, j);
                        iZzD4 = zzlk.zzD(i7 << 3);
                        iZzx = zzlk.zzD((i13 >> 31) ^ (i13 + i13));
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 16:
                    if ((i4 & i) != 0) {
                        long j4 = unsafe.getLong(t, j);
                        iZzD4 = zzlk.zzD(i7 << 3);
                        iZzx = zzlk.zzE((j4 >> 63) ^ (j4 + j4));
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 17:
                    if ((i4 & i) != 0) {
                        iZzo = zzlk.zzv(i7, (zznn) unsafe.getObject(t, j), zzE(i6));
                        i3 += iZzo;
                    }
                    break;
                case 18:
                    iZzo = zzob.zzh(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 19:
                    iZzo = zzob.zzf(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 20:
                    iZzo = zzob.zzm(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 21:
                    iZzo = zzob.zzx(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 22:
                    iZzo = zzob.zzk(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 23:
                    iZzo = zzob.zzh(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 24:
                    iZzo = zzob.zzf(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 25:
                    iZzo = zzob.zza(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 26:
                    iZzo = zzob.zzu(i7, (List) unsafe.getObject(t, j));
                    i3 += iZzo;
                    break;
                case 27:
                    iZzo = zzob.zzp(i7, (List) unsafe.getObject(t, j), zzE(i6));
                    i3 += iZzo;
                    break;
                case 28:
                    iZzo = zzob.zzc(i7, (List) unsafe.getObject(t, j));
                    i3 += iZzo;
                    break;
                case 29:
                    iZzo = zzob.zzv(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 30:
                    iZzo = zzob.zzd(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 31:
                    iZzo = zzob.zzf(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 32:
                    iZzo = zzob.zzh(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 33:
                    iZzo = zzob.zzq(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 34:
                    iZzo = zzob.zzs(i7, (List) unsafe.getObject(t, j), false);
                    i3 += iZzo;
                    break;
                case 35:
                    iZzx = zzob.zzi((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 36:
                    iZzx = zzob.zzg((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 37:
                    iZzx = zzob.zzn((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 38:
                    iZzx = zzob.zzy((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 39:
                    iZzx = zzob.zzl((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 40:
                    iZzx = zzob.zzi((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 41:
                    iZzx = zzob.zzg((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 42:
                    iZzx = zzob.zzb((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 43:
                    iZzx = zzob.zzw((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 44:
                    iZzx = zzob.zze((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 45:
                    iZzx = zzob.zzg((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 46:
                    iZzx = zzob.zzi((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 47:
                    iZzx = zzob.zzr((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 48:
                    iZzx = zzob.zzt((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i7);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 49:
                    iZzo = zzob.zzj(i7, (List) unsafe.getObject(t, j), zzE(i6));
                    i3 += iZzo;
                    break;
                case 50:
                    zzni.zza(i7, unsafe.getObject(t, j), zzF(i6));
                    break;
                case 51:
                    if (zzP(t, i7, i6)) {
                        iZzD = zzlk.zzD(i7 << 3);
                        iZzo = iZzD + 8;
                        i3 += iZzo;
                    }
                    break;
                case 52:
                    if (zzP(t, i7, i6)) {
                        iZzD2 = zzlk.zzD(i7 << 3);
                        iZzo = iZzD2 + 4;
                        i3 += iZzo;
                    }
                    break;
                case 53:
                    if (zzP(t, i7, i6)) {
                        long jZzC = zzC(t, j);
                        iZzD3 = zzlk.zzD(i7 << 3);
                        iZzE = zzlk.zzE(jZzC);
                        iZzo = iZzD3 + iZzE;
                        i3 += iZzo;
                    }
                    break;
                case 54:
                    if (zzP(t, i7, i6)) {
                        long jZzC2 = zzC(t, j);
                        iZzD3 = zzlk.zzD(i7 << 3);
                        iZzE = zzlk.zzE(jZzC2);
                        iZzo = iZzD3 + iZzE;
                        i3 += iZzo;
                    }
                    break;
                case 55:
                    if (zzP(t, i7, i6)) {
                        int iZzr = zzr(t, j);
                        iZzD4 = zzlk.zzD(i7 << 3);
                        iZzx = zzlk.zzx(iZzr);
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 56:
                    if (zzP(t, i7, i6)) {
                        iZzD = zzlk.zzD(i7 << 3);
                        iZzo = iZzD + 8;
                        i3 += iZzo;
                    }
                    break;
                case 57:
                    if (zzP(t, i7, i6)) {
                        iZzD2 = zzlk.zzD(i7 << 3);
                        iZzo = iZzD2 + 4;
                        i3 += iZzo;
                    }
                    break;
                case 58:
                    if (zzP(t, i7, i6)) {
                        iZzD5 = zzlk.zzD(i7 << 3);
                        iZzo = iZzD5 + 1;
                        i3 += iZzo;
                    }
                    break;
                case 59:
                    if (zzP(t, i7, i6)) {
                        Object object2 = unsafe.getObject(t, j);
                        if (object2 instanceof zzld) {
                            iZzD6 = zzlk.zzD(i7 << 3);
                            iZzd = ((zzld) object2).zzd();
                            iZzD7 = zzlk.zzD(iZzd);
                            i2 = iZzD6 + iZzD7 + iZzd;
                            i3 += i2;
                        } else {
                            iZzD4 = zzlk.zzD(i7 << 3);
                            iZzx = zzlk.zzB((String) object2);
                            i2 = iZzD4 + iZzx;
                            i3 += i2;
                        }
                    }
                    break;
                case 60:
                    if (zzP(t, i7, i6)) {
                        iZzo = zzob.zzo(i7, unsafe.getObject(t, j), zzE(i6));
                        i3 += iZzo;
                    }
                    break;
                case 61:
                    if (zzP(t, i7, i6)) {
                        zzld zzldVar2 = (zzld) unsafe.getObject(t, j);
                        iZzD6 = zzlk.zzD(i7 << 3);
                        iZzd = zzldVar2.zzd();
                        iZzD7 = zzlk.zzD(iZzd);
                        i2 = iZzD6 + iZzD7 + iZzd;
                        i3 += i2;
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzP(t, i7, i6)) {
                        int iZzr2 = zzr(t, j);
                        iZzD4 = zzlk.zzD(i7 << 3);
                        iZzx = zzlk.zzD(iZzr2);
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 63:
                    if (zzP(t, i7, i6)) {
                        int iZzr3 = zzr(t, j);
                        iZzD4 = zzlk.zzD(i7 << 3);
                        iZzx = zzlk.zzx(iZzr3);
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 64:
                    if (zzP(t, i7, i6)) {
                        iZzD2 = zzlk.zzD(i7 << 3);
                        iZzo = iZzD2 + 4;
                        i3 += iZzo;
                    }
                    break;
                case 65:
                    if (zzP(t, i7, i6)) {
                        iZzD = zzlk.zzD(i7 << 3);
                        iZzo = iZzD + 8;
                        i3 += iZzo;
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzP(t, i7, i6)) {
                        int iZzr4 = zzr(t, j);
                        iZzD4 = zzlk.zzD(i7 << 3);
                        iZzx = zzlk.zzD((iZzr4 >> 31) ^ (iZzr4 + iZzr4));
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzP(t, i7, i6)) {
                        long jZzC3 = zzC(t, j);
                        iZzD4 = zzlk.zzD(i7 << 3);
                        iZzx = zzlk.zzE((jZzC3 >> 63) ^ (jZzC3 + jZzC3));
                        i2 = iZzD4 + iZzx;
                        i3 += i2;
                    }
                    break;
                case 68:
                    if (zzP(t, i7, i6)) {
                        iZzo = zzlk.zzv(i7, (zznn) unsafe.getObject(t, j), zzE(i6));
                        i3 += iZzo;
                    }
                    break;
            }
        }
        zzon<?, ?> zzonVar = this.zzn;
        int iZza = i3 + zzonVar.zza(zzonVar.zzc(t));
        if (!this.zzh) {
            return iZza;
        }
        zzlu<T> zzluVarZzb = this.zzo.zzb(t);
        int iZza2 = 0;
        for (int i14 = 0; i14 < zzluVarZzb.zza.zzb(); i14++) {
            Map.Entry entryZzg = zzluVarZzb.zza.zzg(i14);
            iZza2 += zzlu.zza((zzlt) entryZzg.getKey(), entryZzg.getValue());
        }
        for (Map.Entry entry : zzluVarZzb.zza.zzc()) {
            iZza2 += zzlu.zza((zzlt) entry.getKey(), entry.getValue());
        }
        return iZza + iZza2;
    }

    private final int zzq(T t) {
        int iZzD;
        int iZzD2;
        int iZzD3;
        int iZzE;
        int iZzD4;
        int iZzx;
        int iZzD5;
        int iZzD6;
        int iZzd;
        int iZzD7;
        int iZzo;
        int iZzC;
        int iZzD8;
        int i;
        Unsafe unsafe = zzb;
        int i2 = 0;
        for (int i3 = 0; i3 < this.zzc.length; i3 += 3) {
            int iZzB = zzB(i3);
            int iZzA = zzA(iZzB);
            int i4 = this.zzc[i3];
            long j = iZzB & 1048575;
            if (iZzA >= zzlv.DOUBLE_LIST_PACKED.zza() && iZzA <= zzlv.SINT64_LIST_PACKED.zza()) {
                int i5 = this.zzc[i3 + 2];
            }
            switch (iZzA) {
                case 0:
                    if (zzM(t, i3)) {
                        iZzD = zzlk.zzD(i4 << 3);
                        iZzo = iZzD + 8;
                        i2 += iZzo;
                    }
                    break;
                case 1:
                    if (zzM(t, i3)) {
                        iZzD2 = zzlk.zzD(i4 << 3);
                        iZzo = iZzD2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 2:
                    if (zzM(t, i3)) {
                        long jZzd = zzox.zzd(t, j);
                        iZzD3 = zzlk.zzD(i4 << 3);
                        iZzE = zzlk.zzE(jZzd);
                        i2 += iZzD3 + iZzE;
                    }
                    break;
                case 3:
                    if (zzM(t, i3)) {
                        long jZzd2 = zzox.zzd(t, j);
                        iZzD3 = zzlk.zzD(i4 << 3);
                        iZzE = zzlk.zzE(jZzd2);
                        i2 += iZzD3 + iZzE;
                    }
                    break;
                case 4:
                    if (zzM(t, i3)) {
                        int iZzc = zzox.zzc(t, j);
                        iZzD4 = zzlk.zzD(i4 << 3);
                        iZzx = zzlk.zzx(iZzc);
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 5:
                    if (zzM(t, i3)) {
                        iZzD = zzlk.zzD(i4 << 3);
                        iZzo = iZzD + 8;
                        i2 += iZzo;
                    }
                    break;
                case 6:
                    if (zzM(t, i3)) {
                        iZzD2 = zzlk.zzD(i4 << 3);
                        iZzo = iZzD2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 7:
                    if (zzM(t, i3)) {
                        iZzD5 = zzlk.zzD(i4 << 3);
                        iZzo = iZzD5 + 1;
                        i2 += iZzo;
                    }
                    break;
                case 8:
                    if (zzM(t, i3)) {
                        Object objZzf = zzox.zzf(t, j);
                        if (objZzf instanceof zzld) {
                            iZzD6 = zzlk.zzD(i4 << 3);
                            iZzd = ((zzld) objZzf).zzd();
                            iZzD7 = zzlk.zzD(iZzd);
                            i = iZzD6 + iZzD7 + iZzd;
                            i2 += i;
                        } else {
                            iZzD4 = zzlk.zzD(i4 << 3);
                            iZzx = zzlk.zzB((String) objZzf);
                            i = iZzD4 + iZzx;
                            i2 += i;
                        }
                    }
                    break;
                case 9:
                    if (zzM(t, i3)) {
                        iZzo = zzob.zzo(i4, zzox.zzf(t, j), zzE(i3));
                        i2 += iZzo;
                    }
                    break;
                case 10:
                    if (zzM(t, i3)) {
                        zzld zzldVar = (zzld) zzox.zzf(t, j);
                        iZzD6 = zzlk.zzD(i4 << 3);
                        iZzd = zzldVar.zzd();
                        iZzD7 = zzlk.zzD(iZzd);
                        i = iZzD6 + iZzD7 + iZzd;
                        i2 += i;
                    }
                    break;
                case 11:
                    if (zzM(t, i3)) {
                        int iZzc2 = zzox.zzc(t, j);
                        iZzD4 = zzlk.zzD(i4 << 3);
                        iZzx = zzlk.zzD(iZzc2);
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 12:
                    if (zzM(t, i3)) {
                        int iZzc3 = zzox.zzc(t, j);
                        iZzD4 = zzlk.zzD(i4 << 3);
                        iZzx = zzlk.zzx(iZzc3);
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 13:
                    if (zzM(t, i3)) {
                        iZzD2 = zzlk.zzD(i4 << 3);
                        iZzo = iZzD2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 14:
                    if (zzM(t, i3)) {
                        iZzD = zzlk.zzD(i4 << 3);
                        iZzo = iZzD + 8;
                        i2 += iZzo;
                    }
                    break;
                case 15:
                    if (zzM(t, i3)) {
                        int iZzc4 = zzox.zzc(t, j);
                        iZzD4 = zzlk.zzD(i4 << 3);
                        iZzx = zzlk.zzD((iZzc4 >> 31) ^ (iZzc4 + iZzc4));
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 16:
                    if (zzM(t, i3)) {
                        long jZzd3 = zzox.zzd(t, j);
                        iZzD4 = zzlk.zzD(i4 << 3);
                        iZzx = zzlk.zzE((jZzd3 >> 63) ^ (jZzd3 + jZzd3));
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 17:
                    if (zzM(t, i3)) {
                        iZzo = zzlk.zzv(i4, (zznn) zzox.zzf(t, j), zzE(i3));
                        i2 += iZzo;
                    }
                    break;
                case 18:
                    iZzo = zzob.zzh(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 19:
                    iZzo = zzob.zzf(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 20:
                    iZzo = zzob.zzm(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 21:
                    iZzo = zzob.zzx(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 22:
                    iZzo = zzob.zzk(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 23:
                    iZzo = zzob.zzh(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 24:
                    iZzo = zzob.zzf(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 25:
                    iZzo = zzob.zza(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 26:
                    iZzo = zzob.zzu(i4, (List) zzox.zzf(t, j));
                    i2 += iZzo;
                    break;
                case 27:
                    iZzo = zzob.zzp(i4, (List) zzox.zzf(t, j), zzE(i3));
                    i2 += iZzo;
                    break;
                case 28:
                    iZzo = zzob.zzc(i4, (List) zzox.zzf(t, j));
                    i2 += iZzo;
                    break;
                case 29:
                    iZzo = zzob.zzv(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 30:
                    iZzo = zzob.zzd(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 31:
                    iZzo = zzob.zzf(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 32:
                    iZzo = zzob.zzh(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 33:
                    iZzo = zzob.zzq(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 34:
                    iZzo = zzob.zzs(i4, (List) zzox.zzf(t, j), false);
                    i2 += iZzo;
                    break;
                case 35:
                    iZzx = zzob.zzi((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 36:
                    iZzx = zzob.zzg((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 37:
                    iZzx = zzob.zzn((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 38:
                    iZzx = zzob.zzy((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 39:
                    iZzx = zzob.zzl((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 40:
                    iZzx = zzob.zzi((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 41:
                    iZzx = zzob.zzg((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 42:
                    iZzx = zzob.zzb((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 43:
                    iZzx = zzob.zzw((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 44:
                    iZzx = zzob.zze((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 45:
                    iZzx = zzob.zzg((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 46:
                    iZzx = zzob.zzi((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 47:
                    iZzx = zzob.zzr((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 48:
                    iZzx = zzob.zzt((List) unsafe.getObject(t, j));
                    if (iZzx > 0) {
                        iZzC = zzlk.zzC(i4);
                        iZzD8 = zzlk.zzD(iZzx);
                        iZzD4 = iZzC + iZzD8;
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 49:
                    iZzo = zzob.zzj(i4, (List) zzox.zzf(t, j), zzE(i3));
                    i2 += iZzo;
                    break;
                case 50:
                    zzni.zza(i4, zzox.zzf(t, j), zzF(i3));
                    break;
                case 51:
                    if (zzP(t, i4, i3)) {
                        iZzD = zzlk.zzD(i4 << 3);
                        iZzo = iZzD + 8;
                        i2 += iZzo;
                    }
                    break;
                case 52:
                    if (zzP(t, i4, i3)) {
                        iZzD2 = zzlk.zzD(i4 << 3);
                        iZzo = iZzD2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 53:
                    if (zzP(t, i4, i3)) {
                        long jZzC = zzC(t, j);
                        iZzD3 = zzlk.zzD(i4 << 3);
                        iZzE = zzlk.zzE(jZzC);
                        i2 += iZzD3 + iZzE;
                    }
                    break;
                case 54:
                    if (zzP(t, i4, i3)) {
                        long jZzC2 = zzC(t, j);
                        iZzD3 = zzlk.zzD(i4 << 3);
                        iZzE = zzlk.zzE(jZzC2);
                        i2 += iZzD3 + iZzE;
                    }
                    break;
                case 55:
                    if (zzP(t, i4, i3)) {
                        int iZzr = zzr(t, j);
                        iZzD4 = zzlk.zzD(i4 << 3);
                        iZzx = zzlk.zzx(iZzr);
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 56:
                    if (zzP(t, i4, i3)) {
                        iZzD = zzlk.zzD(i4 << 3);
                        iZzo = iZzD + 8;
                        i2 += iZzo;
                    }
                    break;
                case 57:
                    if (zzP(t, i4, i3)) {
                        iZzD2 = zzlk.zzD(i4 << 3);
                        iZzo = iZzD2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 58:
                    if (zzP(t, i4, i3)) {
                        iZzD5 = zzlk.zzD(i4 << 3);
                        iZzo = iZzD5 + 1;
                        i2 += iZzo;
                    }
                    break;
                case 59:
                    if (zzP(t, i4, i3)) {
                        Object objZzf2 = zzox.zzf(t, j);
                        if (objZzf2 instanceof zzld) {
                            iZzD6 = zzlk.zzD(i4 << 3);
                            iZzd = ((zzld) objZzf2).zzd();
                            iZzD7 = zzlk.zzD(iZzd);
                            i = iZzD6 + iZzD7 + iZzd;
                            i2 += i;
                        } else {
                            iZzD4 = zzlk.zzD(i4 << 3);
                            iZzx = zzlk.zzB((String) objZzf2);
                            i = iZzD4 + iZzx;
                            i2 += i;
                        }
                    }
                    break;
                case 60:
                    if (zzP(t, i4, i3)) {
                        iZzo = zzob.zzo(i4, zzox.zzf(t, j), zzE(i3));
                        i2 += iZzo;
                    }
                    break;
                case 61:
                    if (zzP(t, i4, i3)) {
                        zzld zzldVar2 = (zzld) zzox.zzf(t, j);
                        iZzD6 = zzlk.zzD(i4 << 3);
                        iZzd = zzldVar2.zzd();
                        iZzD7 = zzlk.zzD(iZzd);
                        i = iZzD6 + iZzD7 + iZzd;
                        i2 += i;
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzP(t, i4, i3)) {
                        int iZzr2 = zzr(t, j);
                        iZzD4 = zzlk.zzD(i4 << 3);
                        iZzx = zzlk.zzD(iZzr2);
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 63:
                    if (zzP(t, i4, i3)) {
                        int iZzr3 = zzr(t, j);
                        iZzD4 = zzlk.zzD(i4 << 3);
                        iZzx = zzlk.zzx(iZzr3);
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 64:
                    if (zzP(t, i4, i3)) {
                        iZzD2 = zzlk.zzD(i4 << 3);
                        iZzo = iZzD2 + 4;
                        i2 += iZzo;
                    }
                    break;
                case 65:
                    if (zzP(t, i4, i3)) {
                        iZzD = zzlk.zzD(i4 << 3);
                        iZzo = iZzD + 8;
                        i2 += iZzo;
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzP(t, i4, i3)) {
                        int iZzr4 = zzr(t, j);
                        iZzD4 = zzlk.zzD(i4 << 3);
                        iZzx = zzlk.zzD((iZzr4 >> 31) ^ (iZzr4 + iZzr4));
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzP(t, i4, i3)) {
                        long jZzC3 = zzC(t, j);
                        iZzD4 = zzlk.zzD(i4 << 3);
                        iZzx = zzlk.zzE((jZzC3 >> 63) ^ (jZzC3 + jZzC3));
                        i = iZzD4 + iZzx;
                        i2 += i;
                    }
                    break;
                case 68:
                    if (zzP(t, i4, i3)) {
                        iZzo = zzlk.zzv(i4, (zznn) zzox.zzf(t, j), zzE(i3));
                        i2 += iZzo;
                    }
                    break;
            }
        }
        zzon<?, ?> zzonVar = this.zzn;
        return i2 + zzonVar.zza(zzonVar.zzc(t));
    }

    private static <T> int zzr(T t, long j) {
        return ((Integer) zzox.zzf(t, j)).intValue();
    }

    private final <K, V> int zzs(T t, byte[] bArr, int i, int i2, int i3, long j, zzkq zzkqVar) throws IOException {
        Unsafe unsafe = zzb;
        Object objZzF = zzF(i3);
        Object object = unsafe.getObject(t, j);
        if (!((zznh) object).zze()) {
            zznh<K, V> zznhVarZzb = zznh.zza().zzb();
            zzni.zzb(zznhVarZzb, object);
            unsafe.putObject(t, j, zznhVarZzb);
        }
        throw null;
    }

    private final int zzt(T t, byte[] bArr, int i, int i2, int i3, int i4, int i5, int i6, int i7, long j, int i8, zzkq zzkqVar) throws IOException {
        Unsafe unsafe = zzb;
        long j2 = this.zzc[i8 + 2] & 1048575;
        switch (i7) {
            case 51:
                if (i5 != 1) {
                    return i;
                }
                unsafe.putObject(t, j, Double.valueOf(Double.longBitsToDouble(zzkr.zzo(bArr, i))));
                unsafe.putInt(t, j2, i4);
                return i + 8;
            case 52:
                if (i5 != 5) {
                    return i;
                }
                unsafe.putObject(t, j, Float.valueOf(Float.intBitsToFloat(zzkr.zzb(bArr, i))));
                unsafe.putInt(t, j2, i4);
                return i + 4;
            case 53:
            case 54:
                if (i5 != 0) {
                    return i;
                }
                int iZzm = zzkr.zzm(bArr, i, zzkqVar);
                unsafe.putObject(t, j, Long.valueOf(zzkqVar.zzb));
                unsafe.putInt(t, j2, i4);
                return iZzm;
            case 55:
            case Place.TYPE_MOSQUE /* 62 */:
                if (i5 != 0) {
                    return i;
                }
                int iZzj = zzkr.zzj(bArr, i, zzkqVar);
                unsafe.putObject(t, j, Integer.valueOf(zzkqVar.zza));
                unsafe.putInt(t, j2, i4);
                return iZzj;
            case 56:
            case 65:
                if (i5 != 1) {
                    return i;
                }
                unsafe.putObject(t, j, Long.valueOf(zzkr.zzo(bArr, i)));
                unsafe.putInt(t, j2, i4);
                return i + 8;
            case 57:
            case 64:
                if (i5 != 5) {
                    return i;
                }
                unsafe.putObject(t, j, Integer.valueOf(zzkr.zzb(bArr, i)));
                unsafe.putInt(t, j2, i4);
                return i + 4;
            case 58:
                if (i5 != 0) {
                    return i;
                }
                int iZzm2 = zzkr.zzm(bArr, i, zzkqVar);
                unsafe.putObject(t, j, Boolean.valueOf(zzkqVar.zzb != 0));
                unsafe.putInt(t, j2, i4);
                return iZzm2;
            case 59:
                if (i5 != 2) {
                    return i;
                }
                int iZzj2 = zzkr.zzj(bArr, i, zzkqVar);
                int i9 = zzkqVar.zza;
                if (i9 == 0) {
                    unsafe.putObject(t, j, "");
                } else {
                    if ((i6 & DriveFile.MODE_WRITE_ONLY) != 0 && !zzpc.zzf(bArr, iZzj2, iZzj2 + i9)) {
                        throw zzmp.zzc();
                    }
                    unsafe.putObject(t, j, new String(bArr, iZzj2, i9, zzmn.zza));
                    iZzj2 += i9;
                }
                unsafe.putInt(t, j2, i4);
                return iZzj2;
            case 60:
                if (i5 != 2) {
                    return i;
                }
                int iZzd = zzkr.zzd(zzE(i8), bArr, i, i2, zzkqVar);
                Object object = unsafe.getInt(t, j2) == i4 ? unsafe.getObject(t, j) : null;
                if (object == null) {
                    unsafe.putObject(t, j, zzkqVar.zzc);
                } else {
                    unsafe.putObject(t, j, zzmn.zzg(object, zzkqVar.zzc));
                }
                unsafe.putInt(t, j2, i4);
                return iZzd;
            case 61:
                if (i5 != 2) {
                    return i;
                }
                int iZza = zzkr.zza(bArr, i, zzkqVar);
                unsafe.putObject(t, j, zzkqVar.zzc);
                unsafe.putInt(t, j2, i4);
                return iZza;
            case 63:
                if (i5 != 0) {
                    return i;
                }
                int iZzj3 = zzkr.zzj(bArr, i, zzkqVar);
                int i10 = zzkqVar.zza;
                zzmj zzmjVarZzD = zzD(i8);
                if (zzmjVarZzD == null || zzmjVarZzD.zza(i10)) {
                    unsafe.putObject(t, j, Integer.valueOf(i10));
                    unsafe.putInt(t, j2, i4);
                } else {
                    zzd(t).zzh(i3, Long.valueOf(i10));
                }
                return iZzj3;
            case Place.TYPE_MUSEUM /* 66 */:
                if (i5 != 0) {
                    return i;
                }
                int iZzj4 = zzkr.zzj(bArr, i, zzkqVar);
                unsafe.putObject(t, j, Integer.valueOf(zzlg.zzb(zzkqVar.zza)));
                unsafe.putInt(t, j2, i4);
                return iZzj4;
            case Place.TYPE_NIGHT_CLUB /* 67 */:
                if (i5 != 0) {
                    return i;
                }
                int iZzm3 = zzkr.zzm(bArr, i, zzkqVar);
                unsafe.putObject(t, j, Long.valueOf(zzlg.zzc(zzkqVar.zzb)));
                unsafe.putInt(t, j2, i4);
                return iZzm3;
            case 68:
                if (i5 != 3) {
                    return i;
                }
                int iZzc = zzkr.zzc(zzE(i8), bArr, i, i2, (i3 & (-8)) | 4, zzkqVar);
                Object object2 = unsafe.getInt(t, j2) == i4 ? unsafe.getObject(t, j) : null;
                if (object2 == null) {
                    unsafe.putObject(t, j, zzkqVar.zzc);
                } else {
                    unsafe.putObject(t, j, zzmn.zzg(object2, zzkqVar.zzc));
                }
                unsafe.putInt(t, j2, i4);
                return iZzc;
            default:
                return i;
        }
    }

    /* JADX WARN: Code restructure failed: missing block: B:101:0x029f, code lost:
    
        if (r0 != r15) goto L102;
     */
    /* JADX WARN: Code restructure failed: missing block: B:102:0x02a1, code lost:
    
        r15 = r29;
        r14 = r30;
        r12 = r31;
        r13 = r33;
        r11 = r34;
        r2 = r18;
        r1 = r19;
        r6 = r23;
        r7 = r26;
     */
    /* JADX WARN: Code restructure failed: missing block: B:103:0x02b5, code lost:
    
        r2 = r0;
     */
    /* JADX WARN: Code restructure failed: missing block: B:109:0x02e6, code lost:
    
        if (r0 != r15) goto L102;
     */
    /* JADX WARN: Code restructure failed: missing block: B:114:0x0309, code lost:
    
        if (r0 != r15) goto L102;
     */
    /* JADX WARN: Failed to find 'out' block for switch in B:26:0x0086. Please report as an issue. */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private final int zzu(T r30, byte[] r31, int r32, int r33, com.google.android.gms.internal.contextmanager.zzkq r34) throws java.io.IOException {
        /*
            Method dump skipped, instruction units count: 886
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.contextmanager.zznq.zzu(java.lang.Object, byte[], int, int, com.google.android.gms.internal.contextmanager.zzkq):int");
    }

    /* JADX WARN: Multi-variable type inference failed */
    private final int zzv(T t, byte[] bArr, int i, int i2, int i3, int i4, int i5, int i6, long j, int i7, long j2, zzkq zzkqVar) throws IOException {
        int i8;
        int i9;
        int i10;
        int i11;
        int iZzj;
        int iZzj2 = i;
        Unsafe unsafe = zzb;
        zzmm zzmmVarZzd = (zzmm) unsafe.getObject(t, j2);
        if (!zzmmVarZzd.zzc()) {
            int size = zzmmVarZzd.size();
            zzmmVarZzd = zzmmVarZzd.zzd(size == 0 ? 10 : size + size);
            unsafe.putObject(t, j2, zzmmVarZzd);
        }
        switch (i7) {
            case 18:
            case 35:
                if (i5 == 2) {
                    zzlm zzlmVar = (zzlm) zzmmVarZzd;
                    int iZzj3 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                    int i12 = zzkqVar.zza + iZzj3;
                    while (iZzj3 < i12) {
                        zzlmVar.zze(Double.longBitsToDouble(zzkr.zzo(bArr, iZzj3)));
                        iZzj3 += 8;
                    }
                    if (iZzj3 == i12) {
                        return iZzj3;
                    }
                    throw zzmp.zzg();
                }
                if (i5 == 1) {
                    zzlm zzlmVar2 = (zzlm) zzmmVarZzd;
                    zzlmVar2.zze(Double.longBitsToDouble(zzkr.zzo(bArr, i)));
                    while (true) {
                        i8 = iZzj2 + 8;
                        if (i8 < i2) {
                            iZzj2 = zzkr.zzj(bArr, i8, zzkqVar);
                            if (i3 == zzkqVar.zza) {
                                zzlmVar2.zze(Double.longBitsToDouble(zzkr.zzo(bArr, iZzj2)));
                            }
                        }
                    }
                    return i8;
                }
                return iZzj2;
            case 19:
            case 36:
                if (i5 == 2) {
                    zzlw zzlwVar = (zzlw) zzmmVarZzd;
                    int iZzj4 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                    int i13 = zzkqVar.zza + iZzj4;
                    while (iZzj4 < i13) {
                        zzlwVar.zze(Float.intBitsToFloat(zzkr.zzb(bArr, iZzj4)));
                        iZzj4 += 4;
                    }
                    if (iZzj4 == i13) {
                        return iZzj4;
                    }
                    throw zzmp.zzg();
                }
                if (i5 == 5) {
                    zzlw zzlwVar2 = (zzlw) zzmmVarZzd;
                    zzlwVar2.zze(Float.intBitsToFloat(zzkr.zzb(bArr, i)));
                    while (true) {
                        i9 = iZzj2 + 4;
                        if (i9 < i2) {
                            iZzj2 = zzkr.zzj(bArr, i9, zzkqVar);
                            if (i3 == zzkqVar.zza) {
                                zzlwVar2.zze(Float.intBitsToFloat(zzkr.zzb(bArr, iZzj2)));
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
                    zznc zzncVar = (zznc) zzmmVarZzd;
                    int iZzj5 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                    int i14 = zzkqVar.zza + iZzj5;
                    while (iZzj5 < i14) {
                        iZzj5 = zzkr.zzm(bArr, iZzj5, zzkqVar);
                        zzncVar.zzf(zzkqVar.zzb);
                    }
                    if (iZzj5 == i14) {
                        return iZzj5;
                    }
                    throw zzmp.zzg();
                }
                if (i5 == 0) {
                    zznc zzncVar2 = (zznc) zzmmVarZzd;
                    int iZzm = zzkr.zzm(bArr, iZzj2, zzkqVar);
                    zzncVar2.zzf(zzkqVar.zzb);
                    while (iZzm < i2) {
                        int iZzj6 = zzkr.zzj(bArr, iZzm, zzkqVar);
                        if (i3 != zzkqVar.zza) {
                            return iZzm;
                        }
                        iZzm = zzkr.zzm(bArr, iZzj6, zzkqVar);
                        zzncVar2.zzf(zzkqVar.zzb);
                    }
                    return iZzm;
                }
                return iZzj2;
            case 22:
            case 29:
            case 39:
            case 43:
                if (i5 == 2) {
                    return zzkr.zzf(bArr, iZzj2, zzmmVarZzd, zzkqVar);
                }
                if (i5 == 0) {
                    return zzkr.zzl(i3, bArr, i, i2, zzmmVarZzd, zzkqVar);
                }
                return iZzj2;
            case 23:
            case 32:
            case 40:
            case 46:
                if (i5 == 2) {
                    zznc zzncVar3 = (zznc) zzmmVarZzd;
                    int iZzj7 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                    int i15 = zzkqVar.zza + iZzj7;
                    while (iZzj7 < i15) {
                        zzncVar3.zzf(zzkr.zzo(bArr, iZzj7));
                        iZzj7 += 8;
                    }
                    if (iZzj7 == i15) {
                        return iZzj7;
                    }
                    throw zzmp.zzg();
                }
                if (i5 == 1) {
                    zznc zzncVar4 = (zznc) zzmmVarZzd;
                    zzncVar4.zzf(zzkr.zzo(bArr, i));
                    while (true) {
                        i10 = iZzj2 + 8;
                        if (i10 < i2) {
                            iZzj2 = zzkr.zzj(bArr, i10, zzkqVar);
                            if (i3 == zzkqVar.zza) {
                                zzncVar4.zzf(zzkr.zzo(bArr, iZzj2));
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
                    zzmg zzmgVar = (zzmg) zzmmVarZzd;
                    int iZzj8 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                    int i16 = zzkqVar.zza + iZzj8;
                    while (iZzj8 < i16) {
                        zzmgVar.zzh(zzkr.zzb(bArr, iZzj8));
                        iZzj8 += 4;
                    }
                    if (iZzj8 == i16) {
                        return iZzj8;
                    }
                    throw zzmp.zzg();
                }
                if (i5 == 5) {
                    zzmg zzmgVar2 = (zzmg) zzmmVarZzd;
                    zzmgVar2.zzh(zzkr.zzb(bArr, i));
                    while (true) {
                        i11 = iZzj2 + 4;
                        if (i11 < i2) {
                            iZzj2 = zzkr.zzj(bArr, i11, zzkqVar);
                            if (i3 == zzkqVar.zza) {
                                zzmgVar2.zzh(zzkr.zzb(bArr, iZzj2));
                            }
                        }
                    }
                    return i11;
                }
                return iZzj2;
            case 25:
            case 42:
                if (i5 == 2) {
                    zzks zzksVar = (zzks) zzmmVarZzd;
                    iZzj = zzkr.zzj(bArr, iZzj2, zzkqVar);
                    int i17 = zzkqVar.zza + iZzj;
                    while (iZzj < i17) {
                        iZzj = zzkr.zzm(bArr, iZzj, zzkqVar);
                        zzksVar.zze(zzkqVar.zzb != 0);
                    }
                    if (iZzj != i17) {
                        throw zzmp.zzg();
                    }
                    return iZzj;
                }
                if (i5 == 0) {
                    zzks zzksVar2 = (zzks) zzmmVarZzd;
                    int iZzm2 = zzkr.zzm(bArr, iZzj2, zzkqVar);
                    zzksVar2.zze(zzkqVar.zzb != 0);
                    while (iZzm2 < i2) {
                        int iZzj9 = zzkr.zzj(bArr, iZzm2, zzkqVar);
                        if (i3 != zzkqVar.zza) {
                            return iZzm2;
                        }
                        iZzm2 = zzkr.zzm(bArr, iZzj9, zzkqVar);
                        zzksVar2.zze(zzkqVar.zzb != 0);
                    }
                    return iZzm2;
                }
                return iZzj2;
            case 26:
                if (i5 == 2) {
                    if ((j & 536870912) == 0) {
                        iZzj2 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                        int i18 = zzkqVar.zza;
                        if (i18 < 0) {
                            throw zzmp.zzd();
                        }
                        if (i18 == 0) {
                            zzmmVarZzd.add("");
                        } else {
                            zzmmVarZzd.add(new String(bArr, iZzj2, i18, zzmn.zza));
                            iZzj2 += i18;
                        }
                        while (iZzj2 < i2) {
                            int iZzj10 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                            if (i3 == zzkqVar.zza) {
                                iZzj2 = zzkr.zzj(bArr, iZzj10, zzkqVar);
                                int i19 = zzkqVar.zza;
                                if (i19 < 0) {
                                    throw zzmp.zzd();
                                }
                                if (i19 == 0) {
                                    zzmmVarZzd.add("");
                                } else {
                                    zzmmVarZzd.add(new String(bArr, iZzj2, i19, zzmn.zza));
                                    iZzj2 += i19;
                                }
                            }
                        }
                    } else {
                        iZzj2 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                        int i20 = zzkqVar.zza;
                        if (i20 < 0) {
                            throw zzmp.zzd();
                        }
                        if (i20 == 0) {
                            zzmmVarZzd.add("");
                        } else {
                            int i21 = iZzj2 + i20;
                            if (!zzpc.zzf(bArr, iZzj2, i21)) {
                                throw zzmp.zzc();
                            }
                            zzmmVarZzd.add(new String(bArr, iZzj2, i20, zzmn.zza));
                            iZzj2 = i21;
                        }
                        while (iZzj2 < i2) {
                            int iZzj11 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                            if (i3 == zzkqVar.zza) {
                                iZzj2 = zzkr.zzj(bArr, iZzj11, zzkqVar);
                                int i22 = zzkqVar.zza;
                                if (i22 < 0) {
                                    throw zzmp.zzd();
                                }
                                if (i22 == 0) {
                                    zzmmVarZzd.add("");
                                } else {
                                    int i23 = iZzj2 + i22;
                                    if (!zzpc.zzf(bArr, iZzj2, i23)) {
                                        throw zzmp.zzc();
                                    }
                                    zzmmVarZzd.add(new String(bArr, iZzj2, i22, zzmn.zza));
                                    iZzj2 = i23;
                                }
                            }
                        }
                    }
                }
                return iZzj2;
            case 27:
                if (i5 == 2) {
                    return zzkr.zze(zzE(i6), i3, bArr, i, i2, zzmmVarZzd, zzkqVar);
                }
                return iZzj2;
            case 28:
                if (i5 == 2) {
                    int iZzj12 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                    int i24 = zzkqVar.zza;
                    if (i24 < 0) {
                        throw zzmp.zzd();
                    }
                    if (i24 > bArr.length - iZzj12) {
                        throw zzmp.zzg();
                    }
                    if (i24 == 0) {
                        zzmmVarZzd.add(zzld.zzb);
                    } else {
                        zzmmVarZzd.add(zzld.zzn(bArr, iZzj12, i24));
                        iZzj12 += i24;
                    }
                    while (iZzj12 < i2) {
                        int iZzj13 = zzkr.zzj(bArr, iZzj12, zzkqVar);
                        if (i3 != zzkqVar.zza) {
                            return iZzj12;
                        }
                        iZzj12 = zzkr.zzj(bArr, iZzj13, zzkqVar);
                        int i25 = zzkqVar.zza;
                        if (i25 < 0) {
                            throw zzmp.zzd();
                        }
                        if (i25 > bArr.length - iZzj12) {
                            throw zzmp.zzg();
                        }
                        if (i25 == 0) {
                            zzmmVarZzd.add(zzld.zzb);
                        } else {
                            zzmmVarZzd.add(zzld.zzn(bArr, iZzj12, i25));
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
                        iZzj = zzkr.zzl(i3, bArr, i, i2, zzmmVarZzd, zzkqVar);
                    }
                    return iZzj2;
                }
                iZzj = zzkr.zzf(bArr, iZzj2, zzmmVarZzd, zzkqVar);
                zzmf zzmfVar = (zzmf) t;
                zzoo zzooVar = zzmfVar.zzc;
                if (zzooVar == zzoo.zzc()) {
                    zzooVar = null;
                }
                Object objZzC = zzob.zzC(i4, zzmmVarZzd, zzD(i6), zzooVar, this.zzn);
                if (objZzC != null) {
                    zzmfVar.zzc = (zzoo) objZzC;
                    return iZzj;
                }
                return iZzj;
            case 33:
            case 47:
                if (i5 == 2) {
                    zzmg zzmgVar3 = (zzmg) zzmmVarZzd;
                    int iZzj14 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                    int i26 = zzkqVar.zza + iZzj14;
                    while (iZzj14 < i26) {
                        iZzj14 = zzkr.zzj(bArr, iZzj14, zzkqVar);
                        zzmgVar3.zzh(zzlg.zzb(zzkqVar.zza));
                    }
                    if (iZzj14 == i26) {
                        return iZzj14;
                    }
                    throw zzmp.zzg();
                }
                if (i5 == 0) {
                    zzmg zzmgVar4 = (zzmg) zzmmVarZzd;
                    int iZzj15 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                    zzmgVar4.zzh(zzlg.zzb(zzkqVar.zza));
                    while (iZzj15 < i2) {
                        int iZzj16 = zzkr.zzj(bArr, iZzj15, zzkqVar);
                        if (i3 != zzkqVar.zza) {
                            return iZzj15;
                        }
                        iZzj15 = zzkr.zzj(bArr, iZzj16, zzkqVar);
                        zzmgVar4.zzh(zzlg.zzb(zzkqVar.zza));
                    }
                    return iZzj15;
                }
                return iZzj2;
            case 34:
            case 48:
                if (i5 == 2) {
                    zznc zzncVar5 = (zznc) zzmmVarZzd;
                    int iZzj17 = zzkr.zzj(bArr, iZzj2, zzkqVar);
                    int i27 = zzkqVar.zza + iZzj17;
                    while (iZzj17 < i27) {
                        iZzj17 = zzkr.zzm(bArr, iZzj17, zzkqVar);
                        zzncVar5.zzf(zzlg.zzc(zzkqVar.zzb));
                    }
                    if (iZzj17 == i27) {
                        return iZzj17;
                    }
                    throw zzmp.zzg();
                }
                if (i5 == 0) {
                    zznc zzncVar6 = (zznc) zzmmVarZzd;
                    int iZzm3 = zzkr.zzm(bArr, iZzj2, zzkqVar);
                    zzncVar6.zzf(zzlg.zzc(zzkqVar.zzb));
                    while (iZzm3 < i2) {
                        int iZzj18 = zzkr.zzj(bArr, iZzm3, zzkqVar);
                        if (i3 != zzkqVar.zza) {
                            return iZzm3;
                        }
                        iZzm3 = zzkr.zzm(bArr, iZzj18, zzkqVar);
                        zzncVar6.zzf(zzlg.zzc(zzkqVar.zzb));
                    }
                    return iZzm3;
                }
                return iZzj2;
            default:
                if (i5 == 3) {
                    zznz zznzVarZzE = zzE(i6);
                    int i28 = (i3 & (-8)) | 4;
                    int iZzc = zzkr.zzc(zznzVarZzE, bArr, i, i2, i28, zzkqVar);
                    zzmmVarZzd.add(zzkqVar.zzc);
                    while (iZzc < i2) {
                        int iZzj19 = zzkr.zzj(bArr, iZzc, zzkqVar);
                        if (i3 != zzkqVar.zza) {
                            return iZzc;
                        }
                        iZzc = zzkr.zzc(zznzVarZzE, bArr, iZzj19, i2, i28, zzkqVar);
                        zzmmVarZzd.add(zzkqVar.zzc);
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

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final int zza(T t) {
        return this.zzi ? zzq(t) : zzp(t);
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final int zzb(T t) {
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
                    iZzc = zzmn.zzc(Double.doubleToLongBits(zzox.zza(t, j)));
                    i2 = i + iZzc;
                    break;
                case 1:
                    i = i2 * 53;
                    iZzc = Float.floatToIntBits(zzox.zzb(t, j));
                    i2 = i + iZzc;
                    break;
                case 2:
                    i = i2 * 53;
                    iZzc = zzmn.zzc(zzox.zzd(t, j));
                    i2 = i + iZzc;
                    break;
                case 3:
                    i = i2 * 53;
                    iZzc = zzmn.zzc(zzox.zzd(t, j));
                    i2 = i + iZzc;
                    break;
                case 4:
                    i = i2 * 53;
                    iZzc = zzox.zzc(t, j);
                    i2 = i + iZzc;
                    break;
                case 5:
                    i = i2 * 53;
                    iZzc = zzmn.zzc(zzox.zzd(t, j));
                    i2 = i + iZzc;
                    break;
                case 6:
                    i = i2 * 53;
                    iZzc = zzox.zzc(t, j);
                    i2 = i + iZzc;
                    break;
                case 7:
                    i = i2 * 53;
                    iZzc = zzmn.zza(zzox.zzw(t, j));
                    i2 = i + iZzc;
                    break;
                case 8:
                    i = i2 * 53;
                    iZzc = ((String) zzox.zzf(t, j)).hashCode();
                    i2 = i + iZzc;
                    break;
                case 9:
                    Object objZzf = zzox.zzf(t, j);
                    if (objZzf != null) {
                        iHashCode = objZzf.hashCode();
                    }
                    i2 = (i2 * 53) + iHashCode;
                    break;
                case 10:
                    i = i2 * 53;
                    iZzc = zzox.zzf(t, j).hashCode();
                    i2 = i + iZzc;
                    break;
                case 11:
                    i = i2 * 53;
                    iZzc = zzox.zzc(t, j);
                    i2 = i + iZzc;
                    break;
                case 12:
                    i = i2 * 53;
                    iZzc = zzox.zzc(t, j);
                    i2 = i + iZzc;
                    break;
                case 13:
                    i = i2 * 53;
                    iZzc = zzox.zzc(t, j);
                    i2 = i + iZzc;
                    break;
                case 14:
                    i = i2 * 53;
                    iZzc = zzmn.zzc(zzox.zzd(t, j));
                    i2 = i + iZzc;
                    break;
                case 15:
                    i = i2 * 53;
                    iZzc = zzox.zzc(t, j);
                    i2 = i + iZzc;
                    break;
                case 16:
                    i = i2 * 53;
                    iZzc = zzmn.zzc(zzox.zzd(t, j));
                    i2 = i + iZzc;
                    break;
                case 17:
                    Object objZzf2 = zzox.zzf(t, j);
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
                    iZzc = zzox.zzf(t, j).hashCode();
                    i2 = i + iZzc;
                    break;
                case 50:
                    i = i2 * 53;
                    iZzc = zzox.zzf(t, j).hashCode();
                    i2 = i + iZzc;
                    break;
                case 51:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzmn.zzc(Double.doubleToLongBits(zzn(t, j)));
                        i2 = i + iZzc;
                    }
                    break;
                case 52:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = Float.floatToIntBits(zzo(t, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 53:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzmn.zzc(zzC(t, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 54:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzmn.zzc(zzC(t, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 55:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(t, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 56:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzmn.zzc(zzC(t, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 57:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(t, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 58:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzmn.zza(zzQ(t, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 59:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = ((String) zzox.zzf(t, j)).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
                case 60:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzox.zzf(t, j).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
                case 61:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzox.zzf(t, j).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
                case Place.TYPE_MOSQUE /* 62 */:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(t, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 63:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(t, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 64:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(t, j);
                        i2 = i + iZzc;
                    }
                    break;
                case 65:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzmn.zzc(zzC(t, j));
                        i2 = i + iZzc;
                    }
                    break;
                case Place.TYPE_MUSEUM /* 66 */:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzr(t, j);
                        i2 = i + iZzc;
                    }
                    break;
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzmn.zzc(zzC(t, j));
                        i2 = i + iZzc;
                    }
                    break;
                case 68:
                    if (zzP(t, i4, i3)) {
                        i = i2 * 53;
                        iZzc = zzox.zzf(t, j).hashCode();
                        i2 = i + iZzc;
                    }
                    break;
            }
        }
        int iHashCode2 = (i2 * 53) + this.zzn.zzc(t).hashCode();
        return this.zzh ? (iHashCode2 * 53) + this.zzo.zzb(t).zza.hashCode() : iHashCode2;
    }

    /* JADX WARN: Code restructure failed: missing block: B:189:0x05e1, code lost:
    
        if (r2 == r3) goto L191;
     */
    /* JADX WARN: Code restructure failed: missing block: B:190:0x05e3, code lost:
    
        r28.putInt(r13, r2, r5);
     */
    /* JADX WARN: Code restructure failed: missing block: B:191:0x05e9, code lost:
    
        r2 = r9.zzk;
     */
    /* JADX WARN: Code restructure failed: missing block: B:193:0x05ed, code lost:
    
        if (r2 >= r9.zzl) goto L277;
     */
    /* JADX WARN: Code restructure failed: missing block: B:194:0x05ef, code lost:
    
        r4 = r9.zzj[r2];
        r5 = r9.zzc[r4];
        r5 = com.google.android.gms.internal.contextmanager.zzox.zzf(r13, r9.zzB(r4) & r3);
     */
    /* JADX WARN: Code restructure failed: missing block: B:195:0x0601, code lost:
    
        if (r5 != null) goto L197;
     */
    /* JADX WARN: Code restructure failed: missing block: B:198:0x0608, code lost:
    
        if (r9.zzD(r4) != null) goto L278;
     */
    /* JADX WARN: Code restructure failed: missing block: B:199:0x060a, code lost:
    
        r2 = r2 + 1;
     */
    /* JADX WARN: Code restructure failed: missing block: B:200:0x060d, code lost:
    
        r5 = (com.google.android.gms.internal.contextmanager.zznh) r5;
        r0 = (com.google.android.gms.internal.contextmanager.zzng) r9.zzF(r4);
     */
    /* JADX WARN: Code restructure failed: missing block: B:201:0x0615, code lost:
    
        throw null;
     */
    /* JADX WARN: Code restructure failed: missing block: B:202:0x0616, code lost:
    
        if (r7 != 0) goto L207;
     */
    /* JADX WARN: Code restructure failed: missing block: B:203:0x0618, code lost:
    
        if (r0 != r6) goto L205;
     */
    /* JADX WARN: Code restructure failed: missing block: B:206:0x061f, code lost:
    
        throw com.google.android.gms.internal.contextmanager.zzmp.zze();
     */
    /* JADX WARN: Code restructure failed: missing block: B:207:0x0620, code lost:
    
        if (r0 > r6) goto L210;
     */
    /* JADX WARN: Code restructure failed: missing block: B:208:0x0622, code lost:
    
        if (r1 != r7) goto L210;
     */
    /* JADX WARN: Code restructure failed: missing block: B:209:0x0624, code lost:
    
        return r0;
     */
    /* JADX WARN: Code restructure failed: missing block: B:211:0x0629, code lost:
    
        throw com.google.android.gms.internal.contextmanager.zzmp.zze();
     */
    /* JADX WARN: Removed duplicated region for block: B:175:0x0580  */
    /* JADX WARN: Removed duplicated region for block: B:178:0x0585  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    final int zzc(T r31, byte[] r32, int r33, int r34, int r35, com.google.android.gms.internal.contextmanager.zzkq r36) throws java.io.IOException {
        /*
            Method dump skipped, instruction units count: 1656
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.contextmanager.zznq.zzc(java.lang.Object, byte[], int, int, int, com.google.android.gms.internal.contextmanager.zzkq):int");
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final T zze() {
        return (T) ((zzmf) this.zzg).zzf(4, null, null);
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final void zzf(T t) {
        int i;
        int i2 = this.zzk;
        while (true) {
            i = this.zzl;
            if (i2 >= i) {
                break;
            }
            long jZzB = zzB(this.zzj[i2]) & 1048575;
            Object objZzf = zzox.zzf(t, jZzB);
            if (objZzf != null) {
                ((zznh) objZzf).zzc();
                zzox.zzs(t, jZzB, objZzf);
            }
            i2++;
        }
        int length = this.zzj.length;
        while (i < length) {
            this.zzm.zza(t, this.zzj[i]);
            i++;
        }
        this.zzn.zzg(t);
        if (this.zzh) {
            this.zzo.zze(t);
        }
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final void zzh(T t, byte[] bArr, int i, int i2, zzkq zzkqVar) throws IOException {
        if (this.zzi) {
            zzu(t, bArr, i, i2, zzkqVar);
        } else {
            zzc(t, bArr, i, i2, 0, zzkqVar);
        }
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final boolean zzi(T t, T t2) {
        boolean zZzH;
        int length = this.zzc.length;
        for (int i = 0; i < length; i += 3) {
            int iZzB = zzB(i);
            long j = iZzB & 1048575;
            switch (zzA(iZzB)) {
                case 0:
                    if (!zzL(t, t2, i) || Double.doubleToLongBits(zzox.zza(t, j)) != Double.doubleToLongBits(zzox.zza(t2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 1:
                    if (!zzL(t, t2, i) || Float.floatToIntBits(zzox.zzb(t, j)) != Float.floatToIntBits(zzox.zzb(t2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 2:
                    if (!zzL(t, t2, i) || zzox.zzd(t, j) != zzox.zzd(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 3:
                    if (!zzL(t, t2, i) || zzox.zzd(t, j) != zzox.zzd(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 4:
                    if (!zzL(t, t2, i) || zzox.zzc(t, j) != zzox.zzc(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 5:
                    if (!zzL(t, t2, i) || zzox.zzd(t, j) != zzox.zzd(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 6:
                    if (!zzL(t, t2, i) || zzox.zzc(t, j) != zzox.zzc(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 7:
                    if (!zzL(t, t2, i) || zzox.zzw(t, j) != zzox.zzw(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 8:
                    if (!zzL(t, t2, i) || !zzob.zzH(zzox.zzf(t, j), zzox.zzf(t2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 9:
                    if (!zzL(t, t2, i) || !zzob.zzH(zzox.zzf(t, j), zzox.zzf(t2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 10:
                    if (!zzL(t, t2, i) || !zzob.zzH(zzox.zzf(t, j), zzox.zzf(t2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 11:
                    if (!zzL(t, t2, i) || zzox.zzc(t, j) != zzox.zzc(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 12:
                    if (!zzL(t, t2, i) || zzox.zzc(t, j) != zzox.zzc(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 13:
                    if (!zzL(t, t2, i) || zzox.zzc(t, j) != zzox.zzc(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 14:
                    if (!zzL(t, t2, i) || zzox.zzd(t, j) != zzox.zzd(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 15:
                    if (!zzL(t, t2, i) || zzox.zzc(t, j) != zzox.zzc(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 16:
                    if (!zzL(t, t2, i) || zzox.zzd(t, j) != zzox.zzd(t2, j)) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                case 17:
                    if (!zzL(t, t2, i) || !zzob.zzH(zzox.zzf(t, j), zzox.zzf(t2, j))) {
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
                    zZzH = zzob.zzH(zzox.zzf(t, j), zzox.zzf(t2, j));
                    break;
                case 50:
                    zZzH = zzob.zzH(zzox.zzf(t, j), zzox.zzf(t2, j));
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
                    if (zzox.zzc(t, jZzy) != zzox.zzc(t2, jZzy) || !zzob.zzH(zzox.zzf(t, j), zzox.zzf(t2, j))) {
                        return false;
                    }
                    continue;
                    break;
                    break;
                default:
                    break;
            }
            if (!zZzH) {
                return false;
            }
        }
        if (!this.zzn.zzc(t).equals(this.zzn.zzc(t2))) {
            return false;
        }
        if (this.zzh) {
            return this.zzo.zzb(t).equals(this.zzo.zzb(t2));
        }
        return true;
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:42:0x009d  */
    @Override // com.google.android.gms.internal.contextmanager.zznz
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final boolean zzj(T r18) {
        /*
            Method dump skipped, instruction units count: 248
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.contextmanager.zznq.zzj(java.lang.Object):boolean");
    }

    /* JADX WARN: Removed duplicated region for block: B:100:0x0321  */
    /* JADX WARN: Removed duplicated region for block: B:101:0x0336  */
    /* JADX WARN: Removed duplicated region for block: B:102:0x0347  */
    /* JADX WARN: Removed duplicated region for block: B:103:0x0358  */
    /* JADX WARN: Removed duplicated region for block: B:104:0x0369  */
    /* JADX WARN: Removed duplicated region for block: B:105:0x037a  */
    /* JADX WARN: Removed duplicated region for block: B:106:0x038b  */
    /* JADX WARN: Removed duplicated region for block: B:107:0x039c  */
    /* JADX WARN: Removed duplicated region for block: B:108:0x03ad  */
    /* JADX WARN: Removed duplicated region for block: B:109:0x03be  */
    /* JADX WARN: Removed duplicated region for block: B:110:0x03cf  */
    /* JADX WARN: Removed duplicated region for block: B:113:0x03e4  */
    /* JADX WARN: Removed duplicated region for block: B:116:0x03f5  */
    /* JADX WARN: Removed duplicated region for block: B:119:0x0406  */
    /* JADX WARN: Removed duplicated region for block: B:122:0x0417  */
    /* JADX WARN: Removed duplicated region for block: B:125:0x0428  */
    /* JADX WARN: Removed duplicated region for block: B:128:0x0439  */
    /* JADX WARN: Removed duplicated region for block: B:131:0x044a  */
    /* JADX WARN: Removed duplicated region for block: B:134:0x045d  */
    /* JADX WARN: Removed duplicated region for block: B:137:0x0472  */
    /* JADX WARN: Removed duplicated region for block: B:140:0x0483  */
    /* JADX WARN: Removed duplicated region for block: B:143:0x0494  */
    /* JADX WARN: Removed duplicated region for block: B:146:0x04a4  */
    /* JADX WARN: Removed duplicated region for block: B:149:0x04b4  */
    /* JADX WARN: Removed duplicated region for block: B:152:0x04c4  */
    /* JADX WARN: Removed duplicated region for block: B:155:0x04d4  */
    /* JADX WARN: Removed duplicated region for block: B:158:0x04e4  */
    /* JADX WARN: Removed duplicated region for block: B:161:0x04f4  */
    /* JADX WARN: Removed duplicated region for block: B:23:0x0060  */
    /* JADX WARN: Removed duplicated region for block: B:26:0x0075  */
    /* JADX WARN: Removed duplicated region for block: B:280:0x0503 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:29:0x0086  */
    /* JADX WARN: Removed duplicated region for block: B:32:0x0097  */
    /* JADX WARN: Removed duplicated region for block: B:35:0x00a8  */
    /* JADX WARN: Removed duplicated region for block: B:38:0x00b9  */
    /* JADX WARN: Removed duplicated region for block: B:41:0x00ca  */
    /* JADX WARN: Removed duplicated region for block: B:44:0x00db  */
    /* JADX WARN: Removed duplicated region for block: B:47:0x00ee  */
    /* JADX WARN: Removed duplicated region for block: B:50:0x0103  */
    /* JADX WARN: Removed duplicated region for block: B:53:0x0114  */
    /* JADX WARN: Removed duplicated region for block: B:56:0x0125  */
    /* JADX WARN: Removed duplicated region for block: B:59:0x0136  */
    /* JADX WARN: Removed duplicated region for block: B:62:0x0147  */
    /* JADX WARN: Removed duplicated region for block: B:65:0x0158  */
    /* JADX WARN: Removed duplicated region for block: B:68:0x0169  */
    /* JADX WARN: Removed duplicated region for block: B:71:0x017a  */
    /* JADX WARN: Removed duplicated region for block: B:74:0x018b  */
    /* JADX WARN: Removed duplicated region for block: B:77:0x019c  */
    /* JADX WARN: Removed duplicated region for block: B:78:0x01a7  */
    /* JADX WARN: Removed duplicated region for block: B:79:0x01bc  */
    /* JADX WARN: Removed duplicated region for block: B:80:0x01cd  */
    /* JADX WARN: Removed duplicated region for block: B:81:0x01de  */
    /* JADX WARN: Removed duplicated region for block: B:82:0x01ef  */
    /* JADX WARN: Removed duplicated region for block: B:83:0x0200  */
    /* JADX WARN: Removed duplicated region for block: B:84:0x0211  */
    /* JADX WARN: Removed duplicated region for block: B:85:0x0222  */
    /* JADX WARN: Removed duplicated region for block: B:86:0x0233  */
    /* JADX WARN: Removed duplicated region for block: B:87:0x0244  */
    /* JADX WARN: Removed duplicated region for block: B:88:0x0255  */
    /* JADX WARN: Removed duplicated region for block: B:89:0x0266  */
    /* JADX WARN: Removed duplicated region for block: B:90:0x0277  */
    /* JADX WARN: Removed duplicated region for block: B:91:0x0288  */
    /* JADX WARN: Removed duplicated region for block: B:92:0x0299  */
    /* JADX WARN: Removed duplicated region for block: B:93:0x02aa  */
    /* JADX WARN: Removed duplicated region for block: B:94:0x02bb  */
    /* JADX WARN: Removed duplicated region for block: B:95:0x02cc  */
    /* JADX WARN: Removed duplicated region for block: B:96:0x02dd  */
    /* JADX WARN: Removed duplicated region for block: B:97:0x02ee  */
    /* JADX WARN: Removed duplicated region for block: B:98:0x02ff  */
    /* JADX WARN: Removed duplicated region for block: B:99:0x0310  */
    /* JADX WARN: Removed duplicated region for block: B:9:0x0022  */
    @Override // com.google.android.gms.internal.contextmanager.zznz
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final void zzm(T r13, com.google.android.gms.internal.contextmanager.zzll r14) throws java.io.IOException {
        /*
            Method dump skipped, instruction units count: 1466
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.contextmanager.zznq.zzm(java.lang.Object, com.google.android.gms.internal.contextmanager.zzll):void");
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final void zzg(T t, T t2) {
        t2.getClass();
        for (int i = 0; i < this.zzc.length; i += 3) {
            int iZzB = zzB(i);
            long j = 1048575 & iZzB;
            int i2 = this.zzc[i];
            switch (zzA(iZzB)) {
                case 0:
                    if (zzM(t2, i)) {
                        zzox.zzo(t, j, zzox.zza(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 1:
                    if (zzM(t2, i)) {
                        zzox.zzp(t, j, zzox.zzb(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 2:
                    if (zzM(t2, i)) {
                        zzox.zzr(t, j, zzox.zzd(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 3:
                    if (zzM(t2, i)) {
                        zzox.zzr(t, j, zzox.zzd(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 4:
                    if (zzM(t2, i)) {
                        zzox.zzq(t, j, zzox.zzc(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 5:
                    if (zzM(t2, i)) {
                        zzox.zzr(t, j, zzox.zzd(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 6:
                    if (zzM(t2, i)) {
                        zzox.zzq(t, j, zzox.zzc(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 7:
                    if (zzM(t2, i)) {
                        zzox.zzm(t, j, zzox.zzw(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 8:
                    if (zzM(t2, i)) {
                        zzox.zzs(t, j, zzox.zzf(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 9:
                    zzH(t, t2, i);
                    break;
                case 10:
                    if (zzM(t2, i)) {
                        zzox.zzs(t, j, zzox.zzf(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 11:
                    if (zzM(t2, i)) {
                        zzox.zzq(t, j, zzox.zzc(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 12:
                    if (zzM(t2, i)) {
                        zzox.zzq(t, j, zzox.zzc(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 13:
                    if (zzM(t2, i)) {
                        zzox.zzq(t, j, zzox.zzc(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 14:
                    if (zzM(t2, i)) {
                        zzox.zzr(t, j, zzox.zzd(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 15:
                    if (zzM(t2, i)) {
                        zzox.zzq(t, j, zzox.zzc(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 16:
                    if (zzM(t2, i)) {
                        zzox.zzr(t, j, zzox.zzd(t2, j));
                        zzJ(t, i);
                    }
                    break;
                case 17:
                    zzH(t, t2, i);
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
                    this.zzm.zzb(t, t2, j);
                    break;
                case 50:
                    zzob.zzI(this.zzq, t, t2, j);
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
                    if (zzP(t2, i2, i)) {
                        zzox.zzs(t, j, zzox.zzf(t2, j));
                        zzK(t, i2, i);
                    }
                    break;
                case 60:
                    zzI(t, t2, i);
                    break;
                case 61:
                case Place.TYPE_MOSQUE /* 62 */:
                case 63:
                case 64:
                case 65:
                case Place.TYPE_MUSEUM /* 66 */:
                case Place.TYPE_NIGHT_CLUB /* 67 */:
                    if (zzP(t2, i2, i)) {
                        zzox.zzs(t, j, zzox.zzf(t2, j));
                        zzK(t, i2, i);
                    }
                    break;
                case 68:
                    zzI(t, t2, i);
                    break;
            }
        }
        zzob.zzF(this.zzn, t, t2);
        if (this.zzh) {
            zzob.zzE(this.zzo, t, t2);
        }
    }
}
