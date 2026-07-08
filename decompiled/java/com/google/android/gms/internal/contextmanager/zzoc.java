package com.google.android.gms.internal.contextmanager;

import java.util.Iterator;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzoc extends zzoj {
    zzoc(int i) {
        super(i, null);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzoj
    public final void zza() {
        if (!zzj()) {
            for (int i = 0; i < zzb(); i++) {
                ((zzlt) zzg(i).getKey()).zzg();
            }
            Iterator it = zzc().iterator();
            while (it.hasNext()) {
                ((zzlt) ((Map.Entry) it.next()).getKey()).zzg();
            }
        }
        super.zza();
    }
}
