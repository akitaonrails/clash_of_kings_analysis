package com.google.android.gms.internal.contextmanager;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzmz extends zznb {
    private static final Class<?> zza = Collections.unmodifiableList(Collections.emptyList()).getClass();

    private zzmz() {
        super(null);
    }

    /* synthetic */ zzmz(zzmy zzmyVar) {
        super(null);
    }

    @Override // com.google.android.gms.internal.contextmanager.zznb
    final void zza(Object obj, long j) {
        Object objUnmodifiableList;
        List list = (List) zzox.zzf(obj, j);
        if (list instanceof zzmx) {
            objUnmodifiableList = ((zzmx) list).zze();
        } else {
            if (zza.isAssignableFrom(list.getClass())) {
                return;
            }
            if ((list instanceof zznv) && (list instanceof zzmm)) {
                zzmm zzmmVar = (zzmm) list;
                if (zzmmVar.zzc()) {
                    zzmmVar.zzb();
                    return;
                }
                return;
            }
            objUnmodifiableList = Collections.unmodifiableList(list);
        }
        zzox.zzs(obj, j, objUnmodifiableList);
    }

    @Override // com.google.android.gms.internal.contextmanager.zznb
    final <E> void zzb(Object obj, Object obj2, long j) {
        List list;
        List list2;
        List list3 = (List) zzox.zzf(obj2, j);
        int size = list3.size();
        List list4 = (List) zzox.zzf(obj, j);
        if (list4.isEmpty()) {
            List zzmwVar = list4 instanceof zzmx ? new zzmw(size) : ((list4 instanceof zznv) && (list4 instanceof zzmm)) ? ((zzmm) list4).zzd(size) : new ArrayList(size);
            zzox.zzs(obj, j, zzmwVar);
            list2 = zzmwVar;
        } else {
            if (zza.isAssignableFrom(list4.getClass())) {
                ArrayList arrayList = new ArrayList(list4.size() + size);
                arrayList.addAll(list4);
                zzox.zzs(obj, j, arrayList);
                list = arrayList;
            } else if (list4 instanceof zzos) {
                zzmw zzmwVar2 = new zzmw(list4.size() + size);
                zzmwVar2.addAll(zzmwVar2.size(), (zzos) list4);
                zzox.zzs(obj, j, zzmwVar2);
                list = zzmwVar2;
            } else {
                boolean z = list4 instanceof zznv;
                list2 = list4;
                if (z) {
                    boolean z2 = list4 instanceof zzmm;
                    list2 = list4;
                    if (z2) {
                        zzmm zzmmVar = (zzmm) list4;
                        list2 = list4;
                        if (!zzmmVar.zzc()) {
                            zzmm<E> zzmmVarZzd = zzmmVar.zzd(list4.size() + size);
                            zzox.zzs(obj, j, zzmmVarZzd);
                            list2 = zzmmVarZzd;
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
        zzox.zzs(obj, j, list3);
    }
}
