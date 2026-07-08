package com.google.android.gms.internal.ads;

import android.os.Handler;
import android.os.HandlerThread;
import android.os.Looper;
import android.os.SystemClock;
import android.util.Pair;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Set;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzkz implements Handler.Callback, zzuo, zzyn, zzlw, zziw, zzlz {
    private boolean zzB;
    private boolean zzE;
    private int zzF;
    private zzky zzG;
    private long zzH;
    private int zzI;
    private boolean zzJ;
    private zziz zzK;
    private final zzjk zzM;
    private final zziu zzN;
    private final zzmf[] zza;
    private final Set zzb;
    private final zzmh[] zzc;
    private final zzyo zzd;
    private final zzyp zze;
    private final zzlc zzf;
    private final zzyw zzg;
    private final zzew zzh;
    private final HandlerThread zzi;
    private final Looper zzj;
    private final zzcw zzk;
    private final zzcu zzl;
    private final long zzm;
    private final zzix zzn;
    private final ArrayList zzo;
    private final zzel zzp;
    private final zzll zzq;
    private final zzlx zzr;
    private final long zzs;
    private zzmj zzt;
    private zzly zzu;
    private zzkx zzv;
    private boolean zzw;
    private boolean zzy;
    private boolean zzz;
    private int zzC = 0;
    private boolean zzD = false;
    private boolean zzx = false;
    private long zzL = -9223372036854775807L;
    private long zzA = -9223372036854775807L;

    public zzkz(zzmf[] zzmfVarArr, zzyo zzyoVar, zzyp zzypVar, zzlc zzlcVar, zzyw zzywVar, int i, boolean z, zzmp zzmpVar, zzmj zzmjVar, zziu zziuVar, long j, boolean z2, Looper looper, zzel zzelVar, zzjk zzjkVar, zzpb zzpbVar, Looper looper2) {
        this.zzM = zzjkVar;
        this.zza = zzmfVarArr;
        this.zzd = zzyoVar;
        this.zze = zzypVar;
        this.zzf = zzlcVar;
        this.zzg = zzywVar;
        int i2 = 0;
        this.zzt = zzmjVar;
        this.zzN = zziuVar;
        this.zzs = j;
        this.zzp = zzelVar;
        this.zzm = zzlcVar.zza();
        zzlcVar.zzf();
        zzly zzlyVarZzg = zzly.zzg(zzypVar);
        this.zzu = zzlyVarZzg;
        this.zzv = new zzkx(zzlyVarZzg);
        int length = zzmfVarArr.length;
        this.zzc = new zzmh[2];
        zzmg zzmgVarZzd = zzyoVar.zzd();
        while (true) {
            int length2 = zzmfVarArr.length;
            if (i2 >= 2) {
                this.zzn = new zzix(this, zzelVar);
                this.zzo = new ArrayList();
                this.zzb = Collections.newSetFromMap(new IdentityHashMap());
                this.zzk = new zzcw();
                this.zzl = new zzcu();
                zzyoVar.zzs(this, zzywVar);
                this.zzJ = true;
                zzew zzewVarZzb = zzelVar.zzb(looper, null);
                this.zzq = new zzll(zzmpVar, zzewVarZzb, new zzkr(this));
                this.zzr = new zzlx(this, zzmpVar, zzewVarZzb, zzpbVar);
                HandlerThread handlerThread = new HandlerThread("ExoPlayer:Playback", -16);
                this.zzi = handlerThread;
                handlerThread.start();
                Looper looper3 = handlerThread.getLooper();
                this.zzj = looper3;
                this.zzh = zzelVar.zzb(looper3, this);
                return;
            }
            zzmfVarArr[i2].zzu(i2, zzpbVar, zzelVar);
            this.zzc[i2] = zzmfVarArr[i2].zzl();
            this.zzc[i2].zzK(zzmgVarZzd);
            i2++;
        }
    }

    private final void zzA(zzmf zzmfVar) throws zziz {
        if (zzaf(zzmfVar)) {
            this.zzn.zzd(zzmfVar);
            zzam(zzmfVar);
            zzmfVar.zzq();
            this.zzF--;
        }
    }

    private final void zzB() throws zziz {
        int length = this.zza.length;
        zzC(new boolean[2], this.zzq.zzf().zzf());
    }

    private final void zzC(boolean[] zArr, long j) throws zziz {
        zzli zzliVarZzf = this.zzq.zzf();
        zzyp zzypVarZzi = zzliVarZzf.zzi();
        int i = 0;
        while (true) {
            int length = this.zza.length;
            if (i >= 2) {
                break;
            }
            if (!zzypVarZzi.zzb(i) && this.zzb.remove(this.zza[i])) {
                this.zza[i].zzH();
            }
            i++;
        }
        int i2 = 0;
        while (true) {
            int length2 = this.zza.length;
            if (i2 >= 2) {
                zzliVarZzf.zzg = true;
                return;
            }
            if (zzypVarZzi.zzb(i2)) {
                boolean z = zArr[i2];
                zzmf zzmfVar = this.zza[i2];
                if (!zzaf(zzmfVar)) {
                    zzll zzllVar = this.zzq;
                    zzli zzliVarZzf2 = zzllVar.zzf();
                    boolean z2 = zzliVarZzf2 == zzllVar.zze();
                    zzyp zzypVarZzi2 = zzliVarZzf2.zzi();
                    zzmi zzmiVar = zzypVarZzi2.zzb[i2];
                    zzam[] zzamVarArrZzak = zzak(zzypVarZzi2.zzc[i2]);
                    boolean z3 = zzai() && this.zzu.zze == 3;
                    boolean z4 = !z && z3;
                    this.zzF++;
                    this.zzb.add(zzmfVar);
                    zzmfVar.zzr(zzmiVar, zzamVarArrZzak, zzliVarZzf2.zzc[i2], this.zzH, z4, z2, j, zzliVarZzf2.zze(), zzliVarZzf2.zzf.zza);
                    zzmfVar.zzt(11, new zzks(this));
                    this.zzn.zze(zzmfVar);
                    if (z3) {
                        zzmfVar.zzN();
                    }
                }
            }
            i2++;
        }
    }

    private final void zzD(IOException iOException, int i) {
        zzll zzllVar = this.zzq;
        zziz zzizVarZzc = zziz.zzc(iOException, i);
        zzli zzliVarZze = zzllVar.zze();
        if (zzliVarZze != null) {
            zzizVarZzc = zzizVarZzc.zza(zzliVarZze.zzf.zza);
        }
        zzff.zzd("ExoPlayerImplInternal", "Playback error", zzizVarZzc);
        zzW(false, false);
        this.zzu = this.zzu.zzd(zzizVarZzc);
    }

    private final void zzE(boolean z) {
        zzli zzliVarZzd = this.zzq.zzd();
        zzur zzurVar = zzliVarZzd == null ? this.zzu.zzb : zzliVarZzd.zzf.zza;
        boolean zEquals = this.zzu.zzk.equals(zzurVar);
        if (!zEquals) {
            this.zzu = this.zzu.zza(zzurVar);
        }
        zzly zzlyVar = this.zzu;
        zzlyVar.zzp = zzliVarZzd == null ? zzlyVar.zzr : zzliVarZzd.zzc();
        this.zzu.zzq = zzt();
        if ((!zEquals || z) && zzliVarZzd != null && zzliVarZzd.zzd) {
            zzZ(zzliVarZzd.zzf.zza, zzliVarZzd.zzh(), zzliVarZzd.zzi());
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:194:0x0393  */
    /* JADX WARN: Removed duplicated region for block: B:195:0x0399  */
    /* JADX WARN: Removed duplicated region for block: B:198:0x03ad  */
    /* JADX WARN: Removed duplicated region for block: B:202:0x03b8  */
    /* JADX WARN: Removed duplicated region for block: B:210:0x03d5  */
    /* JADX WARN: Removed duplicated region for block: B:213:0x03e2  */
    /* JADX WARN: Removed duplicated region for block: B:217:0x040d  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private final void zzF(com.google.android.gms.internal.ads.zzcx r31, boolean r32) throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 1044
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzkz.zzF(com.google.android.gms.internal.ads.zzcx, boolean):void");
    }

    private final void zzG(zzcg zzcgVar, boolean z) throws zziz {
        zzH(zzcgVar, zzcgVar.zzc, true, z);
    }

    private final void zzH(zzcg zzcgVar, float f, boolean z, boolean z2) throws zziz {
        int i;
        zzkz zzkzVar = this;
        if (z) {
            if (z2) {
                zzkzVar.zzv.zza(1);
            }
            zzly zzlyVar = zzkzVar.zzu;
            zzcx zzcxVar = zzlyVar.zza;
            zzur zzurVar = zzlyVar.zzb;
            long j = zzlyVar.zzc;
            long j2 = zzlyVar.zzd;
            int i2 = zzlyVar.zze;
            zziz zzizVar = zzlyVar.zzf;
            boolean z3 = zzlyVar.zzg;
            zzws zzwsVar = zzlyVar.zzh;
            zzyp zzypVar = zzlyVar.zzi;
            List list = zzlyVar.zzj;
            zzur zzurVar2 = zzlyVar.zzk;
            boolean z4 = zzlyVar.zzl;
            int i3 = zzlyVar.zzm;
            long j3 = zzlyVar.zzp;
            long j4 = zzlyVar.zzq;
            long j5 = zzlyVar.zzr;
            long j6 = zzlyVar.zzs;
            boolean z5 = zzlyVar.zzo;
            zzkzVar = this;
            zzkzVar.zzu = new zzly(zzcxVar, zzurVar, j, j2, i2, zzizVar, z3, zzwsVar, zzypVar, list, zzurVar2, z4, i3, zzcgVar, j3, j4, j5, j6, false);
        }
        float f2 = zzcgVar.zzc;
        zzli zzliVarZze = zzkzVar.zzq.zze();
        while (true) {
            i = 0;
            if (zzliVarZze == null) {
                break;
            }
            zzyi[] zzyiVarArr = zzliVarZze.zzi().zzc;
            int length = zzyiVarArr.length;
            while (i < length) {
                zzyi zzyiVar = zzyiVarArr[i];
                i++;
            }
            zzliVarZze = zzliVarZze.zzg();
        }
        zzmf[] zzmfVarArr = zzkzVar.zza;
        int length2 = zzmfVarArr.length;
        while (i < 2) {
            zzmf zzmfVar = zzmfVarArr[i];
            if (zzmfVar != null) {
                zzmfVar.zzL(f, zzcgVar.zzc);
            }
            i++;
        }
    }

    private final void zzI() {
        long jZze;
        long jZze2;
        boolean zZzg = false;
        if (zzae()) {
            zzli zzliVarZzd = this.zzq.zzd();
            long jZzu = zzu(zzliVarZzd.zzd());
            if (zzliVarZzd == this.zzq.zze()) {
                jZze = this.zzH;
                jZze2 = zzliVarZzd.zze();
            } else {
                jZze = this.zzH - zzliVarZzd.zze();
                jZze2 = zzliVarZzd.zzf.zzb;
            }
            long j = jZze - jZze2;
            boolean zZzg2 = this.zzf.zzg(j, jZzu, this.zzn.zzc().zzc);
            if (zZzg2 || jZzu >= 500000 || this.zzm <= 0) {
                zZzg = zZzg2;
            } else {
                this.zzq.zze().zza.zzj(this.zzu.zzr, false);
                zZzg = this.zzf.zzg(j, jZzu, this.zzn.zzc().zzc);
            }
        }
        this.zzB = zZzg;
        if (zZzg) {
            this.zzq.zzd().zzk(this.zzH, this.zzn.zzc().zzc, this.zzA);
        }
        zzY();
    }

    private final void zzJ() {
        this.zzv.zzc(this.zzu);
        if (this.zzv.zzg) {
            zzjk zzjkVar = this.zzM;
            zzjkVar.zza.zzT(this.zzv);
            this.zzv = new zzkx(this.zzu);
        }
    }

    private final void zzK() throws zziz {
        int i;
        float f = this.zzn.zzc().zzc;
        zzll zzllVar = this.zzq;
        zzli zzliVarZzf = zzllVar.zzf();
        boolean z = true;
        for (zzli zzliVarZze = zzllVar.zze(); zzliVarZze != null && zzliVarZze.zzd; zzliVarZze = zzliVarZze.zzg()) {
            zzyp zzypVarZzj = zzliVarZze.zzj(f, this.zzu.zza);
            zzyp zzypVarZzi = zzliVarZze.zzi();
            boolean z2 = false;
            if (zzypVarZzi != null) {
                if (zzypVarZzi.zzc.length == zzypVarZzj.zzc.length) {
                    for (int i2 = 0; i2 < zzypVarZzj.zzc.length; i2++) {
                        if (zzypVarZzj.zza(zzypVarZzi, i2)) {
                        }
                    }
                    if (zzliVarZze != zzliVarZzf) {
                        z2 = true;
                    }
                    z &= z2;
                }
            }
            if (z) {
                zzll zzllVar2 = this.zzq;
                zzli zzliVarZze2 = zzllVar2.zze();
                boolean zZzn = zzllVar2.zzn(zzliVarZze2);
                int length = this.zza.length;
                boolean[] zArr = new boolean[2];
                long jZzb = zzliVarZze2.zzb(zzypVarZzj, this.zzu.zzr, zZzn, zArr);
                zzly zzlyVar = this.zzu;
                boolean z3 = (zzlyVar.zze == 4 || jZzb == zzlyVar.zzr) ? false : true;
                zzly zzlyVar2 = this.zzu;
                i = 2;
                this.zzu = zzz(zzlyVar2.zzb, jZzb, zzlyVar2.zzc, zzlyVar2.zzd, z3, 5);
                if (z3) {
                    zzO(jZzb);
                }
                int length2 = this.zza.length;
                boolean[] zArr2 = new boolean[2];
                int i3 = 0;
                while (true) {
                    zzmf[] zzmfVarArr = this.zza;
                    int length3 = zzmfVarArr.length;
                    if (i3 >= 2) {
                        break;
                    }
                    zzmf zzmfVar = zzmfVarArr[i3];
                    boolean zZzaf = zzaf(zzmfVar);
                    zArr2[i3] = zZzaf;
                    zzwh zzwhVar = zzliVarZze2.zzc[i3];
                    if (zZzaf) {
                        if (zzwhVar != zzmfVar.zzo()) {
                            zzA(zzmfVar);
                        } else if (zArr[i3]) {
                            zzmfVar.zzI(this.zzH);
                        }
                    }
                    i3++;
                }
                zzC(zArr2, this.zzH);
            } else {
                i = 2;
                this.zzq.zzn(zzliVarZze);
                if (zzliVarZze.zzd) {
                    zzliVarZze.zza(zzypVarZzj, Math.max(zzliVarZze.zzf.zzb, this.zzH - zzliVarZze.zze()), false);
                }
            }
            zzE(true);
            if (this.zzu.zze != 4) {
                zzI();
                zzaa();
                this.zzh.zzi(i);
                return;
            }
            return;
        }
    }

    private final void zzL() throws zziz {
        zzK();
        zzR(true);
    }

    /* JADX WARN: Removed duplicated region for block: B:34:0x00a6 A[PHI: r2 r6 r8
      0x00a6: PHI (r2v2 com.google.android.gms.internal.ads.zzur) = (r2v1 com.google.android.gms.internal.ads.zzur), (r2v19 com.google.android.gms.internal.ads.zzur) binds: [B:30:0x007b, B:32:0x00a0] A[DONT_GENERATE, DONT_INLINE]
      0x00a6: PHI (r6v3 long) = (r6v2 long), (r6v9 long) binds: [B:30:0x007b, B:32:0x00a0] A[DONT_GENERATE, DONT_INLINE]
      0x00a6: PHI (r8v3 long) = (r8v2 long), (r8v5 long) binds: [B:30:0x007b, B:32:0x00a0] A[DONT_GENERATE, DONT_INLINE]] */
    /* JADX WARN: Removed duplicated region for block: B:44:0x00f1 A[PHI: r0
      0x00f1: PHI (r0v11 com.google.android.gms.internal.ads.zzcx) = 
      (r0v10 com.google.android.gms.internal.ads.zzcx)
      (r0v10 com.google.android.gms.internal.ads.zzcx)
      (r0v15 com.google.android.gms.internal.ads.zzcx)
      (r0v15 com.google.android.gms.internal.ads.zzcx)
     binds: [B:36:0x00b5, B:38:0x00b9, B:40:0x00ca, B:42:0x00e2] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private final void zzM(boolean r33, boolean r34, boolean r35, boolean r36) {
        /*
            Method dump skipped, instruction units count: 330
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzkz.zzM(boolean, boolean, boolean, boolean):void");
    }

    private final void zzN() {
        zzli zzliVarZze = this.zzq.zze();
        boolean z = false;
        if (zzliVarZze != null && zzliVarZze.zzf.zzh && this.zzx) {
            z = true;
        }
        this.zzy = z;
    }

    private final void zzO(long j) throws zziz {
        zzli zzliVarZze = this.zzq.zze();
        long jZze = j + (zzliVarZze == null ? 1000000000000L : zzliVarZze.zze());
        this.zzH = jZze;
        this.zzn.zzf(jZze);
        zzmf[] zzmfVarArr = this.zza;
        int length = zzmfVarArr.length;
        for (int i = 0; i < 2; i++) {
            zzmf zzmfVar = zzmfVarArr[i];
            if (zzaf(zzmfVar)) {
                zzmfVar.zzI(this.zzH);
            }
        }
        for (zzli zzliVarZze2 = this.zzq.zze(); zzliVarZze2 != null; zzliVarZze2 = zzliVarZze2.zzg()) {
            for (zzyi zzyiVar : zzliVarZze2.zzi().zzc) {
            }
        }
    }

    private final void zzP(zzcx zzcxVar, zzcx zzcxVar2) {
        if (zzcxVar.zzo() && zzcxVar2.zzo()) {
            return;
        }
        int size = this.zzo.size() - 1;
        if (size < 0) {
            Collections.sort(this.zzo);
            return;
        }
        zzkw zzkwVar = (zzkw) this.zzo.get(size);
        Object obj = zzkwVar.zzb;
        zzmb zzmbVar = zzkwVar.zza;
        int i = zzfy.zza;
        zzmb zzmbVar2 = zzkwVar.zza;
        throw null;
    }

    private final void zzQ(long j, long j2) {
        this.zzh.zzj(2, j + j2);
    }

    private final void zzR(boolean z) throws zziz {
        zzur zzurVar = this.zzq.zze().zzf.zza;
        long jZzw = zzw(zzurVar, this.zzu.zzr, true, false);
        if (jZzw != this.zzu.zzr) {
            zzly zzlyVar = this.zzu;
            this.zzu = zzz(zzurVar, jZzw, zzlyVar.zzc, zzlyVar.zzd, z, 5);
        }
    }

    private final void zzS(zzcg zzcgVar) {
        this.zzh.zzf(16);
        this.zzn.zzg(zzcgVar);
    }

    private final void zzT(boolean z, int i, boolean z2, int i2) throws zziz {
        this.zzv.zza(z2 ? 1 : 0);
        this.zzv.zzb(i2);
        this.zzu = this.zzu.zzc(z, i);
        zzac(false, false);
        for (zzli zzliVarZze = this.zzq.zze(); zzliVarZze != null; zzliVarZze = zzliVarZze.zzg()) {
            for (zzyi zzyiVar : zzliVarZze.zzi().zzc) {
            }
        }
        if (!zzai()) {
            zzX();
            zzaa();
            return;
        }
        int i3 = this.zzu.zze;
        if (i3 == 3) {
            zzV();
            this.zzh.zzi(2);
        } else if (i3 == 2) {
            this.zzh.zzi(2);
        }
    }

    private final void zzU(int i) {
        zzly zzlyVar = this.zzu;
        if (zzlyVar.zze != i) {
            if (i != 2) {
                this.zzL = -9223372036854775807L;
            }
            this.zzu = zzlyVar.zze(i);
        }
    }

    private final void zzV() throws zziz {
        zzac(false, false);
        this.zzn.zzh();
        zzmf[] zzmfVarArr = this.zza;
        int length = zzmfVarArr.length;
        for (int i = 0; i < 2; i++) {
            zzmf zzmfVar = zzmfVarArr[i];
            if (zzaf(zzmfVar)) {
                zzmfVar.zzN();
            }
        }
    }

    private final void zzW(boolean z, boolean z2) {
        zzM(z || !this.zzE, false, true, false);
        this.zzv.zza(z2 ? 1 : 0);
        this.zzf.zzd();
        zzU(1);
    }

    private final void zzX() throws zziz {
        this.zzn.zzi();
        zzmf[] zzmfVarArr = this.zza;
        int length = zzmfVarArr.length;
        for (int i = 0; i < 2; i++) {
            zzmf zzmfVar = zzmfVarArr[i];
            if (zzaf(zzmfVar)) {
                zzam(zzmfVar);
            }
        }
    }

    private final void zzY() {
        zzli zzliVarZzd = this.zzq.zzd();
        boolean z = this.zzB || (zzliVarZzd != null && zzliVarZzd.zza.zzp());
        zzly zzlyVar = this.zzu;
        if (z != zzlyVar.zzg) {
            zzcx zzcxVar = zzlyVar.zza;
            zzur zzurVar = zzlyVar.zzb;
            long j = zzlyVar.zzc;
            long j2 = zzlyVar.zzd;
            int i = zzlyVar.zze;
            zziz zzizVar = zzlyVar.zzf;
            zzws zzwsVar = zzlyVar.zzh;
            zzyp zzypVar = zzlyVar.zzi;
            List list = zzlyVar.zzj;
            zzur zzurVar2 = zzlyVar.zzk;
            boolean z2 = zzlyVar.zzl;
            int i2 = zzlyVar.zzm;
            zzcg zzcgVar = zzlyVar.zzn;
            long j3 = zzlyVar.zzp;
            long j4 = zzlyVar.zzq;
            long j5 = zzlyVar.zzr;
            long j6 = zzlyVar.zzs;
            boolean z3 = zzlyVar.zzo;
            this.zzu = new zzly(zzcxVar, zzurVar, j, j2, i, zzizVar, z, zzwsVar, zzypVar, list, zzurVar2, z2, i2, zzcgVar, j3, j4, j5, j6, false);
        }
    }

    private final void zzZ(zzur zzurVar, zzws zzwsVar, zzyp zzypVar) {
        zzcx zzcxVar = this.zzu.zza;
        zzyi[] zzyiVarArr = zzypVar.zzc;
        this.zzf.zze(zzcxVar, zzurVar, this.zza, zzwsVar, zzyiVarArr);
    }

    /* JADX WARN: Code restructure failed: missing block: B:62:0x00ad, code lost:
    
        r5 = null;
     */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private final void zzaa() throws com.google.android.gms.internal.ads.zziz {
        /*
            Method dump skipped, instruction units count: 378
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzkz.zzaa():void");
    }

    private final void zzab(zzcx zzcxVar, zzur zzurVar, zzcx zzcxVar2, zzur zzurVar2, long j, boolean z) throws zziz {
        if (!zzaj(zzcxVar, zzurVar)) {
            zzcg zzcgVar = zzurVar.zzb() ? zzcg.zza : this.zzu.zzn;
            if (this.zzn.zzc().equals(zzcgVar)) {
                return;
            }
            zzS(zzcgVar);
            zzH(this.zzu.zzn, zzcgVar.zzc, false, false);
            return;
        }
        zzcxVar.zze(zzcxVar.zzn(zzurVar.zza, this.zzl).zzd, this.zzk, 0L);
        zziu zziuVar = this.zzN;
        zzbf zzbfVar = this.zzk.zzl;
        int i = zzfy.zza;
        zziuVar.zzd(zzbfVar);
        if (j != -9223372036854775807L) {
            this.zzN.zze(zzs(zzcxVar, zzurVar.zza, j));
            return;
        }
        if (!zzfy.zzF(!zzcxVar2.zzo() ? zzcxVar2.zze(zzcxVar2.zzn(zzurVar2.zza, this.zzl).zzd, this.zzk, 0L).zzc : null, this.zzk.zzc) || z) {
            this.zzN.zze(-9223372036854775807L);
        }
    }

    private final void zzac(boolean z, boolean z2) {
        this.zzz = z;
        this.zzA = z2 ? -9223372036854775807L : SystemClock.elapsedRealtime();
    }

    private final synchronized void zzad(zzfxu zzfxuVar, long j) {
        long jElapsedRealtime = SystemClock.elapsedRealtime() + j;
        boolean z = false;
        while (true) {
            boolean z2 = ((zzkp) zzfxuVar).zza.zzw;
            Boolean.valueOf(z2).getClass();
            if (z2 || j <= 0) {
                break;
            }
            try {
                wait(j);
            } catch (InterruptedException unused) {
                z = true;
            }
            j = jElapsedRealtime - SystemClock.elapsedRealtime();
        }
        if (z) {
            Thread.currentThread().interrupt();
        }
    }

    private final boolean zzae() {
        zzli zzliVarZzd = this.zzq.zzd();
        return (zzliVarZzd == null || zzliVarZzd.zzd() == Long.MIN_VALUE) ? false : true;
    }

    private static boolean zzaf(zzmf zzmfVar) {
        return zzmfVar.zzbf() != 0;
    }

    private final boolean zzag() {
        zzli zzliVarZze = this.zzq.zze();
        long j = zzliVarZze.zzf.zze;
        if (zzliVarZze.zzd) {
            return j == -9223372036854775807L || this.zzu.zzr < j || !zzai();
        }
        return false;
    }

    private static boolean zzah(zzly zzlyVar, zzcu zzcuVar) {
        zzur zzurVar = zzlyVar.zzb;
        zzcx zzcxVar = zzlyVar.zza;
        return zzcxVar.zzo() || zzcxVar.zzn(zzurVar.zza, zzcuVar).zzg;
    }

    private final boolean zzai() {
        zzly zzlyVar = this.zzu;
        return zzlyVar.zzl && zzlyVar.zzm == 0;
    }

    private final boolean zzaj(zzcx zzcxVar, zzur zzurVar) {
        if (!zzurVar.zzb() && !zzcxVar.zzo()) {
            zzcxVar.zze(zzcxVar.zzn(zzurVar.zza, this.zzl).zzd, this.zzk, 0L);
            if (this.zzk.zzb()) {
                zzcw zzcwVar = this.zzk;
                if (zzcwVar.zzj && zzcwVar.zzg != -9223372036854775807L) {
                    return true;
                }
            }
        }
        return false;
    }

    private static zzam[] zzak(zzyi zzyiVar) {
        int iZzc = zzyiVar != null ? zzyiVar.zzc() : 0;
        zzam[] zzamVarArr = new zzam[iZzc];
        for (int i = 0; i < iZzc; i++) {
            zzamVarArr[i] = zzyiVar.zzd(i);
        }
        return zzamVarArr;
    }

    private static final void zzal(zzmb zzmbVar) throws zziz {
        zzmbVar.zzj();
        try {
            zzmbVar.zzc().zzt(zzmbVar.zza(), zzmbVar.zzg());
        } finally {
            zzmbVar.zzh(true);
        }
    }

    private static final void zzam(zzmf zzmfVar) {
        if (zzmfVar.zzbf() == 2) {
            zzmfVar.zzO();
        }
    }

    private static final void zzan(zzmf zzmfVar, long j) {
        zzmfVar.zzJ();
        if (zzmfVar instanceof zzww) {
            throw null;
        }
    }

    public static /* synthetic */ zzli zzd(zzkz zzkzVar, zzlj zzljVar, long j) {
        zzlc zzlcVar = zzkzVar.zzf;
        zzyo zzyoVar = zzkzVar.zzd;
        zzyx zzyxVarZzi = zzlcVar.zzi();
        zzyp zzypVar = zzkzVar.zze;
        return new zzli(zzkzVar.zzc, j, zzyoVar, zzyxVarZzi, zzkzVar.zzr, zzljVar, zzypVar);
    }

    static Object zzf(zzcw zzcwVar, zzcu zzcuVar, int i, boolean z, Object obj, zzcx zzcxVar, zzcx zzcxVar2) {
        int iZza = zzcxVar.zza(obj);
        int iZzb = zzcxVar.zzb();
        int i2 = 0;
        int iZzi = iZza;
        int iZza2 = -1;
        while (true) {
            if (i2 >= iZzb || iZza2 != -1) {
                break;
            }
            iZzi = zzcxVar.zzi(iZzi, zzcuVar, zzcwVar, i, z);
            if (iZzi == -1) {
                iZza2 = -1;
                break;
            }
            iZza2 = zzcxVar2.zza(zzcxVar.zzf(iZzi));
            i2++;
        }
        if (iZza2 == -1) {
            return null;
        }
        return zzcxVar2.zzf(iZza2);
    }

    static final /* synthetic */ void zzr(zzmb zzmbVar) {
        try {
            zzal(zzmbVar);
        } catch (zziz e) {
            zzff.zzd("ExoPlayerImplInternal", "Unexpected error delivering message on external thread.", e);
            throw new RuntimeException(e);
        }
    }

    private final long zzs(zzcx zzcxVar, Object obj, long j) {
        zzcxVar.zze(zzcxVar.zzn(obj, this.zzl).zzd, this.zzk, 0L);
        zzcw zzcwVar = this.zzk;
        if (zzcwVar.zzg != -9223372036854775807L && zzcwVar.zzb()) {
            zzcw zzcwVar2 = this.zzk;
            if (zzcwVar2.zzj) {
                long j2 = zzcwVar2.zzh;
                return zzfy.zzq((j2 == -9223372036854775807L ? System.currentTimeMillis() : j2 + SystemClock.elapsedRealtime()) - this.zzk.zzg) - j;
            }
        }
        return -9223372036854775807L;
    }

    private final long zzt() {
        return zzu(this.zzu.zzp);
    }

    private final long zzu(long j) {
        zzli zzliVarZzd = this.zzq.zzd();
        if (zzliVarZzd == null) {
            return 0L;
        }
        return Math.max(0L, j - (this.zzH - zzliVarZzd.zze()));
    }

    private final long zzv(zzur zzurVar, long j, boolean z) throws zziz {
        zzll zzllVar = this.zzq;
        return zzw(zzurVar, j, zzllVar.zze() != zzllVar.zzf(), z);
    }

    private final long zzw(zzur zzurVar, long j, boolean z, boolean z2) throws zziz {
        zzX();
        zzac(false, true);
        if (z2 || this.zzu.zze == 3) {
            zzU(2);
        }
        zzli zzliVarZze = this.zzq.zze();
        zzli zzliVarZzg = zzliVarZze;
        while (zzliVarZzg != null && !zzurVar.equals(zzliVarZzg.zzf.zza)) {
            zzliVarZzg = zzliVarZzg.zzg();
        }
        if (z || zzliVarZze != zzliVarZzg || (zzliVarZzg != null && zzliVarZzg.zze() + j < 0)) {
            zzmf[] zzmfVarArr = this.zza;
            int length = zzmfVarArr.length;
            for (int i = 0; i < 2; i++) {
                zzA(zzmfVarArr[i]);
            }
            if (zzliVarZzg != null) {
                while (this.zzq.zze() != zzliVarZzg) {
                    this.zzq.zza();
                }
                this.zzq.zzn(zzliVarZzg);
                zzliVarZzg.zzp(1000000000000L);
                zzB();
            }
        }
        if (zzliVarZzg != null) {
            this.zzq.zzn(zzliVarZzg);
            if (!zzliVarZzg.zzd) {
                zzliVarZzg.zzf = zzliVarZzg.zzf.zzb(j);
            } else if (zzliVarZzg.zze) {
                j = zzliVarZzg.zza.zze(j);
                zzliVarZzg.zza.zzj(j - this.zzm, false);
            }
            zzO(j);
            zzI();
        } else {
            this.zzq.zzj();
            zzO(j);
        }
        zzE(false);
        this.zzh.zzi(2);
        return j;
    }

    private final Pair zzx(zzcx zzcxVar) {
        long j = 0;
        if (zzcxVar.zzo()) {
            return Pair.create(zzly.zzh(), 0L);
        }
        Pair pairZzl = zzcxVar.zzl(this.zzk, this.zzl, zzcxVar.zzg(this.zzD), -9223372036854775807L);
        zzur zzurVarZzi = this.zzq.zzi(zzcxVar, pairZzl.first, 0L);
        long jLongValue = ((Long) pairZzl.second).longValue();
        if (zzurVarZzi.zzb()) {
            zzcxVar.zzn(zzurVarZzi.zza, this.zzl);
            if (zzurVarZzi.zzc == this.zzl.zze(zzurVarZzi.zzb)) {
                this.zzl.zzj();
            }
        } else {
            j = jLongValue;
        }
        return Pair.create(zzurVarZzi, Long.valueOf(j));
    }

    private static Pair zzy(zzcx zzcxVar, zzky zzkyVar, boolean z, int i, boolean z2, zzcw zzcwVar, zzcu zzcuVar) {
        Pair pairZzl;
        zzcx zzcxVar2 = zzkyVar.zza;
        if (zzcxVar.zzo()) {
            return null;
        }
        zzcx zzcxVar3 = true == zzcxVar2.zzo() ? zzcxVar : zzcxVar2;
        try {
            pairZzl = zzcxVar3.zzl(zzcwVar, zzcuVar, zzkyVar.zzb, zzkyVar.zzc);
        } catch (IndexOutOfBoundsException unused) {
        }
        if (zzcxVar.equals(zzcxVar3)) {
            return pairZzl;
        }
        if (zzcxVar.zza(pairZzl.first) != -1) {
            return (zzcxVar3.zzn(pairZzl.first, zzcuVar).zzg && zzcxVar3.zze(zzcuVar.zzd, zzcwVar, 0L).zzp == zzcxVar3.zza(pairZzl.first)) ? zzcxVar.zzl(zzcwVar, zzcuVar, zzcxVar.zzn(pairZzl.first, zzcuVar).zzd, zzkyVar.zzc) : pairZzl;
        }
        Object objZzf = zzf(zzcwVar, zzcuVar, i, z2, pairZzl.first, zzcxVar3, zzcxVar);
        if (objZzf != null) {
            return zzcxVar.zzl(zzcwVar, zzcuVar, zzcxVar.zzn(objZzf, zzcuVar).zzd, -9223372036854775807L);
        }
        return null;
    }

    /* JADX WARN: Removed duplicated region for block: B:56:0x00eb  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private final com.google.android.gms.internal.ads.zzly zzz(com.google.android.gms.internal.ads.zzur r17, long r18, long r20, long r22, boolean r24, int r25) {
        /*
            Method dump skipped, instruction units count: 264
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzkz.zzz(com.google.android.gms.internal.ads.zzur, long, long, long, boolean, int):com.google.android.gms.internal.ads.zzly");
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:206:0x0484  */
    /* JADX WARN: Removed duplicated region for block: B:332:0x06e3 A[Catch: RuntimeException -> 0x09ab, IOException -> 0x09d6, zztt -> 0x09de, zzgx -> 0x09e6, zzcc -> 0x09ee, zzrq -> 0x0a05, zziz -> 0x0a0f, TryCatch #8 {zzcc -> 0x09ee, zzgx -> 0x09e6, zziz -> 0x0a0f, zzrq -> 0x0a05, zztt -> 0x09de, IOException -> 0x09d6, RuntimeException -> 0x09ab, blocks: (B:3:0x0006, B:4:0x0011, B:7:0x0016, B:8:0x002e, B:9:0x0033, B:10:0x0038, B:14:0x003f, B:16:0x0048, B:18:0x0056, B:19:0x005e, B:20:0x0069, B:21:0x007d, B:22:0x0095, B:23:0x00b1, B:25:0x00c0, B:26:0x00c4, B:27:0x00d5, B:29:0x00e4, B:30:0x0100, B:31:0x0113, B:32:0x011c, B:34:0x012e, B:35:0x013a, B:36:0x014a, B:38:0x0156, B:41:0x0161, B:42:0x0168, B:43:0x0175, B:47:0x017c, B:49:0x0184, B:51:0x0188, B:53:0x018e, B:55:0x0196, B:57:0x019e, B:58:0x01a1, B:60:0x01a6, B:67:0x01b3, B:68:0x01b4, B:72:0x01bb, B:74:0x01c9, B:75:0x01cc, B:76:0x01d1, B:78:0x01e1, B:79:0x01e4, B:80:0x01e9, B:81:0x01ee, B:83:0x01fa, B:84:0x0206, B:86:0x0212, B:88:0x023e, B:89:0x025e, B:90:0x0263, B:91:0x0267, B:93:0x026c, B:94:0x027d, B:96:0x0289, B:97:0x028c, B:104:0x0297, B:105:0x0298, B:106:0x029d, B:107:0x02a5, B:108:0x02b7, B:110:0x02de, B:176:0x03f5, B:160:0x03c2, B:159:0x03be, B:185:0x0406, B:186:0x0413, B:111:0x0300, B:115:0x0313, B:117:0x0323, B:119:0x033a, B:121:0x0344, B:187:0x0414, B:189:0x0428, B:192:0x0432, B:194:0x0441, B:196:0x044d, B:198:0x0462, B:199:0x0467, B:200:0x046b, B:202:0x046f, B:204:0x047c, B:276:0x05d8, B:278:0x05e0, B:280:0x05e8, B:283:0x05ed, B:284:0x05f9, B:286:0x05ff, B:288:0x0607, B:291:0x0617, B:293:0x061d, B:294:0x063d, B:296:0x0643, B:298:0x0648, B:300:0x064d, B:302:0x0651, B:304:0x0657, B:306:0x065b, B:308:0x0663, B:310:0x0669, B:312:0x0673, B:315:0x0679, B:316:0x067c, B:318:0x0684, B:320:0x0696, B:322:0x069f, B:324:0x06a7, B:329:0x06b1, B:330:0x06dd, B:332:0x06e3, B:334:0x06e9, B:335:0x06f0, B:338:0x06fc, B:207:0x048b, B:209:0x0491, B:212:0x0497, B:215:0x04a2, B:217:0x04a7, B:220:0x04b5, B:222:0x04bb, B:223:0x04c3, B:224:0x04c6, B:226:0x04ce, B:228:0x04dc, B:230:0x0518, B:232:0x0522, B:235:0x052d, B:237:0x0535, B:238:0x0538, B:239:0x053b, B:241:0x0541, B:243:0x0550, B:245:0x0556, B:247:0x0562, B:249:0x056c, B:251:0x057d, B:253:0x0583, B:254:0x058e, B:255:0x0593, B:257:0x059e, B:260:0x05a3, B:262:0x05a9, B:264:0x05b1, B:266:0x05b7, B:268:0x05bd, B:272:0x05cb, B:274:0x05d2, B:275:0x05d5, B:203:0x0479, B:340:0x06fe, B:344:0x0709, B:346:0x0713, B:347:0x0718, B:349:0x0726, B:350:0x073e, B:352:0x0744, B:354:0x074c, B:356:0x0753, B:360:0x075c, B:365:0x076b, B:371:0x0778, B:373:0x077e, B:383:0x0791, B:385:0x0796, B:387:0x07a2, B:389:0x07a8, B:393:0x07b5, B:395:0x07bd, B:397:0x07c1, B:398:0x07cc, B:400:0x07d2, B:454:0x08c4, B:457:0x08cc, B:459:0x08d1, B:461:0x08d9, B:463:0x08e7, B:464:0x08ee, B:465:0x08f2, B:467:0x08f8, B:469:0x0901, B:471:0x0907, B:473:0x0912, B:480:0x0936, B:482:0x093c, B:486:0x0945, B:498:0x0967, B:494:0x0958, B:496:0x095c, B:497:0x0962, B:474:0x0919, B:477:0x0927, B:478:0x092e, B:479:0x092f, B:401:0x07db, B:403:0x07e2, B:405:0x07e6, B:433:0x086c, B:435:0x0878, B:410:0x07f3, B:412:0x07f7, B:414:0x080b, B:416:0x0819, B:418:0x0825, B:422:0x082e, B:424:0x0838, B:430:0x0843, B:436:0x087c, B:438:0x0883, B:440:0x0887, B:444:0x0890, B:446:0x08a0, B:448:0x08a8, B:450:0x08b2, B:451:0x08b7, B:452:0x08bc, B:453:0x08c1, B:386:0x079b, B:499:0x096c, B:503:0x0973, B:504:0x097b, B:508:0x0999), top: B:580:0x0006 }] */
    /* JADX WARN: Removed duplicated region for block: B:401:0x07db A[Catch: RuntimeException -> 0x09ab, IOException -> 0x09d6, zztt -> 0x09de, zzgx -> 0x09e6, zzcc -> 0x09ee, zzrq -> 0x0a05, zziz -> 0x0a0f, TryCatch #8 {zzcc -> 0x09ee, zzgx -> 0x09e6, zziz -> 0x0a0f, zzrq -> 0x0a05, zztt -> 0x09de, IOException -> 0x09d6, RuntimeException -> 0x09ab, blocks: (B:3:0x0006, B:4:0x0011, B:7:0x0016, B:8:0x002e, B:9:0x0033, B:10:0x0038, B:14:0x003f, B:16:0x0048, B:18:0x0056, B:19:0x005e, B:20:0x0069, B:21:0x007d, B:22:0x0095, B:23:0x00b1, B:25:0x00c0, B:26:0x00c4, B:27:0x00d5, B:29:0x00e4, B:30:0x0100, B:31:0x0113, B:32:0x011c, B:34:0x012e, B:35:0x013a, B:36:0x014a, B:38:0x0156, B:41:0x0161, B:42:0x0168, B:43:0x0175, B:47:0x017c, B:49:0x0184, B:51:0x0188, B:53:0x018e, B:55:0x0196, B:57:0x019e, B:58:0x01a1, B:60:0x01a6, B:67:0x01b3, B:68:0x01b4, B:72:0x01bb, B:74:0x01c9, B:75:0x01cc, B:76:0x01d1, B:78:0x01e1, B:79:0x01e4, B:80:0x01e9, B:81:0x01ee, B:83:0x01fa, B:84:0x0206, B:86:0x0212, B:88:0x023e, B:89:0x025e, B:90:0x0263, B:91:0x0267, B:93:0x026c, B:94:0x027d, B:96:0x0289, B:97:0x028c, B:104:0x0297, B:105:0x0298, B:106:0x029d, B:107:0x02a5, B:108:0x02b7, B:110:0x02de, B:176:0x03f5, B:160:0x03c2, B:159:0x03be, B:185:0x0406, B:186:0x0413, B:111:0x0300, B:115:0x0313, B:117:0x0323, B:119:0x033a, B:121:0x0344, B:187:0x0414, B:189:0x0428, B:192:0x0432, B:194:0x0441, B:196:0x044d, B:198:0x0462, B:199:0x0467, B:200:0x046b, B:202:0x046f, B:204:0x047c, B:276:0x05d8, B:278:0x05e0, B:280:0x05e8, B:283:0x05ed, B:284:0x05f9, B:286:0x05ff, B:288:0x0607, B:291:0x0617, B:293:0x061d, B:294:0x063d, B:296:0x0643, B:298:0x0648, B:300:0x064d, B:302:0x0651, B:304:0x0657, B:306:0x065b, B:308:0x0663, B:310:0x0669, B:312:0x0673, B:315:0x0679, B:316:0x067c, B:318:0x0684, B:320:0x0696, B:322:0x069f, B:324:0x06a7, B:329:0x06b1, B:330:0x06dd, B:332:0x06e3, B:334:0x06e9, B:335:0x06f0, B:338:0x06fc, B:207:0x048b, B:209:0x0491, B:212:0x0497, B:215:0x04a2, B:217:0x04a7, B:220:0x04b5, B:222:0x04bb, B:223:0x04c3, B:224:0x04c6, B:226:0x04ce, B:228:0x04dc, B:230:0x0518, B:232:0x0522, B:235:0x052d, B:237:0x0535, B:238:0x0538, B:239:0x053b, B:241:0x0541, B:243:0x0550, B:245:0x0556, B:247:0x0562, B:249:0x056c, B:251:0x057d, B:253:0x0583, B:254:0x058e, B:255:0x0593, B:257:0x059e, B:260:0x05a3, B:262:0x05a9, B:264:0x05b1, B:266:0x05b7, B:268:0x05bd, B:272:0x05cb, B:274:0x05d2, B:275:0x05d5, B:203:0x0479, B:340:0x06fe, B:344:0x0709, B:346:0x0713, B:347:0x0718, B:349:0x0726, B:350:0x073e, B:352:0x0744, B:354:0x074c, B:356:0x0753, B:360:0x075c, B:365:0x076b, B:371:0x0778, B:373:0x077e, B:383:0x0791, B:385:0x0796, B:387:0x07a2, B:389:0x07a8, B:393:0x07b5, B:395:0x07bd, B:397:0x07c1, B:398:0x07cc, B:400:0x07d2, B:454:0x08c4, B:457:0x08cc, B:459:0x08d1, B:461:0x08d9, B:463:0x08e7, B:464:0x08ee, B:465:0x08f2, B:467:0x08f8, B:469:0x0901, B:471:0x0907, B:473:0x0912, B:480:0x0936, B:482:0x093c, B:486:0x0945, B:498:0x0967, B:494:0x0958, B:496:0x095c, B:497:0x0962, B:474:0x0919, B:477:0x0927, B:478:0x092e, B:479:0x092f, B:401:0x07db, B:403:0x07e2, B:405:0x07e6, B:433:0x086c, B:435:0x0878, B:410:0x07f3, B:412:0x07f7, B:414:0x080b, B:416:0x0819, B:418:0x0825, B:422:0x082e, B:424:0x0838, B:430:0x0843, B:436:0x087c, B:438:0x0883, B:440:0x0887, B:444:0x0890, B:446:0x08a0, B:448:0x08a8, B:450:0x08b2, B:451:0x08b7, B:452:0x08bc, B:453:0x08c1, B:386:0x079b, B:499:0x096c, B:503:0x0973, B:504:0x097b, B:508:0x0999), top: B:580:0x0006 }] */
    /* JADX WARN: Removed duplicated region for block: B:435:0x0878 A[Catch: RuntimeException -> 0x09ab, IOException -> 0x09d6, zztt -> 0x09de, zzgx -> 0x09e6, zzcc -> 0x09ee, zzrq -> 0x0a05, zziz -> 0x0a0f, TryCatch #8 {zzcc -> 0x09ee, zzgx -> 0x09e6, zziz -> 0x0a0f, zzrq -> 0x0a05, zztt -> 0x09de, IOException -> 0x09d6, RuntimeException -> 0x09ab, blocks: (B:3:0x0006, B:4:0x0011, B:7:0x0016, B:8:0x002e, B:9:0x0033, B:10:0x0038, B:14:0x003f, B:16:0x0048, B:18:0x0056, B:19:0x005e, B:20:0x0069, B:21:0x007d, B:22:0x0095, B:23:0x00b1, B:25:0x00c0, B:26:0x00c4, B:27:0x00d5, B:29:0x00e4, B:30:0x0100, B:31:0x0113, B:32:0x011c, B:34:0x012e, B:35:0x013a, B:36:0x014a, B:38:0x0156, B:41:0x0161, B:42:0x0168, B:43:0x0175, B:47:0x017c, B:49:0x0184, B:51:0x0188, B:53:0x018e, B:55:0x0196, B:57:0x019e, B:58:0x01a1, B:60:0x01a6, B:67:0x01b3, B:68:0x01b4, B:72:0x01bb, B:74:0x01c9, B:75:0x01cc, B:76:0x01d1, B:78:0x01e1, B:79:0x01e4, B:80:0x01e9, B:81:0x01ee, B:83:0x01fa, B:84:0x0206, B:86:0x0212, B:88:0x023e, B:89:0x025e, B:90:0x0263, B:91:0x0267, B:93:0x026c, B:94:0x027d, B:96:0x0289, B:97:0x028c, B:104:0x0297, B:105:0x0298, B:106:0x029d, B:107:0x02a5, B:108:0x02b7, B:110:0x02de, B:176:0x03f5, B:160:0x03c2, B:159:0x03be, B:185:0x0406, B:186:0x0413, B:111:0x0300, B:115:0x0313, B:117:0x0323, B:119:0x033a, B:121:0x0344, B:187:0x0414, B:189:0x0428, B:192:0x0432, B:194:0x0441, B:196:0x044d, B:198:0x0462, B:199:0x0467, B:200:0x046b, B:202:0x046f, B:204:0x047c, B:276:0x05d8, B:278:0x05e0, B:280:0x05e8, B:283:0x05ed, B:284:0x05f9, B:286:0x05ff, B:288:0x0607, B:291:0x0617, B:293:0x061d, B:294:0x063d, B:296:0x0643, B:298:0x0648, B:300:0x064d, B:302:0x0651, B:304:0x0657, B:306:0x065b, B:308:0x0663, B:310:0x0669, B:312:0x0673, B:315:0x0679, B:316:0x067c, B:318:0x0684, B:320:0x0696, B:322:0x069f, B:324:0x06a7, B:329:0x06b1, B:330:0x06dd, B:332:0x06e3, B:334:0x06e9, B:335:0x06f0, B:338:0x06fc, B:207:0x048b, B:209:0x0491, B:212:0x0497, B:215:0x04a2, B:217:0x04a7, B:220:0x04b5, B:222:0x04bb, B:223:0x04c3, B:224:0x04c6, B:226:0x04ce, B:228:0x04dc, B:230:0x0518, B:232:0x0522, B:235:0x052d, B:237:0x0535, B:238:0x0538, B:239:0x053b, B:241:0x0541, B:243:0x0550, B:245:0x0556, B:247:0x0562, B:249:0x056c, B:251:0x057d, B:253:0x0583, B:254:0x058e, B:255:0x0593, B:257:0x059e, B:260:0x05a3, B:262:0x05a9, B:264:0x05b1, B:266:0x05b7, B:268:0x05bd, B:272:0x05cb, B:274:0x05d2, B:275:0x05d5, B:203:0x0479, B:340:0x06fe, B:344:0x0709, B:346:0x0713, B:347:0x0718, B:349:0x0726, B:350:0x073e, B:352:0x0744, B:354:0x074c, B:356:0x0753, B:360:0x075c, B:365:0x076b, B:371:0x0778, B:373:0x077e, B:383:0x0791, B:385:0x0796, B:387:0x07a2, B:389:0x07a8, B:393:0x07b5, B:395:0x07bd, B:397:0x07c1, B:398:0x07cc, B:400:0x07d2, B:454:0x08c4, B:457:0x08cc, B:459:0x08d1, B:461:0x08d9, B:463:0x08e7, B:464:0x08ee, B:465:0x08f2, B:467:0x08f8, B:469:0x0901, B:471:0x0907, B:473:0x0912, B:480:0x0936, B:482:0x093c, B:486:0x0945, B:498:0x0967, B:494:0x0958, B:496:0x095c, B:497:0x0962, B:474:0x0919, B:477:0x0927, B:478:0x092e, B:479:0x092f, B:401:0x07db, B:403:0x07e2, B:405:0x07e6, B:433:0x086c, B:435:0x0878, B:410:0x07f3, B:412:0x07f7, B:414:0x080b, B:416:0x0819, B:418:0x0825, B:422:0x082e, B:424:0x0838, B:430:0x0843, B:436:0x087c, B:438:0x0883, B:440:0x0887, B:444:0x0890, B:446:0x08a0, B:448:0x08a8, B:450:0x08b2, B:451:0x08b7, B:452:0x08bc, B:453:0x08c1, B:386:0x079b, B:499:0x096c, B:503:0x0973, B:504:0x097b, B:508:0x0999), top: B:580:0x0006 }] */
    /* JADX WARN: Removed duplicated region for block: B:436:0x087c A[Catch: RuntimeException -> 0x09ab, IOException -> 0x09d6, zztt -> 0x09de, zzgx -> 0x09e6, zzcc -> 0x09ee, zzrq -> 0x0a05, zziz -> 0x0a0f, TryCatch #8 {zzcc -> 0x09ee, zzgx -> 0x09e6, zziz -> 0x0a0f, zzrq -> 0x0a05, zztt -> 0x09de, IOException -> 0x09d6, RuntimeException -> 0x09ab, blocks: (B:3:0x0006, B:4:0x0011, B:7:0x0016, B:8:0x002e, B:9:0x0033, B:10:0x0038, B:14:0x003f, B:16:0x0048, B:18:0x0056, B:19:0x005e, B:20:0x0069, B:21:0x007d, B:22:0x0095, B:23:0x00b1, B:25:0x00c0, B:26:0x00c4, B:27:0x00d5, B:29:0x00e4, B:30:0x0100, B:31:0x0113, B:32:0x011c, B:34:0x012e, B:35:0x013a, B:36:0x014a, B:38:0x0156, B:41:0x0161, B:42:0x0168, B:43:0x0175, B:47:0x017c, B:49:0x0184, B:51:0x0188, B:53:0x018e, B:55:0x0196, B:57:0x019e, B:58:0x01a1, B:60:0x01a6, B:67:0x01b3, B:68:0x01b4, B:72:0x01bb, B:74:0x01c9, B:75:0x01cc, B:76:0x01d1, B:78:0x01e1, B:79:0x01e4, B:80:0x01e9, B:81:0x01ee, B:83:0x01fa, B:84:0x0206, B:86:0x0212, B:88:0x023e, B:89:0x025e, B:90:0x0263, B:91:0x0267, B:93:0x026c, B:94:0x027d, B:96:0x0289, B:97:0x028c, B:104:0x0297, B:105:0x0298, B:106:0x029d, B:107:0x02a5, B:108:0x02b7, B:110:0x02de, B:176:0x03f5, B:160:0x03c2, B:159:0x03be, B:185:0x0406, B:186:0x0413, B:111:0x0300, B:115:0x0313, B:117:0x0323, B:119:0x033a, B:121:0x0344, B:187:0x0414, B:189:0x0428, B:192:0x0432, B:194:0x0441, B:196:0x044d, B:198:0x0462, B:199:0x0467, B:200:0x046b, B:202:0x046f, B:204:0x047c, B:276:0x05d8, B:278:0x05e0, B:280:0x05e8, B:283:0x05ed, B:284:0x05f9, B:286:0x05ff, B:288:0x0607, B:291:0x0617, B:293:0x061d, B:294:0x063d, B:296:0x0643, B:298:0x0648, B:300:0x064d, B:302:0x0651, B:304:0x0657, B:306:0x065b, B:308:0x0663, B:310:0x0669, B:312:0x0673, B:315:0x0679, B:316:0x067c, B:318:0x0684, B:320:0x0696, B:322:0x069f, B:324:0x06a7, B:329:0x06b1, B:330:0x06dd, B:332:0x06e3, B:334:0x06e9, B:335:0x06f0, B:338:0x06fc, B:207:0x048b, B:209:0x0491, B:212:0x0497, B:215:0x04a2, B:217:0x04a7, B:220:0x04b5, B:222:0x04bb, B:223:0x04c3, B:224:0x04c6, B:226:0x04ce, B:228:0x04dc, B:230:0x0518, B:232:0x0522, B:235:0x052d, B:237:0x0535, B:238:0x0538, B:239:0x053b, B:241:0x0541, B:243:0x0550, B:245:0x0556, B:247:0x0562, B:249:0x056c, B:251:0x057d, B:253:0x0583, B:254:0x058e, B:255:0x0593, B:257:0x059e, B:260:0x05a3, B:262:0x05a9, B:264:0x05b1, B:266:0x05b7, B:268:0x05bd, B:272:0x05cb, B:274:0x05d2, B:275:0x05d5, B:203:0x0479, B:340:0x06fe, B:344:0x0709, B:346:0x0713, B:347:0x0718, B:349:0x0726, B:350:0x073e, B:352:0x0744, B:354:0x074c, B:356:0x0753, B:360:0x075c, B:365:0x076b, B:371:0x0778, B:373:0x077e, B:383:0x0791, B:385:0x0796, B:387:0x07a2, B:389:0x07a8, B:393:0x07b5, B:395:0x07bd, B:397:0x07c1, B:398:0x07cc, B:400:0x07d2, B:454:0x08c4, B:457:0x08cc, B:459:0x08d1, B:461:0x08d9, B:463:0x08e7, B:464:0x08ee, B:465:0x08f2, B:467:0x08f8, B:469:0x0901, B:471:0x0907, B:473:0x0912, B:480:0x0936, B:482:0x093c, B:486:0x0945, B:498:0x0967, B:494:0x0958, B:496:0x095c, B:497:0x0962, B:474:0x0919, B:477:0x0927, B:478:0x092e, B:479:0x092f, B:401:0x07db, B:403:0x07e2, B:405:0x07e6, B:433:0x086c, B:435:0x0878, B:410:0x07f3, B:412:0x07f7, B:414:0x080b, B:416:0x0819, B:418:0x0825, B:422:0x082e, B:424:0x0838, B:430:0x0843, B:436:0x087c, B:438:0x0883, B:440:0x0887, B:444:0x0890, B:446:0x08a0, B:448:0x08a8, B:450:0x08b2, B:451:0x08b7, B:452:0x08bc, B:453:0x08c1, B:386:0x079b, B:499:0x096c, B:503:0x0973, B:504:0x097b, B:508:0x0999), top: B:580:0x0006 }] */
    /* JADX WARN: Removed duplicated region for block: B:438:0x0883 A[Catch: RuntimeException -> 0x09ab, IOException -> 0x09d6, zztt -> 0x09de, zzgx -> 0x09e6, zzcc -> 0x09ee, zzrq -> 0x0a05, zziz -> 0x0a0f, TryCatch #8 {zzcc -> 0x09ee, zzgx -> 0x09e6, zziz -> 0x0a0f, zzrq -> 0x0a05, zztt -> 0x09de, IOException -> 0x09d6, RuntimeException -> 0x09ab, blocks: (B:3:0x0006, B:4:0x0011, B:7:0x0016, B:8:0x002e, B:9:0x0033, B:10:0x0038, B:14:0x003f, B:16:0x0048, B:18:0x0056, B:19:0x005e, B:20:0x0069, B:21:0x007d, B:22:0x0095, B:23:0x00b1, B:25:0x00c0, B:26:0x00c4, B:27:0x00d5, B:29:0x00e4, B:30:0x0100, B:31:0x0113, B:32:0x011c, B:34:0x012e, B:35:0x013a, B:36:0x014a, B:38:0x0156, B:41:0x0161, B:42:0x0168, B:43:0x0175, B:47:0x017c, B:49:0x0184, B:51:0x0188, B:53:0x018e, B:55:0x0196, B:57:0x019e, B:58:0x01a1, B:60:0x01a6, B:67:0x01b3, B:68:0x01b4, B:72:0x01bb, B:74:0x01c9, B:75:0x01cc, B:76:0x01d1, B:78:0x01e1, B:79:0x01e4, B:80:0x01e9, B:81:0x01ee, B:83:0x01fa, B:84:0x0206, B:86:0x0212, B:88:0x023e, B:89:0x025e, B:90:0x0263, B:91:0x0267, B:93:0x026c, B:94:0x027d, B:96:0x0289, B:97:0x028c, B:104:0x0297, B:105:0x0298, B:106:0x029d, B:107:0x02a5, B:108:0x02b7, B:110:0x02de, B:176:0x03f5, B:160:0x03c2, B:159:0x03be, B:185:0x0406, B:186:0x0413, B:111:0x0300, B:115:0x0313, B:117:0x0323, B:119:0x033a, B:121:0x0344, B:187:0x0414, B:189:0x0428, B:192:0x0432, B:194:0x0441, B:196:0x044d, B:198:0x0462, B:199:0x0467, B:200:0x046b, B:202:0x046f, B:204:0x047c, B:276:0x05d8, B:278:0x05e0, B:280:0x05e8, B:283:0x05ed, B:284:0x05f9, B:286:0x05ff, B:288:0x0607, B:291:0x0617, B:293:0x061d, B:294:0x063d, B:296:0x0643, B:298:0x0648, B:300:0x064d, B:302:0x0651, B:304:0x0657, B:306:0x065b, B:308:0x0663, B:310:0x0669, B:312:0x0673, B:315:0x0679, B:316:0x067c, B:318:0x0684, B:320:0x0696, B:322:0x069f, B:324:0x06a7, B:329:0x06b1, B:330:0x06dd, B:332:0x06e3, B:334:0x06e9, B:335:0x06f0, B:338:0x06fc, B:207:0x048b, B:209:0x0491, B:212:0x0497, B:215:0x04a2, B:217:0x04a7, B:220:0x04b5, B:222:0x04bb, B:223:0x04c3, B:224:0x04c6, B:226:0x04ce, B:228:0x04dc, B:230:0x0518, B:232:0x0522, B:235:0x052d, B:237:0x0535, B:238:0x0538, B:239:0x053b, B:241:0x0541, B:243:0x0550, B:245:0x0556, B:247:0x0562, B:249:0x056c, B:251:0x057d, B:253:0x0583, B:254:0x058e, B:255:0x0593, B:257:0x059e, B:260:0x05a3, B:262:0x05a9, B:264:0x05b1, B:266:0x05b7, B:268:0x05bd, B:272:0x05cb, B:274:0x05d2, B:275:0x05d5, B:203:0x0479, B:340:0x06fe, B:344:0x0709, B:346:0x0713, B:347:0x0718, B:349:0x0726, B:350:0x073e, B:352:0x0744, B:354:0x074c, B:356:0x0753, B:360:0x075c, B:365:0x076b, B:371:0x0778, B:373:0x077e, B:383:0x0791, B:385:0x0796, B:387:0x07a2, B:389:0x07a8, B:393:0x07b5, B:395:0x07bd, B:397:0x07c1, B:398:0x07cc, B:400:0x07d2, B:454:0x08c4, B:457:0x08cc, B:459:0x08d1, B:461:0x08d9, B:463:0x08e7, B:464:0x08ee, B:465:0x08f2, B:467:0x08f8, B:469:0x0901, B:471:0x0907, B:473:0x0912, B:480:0x0936, B:482:0x093c, B:486:0x0945, B:498:0x0967, B:494:0x0958, B:496:0x095c, B:497:0x0962, B:474:0x0919, B:477:0x0927, B:478:0x092e, B:479:0x092f, B:401:0x07db, B:403:0x07e2, B:405:0x07e6, B:433:0x086c, B:435:0x0878, B:410:0x07f3, B:412:0x07f7, B:414:0x080b, B:416:0x0819, B:418:0x0825, B:422:0x082e, B:424:0x0838, B:430:0x0843, B:436:0x087c, B:438:0x0883, B:440:0x0887, B:444:0x0890, B:446:0x08a0, B:448:0x08a8, B:450:0x08b2, B:451:0x08b7, B:452:0x08bc, B:453:0x08c1, B:386:0x079b, B:499:0x096c, B:503:0x0973, B:504:0x097b, B:508:0x0999), top: B:580:0x0006 }] */
    /* JADX WARN: Removed duplicated region for block: B:446:0x08a0 A[Catch: RuntimeException -> 0x09ab, IOException -> 0x09d6, zztt -> 0x09de, zzgx -> 0x09e6, zzcc -> 0x09ee, zzrq -> 0x0a05, zziz -> 0x0a0f, TryCatch #8 {zzcc -> 0x09ee, zzgx -> 0x09e6, zziz -> 0x0a0f, zzrq -> 0x0a05, zztt -> 0x09de, IOException -> 0x09d6, RuntimeException -> 0x09ab, blocks: (B:3:0x0006, B:4:0x0011, B:7:0x0016, B:8:0x002e, B:9:0x0033, B:10:0x0038, B:14:0x003f, B:16:0x0048, B:18:0x0056, B:19:0x005e, B:20:0x0069, B:21:0x007d, B:22:0x0095, B:23:0x00b1, B:25:0x00c0, B:26:0x00c4, B:27:0x00d5, B:29:0x00e4, B:30:0x0100, B:31:0x0113, B:32:0x011c, B:34:0x012e, B:35:0x013a, B:36:0x014a, B:38:0x0156, B:41:0x0161, B:42:0x0168, B:43:0x0175, B:47:0x017c, B:49:0x0184, B:51:0x0188, B:53:0x018e, B:55:0x0196, B:57:0x019e, B:58:0x01a1, B:60:0x01a6, B:67:0x01b3, B:68:0x01b4, B:72:0x01bb, B:74:0x01c9, B:75:0x01cc, B:76:0x01d1, B:78:0x01e1, B:79:0x01e4, B:80:0x01e9, B:81:0x01ee, B:83:0x01fa, B:84:0x0206, B:86:0x0212, B:88:0x023e, B:89:0x025e, B:90:0x0263, B:91:0x0267, B:93:0x026c, B:94:0x027d, B:96:0x0289, B:97:0x028c, B:104:0x0297, B:105:0x0298, B:106:0x029d, B:107:0x02a5, B:108:0x02b7, B:110:0x02de, B:176:0x03f5, B:160:0x03c2, B:159:0x03be, B:185:0x0406, B:186:0x0413, B:111:0x0300, B:115:0x0313, B:117:0x0323, B:119:0x033a, B:121:0x0344, B:187:0x0414, B:189:0x0428, B:192:0x0432, B:194:0x0441, B:196:0x044d, B:198:0x0462, B:199:0x0467, B:200:0x046b, B:202:0x046f, B:204:0x047c, B:276:0x05d8, B:278:0x05e0, B:280:0x05e8, B:283:0x05ed, B:284:0x05f9, B:286:0x05ff, B:288:0x0607, B:291:0x0617, B:293:0x061d, B:294:0x063d, B:296:0x0643, B:298:0x0648, B:300:0x064d, B:302:0x0651, B:304:0x0657, B:306:0x065b, B:308:0x0663, B:310:0x0669, B:312:0x0673, B:315:0x0679, B:316:0x067c, B:318:0x0684, B:320:0x0696, B:322:0x069f, B:324:0x06a7, B:329:0x06b1, B:330:0x06dd, B:332:0x06e3, B:334:0x06e9, B:335:0x06f0, B:338:0x06fc, B:207:0x048b, B:209:0x0491, B:212:0x0497, B:215:0x04a2, B:217:0x04a7, B:220:0x04b5, B:222:0x04bb, B:223:0x04c3, B:224:0x04c6, B:226:0x04ce, B:228:0x04dc, B:230:0x0518, B:232:0x0522, B:235:0x052d, B:237:0x0535, B:238:0x0538, B:239:0x053b, B:241:0x0541, B:243:0x0550, B:245:0x0556, B:247:0x0562, B:249:0x056c, B:251:0x057d, B:253:0x0583, B:254:0x058e, B:255:0x0593, B:257:0x059e, B:260:0x05a3, B:262:0x05a9, B:264:0x05b1, B:266:0x05b7, B:268:0x05bd, B:272:0x05cb, B:274:0x05d2, B:275:0x05d5, B:203:0x0479, B:340:0x06fe, B:344:0x0709, B:346:0x0713, B:347:0x0718, B:349:0x0726, B:350:0x073e, B:352:0x0744, B:354:0x074c, B:356:0x0753, B:360:0x075c, B:365:0x076b, B:371:0x0778, B:373:0x077e, B:383:0x0791, B:385:0x0796, B:387:0x07a2, B:389:0x07a8, B:393:0x07b5, B:395:0x07bd, B:397:0x07c1, B:398:0x07cc, B:400:0x07d2, B:454:0x08c4, B:457:0x08cc, B:459:0x08d1, B:461:0x08d9, B:463:0x08e7, B:464:0x08ee, B:465:0x08f2, B:467:0x08f8, B:469:0x0901, B:471:0x0907, B:473:0x0912, B:480:0x0936, B:482:0x093c, B:486:0x0945, B:498:0x0967, B:494:0x0958, B:496:0x095c, B:497:0x0962, B:474:0x0919, B:477:0x0927, B:478:0x092e, B:479:0x092f, B:401:0x07db, B:403:0x07e2, B:405:0x07e6, B:433:0x086c, B:435:0x0878, B:410:0x07f3, B:412:0x07f7, B:414:0x080b, B:416:0x0819, B:418:0x0825, B:422:0x082e, B:424:0x0838, B:430:0x0843, B:436:0x087c, B:438:0x0883, B:440:0x0887, B:444:0x0890, B:446:0x08a0, B:448:0x08a8, B:450:0x08b2, B:451:0x08b7, B:452:0x08bc, B:453:0x08c1, B:386:0x079b, B:499:0x096c, B:503:0x0973, B:504:0x097b, B:508:0x0999), top: B:580:0x0006 }] */
    /* JADX WARN: Removed duplicated region for block: B:456:0x08cb  */
    /* JADX WARN: Removed duplicated region for block: B:479:0x092f A[Catch: RuntimeException -> 0x09ab, IOException -> 0x09d6, zztt -> 0x09de, zzgx -> 0x09e6, zzcc -> 0x09ee, zzrq -> 0x0a05, zziz -> 0x0a0f, TryCatch #8 {zzcc -> 0x09ee, zzgx -> 0x09e6, zziz -> 0x0a0f, zzrq -> 0x0a05, zztt -> 0x09de, IOException -> 0x09d6, RuntimeException -> 0x09ab, blocks: (B:3:0x0006, B:4:0x0011, B:7:0x0016, B:8:0x002e, B:9:0x0033, B:10:0x0038, B:14:0x003f, B:16:0x0048, B:18:0x0056, B:19:0x005e, B:20:0x0069, B:21:0x007d, B:22:0x0095, B:23:0x00b1, B:25:0x00c0, B:26:0x00c4, B:27:0x00d5, B:29:0x00e4, B:30:0x0100, B:31:0x0113, B:32:0x011c, B:34:0x012e, B:35:0x013a, B:36:0x014a, B:38:0x0156, B:41:0x0161, B:42:0x0168, B:43:0x0175, B:47:0x017c, B:49:0x0184, B:51:0x0188, B:53:0x018e, B:55:0x0196, B:57:0x019e, B:58:0x01a1, B:60:0x01a6, B:67:0x01b3, B:68:0x01b4, B:72:0x01bb, B:74:0x01c9, B:75:0x01cc, B:76:0x01d1, B:78:0x01e1, B:79:0x01e4, B:80:0x01e9, B:81:0x01ee, B:83:0x01fa, B:84:0x0206, B:86:0x0212, B:88:0x023e, B:89:0x025e, B:90:0x0263, B:91:0x0267, B:93:0x026c, B:94:0x027d, B:96:0x0289, B:97:0x028c, B:104:0x0297, B:105:0x0298, B:106:0x029d, B:107:0x02a5, B:108:0x02b7, B:110:0x02de, B:176:0x03f5, B:160:0x03c2, B:159:0x03be, B:185:0x0406, B:186:0x0413, B:111:0x0300, B:115:0x0313, B:117:0x0323, B:119:0x033a, B:121:0x0344, B:187:0x0414, B:189:0x0428, B:192:0x0432, B:194:0x0441, B:196:0x044d, B:198:0x0462, B:199:0x0467, B:200:0x046b, B:202:0x046f, B:204:0x047c, B:276:0x05d8, B:278:0x05e0, B:280:0x05e8, B:283:0x05ed, B:284:0x05f9, B:286:0x05ff, B:288:0x0607, B:291:0x0617, B:293:0x061d, B:294:0x063d, B:296:0x0643, B:298:0x0648, B:300:0x064d, B:302:0x0651, B:304:0x0657, B:306:0x065b, B:308:0x0663, B:310:0x0669, B:312:0x0673, B:315:0x0679, B:316:0x067c, B:318:0x0684, B:320:0x0696, B:322:0x069f, B:324:0x06a7, B:329:0x06b1, B:330:0x06dd, B:332:0x06e3, B:334:0x06e9, B:335:0x06f0, B:338:0x06fc, B:207:0x048b, B:209:0x0491, B:212:0x0497, B:215:0x04a2, B:217:0x04a7, B:220:0x04b5, B:222:0x04bb, B:223:0x04c3, B:224:0x04c6, B:226:0x04ce, B:228:0x04dc, B:230:0x0518, B:232:0x0522, B:235:0x052d, B:237:0x0535, B:238:0x0538, B:239:0x053b, B:241:0x0541, B:243:0x0550, B:245:0x0556, B:247:0x0562, B:249:0x056c, B:251:0x057d, B:253:0x0583, B:254:0x058e, B:255:0x0593, B:257:0x059e, B:260:0x05a3, B:262:0x05a9, B:264:0x05b1, B:266:0x05b7, B:268:0x05bd, B:272:0x05cb, B:274:0x05d2, B:275:0x05d5, B:203:0x0479, B:340:0x06fe, B:344:0x0709, B:346:0x0713, B:347:0x0718, B:349:0x0726, B:350:0x073e, B:352:0x0744, B:354:0x074c, B:356:0x0753, B:360:0x075c, B:365:0x076b, B:371:0x0778, B:373:0x077e, B:383:0x0791, B:385:0x0796, B:387:0x07a2, B:389:0x07a8, B:393:0x07b5, B:395:0x07bd, B:397:0x07c1, B:398:0x07cc, B:400:0x07d2, B:454:0x08c4, B:457:0x08cc, B:459:0x08d1, B:461:0x08d9, B:463:0x08e7, B:464:0x08ee, B:465:0x08f2, B:467:0x08f8, B:469:0x0901, B:471:0x0907, B:473:0x0912, B:480:0x0936, B:482:0x093c, B:486:0x0945, B:498:0x0967, B:494:0x0958, B:496:0x095c, B:497:0x0962, B:474:0x0919, B:477:0x0927, B:478:0x092e, B:479:0x092f, B:401:0x07db, B:403:0x07e2, B:405:0x07e6, B:433:0x086c, B:435:0x0878, B:410:0x07f3, B:412:0x07f7, B:414:0x080b, B:416:0x0819, B:418:0x0825, B:422:0x082e, B:424:0x0838, B:430:0x0843, B:436:0x087c, B:438:0x0883, B:440:0x0887, B:444:0x0890, B:446:0x08a0, B:448:0x08a8, B:450:0x08b2, B:451:0x08b7, B:452:0x08bc, B:453:0x08c1, B:386:0x079b, B:499:0x096c, B:503:0x0973, B:504:0x097b, B:508:0x0999), top: B:580:0x0006 }] */
    /* JADX WARN: Type inference failed for: r2v35, types: [com.google.android.gms.internal.ads.zzhy, com.google.android.gms.internal.ads.zzyw] */
    /* JADX WARN: Type inference fix 'apply assigned field type' failed
    java.lang.UnsupportedOperationException: ArgType.getObject(), call class: class jadx.core.dex.instructions.args.ArgType$UnknownArg
    	at jadx.core.dex.instructions.args.ArgType.getObject(ArgType.java:593)
    	at jadx.core.dex.attributes.nodes.ClassTypeVarsAttr.getTypeVarsMapFor(ClassTypeVarsAttr.java:35)
    	at jadx.core.dex.nodes.utils.TypeUtils.replaceClassGenerics(TypeUtils.java:177)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.insertExplicitUseCast(FixTypesVisitor.java:397)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.tryFieldTypeWithNewCasts(FixTypesVisitor.java:359)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.applyFieldType(FixTypesVisitor.java:309)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.visit(FixTypesVisitor.java:94)
     */
    @Override // android.os.Handler.Callback
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final boolean handleMessage(android.os.Message r36) throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 2802
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzkz.handleMessage(android.os.Message):boolean");
    }

    @Override // com.google.android.gms.internal.ads.zziw
    public final void zza(zzcg zzcgVar) {
        this.zzh.zzc(16, zzcgVar).zza();
    }

    public final Looper zzb() {
        return this.zzj;
    }

    final /* synthetic */ Boolean zze() {
        return Boolean.valueOf(this.zzw);
    }

    @Override // com.google.android.gms.internal.ads.zzwi
    public final /* bridge */ /* synthetic */ void zzg(zzwj zzwjVar) {
        this.zzh.zzc(9, (zzup) zzwjVar).zza();
    }

    @Override // com.google.android.gms.internal.ads.zzlw
    public final void zzh() {
        this.zzh.zzi(22);
    }

    @Override // com.google.android.gms.internal.ads.zzuo
    public final void zzi(zzup zzupVar) {
        this.zzh.zzc(8, zzupVar).zza();
    }

    @Override // com.google.android.gms.internal.ads.zzyn
    public final void zzj() {
        this.zzh.zzi(10);
    }

    public final void zzk() {
        this.zzh.zzb(0).zza();
    }

    public final void zzl(zzcx zzcxVar, int i, long j) {
        this.zzh.zzc(3, new zzky(zzcxVar, i, j)).zza();
    }

    @Override // com.google.android.gms.internal.ads.zzlz
    public final synchronized void zzm(zzmb zzmbVar) {
        if (!this.zzw && this.zzj.getThread().isAlive()) {
            this.zzh.zzc(14, zzmbVar).zza();
            return;
        }
        zzff.zzf("ExoPlayerImplInternal", "Ignoring messages sent after release.");
        zzmbVar.zzh(false);
    }

    public final void zzn(boolean z, int i) {
        this.zzh.zzd(1, z ? 1 : 0, i).zza();
    }

    public final void zzo() {
        this.zzh.zzb(6).zza();
    }

    public final synchronized boolean zzp() {
        if (!this.zzw && this.zzj.getThread().isAlive()) {
            this.zzh.zzi(7);
            zzad(new zzkp(this), this.zzs);
            return this.zzw;
        }
        return true;
    }

    public final void zzq(List list, int i, long j, zzwk zzwkVar) {
        this.zzh.zzc(17, new zzku(list, zzwkVar, i, j, null)).zza();
    }
}
