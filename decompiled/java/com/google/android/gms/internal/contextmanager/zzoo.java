package com.google.android.gms.internal.contextmanager;

import java.io.IOException;
import java.util.Arrays;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzoo {
    private static final zzoo zza = new zzoo(0, new int[0], new Object[0], false);
    private int zzb;
    private int[] zzc;
    private Object[] zzd;
    private int zze;
    private boolean zzf;

    private zzoo() {
        this(0, new int[8], new Object[8], true);
    }

    private zzoo(int i, int[] iArr, Object[] objArr, boolean z) {
        this.zze = -1;
        this.zzb = i;
        this.zzc = iArr;
        this.zzd = objArr;
        this.zzf = z;
    }

    public static zzoo zzc() {
        return zza;
    }

    static zzoo zzd(zzoo zzooVar, zzoo zzooVar2) {
        int i = zzooVar.zzb + zzooVar2.zzb;
        int[] iArrCopyOf = Arrays.copyOf(zzooVar.zzc, i);
        System.arraycopy(zzooVar2.zzc, 0, iArrCopyOf, zzooVar.zzb, zzooVar2.zzb);
        Object[] objArrCopyOf = Arrays.copyOf(zzooVar.zzd, i);
        System.arraycopy(zzooVar2.zzd, 0, objArrCopyOf, zzooVar.zzb, zzooVar2.zzb);
        return new zzoo(i, iArrCopyOf, objArrCopyOf, true);
    }

    static zzoo zze() {
        return new zzoo(0, new int[8], new Object[8], true);
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj == null || !(obj instanceof zzoo)) {
            return false;
        }
        zzoo zzooVar = (zzoo) obj;
        int i = this.zzb;
        if (i == zzooVar.zzb) {
            int[] iArr = this.zzc;
            int[] iArr2 = zzooVar.zzc;
            int i2 = 0;
            while (true) {
                if (i2 >= i) {
                    Object[] objArr = this.zzd;
                    Object[] objArr2 = zzooVar.zzd;
                    int i3 = this.zzb;
                    for (int i4 = 0; i4 < i3; i4++) {
                        if (objArr[i4].equals(objArr2[i4])) {
                        }
                    }
                    return true;
                }
                if (iArr[i2] != iArr2[i2]) {
                    break;
                }
                i2++;
            }
        }
        return false;
    }

    public final int hashCode() {
        int i = this.zzb;
        int i2 = (i + 527) * 31;
        int[] iArr = this.zzc;
        int iHashCode = 17;
        int i3 = 17;
        for (int i4 = 0; i4 < i; i4++) {
            i3 = (i3 * 31) + iArr[i4];
        }
        int i5 = (i2 + i3) * 31;
        Object[] objArr = this.zzd;
        int i6 = this.zzb;
        for (int i7 = 0; i7 < i6; i7++) {
            iHashCode = (iHashCode * 31) + objArr[i7].hashCode();
        }
        return i5 + iHashCode;
    }

    public final int zza() {
        int iZzD;
        int iZzE;
        int iZzD2;
        int i = this.zze;
        if (i != -1) {
            return i;
        }
        int iZzD3 = 0;
        for (int i2 = 0; i2 < this.zzb; i2++) {
            int i3 = this.zzc[i2];
            int i4 = i3 >>> 3;
            int i5 = i3 & 7;
            if (i5 != 0) {
                if (i5 == 1) {
                    ((Long) this.zzd[i2]).longValue();
                    iZzD2 = zzlk.zzD(i4 << 3) + 8;
                } else if (i5 == 2) {
                    zzld zzldVar = (zzld) this.zzd[i2];
                    int iZzD4 = zzlk.zzD(i4 << 3);
                    int iZzd = zzldVar.zzd();
                    iZzD3 += iZzD4 + zzlk.zzD(iZzd) + iZzd;
                } else if (i5 == 3) {
                    int iZzC = zzlk.zzC(i4);
                    iZzD = iZzC + iZzC;
                    iZzE = ((zzoo) this.zzd[i2]).zza();
                } else {
                    if (i5 != 5) {
                        throw new IllegalStateException(zzmp.zza());
                    }
                    ((Integer) this.zzd[i2]).intValue();
                    iZzD2 = zzlk.zzD(i4 << 3) + 4;
                }
                iZzD3 += iZzD2;
            } else {
                long jLongValue = ((Long) this.zzd[i2]).longValue();
                iZzD = zzlk.zzD(i4 << 3);
                iZzE = zzlk.zzE(jLongValue);
            }
            iZzD2 = iZzD + iZzE;
            iZzD3 += iZzD2;
        }
        this.zze = iZzD3;
        return iZzD3;
    }

    public final int zzb() {
        int i = this.zze;
        if (i != -1) {
            return i;
        }
        int iZzD = 0;
        for (int i2 = 0; i2 < this.zzb; i2++) {
            int i3 = this.zzc[i2];
            zzld zzldVar = (zzld) this.zzd[i2];
            int iZzD2 = zzlk.zzD(8);
            int iZzd = zzldVar.zzd();
            iZzD += iZzD2 + iZzD2 + zzlk.zzD(16) + zzlk.zzD(i3 >>> 3) + zzlk.zzD(24) + zzlk.zzD(iZzd) + iZzd;
        }
        this.zze = iZzD;
        return iZzD;
    }

    public final void zzf() {
        this.zzf = false;
    }

    final void zzg(StringBuilder sb, int i) {
        for (int i2 = 0; i2 < this.zzb; i2++) {
            zznp.zzb(sb, i, String.valueOf(this.zzc[i2] >>> 3), this.zzd[i2]);
        }
    }

    final void zzh(int i, Object obj) {
        if (!this.zzf) {
            throw new UnsupportedOperationException();
        }
        int i2 = this.zzb;
        int[] iArr = this.zzc;
        if (i2 == iArr.length) {
            int i3 = i2 + (i2 < 4 ? 8 : i2 >> 1);
            this.zzc = Arrays.copyOf(iArr, i3);
            this.zzd = Arrays.copyOf(this.zzd, i3);
        }
        int[] iArr2 = this.zzc;
        int i4 = this.zzb;
        iArr2[i4] = i;
        this.zzd[i4] = obj;
        this.zzb = i4 + 1;
    }

    final void zzi(zzll zzllVar) throws IOException {
        for (int i = 0; i < this.zzb; i++) {
            zzllVar.zzw(this.zzc[i] >>> 3, this.zzd[i]);
        }
    }

    public final void zzj(zzll zzllVar) throws IOException {
        if (this.zzb != 0) {
            for (int i = 0; i < this.zzb; i++) {
                int i2 = this.zzc[i];
                Object obj = this.zzd[i];
                int i3 = i2 >>> 3;
                int i4 = i2 & 7;
                if (i4 == 0) {
                    zzllVar.zzt(i3, ((Long) obj).longValue());
                } else if (i4 == 1) {
                    zzllVar.zzm(i3, ((Long) obj).longValue());
                } else if (i4 == 2) {
                    zzllVar.zzd(i3, (zzld) obj);
                } else if (i4 == 3) {
                    zzllVar.zzF(i3);
                    ((zzoo) obj).zzj(zzllVar);
                    zzllVar.zzh(i3);
                } else {
                    if (i4 != 5) {
                        throw new RuntimeException(zzmp.zza());
                    }
                    zzllVar.zzk(i3, ((Integer) obj).intValue());
                }
            }
        }
    }
}
