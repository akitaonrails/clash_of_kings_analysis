package com.google.android.gms.internal.contextmanager;

import java.io.IOException;
import java.io.Serializable;
import java.nio.charset.Charset;
import java.util.Comparator;
import java.util.Iterator;
import java.util.Locale;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzld implements Iterable<Byte>, Serializable {
    private static final Comparator<zzld> zza;
    public static final zzld zzb = new zzlb(zzmn.zzc);
    private static final zzlc zzd;
    private int zzc = 0;

    static {
        int i = zzkp.zza;
        zzd = new zzlc(null);
        zza = new zzkw();
    }

    zzld() {
    }

    public static zzld zzm(byte[] bArr) {
        return zzn(bArr, 0, bArr.length);
    }

    public static zzld zzn(byte[] bArr, int i, int i2) {
        zzk(i, i + i2, bArr.length);
        byte[] bArr2 = new byte[i2];
        System.arraycopy(bArr, i, bArr2, 0, i2);
        return new zzlb(bArr2);
    }

    public static zzld zzo(String str) {
        return new zzlb(str.getBytes(zzmn.zza));
    }

    public abstract boolean equals(Object obj);

    public final int hashCode() {
        int iZzf = this.zzc;
        if (iZzf == 0) {
            int iZzd = zzd();
            iZzf = zzf(iZzd, 0, iZzd);
            if (iZzf == 0) {
                iZzf = 1;
            }
            this.zzc = iZzf;
        }
        return iZzf;
    }

    @Override // java.lang.Iterable
    public final /* bridge */ /* synthetic */ Iterator<Byte> iterator() {
        return new zzku(this);
    }

    public final String toString() {
        return String.format(Locale.ROOT, "<ByteString@%s size=%d contents=\"%s\">", Integer.toHexString(System.identityHashCode(this)), Integer.valueOf(zzd()), zzd() <= 50 ? zzol.zza(this) : String.valueOf(zzol.zza(zzg(0, 47))).concat("..."));
    }

    public abstract byte zza(int i);

    abstract byte zzb(int i);

    public abstract int zzd();

    protected abstract void zze(byte[] bArr, int i, int i2, int i3);

    protected abstract int zzf(int i, int i2, int i3);

    public abstract zzld zzg(int i, int i2);

    protected abstract String zzh(Charset charset);

    abstract void zzi(zzkt zzktVar) throws IOException;

    public abstract boolean zzj();

    protected final int zzl() {
        return this.zzc;
    }

    public final String zzp(Charset charset) {
        return zzd() == 0 ? "" : zzh(charset);
    }

    public final byte[] zzq() {
        int iZzd = zzd();
        if (iZzd == 0) {
            return zzmn.zzc;
        }
        byte[] bArr = new byte[iZzd];
        zze(bArr, 0, 0, iZzd);
        return bArr;
    }

    static int zzk(int i, int i2, int i3) {
        int i4 = i2 - i;
        if ((i | i2 | i4 | (i3 - i2)) >= 0) {
            return i4;
        }
        if (i < 0) {
            StringBuilder sb = new StringBuilder(32);
            sb.append("Beginning index: ");
            sb.append(i);
            sb.append(" < 0");
            throw new IndexOutOfBoundsException(sb.toString());
        }
        if (i2 < i) {
            StringBuilder sb2 = new StringBuilder(66);
            sb2.append("Beginning index larger than ending index: ");
            sb2.append(i);
            sb2.append(", ");
            sb2.append(i2);
            throw new IndexOutOfBoundsException(sb2.toString());
        }
        StringBuilder sb3 = new StringBuilder(37);
        sb3.append("End index: ");
        sb3.append(i2);
        sb3.append(" >= ");
        sb3.append(i3);
        throw new IndexOutOfBoundsException(sb3.toString());
    }
}
