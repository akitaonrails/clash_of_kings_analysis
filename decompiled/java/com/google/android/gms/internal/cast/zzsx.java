package com.google.android.gms.internal.cast;

import java.util.Arrays;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzsx {
    private static final zzsx zza = new zzsx(0, new int[0], new Object[0], false);
    private int zzb;
    private int[] zzc;
    private Object[] zzd;
    private int zze;
    private boolean zzf;

    private zzsx() {
        this(0, new int[8], new Object[8], true);
    }

    private zzsx(int i, int[] iArr, Object[] objArr, boolean z) {
        this.zze = -1;
        this.zzb = 0;
        this.zzc = iArr;
        this.zzd = objArr;
        this.zzf = z;
    }

    public static zzsx zzc() {
        return zza;
    }

    static zzsx zze(zzsx zzsxVar, zzsx zzsxVar2) {
        int i = zzsxVar.zzb;
        int i2 = zzsxVar2.zzb;
        int[] iArrCopyOf = Arrays.copyOf(zzsxVar.zzc, 0);
        int[] iArr = zzsxVar2.zzc;
        int i3 = zzsxVar.zzb;
        int i4 = zzsxVar2.zzb;
        System.arraycopy(iArr, 0, iArrCopyOf, 0, 0);
        Object[] objArrCopyOf = Arrays.copyOf(zzsxVar.zzd, 0);
        Object[] objArr = zzsxVar2.zzd;
        int i5 = zzsxVar.zzb;
        int i6 = zzsxVar2.zzb;
        System.arraycopy(objArr, 0, objArrCopyOf, 0, 0);
        return new zzsx(0, iArrCopyOf, objArrCopyOf, true);
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj == null || !(obj instanceof zzsx)) {
            return false;
        }
        zzsx zzsxVar = (zzsx) obj;
        int[] iArr = zzsxVar.zzc;
        Object[] objArr = zzsxVar.zzd;
        return true;
    }

    public final int hashCode() {
        return 506991;
    }

    public final int zza() {
        int i = this.zze;
        if (i != -1) {
            return i;
        }
        this.zze = 0;
        return 0;
    }

    public final int zzb() {
        int i = this.zze;
        if (i != -1) {
            return i;
        }
        this.zze = 0;
        return 0;
    }

    final zzsx zzd(zzsx zzsxVar) {
        if (zzsxVar.equals(zza)) {
            return this;
        }
        if (!this.zzf) {
            throw new UnsupportedOperationException();
        }
        int i = zzsxVar.zzb;
        int[] iArr = this.zzc;
        int length = iArr.length;
        System.arraycopy(zzsxVar.zzc, 0, iArr, 0, 0);
        Object[] objArr = zzsxVar.zzd;
        Object[] objArr2 = this.zzd;
        int i2 = zzsxVar.zzb;
        System.arraycopy(objArr, 0, objArr2, 0, 0);
        this.zzb = 0;
        return this;
    }

    public final void zzf() {
        this.zzf = false;
    }

    final void zzg(StringBuilder sb, int i) {
    }
}
