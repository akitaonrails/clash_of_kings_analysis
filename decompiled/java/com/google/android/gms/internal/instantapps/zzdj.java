package com.google.android.gms.internal.instantapps;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdj extends zzdl {
    private static final Class<?> zza = Collections.unmodifiableList(Collections.emptyList()).getClass();

    private zzdj() {
        super(null);
    }

    /* synthetic */ zzdj(zzdi zzdiVar) {
        super(null);
    }

    @Override // com.google.android.gms.internal.instantapps.zzdl
    final void zza(Object obj, long j) {
        Object objUnmodifiableList;
        List list = (List) zzfg.zzf(obj, j);
        if (list instanceof zzdh) {
            objUnmodifiableList = ((zzdh) list).zze();
        } else {
            if (zza.isAssignableFrom(list.getClass())) {
                return;
            }
            if ((list instanceof zzee) && (list instanceof zzcz)) {
                zzcz zzczVar = (zzcz) list;
                if (zzczVar.zzc()) {
                    zzczVar.zzb();
                    return;
                }
                return;
            }
            objUnmodifiableList = Collections.unmodifiableList(list);
        }
        zzfg.zzs(obj, j, objUnmodifiableList);
    }

    @Override // com.google.android.gms.internal.instantapps.zzdl
    final <E> void zzb(Object obj, Object obj2, long j) {
        List list;
        List list2;
        List list3 = (List) zzfg.zzf(obj2, j);
        int size = list3.size();
        List list4 = (List) zzfg.zzf(obj, j);
        if (list4.isEmpty()) {
            List zzdgVar = list4 instanceof zzdh ? new zzdg(size) : ((list4 instanceof zzee) && (list4 instanceof zzcz)) ? ((zzcz) list4).zzd(size) : new ArrayList(size);
            zzfg.zzs(obj, j, zzdgVar);
            list2 = zzdgVar;
        } else {
            if (zza.isAssignableFrom(list4.getClass())) {
                ArrayList arrayList = new ArrayList(list4.size() + size);
                arrayList.addAll(list4);
                zzfg.zzs(obj, j, arrayList);
                list = arrayList;
            } else if (list4 instanceof zzfb) {
                zzdg zzdgVar2 = new zzdg(list4.size() + size);
                zzdgVar2.addAll(zzdgVar2.size(), (zzfb) list4);
                zzfg.zzs(obj, j, zzdgVar2);
                list = zzdgVar2;
            } else {
                boolean z = list4 instanceof zzee;
                list2 = list4;
                if (z) {
                    boolean z2 = list4 instanceof zzcz;
                    list2 = list4;
                    if (z2) {
                        zzcz zzczVar = (zzcz) list4;
                        list2 = list4;
                        if (!zzczVar.zzc()) {
                            zzcz<E> zzczVarZzd = zzczVar.zzd(list4.size() + size);
                            zzfg.zzs(obj, j, zzczVarZzd);
                            list2 = zzczVarZzd;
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
        zzfg.zzs(obj, j, list3);
    }
}
