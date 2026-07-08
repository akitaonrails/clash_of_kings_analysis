package com.google.android.gms.internal.gtm;

import java.io.IOException;
import java.io.Serializable;
import java.nio.charset.Charset;
import java.util.Comparator;
import java.util.Iterator;
import java.util.Locale;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzbbw implements Iterable, Serializable {
    private static final Comparator zza;
    public static final zzbbw zzb = new zzbbt(zzbfq.zzd);
    private static final zzbbv zzd;
    private int zzc = 0;

    static {
        int i = zzbbb.zza;
        zzd = new zzbbv(null);
        zza = new zzbbo();
    }

    zzbbw() {
    }

    public static zzbbw zzm(byte[] bArr) {
        return zzn(bArr, 0, bArr.length);
    }

    public static zzbbw zzn(byte[] bArr, int i, int i2) {
        zzk(i, i + i2, bArr.length);
        byte[] bArr2 = new byte[i2];
        System.arraycopy(bArr, i, bArr2, 0, i2);
        return new zzbbt(bArr2);
    }

    public static zzbbw zzo(String str) {
        return new zzbbt(str.getBytes(zzbfq.zzb));
    }

    static zzbbw zzp(byte[] bArr) {
        return new zzbbt(bArr);
    }

    static zzbbw zzq(byte[] bArr, int i, int i2) {
        return new zzbbq(bArr, i, i2);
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
    public final /* synthetic */ Iterator iterator() {
        return new zzbbn(this);
    }

    public final String toString() {
        return String.format(Locale.ROOT, "<ByteString@%s size=%d contents=\"%s\">", Integer.toHexString(System.identityHashCode(this)), Integer.valueOf(zzd()), zzd() <= 50 ? zzbhu.zza(this) : zzbhu.zza(zzg(0, 47)).concat("..."));
    }

    public abstract byte zza(int i);

    abstract byte zzb(int i);

    public abstract int zzd();

    protected abstract void zze(byte[] bArr, int i, int i2, int i3);

    protected abstract int zzf(int i, int i2, int i3);

    public abstract zzbbw zzg(int i, int i2);

    protected abstract String zzh(Charset charset);

    abstract void zzi(zzbbm zzbbmVar) throws IOException;

    public abstract boolean zzj();

    protected final int zzl() {
        return this.zzc;
    }

    public final String zzr(Charset charset) {
        return zzd() == 0 ? "" : zzh(charset);
    }

    static int zzk(int i, int i2, int i3) {
        int i4 = i2 - i;
        if ((i | i2 | i4 | (i3 - i2)) >= 0) {
            return i4;
        }
        if (i < 0) {
            throw new IndexOutOfBoundsException("Beginning index: " + i + " < 0");
        }
        if (i2 < i) {
            throw new IndexOutOfBoundsException("Beginning index larger than ending index: " + i + ", " + i2);
        }
        throw new IndexOutOfBoundsException("End index: " + i2 + " >= " + i3);
    }
}
