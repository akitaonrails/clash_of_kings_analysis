package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.internal.contextmanager.zznn;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzmd<ContainingType extends zznn, Type> extends zzln<ContainingType, Type> {
    final ContainingType zza;
    final Type zzb;
    final zznn zzc;
    final zzmc zzd;

    zzmd(ContainingType containingtype, Type type, zznn zznnVar, zzmc zzmcVar, Class cls) {
        if (containingtype == null) {
            throw new IllegalArgumentException("Null containingTypeDefaultInstance");
        }
        if (zzmcVar.zzb == zzpd.MESSAGE && zznnVar == null) {
            throw new IllegalArgumentException("Null messageDefaultInstance");
        }
        this.zza = containingtype;
        this.zzb = type;
        this.zzc = zznnVar;
        this.zzd = zzmcVar;
    }
}
