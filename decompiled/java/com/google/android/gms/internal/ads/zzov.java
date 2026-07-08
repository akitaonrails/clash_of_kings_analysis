package com.google.android.gms.internal.ads;

import android.util.Base64;
import com.google.android.gms.common.internal.ServiceSpecificExtraArgs;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Random;
import org.checkerframework.checker.nullness.qual.RequiresNonNull;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzov implements zzoz {
    public static final zzfxu zza = new zzfxu() { // from class: com.google.android.gms.internal.ads.zzot
        @Override // com.google.android.gms.internal.ads.zzfxu
        public final Object zza() {
            return zzov.zzn();
        }
    };
    private static final Random zzb = new Random();
    private final zzcw zzc;
    private final zzcu zzd;
    private final HashMap zze;
    private final zzfxu zzf;
    private zzoy zzg;
    private zzcx zzh;
    private String zzi;
    private long zzj;

    public zzov() {
        throw null;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public final long zzl() {
        zzou zzouVar = (zzou) this.zze.get(this.zzi);
        return (zzouVar == null || zzouVar.zzd == -1) ? this.zzj + 1 : zzouVar.zzd;
    }

    private final zzou zzm(int i, zzur zzurVar) {
        long j = Long.MAX_VALUE;
        zzou zzouVar = null;
        for (zzou zzouVar2 : this.zze.values()) {
            zzouVar2.zzg(i, zzurVar);
            if (zzouVar2.zzj(i, zzurVar)) {
                long j2 = zzouVar2.zzd;
                if (j2 == -1 || j2 < j) {
                    zzouVar = zzouVar2;
                    j = j2;
                } else if (j2 == j) {
                    int i2 = zzfy.zza;
                    if (zzouVar.zze != null && zzouVar2.zze != null) {
                        zzouVar = zzouVar2;
                    }
                }
            }
        }
        if (zzouVar != null) {
            return zzouVar;
        }
        String strZzn = zzn();
        zzou zzouVar3 = new zzou(this, strZzn, i, zzurVar);
        this.zze.put(strZzn, zzouVar3);
        return zzouVar3;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static String zzn() {
        byte[] bArr = new byte[12];
        zzb.nextBytes(bArr);
        return Base64.encodeToString(bArr, 10);
    }

    private final void zzo(zzou zzouVar) {
        if (zzouVar.zzd != -1) {
            this.zzj = zzouVar.zzd;
        }
        this.zzi = null;
    }

    @RequiresNonNull({ServiceSpecificExtraArgs.CastExtraArgs.LISTENER})
    private final void zzp(zzmq zzmqVar) {
        if (zzmqVar.zzb.zzo()) {
            String str = this.zzi;
            if (str != null) {
                zzou zzouVar = (zzou) this.zze.get(str);
                zzouVar.getClass();
                zzo(zzouVar);
                return;
            }
            return;
        }
        zzou zzouVar2 = (zzou) this.zze.get(this.zzi);
        zzou zzouVarZzm = zzm(zzmqVar.zzc, zzmqVar.zzd);
        this.zzi = zzouVarZzm.zzb;
        zzi(zzmqVar);
        zzur zzurVar = zzmqVar.zzd;
        if (zzurVar == null || !zzurVar.zzb()) {
            return;
        }
        if (zzouVar2 != null) {
            if (zzouVar2.zzd == zzurVar.zzd && zzouVar2.zze != null && zzouVar2.zze.zzb == zzmqVar.zzd.zzb && zzouVar2.zze.zzc == zzmqVar.zzd.zzc) {
                return;
            }
        }
        zzur zzurVar2 = zzmqVar.zzd;
        String unused = zzm(zzmqVar.zzc, new zzur(zzurVar2.zza, zzurVar2.zzd)).zzb;
        String unused2 = zzouVarZzm.zzb;
    }

    @Override // com.google.android.gms.internal.ads.zzoz
    public final synchronized String zze() {
        return this.zzi;
    }

    @Override // com.google.android.gms.internal.ads.zzoz
    public final synchronized String zzf(zzcx zzcxVar, zzur zzurVar) {
        return zzm(zzcxVar.zzn(zzurVar.zza, this.zzd).zzd, zzurVar).zzb;
    }

    @Override // com.google.android.gms.internal.ads.zzoz
    public final synchronized void zzg(zzmq zzmqVar) {
        zzoy zzoyVar;
        String str = this.zzi;
        if (str != null) {
            zzou zzouVar = (zzou) this.zze.get(str);
            if (zzouVar == null) {
                throw null;
            }
            zzo(zzouVar);
        }
        Iterator it = this.zze.values().iterator();
        while (it.hasNext()) {
            zzou zzouVar2 = (zzou) it.next();
            it.remove();
            if (zzouVar2.zzf && (zzoyVar = this.zzg) != null) {
                zzoyVar.zzd(zzmqVar, zzouVar2.zzb, false);
            }
        }
    }

    @Override // com.google.android.gms.internal.ads.zzoz
    public final void zzh(zzoy zzoyVar) {
        this.zzg = zzoyVar;
    }

    /* JADX WARN: Removed duplicated region for block: B:18:0x003b A[Catch: all -> 0x00c7, TryCatch #0 {, blocks: (B:3:0x0001, B:5:0x0005, B:8:0x000f, B:10:0x0013, B:12:0x001d, B:14:0x0029, B:16:0x0033, B:18:0x003b, B:20:0x0047, B:21:0x004d, B:23:0x0052, B:25:0x0058, B:27:0x006f, B:28:0x0097, B:30:0x009d, B:31:0x00a3, B:33:0x00af, B:35:0x00b5, B:41:0x00c6), top: B:45:0x0001 }] */
    @Override // com.google.android.gms.internal.ads.zzoz
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final synchronized void zzi(com.google.android.gms.internal.ads.zzmq r10) {
        /*
            Method dump skipped, instruction units count: 202
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzov.zzi(com.google.android.gms.internal.ads.zzmq):void");
    }

    @Override // com.google.android.gms.internal.ads.zzoz
    public final synchronized void zzj(zzmq zzmqVar, int i) {
        if (this.zzg == null) {
            throw null;
        }
        Iterator it = this.zze.values().iterator();
        while (it.hasNext()) {
            zzou zzouVar = (zzou) it.next();
            if (zzouVar.zzk(zzmqVar)) {
                it.remove();
                if (zzouVar.zzf) {
                    boolean zEquals = zzouVar.zzb.equals(this.zzi);
                    boolean z = false;
                    if (i == 0 && zEquals && zzouVar.zzg) {
                        z = true;
                    }
                    if (zEquals) {
                        zzo(zzouVar);
                    }
                    this.zzg.zzd(zzmqVar, zzouVar.zzb, z);
                }
            }
        }
        zzp(zzmqVar);
    }

    @Override // com.google.android.gms.internal.ads.zzoz
    public final synchronized void zzk(zzmq zzmqVar) {
        if (this.zzg == null) {
            throw null;
        }
        zzcx zzcxVar = this.zzh;
        this.zzh = zzmqVar.zzb;
        Iterator it = this.zze.values().iterator();
        while (it.hasNext()) {
            zzou zzouVar = (zzou) it.next();
            if (!zzouVar.zzl(zzcxVar, this.zzh) || zzouVar.zzk(zzmqVar)) {
                it.remove();
                if (zzouVar.zzf) {
                    if (zzouVar.zzb.equals(this.zzi)) {
                        zzo(zzouVar);
                    }
                    this.zzg.zzd(zzmqVar, zzouVar.zzb, false);
                }
            }
        }
        zzp(zzmqVar);
    }

    public zzov(zzfxu zzfxuVar) {
        this.zzf = zzfxuVar;
        this.zzc = new zzcw();
        this.zzd = new zzcu();
        this.zze = new HashMap();
        this.zzh = zzcx.zza;
        this.zzj = -1L;
    }
}
