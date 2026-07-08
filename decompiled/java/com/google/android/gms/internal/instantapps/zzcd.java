package com.google.android.gms.internal.instantapps;

import com.google.android.gms.nearby.uwb.RangingPosition;
import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzcd extends zzbm {
    private static final Logger zzb = Logger.getLogger(zzcd.class.getName());
    private static final boolean zzc = zzfg.zzx();
    zzce zza;

    private zzcd() {
    }

    /* synthetic */ zzcd(zzca zzcaVar) {
    }

    public static int zzA(int i) {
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

    public static int zzB(long j) {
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

    public static zzcd zzC(byte[] bArr) {
        return new zzcb(bArr, 0, bArr.length);
    }

    public static int zzt(zzbw zzbwVar) {
        int iZzd = zzbwVar.zzd();
        return zzA(iZzd) + iZzd;
    }

    @Deprecated
    static int zzu(int i, zzdx zzdxVar, zzei zzeiVar) {
        int iZzA = zzA(i << 3);
        int i2 = iZzA + iZzA;
        zzbg zzbgVar = (zzbg) zzdxVar;
        int iZzg = zzbgVar.zzg();
        if (iZzg == -1) {
            iZzg = zzeiVar.zza(zzbgVar);
            zzbgVar.zzi(iZzg);
        }
        return i2 + iZzg;
    }

    public static int zzv(int i) {
        if (i >= 0) {
            return zzA(i);
        }
        return 10;
    }

    public static int zzw(zzdf zzdfVar) {
        int iZza = zzdfVar.zza();
        return zzA(iZza) + iZza;
    }

    static int zzx(zzdx zzdxVar, zzei zzeiVar) {
        zzbg zzbgVar = (zzbg) zzdxVar;
        int iZzg = zzbgVar.zzg();
        if (iZzg == -1) {
            iZzg = zzeiVar.zza(zzbgVar);
            zzbgVar.zzi(iZzg);
        }
        return zzA(iZzg) + iZzg;
    }

    public static int zzy(String str) {
        int length;
        try {
            length = zzfl.zzc(str);
        } catch (zzfk unused) {
            length = str.getBytes(zzda.zza).length;
        }
        return zzA(length) + length;
    }

    public static int zzz(int i) {
        return zzA(i << 3);
    }

    public final void zzD() {
        if (zza() != 0) {
            throw new IllegalStateException("Did not write as much data as expected.");
        }
    }

    final void zzE(String str, zzfk zzfkVar) throws IOException {
        zzb.logp(Level.WARNING, "com.google.protobuf.CodedOutputStream", "inefficientWriteStringNoTag", "Converting ill-formed UTF-16. Your Protocol Buffer will not round trip correctly!", (Throwable) zzfkVar);
        byte[] bytes = str.getBytes(zzda.zza);
        try {
            int length = bytes.length;
            zzq(length);
            zzl(bytes, 0, length);
        } catch (zzcc e) {
            throw e;
        } catch (IndexOutOfBoundsException e2) {
            throw new zzcc(e2);
        }
    }

    public abstract int zza();

    public abstract void zzb(byte b) throws IOException;

    public abstract void zzd(int i, boolean z) throws IOException;

    public abstract void zze(int i, zzbw zzbwVar) throws IOException;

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
