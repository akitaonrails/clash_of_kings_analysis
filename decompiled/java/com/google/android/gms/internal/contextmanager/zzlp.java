package com.google.android.gms.internal.contextmanager;

import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzlp {
    static final zzlp zza = new zzlp(true);
    private static volatile boolean zzb = false;
    private static volatile zzlp zzc;
    private static volatile zzlp zzd;
    private final Map<zzlo, zzmd<?, ?>> zze;

    zzlp() {
        this.zze = new HashMap();
    }

    public static zzlp zza() {
        zzlp zzlpVar = zzc;
        if (zzlpVar == null) {
            synchronized (zzlp.class) {
                zzlpVar = zzc;
                if (zzlpVar == null) {
                    zzlpVar = zza;
                    zzc = zzlpVar;
                }
            }
        }
        return zzlpVar;
    }

    public final <ContainingType extends zznn> zzmd<ContainingType, ?> zzc(ContainingType containingtype, int i) {
        return (zzmd) this.zze.get(new zzlo(containingtype, i));
    }

    zzlp(boolean z) {
        this.zze = Collections.emptyMap();
    }

    public static zzlp zzb() {
        zzlp zzlpVar = zzd;
        if (zzlpVar != null) {
            return zzlpVar;
        }
        synchronized (zzlp.class) {
            zzlp zzlpVar2 = zzd;
            if (zzlpVar2 != null) {
                return zzlpVar2;
            }
            zzlp zzlpVarZzb = zzlx.zzb(zzlp.class);
            zzd = zzlpVarZzb;
            return zzlpVarZzb;
        }
    }
}
