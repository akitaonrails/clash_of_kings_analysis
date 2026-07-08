package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzep extends zzei {
    private final zzer zza;

    zzep(zzer zzerVar, int i) {
        super(zzerVar.size(), i);
        this.zza = zzerVar;
    }

    @Override // com.google.android.gms.internal.cast.zzei
    protected final Object zza(int i) {
        return this.zza.get(i);
    }
}
