package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.internal.contextmanager.zzlt;
import java.util.Iterator;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzlu<T extends zzlt<T>> {
    private static final zzlu zzb = new zzlu(true);
    final zzoj<T, Object> zza = new zzoc(16);
    private boolean zzc;
    private boolean zzd;

    private zzlu() {
    }

    public static int zza(zzlt<?> zzltVar, Object obj) {
        zzpd zzpdVarZzd = zzltVar.zzd();
        zzltVar.zza();
        zzltVar.zzg();
        int iZzC = zzlk.zzC(106879161);
        if (zzpdVarZzd == zzpd.GROUP) {
            zzmn.zzi((zznn) obj);
            iZzC += iZzC;
        }
        zzpe zzpeVar = zzpe.INT;
        int iZzE = 4;
        switch (zzpdVarZzd) {
            case DOUBLE:
                ((Double) obj).doubleValue();
                iZzE = 8;
                return iZzC + iZzE;
            case FLOAT:
                ((Float) obj).floatValue();
                return iZzC + iZzE;
            case INT64:
                iZzE = zzlk.zzE(((Long) obj).longValue());
                return iZzC + iZzE;
            case UINT64:
                iZzE = zzlk.zzE(((Long) obj).longValue());
                return iZzC + iZzE;
            case INT32:
                iZzE = zzlk.zzx(((Integer) obj).intValue());
                return iZzC + iZzE;
            case FIXED64:
                ((Long) obj).longValue();
                iZzE = 8;
                return iZzC + iZzE;
            case FIXED32:
                ((Integer) obj).intValue();
                return iZzC + iZzE;
            case BOOL:
                ((Boolean) obj).booleanValue();
                iZzE = 1;
                return iZzC + iZzE;
            case STRING:
                iZzE = obj instanceof zzld ? zzlk.zzu((zzld) obj) : zzlk.zzB((String) obj);
                return iZzC + iZzE;
            case GROUP:
                iZzE = zzlk.zzw((zznn) obj);
                return iZzC + iZzE;
            case MESSAGE:
                iZzE = obj instanceof zzmu ? zzlk.zzy((zzmu) obj) : zzlk.zzz((zznn) obj);
                return iZzC + iZzE;
            case BYTES:
                iZzE = obj instanceof zzld ? zzlk.zzu((zzld) obj) : zzlk.zzt((byte[]) obj);
                return iZzC + iZzE;
            case UINT32:
                iZzE = zzlk.zzD(((Integer) obj).intValue());
                return iZzC + iZzE;
            case ENUM:
                iZzE = obj instanceof zzmh ? zzlk.zzx(((zzmh) obj).zza()) : zzlk.zzx(((Integer) obj).intValue());
                return iZzC + iZzE;
            case SFIXED32:
                ((Integer) obj).intValue();
                return iZzC + iZzE;
            case SFIXED64:
                ((Long) obj).longValue();
                iZzE = 8;
                return iZzC + iZzE;
            case SINT32:
                int iIntValue = ((Integer) obj).intValue();
                iZzE = zzlk.zzD((iIntValue >> 31) ^ (iIntValue + iIntValue));
                return iZzC + iZzE;
            case SINT64:
                long jLongValue = ((Long) obj).longValue();
                iZzE = zzlk.zzE((jLongValue >> 63) ^ (jLongValue + jLongValue));
                return iZzC + iZzE;
            default:
                throw new RuntimeException("There is no way to get here, but the compiler thinks otherwise.");
        }
    }

    public static <T extends zzlt<T>> zzlu<T> zzd() {
        return zzb;
    }

    private static Object zzl(Object obj) {
        if (obj instanceof zzns) {
            return ((zzns) obj).zzc();
        }
        if (!(obj instanceof byte[])) {
            return obj;
        }
        byte[] bArr = (byte[]) obj;
        int length = bArr.length;
        byte[] bArr2 = new byte[length];
        System.arraycopy(bArr, 0, bArr2, 0, length);
        return bArr2;
    }

    private final void zzm(Map.Entry<T, Object> entry) {
        zznn zznnVarZzs;
        T key = entry.getKey();
        Object value = entry.getValue();
        if (value instanceof zzmu) {
            throw null;
        }
        key.zzg();
        if (key.zze() != zzpe.MESSAGE) {
            this.zza.put(key, zzl(value));
            return;
        }
        Object objZze = zze(key);
        if (objZze == null) {
            this.zza.put(key, zzl(value));
            return;
        }
        if (objZze instanceof zzns) {
            zznnVarZzs = key.zzc((zzns) objZze, (zzns) value);
        } else {
            zznm zznmVarZzK = ((zznn) objZze).zzK();
            key.zzb(zznmVarZzK, (zznn) value);
            zznnVarZzs = zznmVarZzK.zzs();
        }
        this.zza.put(key, zznnVarZzs);
    }

    private static <T extends zzlt<T>> boolean zzn(Map.Entry<T, Object> entry) {
        T key = entry.getKey();
        if (key.zze() == zzpe.MESSAGE) {
            key.zzg();
            Object value = entry.getValue();
            if (!(value instanceof zznn)) {
                if (value instanceof zzmu) {
                    return true;
                }
                throw new IllegalArgumentException("Wrong object type used with protocol message reflection.");
            }
            if (!((zznn) value).zzw()) {
                return false;
            }
        }
        return true;
    }

    private static final int zzo(Map.Entry<T, Object> entry) {
        T key = entry.getKey();
        Object value = entry.getValue();
        if (key.zze() != zzpe.MESSAGE) {
            return zza(key, value);
        }
        key.zzg();
        key.zzf();
        if (!(value instanceof zzmu)) {
            entry.getKey().zza();
            int iZzD = zzlk.zzD(8);
            return iZzD + iZzD + zzlk.zzD(16) + zzlk.zzD(106879161) + zzlk.zzD(24) + zzlk.zzz((zznn) value);
        }
        entry.getKey().zza();
        int iZzD2 = zzlk.zzD(8);
        int iZza = ((zzmu) value).zza();
        return iZzD2 + iZzD2 + zzlk.zzD(16) + zzlk.zzD(106879161) + zzlk.zzD(24) + zzlk.zzD(iZza) + iZza;
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj instanceof zzlu) {
            return this.zza.equals(((zzlu) obj).zza);
        }
        return false;
    }

    public final int hashCode() {
        return this.zza.hashCode();
    }

    public final int zzb() {
        int iZzo = 0;
        for (int i = 0; i < this.zza.zzb(); i++) {
            iZzo += zzo(this.zza.zzg(i));
        }
        Iterator it = this.zza.zzc().iterator();
        while (it.hasNext()) {
            iZzo += zzo((Map.Entry) it.next());
        }
        return iZzo;
    }

    /* JADX INFO: renamed from: zzc, reason: merged with bridge method [inline-methods] */
    public final zzlu<T> clone() {
        zzlu<T> zzluVar = new zzlu<>();
        for (int i = 0; i < this.zza.zzb(); i++) {
            Map.Entry<K, Object> entryZzg = this.zza.zzg(i);
            zzluVar.zzi((zzlt) entryZzg.getKey(), entryZzg.getValue());
        }
        Iterator it = this.zza.zzc().iterator();
        while (it.hasNext()) {
            Map.Entry entry = (Map.Entry) it.next();
            zzluVar.zzi((zzlt) entry.getKey(), entry.getValue());
        }
        zzluVar.zzd = this.zzd;
        return zzluVar;
    }

    public final Object zze(T t) {
        Object obj = this.zza.get(t);
        if (!(obj instanceof zzmu)) {
            return obj;
        }
        throw null;
    }

    public final Iterator<Map.Entry<T, Object>> zzf() {
        return this.zzd ? new zzmt(this.zza.entrySet().iterator()) : this.zza.entrySet().iterator();
    }

    public final void zzg() {
        if (this.zzc) {
            return;
        }
        this.zza.zza();
        this.zzc = true;
    }

    public final void zzh(zzlu<T> zzluVar) {
        for (int i = 0; i < zzluVar.zza.zzb(); i++) {
            zzm(zzluVar.zza.zzg(i));
        }
        Iterator it = zzluVar.zza.zzc().iterator();
        while (it.hasNext()) {
            zzm((Map.Entry) it.next());
        }
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Code restructure failed: missing block: B:13:0x002a, code lost:
    
        if ((r7 instanceof com.google.android.gms.internal.contextmanager.zzmh) == false) goto L32;
     */
    /* JADX WARN: Code restructure failed: missing block: B:18:0x0033, code lost:
    
        if ((r7 instanceof byte[]) == false) goto L32;
     */
    /* JADX WARN: Code restructure failed: missing block: B:26:0x0047, code lost:
    
        if (r0 == false) goto L32;
     */
    /* JADX WARN: Code restructure failed: missing block: B:8:0x0021, code lost:
    
        if ((r7 instanceof com.google.android.gms.internal.contextmanager.zzmu) == false) goto L32;
     */
    /* JADX WARN: Removed duplicated region for block: B:29:0x004d  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final void zzi(T r6, java.lang.Object r7) {
        /*
            r5 = this;
            r6.zzg()
            com.google.android.gms.internal.contextmanager.zzpd r0 = r6.zzd()
            com.google.android.gms.internal.contextmanager.zzmn.zze(r7)
            com.google.android.gms.internal.contextmanager.zzpd r1 = com.google.android.gms.internal.contextmanager.zzpd.DOUBLE
            com.google.android.gms.internal.contextmanager.zzpe r1 = com.google.android.gms.internal.contextmanager.zzpe.INT
            com.google.android.gms.internal.contextmanager.zzpe r0 = r0.zza()
            int r0 = r0.ordinal()
            r1 = 1
            switch(r0) {
                case 0: goto L45;
                case 1: goto L42;
                case 2: goto L3f;
                case 3: goto L3c;
                case 4: goto L39;
                case 5: goto L36;
                case 6: goto L2d;
                case 7: goto L24;
                case 8: goto L1b;
                default: goto L1a;
            }
        L1a:
            goto L55
        L1b:
            boolean r0 = r7 instanceof com.google.android.gms.internal.contextmanager.zznn
            if (r0 != 0) goto L49
            boolean r0 = r7 instanceof com.google.android.gms.internal.contextmanager.zzmu
            if (r0 == 0) goto L55
            goto L49
        L24:
            boolean r0 = r7 instanceof java.lang.Integer
            if (r0 != 0) goto L49
            boolean r0 = r7 instanceof com.google.android.gms.internal.contextmanager.zzmh
            if (r0 == 0) goto L55
            goto L49
        L2d:
            boolean r0 = r7 instanceof com.google.android.gms.internal.contextmanager.zzld
            if (r0 != 0) goto L49
            boolean r0 = r7 instanceof byte[]
            if (r0 == 0) goto L55
            goto L49
        L36:
            boolean r0 = r7 instanceof java.lang.String
            goto L47
        L39:
            boolean r0 = r7 instanceof java.lang.Boolean
            goto L47
        L3c:
            boolean r0 = r7 instanceof java.lang.Double
            goto L47
        L3f:
            boolean r0 = r7 instanceof java.lang.Float
            goto L47
        L42:
            boolean r0 = r7 instanceof java.lang.Long
            goto L47
        L45:
            boolean r0 = r7 instanceof java.lang.Integer
        L47:
            if (r0 == 0) goto L55
        L49:
            boolean r0 = r7 instanceof com.google.android.gms.internal.contextmanager.zzmu
            if (r0 == 0) goto L4f
            r5.zzd = r1
        L4f:
            com.google.android.gms.internal.contextmanager.zzoj<T extends com.google.android.gms.internal.contextmanager.zzlt<T>, java.lang.Object> r0 = r5.zza
            r0.put(r6, r7)
            return
        L55:
            java.lang.IllegalArgumentException r0 = new java.lang.IllegalArgumentException
            r6.zza()
            r2 = 106879161(0x65ed8b9, float:4.1912782E-35)
            java.lang.Integer r2 = java.lang.Integer.valueOf(r2)
            com.google.android.gms.internal.contextmanager.zzpd r6 = r6.zzd()
            com.google.android.gms.internal.contextmanager.zzpe r6 = r6.zza()
            java.lang.Class r7 = r7.getClass()
            java.lang.String r7 = r7.getName()
            r3 = 3
            java.lang.Object[] r3 = new java.lang.Object[r3]
            r4 = 0
            r3[r4] = r2
            r3[r1] = r6
            r6 = 2
            r3[r6] = r7
            java.lang.String r6 = "Wrong object type used with protocol message reflection.\nField number: %d, field java type: %s, value type: %s\n"
            java.lang.String r6 = java.lang.String.format(r6, r3)
            r0.<init>(r6)
            throw r0
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.contextmanager.zzlu.zzi(com.google.android.gms.internal.contextmanager.zzlt, java.lang.Object):void");
    }

    public final boolean zzj() {
        return this.zzc;
    }

    public final boolean zzk() {
        for (int i = 0; i < this.zza.zzb(); i++) {
            if (!zzn(this.zza.zzg(i))) {
                return false;
            }
        }
        Iterator it = this.zza.zzc().iterator();
        while (it.hasNext()) {
            if (!zzn((Map.Entry) it.next())) {
                return false;
            }
        }
        return true;
    }

    private zzlu(boolean z) {
        zzg();
        zzg();
    }
}
