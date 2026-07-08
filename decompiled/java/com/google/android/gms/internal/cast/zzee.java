package com.google.android.gms.internal.cast;

import java.io.Serializable;
import javax.annotation.CheckForNull;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzee implements Serializable {
    zzee() {
    }

    public static zzee zzb(@CheckForNull Object obj) {
        return obj == null ? zzea.zza : new zzeg(obj);
    }

    @CheckForNull
    public abstract Object zza();
}
