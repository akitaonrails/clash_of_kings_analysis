package com.google.android.gms.internal.contextmanager;

import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.List;
import java.util.RandomAccess;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzmw extends zzko<String> implements RandomAccess, zzmx {
    public static final zzmx zza;
    private static final zzmw zzb;
    private final List<Object> zzc;

    static {
        zzmw zzmwVar = new zzmw(10);
        zzb = zzmwVar;
        zzmwVar.zzb();
        zza = zzmwVar;
    }

    public zzmw() {
        this(10);
    }

    private static String zzi(Object obj) {
        return obj instanceof String ? (String) obj : obj instanceof zzld ? ((zzld) obj).zzp(zzmn.zza) : zzmn.zzh((byte[]) obj);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzko, java.util.AbstractList, java.util.List
    public final /* bridge */ /* synthetic */ void add(int i, Object obj) {
        zza();
        this.zzc.add(i, (String) obj);
        this.modCount++;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzko, java.util.AbstractList, java.util.List
    public final boolean addAll(int i, Collection<? extends String> collection) {
        zza();
        if (collection instanceof zzmx) {
            collection = ((zzmx) collection).zzh();
        }
        boolean zAddAll = this.zzc.addAll(i, collection);
        this.modCount++;
        return zAddAll;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzko, java.util.AbstractList, java.util.AbstractCollection, java.util.Collection, java.util.List
    public final void clear() {
        zza();
        this.zzc.clear();
        this.modCount++;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzko, java.util.AbstractList, java.util.List
    public final /* bridge */ /* synthetic */ Object remove(int i) {
        zza();
        Object objRemove = this.zzc.remove(i);
        this.modCount++;
        return zzi(objRemove);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzko, java.util.AbstractList, java.util.List
    public final /* bridge */ /* synthetic */ Object set(int i, Object obj) {
        zza();
        return zzi(this.zzc.set(i, (String) obj));
    }

    @Override // java.util.AbstractCollection, java.util.Collection, java.util.List
    public final int size() {
        return this.zzc.size();
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmm
    public final /* bridge */ /* synthetic */ zzmm zzd(int i) {
        if (i < size()) {
            throw new IllegalArgumentException();
        }
        ArrayList arrayList = new ArrayList(i);
        arrayList.addAll(this.zzc);
        return new zzmw((ArrayList<Object>) arrayList);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmx
    public final zzmx zze() {
        return zzc() ? new zzos(this) : this;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmx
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
        if (obj instanceof zzld) {
            zzld zzldVar = (zzld) obj;
            String strZzp = zzldVar.zzp(zzmn.zza);
            if (zzldVar.zzj()) {
                this.zzc.set(i, strZzp);
            }
            return strZzp;
        }
        byte[] bArr = (byte[]) obj;
        String strZzh = zzmn.zzh(bArr);
        if (zzmn.zzj(bArr)) {
            this.zzc.set(i, strZzh);
        }
        return strZzh;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmx
    public final List<?> zzh() {
        return Collections.unmodifiableList(this.zzc);
    }

    public zzmw(int i) {
        this.zzc = new ArrayList(i);
    }

    private zzmw(ArrayList<Object> arrayList) {
        this.zzc = arrayList;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzko, java.util.AbstractCollection, java.util.Collection, java.util.List
    public final boolean addAll(Collection<? extends String> collection) {
        return addAll(size(), collection);
    }
}
