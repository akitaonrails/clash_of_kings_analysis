package com.google.android.gms.internal.cast;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzre extends zzri {
    private static final Class zza = Collections.unmodifiableList(Collections.emptyList()).getClass();

    private zzre() {
        super(null);
    }

    /* synthetic */ zzre(zzrd zzrdVar) {
        super(null);
    }

    @Override // com.google.android.gms.internal.cast.zzri
    final void zza(Object obj, long j) {
        Object objUnmodifiableList;
        List list = (List) zztg.zzf(obj, j);
        if (list instanceof zzrc) {
            objUnmodifiableList = ((zzrc) list).zzd();
        } else {
            if (zza.isAssignableFrom(list.getClass())) {
                return;
            }
            if ((list instanceof zzsb) && (list instanceof zzqu)) {
                zzqu zzquVar = (zzqu) list;
                if (zzquVar.zzc()) {
                    zzquVar.zzb();
                    return;
                }
                return;
            }
            objUnmodifiableList = Collections.unmodifiableList(list);
        }
        zztg.zzs(obj, j, objUnmodifiableList);
    }

    @Override // com.google.android.gms.internal.cast.zzri
    final void zzb(Object obj, Object obj2, long j) {
        List list;
        List list2;
        List list3 = (List) zztg.zzf(obj2, j);
        int size = list3.size();
        List list4 = (List) zztg.zzf(obj, j);
        if (list4.isEmpty()) {
            List zzrbVar = list4 instanceof zzrc ? new zzrb(size) : ((list4 instanceof zzsb) && (list4 instanceof zzqu)) ? ((zzqu) list4).zzg(size) : new ArrayList(size);
            zztg.zzs(obj, j, zzrbVar);
            list2 = zzrbVar;
        } else {
            if (zza.isAssignableFrom(list4.getClass())) {
                ArrayList arrayList = new ArrayList(list4.size() + size);
                arrayList.addAll(list4);
                zztg.zzs(obj, j, arrayList);
                list = arrayList;
            } else if (list4 instanceof zztb) {
                zzrb zzrbVar2 = new zzrb(list4.size() + size);
                zzrbVar2.addAll(zzrbVar2.size(), (zztb) list4);
                zztg.zzs(obj, j, zzrbVar2);
                list = zzrbVar2;
            } else {
                boolean z = list4 instanceof zzsb;
                list2 = list4;
                if (z) {
                    boolean z2 = list4 instanceof zzqu;
                    list2 = list4;
                    if (z2) {
                        zzqu zzquVar = (zzqu) list4;
                        list2 = list4;
                        if (!zzquVar.zzc()) {
                            zzqu zzquVarZzg = zzquVar.zzg(list4.size() + size);
                            zztg.zzs(obj, j, zzquVarZzg);
                            list2 = zzquVarZzg;
                        }
                    }
                }
            }
            list2 = list;
        }
        int size2 = list2.size();
        int size3 = list3.size();
        if (size2 > 0 && size3 > 0) {
            list2.addAll(list3);
        }
        if (size2 > 0) {
            list3 = list2;
        }
        zztg.zzs(obj, j, list3);
    }
}
