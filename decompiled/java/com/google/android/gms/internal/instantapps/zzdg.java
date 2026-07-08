package com.google.android.gms.internal.instantapps;

import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.List;
import java.util.RandomAccess;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdg extends zzbh<String> implements RandomAccess, zzdh {
    public static final zzdh zza;
    private static final zzdg zzb;
    private final List<Object> zzc;

    static {
        zzdg zzdgVar = new zzdg(10);
        zzb = zzdgVar;
        zzdgVar.zzb();
        zza = zzdgVar;
    }

    public zzdg() {
        this(10);
    }

    private static String zzi(Object obj) {
        return obj instanceof String ? (String) obj : obj instanceof zzbw ? ((zzbw) obj).zzn(zzda.zza) : zzda.zzh((byte[]) obj);
    }

    @Override // com.google.android.gms.internal.instantapps.zzbh, java.util.AbstractList, java.util.List
    public final /* bridge */ /* synthetic */ void add(int i, Object obj) {
        zza();
        this.zzc.add(i, (String) obj);
        this.modCount++;
    }

    @Override // com.google.android.gms.internal.instantapps.zzbh, java.util.AbstractList, java.util.List
    public final boolean addAll(int i, Collection<? extends String> collection) {
        zza();
        if (collection instanceof zzdh) {
            collection = ((zzdh) collection).zzh();
        }
        boolean zAddAll = this.zzc.addAll(i, collection);
        this.modCount++;
        return zAddAll;
    }

    @Override // com.google.android.gms.internal.instantapps.zzbh, java.util.AbstractList, java.util.AbstractCollection, java.util.Collection, java.util.List
    public final void clear() {
        zza();
        this.zzc.clear();
        this.modCount++;
    }

    @Override // com.google.android.gms.internal.instantapps.zzbh, java.util.AbstractList, java.util.List
    public final /* bridge */ /* synthetic */ Object remove(int i) {
        zza();
        Object objRemove = this.zzc.remove(i);
        this.modCount++;
        return zzi(objRemove);
    }

    @Override // com.google.android.gms.internal.instantapps.zzbh, java.util.AbstractList, java.util.List
    public final /* bridge */ /* synthetic */ Object set(int i, Object obj) {
        zza();
        return zzi(this.zzc.set(i, (String) obj));
    }

    @Override // java.util.AbstractCollection, java.util.Collection, java.util.List
    public final int size() {
        return this.zzc.size();
    }

    @Override // com.google.android.gms.internal.instantapps.zzcz
    public final /* bridge */ /* synthetic */ zzcz zzd(int i) {
        if (i < size()) {
            throw new IllegalArgumentException();
        }
        ArrayList arrayList = new ArrayList(i);
        arrayList.addAll(this.zzc);
        return new zzdg((ArrayList<Object>) arrayList);
    }

    @Override // com.google.android.gms.internal.instantapps.zzdh
    public final zzdh zze() {
        return zzc() ? new zzfb(this) : this;
    }

    @Override // com.google.android.gms.internal.instantapps.zzdh
    public final Object zzf(int i) {
        return this.zzc.get(i);
    }

    @Override // java.util.AbstractList, java.util.List
    /* JADX INFO: renamed from: zzg, reason: merged with bridge method [inline-methods] */
    public final String get(int i) {
        Object obj = this.zzc.get(i);
        if (obj instanceof String) {
            return (String) obj;
        }
        if (obj instanceof zzbw) {
            zzbw zzbwVar = (zzbw) obj;
            String strZzn = zzbwVar.zzn(zzda.zza);
            if (zzbwVar.zzi()) {
                this.zzc.set(i, strZzn);
            }
            return strZzn;
        }
        byte[] bArr = (byte[]) obj;
        String strZzh = zzda.zzh(bArr);
        if (zzda.zzi(bArr)) {
            this.zzc.set(i, strZzh);
        }
        return strZzh;
    }

    @Override // com.google.android.gms.internal.instantapps.zzdh
    public final List<?> zzh() {
        return Collections.unmodifiableList(this.zzc);
    }

    public zzdg(int i) {
        this.zzc = new ArrayList(i);
    }

    private zzdg(ArrayList<Object> arrayList) {
        this.zzc = arrayList;
    }

    @Override // com.google.android.gms.internal.instantapps.zzbh, java.util.AbstractCollection, java.util.Collection, java.util.List
    public final boolean addAll(Collection<? extends String> collection) {
        return addAll(size(), collection);
    }
}
