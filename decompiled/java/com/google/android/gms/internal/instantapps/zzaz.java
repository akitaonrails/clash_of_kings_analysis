package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzaz extends zzcu<zzaz, zzay> implements zzdy {
    private static final zzaz zzb;
    private zzcz<zzbb> zze = zzn();

    static {
        zzaz zzazVar = new zzaz();
        zzb = zzazVar;
        zzcu.zzs(zzaz.class, zzazVar);
    }

    private zzaz() {
    }

    public static zzay zzb() {
        return zzb.zzk();
    }

    static /* synthetic */ void zzd(zzaz zzazVar, zzbb zzbbVar) {
        zzbbVar.getClass();
        zzazVar.zzu();
        zzazVar.zze.add(zzbbVar);
    }

    static /* synthetic */ void zze(zzaz zzazVar, int i, zzbb zzbbVar) {
        zzbbVar.getClass();
        zzazVar.zzu();
        zzazVar.zze.add(i, zzbbVar);
    }

    private final void zzu() {
        zzcz<zzbb> zzczVar = this.zze;
        if (zzczVar.zzc()) {
            return;
        }
        int size = zzczVar.size();
        this.zze = zzczVar.zzd(size == 0 ? 10 : size + size);
    }

    public final int zza() {
        return this.zze.size();
    }

    @Override // com.google.android.gms.internal.instantapps.zzcu
    protected final Object zzf(int i, Object obj, Object obj2) {
        int i2 = i - 1;
        if (i2 == 0) {
            return (byte) 1;
        }
        if (i2 == 2) {
            return zzr(zzb, "\u0001\u0001\u0000\u0000\u0001\u0001\u0001\u0000\u0001\u0000\u0001\u001b", new Object[]{"zze", zzbb.class});
        }
        if (i2 == 3) {
            return new zzaz();
        }
        zzax zzaxVar = null;
        if (i2 == 4) {
            return new zzay(zzaxVar);
        }
        if (i2 != 5) {
            return null;
        }
        return zzb;
    }
}
