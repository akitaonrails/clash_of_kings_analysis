package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.nearby.uwb.RangingPosition;
import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzlk extends zzkt {
    private static final Logger zzb = Logger.getLogger(zzlk.class.getName());
    private static final boolean zzc = zzox.zzx();
    zzll zza;

    private zzlk() {
    }

    /* synthetic */ zzlk(zzlh zzlhVar) {
    }

    static int zzA(zznn zznnVar, zznz zznzVar) {
        zzkm zzkmVar = (zzkm) zznnVar;
        int iZzp = zzkmVar.zzp();
        if (iZzp == -1) {
            iZzp = zznzVar.zza(zzkmVar);
            zzkmVar.zzs(iZzp);
        }
        return zzD(iZzp) + iZzp;
    }

    public static int zzB(String str) {
        int length;
        try {
            length = zzpc.zzc(str);
        } catch (zzpb unused) {
            length = str.getBytes(zzmn.zza).length;
        }
        return zzD(length) + length;
    }

    public static int zzC(int i) {
        return zzD(i << 3);
    }

    public static int zzD(int i) {
        if ((i & RangingPosition.RSSI_UNKNOWN) == 0) {
            return 1;
        }
        if ((i & (-16384)) == 0) {
            return 2;
        }
        if (((-2097152) & i) == 0) {
            return 3;
        }
        return (i & (-268435456)) == 0 ? 4 : 5;
    }

    public static int zzE(long j) {
        int i;
        if (((-128) & j) == 0) {
            return 1;
        }
        if (j < 0) {
            return 10;
        }
        if (((-34359738368L) & j) != 0) {
            j >>>= 28;
            i = 6;
        } else {
            i = 2;
        }
        if (((-2097152) & j) != 0) {
            i += 2;
            j >>>= 14;
        }
        return (j & (-16384)) != 0 ? i + 1 : i;
    }

    public static zzlk zzF(byte[] bArr) {
        return new zzli(bArr, 0, bArr.length);
    }

    public static int zzt(byte[] bArr) {
        int length = bArr.length;
        return zzD(length) + length;
    }

    public static int zzu(zzld zzldVar) {
        int iZzd = zzldVar.zzd();
        return zzD(iZzd) + iZzd;
    }

    @Deprecated
    static int zzv(int i, zznn zznnVar, zznz zznzVar) {
        int iZzD = zzD(i << 3);
        int i2 = iZzD + iZzD;
        zzkm zzkmVar = (zzkm) zznnVar;
        int iZzp = zzkmVar.zzp();
        if (iZzp == -1) {
            iZzp = zznzVar.zza(zzkmVar);
            zzkmVar.zzs(iZzp);
        }
        return i2 + iZzp;
    }

    @Deprecated
    public static int zzw(zznn zznnVar) {
        return zznnVar.zzv();
    }

    public static int zzx(int i) {
        if (i >= 0) {
            return zzD(i);
        }
        return 10;
    }

    public static int zzy(zzmv zzmvVar) {
        int iZza = zzmvVar.zza();
        return zzD(iZza) + iZza;
    }

    public static int zzz(zznn zznnVar) {
        int iZzv = zznnVar.zzv();
        return zzD(iZzv) + iZzv;
    }

    public final void zzG() {
        if (zza() != 0) {
            throw new IllegalStateException("Did not write as much data as expected.");
        }
    }

    final void zzH(String str, zzpb zzpbVar) throws IOException {
        zzb.logp(Level.WARNING, "com.google.protobuf.CodedOutputStream", "inefficientWriteStringNoTag", "Converting ill-formed UTF-16. Your Protocol Buffer will not round trip correctly!", (Throwable) zzpbVar);
        byte[] bytes = str.getBytes(zzmn.zza);
        try {
            int length = bytes.length;
            zzq(length);
            zzl(bytes, 0, length);
        } catch (zzlj e) {
            throw e;
        } catch (IndexOutOfBoundsException e2) {
            throw new zzlj(e2);
        }
    }

    public abstract int zza();

    public abstract void zzb(byte b) throws IOException;

    public abstract void zzd(int i, boolean z) throws IOException;

    public abstract void zze(int i, zzld zzldVar) throws IOException;

    public abstract void zzf(int i, int i2) throws IOException;

    public abstract void zzg(int i) throws IOException;

    public abstract void zzh(int i, long j) throws IOException;

    public abstract void zzi(long j) throws IOException;

    public abstract void zzj(int i, int i2) throws IOException;

    public abstract void zzk(int i) throws IOException;

    public abstract void zzl(byte[] bArr, int i, int i2) throws IOException;

    public abstract void zzm(int i, String str) throws IOException;

    public abstract void zzo(int i, int i2) throws IOException;

    public abstract void zzp(int i, int i2) throws IOException;

    public abstract void zzq(int i) throws IOException;

    public abstract void zzr(int i, long j) throws IOException;

    public abstract void zzs(long j) throws IOException;
}
