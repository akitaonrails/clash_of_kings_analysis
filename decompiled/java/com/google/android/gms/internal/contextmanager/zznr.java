package com.google.android.gms.internal.contextmanager;

import java.io.IOException;
import java.util.Iterator;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zznr<T> implements zznz<T> {
    private final zznn zza;
    private final zzon<?, ?> zzb;
    private final boolean zzc;
    private final zzlq<?> zzd;

    private zznr(zzon<?, ?> zzonVar, zzlq<?> zzlqVar, zznn zznnVar) {
        this.zzb = zzonVar;
        this.zzc = zzlqVar.zzf(zznnVar);
        this.zzd = zzlqVar;
        this.zza = zznnVar;
    }

    static <T> zznr<T> zzc(zzon<?, ?> zzonVar, zzlq<?> zzlqVar, zznn zznnVar) {
        return new zznr<>(zzonVar, zzlqVar, zznnVar);
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final int zza(T t) {
        zzon<?, ?> zzonVar = this.zzb;
        int iZzb = zzonVar.zzb(zzonVar.zzc(t));
        return this.zzc ? iZzb + this.zzd.zzb(t).zzb() : iZzb;
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final int zzb(T t) {
        int iHashCode = this.zzb.zzc(t).hashCode();
        return this.zzc ? (iHashCode * 53) + this.zzd.zzb(t).zza.hashCode() : iHashCode;
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final T zze() {
        return (T) this.zza.zzJ().zzt();
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final void zzf(T t) {
        this.zzb.zzg(t);
        this.zzd.zze(t);
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final void zzg(T t, T t2) {
        zzob.zzF(this.zzb, t, t2);
        if (this.zzc) {
            zzob.zzE(this.zzd, t, t2);
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:32:0x00ba  */
    /* JADX WARN: Removed duplicated region for block: B:57:0x00bf A[EDGE_INSN: B:57:0x00bf->B:33:0x00bf BREAK  A[LOOP:1: B:18:0x0067->B:60:0x0067], SYNTHETIC] */
    @Override // com.google.android.gms.internal.contextmanager.zznz
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final void zzh(T r11, byte[] r12, int r13, int r14, com.google.android.gms.internal.contextmanager.zzkq r15) throws java.io.IOException {
        /*
            Method dump skipped, instruction units count: 210
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.contextmanager.zznr.zzh(java.lang.Object, byte[], int, int, com.google.android.gms.internal.contextmanager.zzkq):void");
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final boolean zzi(T t, T t2) {
        if (!this.zzb.zzc(t).equals(this.zzb.zzc(t2))) {
            return false;
        }
        if (this.zzc) {
            return this.zzd.zzb(t).equals(this.zzd.zzb(t2));
        }
        return true;
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final boolean zzj(T t) {
        return this.zzd.zzb(t).zzk();
    }

    @Override // com.google.android.gms.internal.contextmanager.zznz
    public final void zzm(T t, zzll zzllVar) throws IOException {
        Iterator itZzf = this.zzd.zzb(t).zzf();
        while (itZzf.hasNext()) {
            Map.Entry entry = (Map.Entry) itZzf.next();
            zzlt zzltVar = (zzlt) entry.getKey();
            if (zzltVar.zze() != zzpe.MESSAGE) {
                throw new IllegalStateException("Found invalid MessageSet item.");
            }
            zzltVar.zzg();
            zzltVar.zzf();
            if (entry instanceof zzms) {
                zzltVar.zza();
                zzllVar.zzw(106879161, ((zzms) entry).zza().zzb());
            } else {
                zzltVar.zza();
                zzllVar.zzw(106879161, entry.getValue());
            }
        }
        zzon<?, ?> zzonVar = this.zzb;
        zzonVar.zzi(zzonVar.zzc(t), zzllVar);
    }
}
