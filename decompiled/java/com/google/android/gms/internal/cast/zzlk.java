package com.google.android.gms.internal.cast;

import java.util.Iterator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzlk extends zzqm implements zzrv {
    private static final zzqs zzb = new zzli();
    private static final zzlk zzd;
    private int zze;
    private zzlq zzf;
    private zznl zzg;
    private zzqu zzh = zzA();
    private zzqr zzi = zzy();

    static {
        zzlk zzlkVar = new zzlk();
        zzd = zzlkVar;
        zzqm.zzH(zzlk.class, zzlkVar);
    }

    private zzlk() {
    }

    public static zzlj zza() {
        return (zzlj) zzd.zzv();
    }

    static /* synthetic */ void zzd(zzlk zzlkVar, zzlq zzlqVar) {
        zzlqVar.getClass();
        zzlkVar.zzf = zzlqVar;
        zzlkVar.zze |= 1;
    }

    static /* synthetic */ void zze(zzlk zzlkVar, Iterable iterable) {
        zzqr zzqrVar = zzlkVar.zzi;
        if (!zzqrVar.zzc()) {
            int size = zzqrVar.size();
            zzlkVar.zzi = zzqrVar.zzg(size == 0 ? 10 : size + size);
        }
        Iterator it = iterable.iterator();
        while (it.hasNext()) {
            zzlkVar.zzi.zzh(((zzkx) it.next()).zza());
        }
    }

    @Override // com.google.android.gms.internal.cast.zzqm
    protected final Object zzb(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzE(zzd, "\u0001\u0004\u0000\u0001\u0001\u0004\u0004\u0000\u0002\u0000\u0001ဉ\u0000\u0002ဉ\u0001\u0003\u001b\u0004\u001e", new Object[]{"zze", "zzf", "zzg", "zzh", zznh.class, "zzi", zzkx.zzc()});
        }
        if (i2 == 3) {
            return new zzlk();
        }
        zzle zzleVar = null;
        if (i2 == 4) {
            return new zzlj(zzleVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzd;
    }
}
