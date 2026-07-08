package com.google.android.gms.internal.wearable;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzcm extends zzcq {
    private static final Class zza = Collections.unmodifiableList(Collections.emptyList()).getClass();

    private zzcm() {
        super(null);
    }

    /* synthetic */ zzcm(zzcl zzclVar) {
        super(null);
    }

    @Override // com.google.android.gms.internal.wearable.zzcq
    final void zza(Object obj, long j) {
        Object objUnmodifiableList;
        List list = (List) zzeo.zzf(obj, j);
        if (list instanceof zzck) {
            objUnmodifiableList = ((zzck) list).zze();
        } else {
            if (zza.isAssignableFrom(list.getClass())) {
                return;
            }
            if ((list instanceof zzdj) && (list instanceof zzcc)) {
                zzcc zzccVar = (zzcc) list;
                if (zzccVar.zzc()) {
                    zzccVar.zzb();
                    return;
                }
                return;
            }
            objUnmodifiableList = Collections.unmodifiableList(list);
        }
        zzeo.zzs(obj, j, objUnmodifiableList);
    }

    @Override // com.google.android.gms.internal.wearable.zzcq
    final void zzb(Object obj, Object obj2, long j) {
        List list;
        List list2;
        List list3 = (List) zzeo.zzf(obj2, j);
        int size = list3.size();
        List list4 = (List) zzeo.zzf(obj, j);
        if (list4.isEmpty()) {
            List zzcjVar = list4 instanceof zzck ? new zzcj(size) : ((list4 instanceof zzdj) && (list4 instanceof zzcc)) ? ((zzcc) list4).zzd(size) : new ArrayList(size);
            zzeo.zzs(obj, j, zzcjVar);
            list2 = zzcjVar;
        } else {
            if (zza.isAssignableFrom(list4.getClass())) {
                ArrayList arrayList = new ArrayList(list4.size() + size);
                arrayList.addAll(list4);
                zzeo.zzs(obj, j, arrayList);
                list = arrayList;
            } else if (list4 instanceof zzej) {
                zzcj zzcjVar2 = new zzcj(list4.size() + size);
                zzcjVar2.addAll(zzcjVar2.size(), (zzej) list4);
                zzeo.zzs(obj, j, zzcjVar2);
                list = zzcjVar2;
            } else {
                boolean z = list4 instanceof zzdj;
                list2 = list4;
                if (z) {
                    boolean z2 = list4 instanceof zzcc;
                    list2 = list4;
                    if (z2) {
                        zzcc zzccVar = (zzcc) list4;
                        list2 = list4;
                        if (!zzccVar.zzc()) {
                            zzcc zzccVarZzd = zzccVar.zzd(list4.size() + size);
                            zzeo.zzs(obj, j, zzccVarZzd);
                            list2 = zzccVarZzd;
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
        zzeo.zzs(obj, j, list3);
    }
}
