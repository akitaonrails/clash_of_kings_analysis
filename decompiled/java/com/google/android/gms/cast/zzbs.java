package com.google.android.gms.cast;

import com.google.android.gms.cast.Cast;
import com.google.android.gms.common.api.Status;
import java.util.Iterator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes3.dex */
final class zzbs extends com.google.android.gms.cast.internal.zzai {
    final /* synthetic */ zzbt zza;

    zzbs(zzbt zzbtVar) {
        this.zza = zzbtVar;
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzb(ApplicationMetadata applicationMetadata, String str, String str2, boolean z) {
        this.zza.zzp = applicationMetadata;
        this.zza.zzq = str;
        zzbt.zzD(this.zza, new com.google.android.gms.cast.internal.zzq(new Status(0), applicationMetadata, str, str2, z));
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzc(int i) {
        this.zza.zzU(i);
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzd(final int i) {
        zzbt.zzF(this.zza, i);
        zzbt zzbtVar = this.zza;
        if (zzbtVar.zzx != null) {
            zzbt.zzo(zzbtVar).post(new Runnable() { // from class: com.google.android.gms.cast.zzbm
                @Override // java.lang.Runnable
                public final void run() {
                    zzbs zzbsVar = this.zza;
                    zzbsVar.zza.zzx.onApplicationDisconnected(i);
                }
            });
        }
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zze(int i) {
        zzbt.zzF(this.zza, i);
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzf(final com.google.android.gms.cast.internal.zza zzaVar) {
        zzbt.zzo(this.zza).post(new Runnable() { // from class: com.google.android.gms.cast.zzbl
            @Override // java.lang.Runnable
            public final void run() {
                zzbs zzbsVar = this.zza;
                zzbt.zzz(zzbsVar.zza, zzaVar);
            }
        });
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzg(int i) {
        zzbt.zzF(this.zza, i);
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzh(String str, byte[] bArr) {
        zzbt.zzg.d("IGNORING: Receive (type=binary, ns=%s) <%d bytes>", str, Integer.valueOf(bArr.length));
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzi(final int i) {
        zzbt.zzo(this.zza).post(new Runnable() { // from class: com.google.android.gms.cast.zzbr
            @Override // java.lang.Runnable
            public final void run() {
                zzbs zzbsVar = this.zza;
                int i2 = i;
                if (i2 != 0) {
                    zzbsVar.zza.zzz = 1;
                    synchronized (zzbsVar.zza.zzy) {
                        Iterator it = zzbsVar.zza.zzy.iterator();
                        while (it.hasNext()) {
                            ((zzq) it.next()).zzb(i2);
                        }
                    }
                    zzbsVar.zza.zzS();
                    return;
                }
                zzbsVar.zza.zzz = 2;
                zzbsVar.zza.zzk = true;
                zzbsVar.zza.zzl = true;
                synchronized (zzbsVar.zza.zzy) {
                    Iterator it2 = zzbsVar.zza.zzy.iterator();
                    while (it2.hasNext()) {
                        ((zzq) it2.next()).zza();
                    }
                }
            }
        });
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzj(final com.google.android.gms.cast.internal.zzab zzabVar) {
        zzbt.zzo(this.zza).post(new Runnable() { // from class: com.google.android.gms.cast.zzbn
            @Override // java.lang.Runnable
            public final void run() {
                zzbs zzbsVar = this.zza;
                zzbt.zzA(zzbsVar.zza, zzabVar);
            }
        });
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzk(final int i) {
        zzbt.zzo(this.zza).post(new Runnable() { // from class: com.google.android.gms.cast.zzbo
            @Override // java.lang.Runnable
            public final void run() {
                zzbs zzbsVar = this.zza;
                int i2 = i;
                zzbt.zzy(zzbsVar.zza);
                zzbsVar.zza.zzz = 1;
                synchronized (zzbsVar.zza.zzy) {
                    Iterator it = zzbsVar.zza.zzy.iterator();
                    while (it.hasNext()) {
                        ((zzq) it.next()).zzd(i2);
                    }
                }
                zzbsVar.zza.zzS();
                zzbt zzbtVar = zzbsVar.zza;
                zzbtVar.zzQ(zzbtVar.zza);
            }
        });
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzl(String str, long j) {
        zzbt.zzE(this.zza, j, 0);
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzm(String str, long j, int i) {
        zzbt.zzE(this.zza, j, i);
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzn(String str, double d, boolean z) {
        zzbt.zzg.d("Deprecated callback: \"onStatusReceived\"", new Object[0]);
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzo(final int i) {
        zzbt.zzo(this.zza).post(new Runnable() { // from class: com.google.android.gms.cast.zzbp
            @Override // java.lang.Runnable
            public final void run() {
                zzbs zzbsVar = this.zza;
                int i2 = i;
                zzbsVar.zza.zzz = 3;
                synchronized (zzbsVar.zza.zzy) {
                    Iterator it = zzbsVar.zza.zzy.iterator();
                    while (it.hasNext()) {
                        ((zzq) it.next()).zzc(i2);
                    }
                }
            }
        });
    }

    @Override // com.google.android.gms.cast.internal.zzaj
    public final void zzp(final String str, final String str2) {
        zzbt.zzg.d("Receive (type=text, ns=%s) %s", str, str2);
        zzbt.zzo(this.zza).post(new Runnable() { // from class: com.google.android.gms.cast.zzbq
            @Override // java.lang.Runnable
            public final void run() {
                Cast.MessageReceivedCallback messageReceivedCallback;
                zzbs zzbsVar = this.zza;
                String str3 = str;
                String str4 = str2;
                synchronized (zzbsVar.zza.zze) {
                    messageReceivedCallback = (Cast.MessageReceivedCallback) zzbsVar.zza.zze.get(str3);
                }
                if (messageReceivedCallback != null) {
                    messageReceivedCallback.onMessageReceived(zzbsVar.zza.zzw, str3, str4);
                } else {
                    zzbt.zzg.d("Discarded message for unknown namespace '%s'", str3);
                }
            }
        });
    }
}
