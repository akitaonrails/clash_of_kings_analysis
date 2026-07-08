package com.google.android.gms.internal.cast;

import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.List;
import java.util.RandomAccess;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzrb extends zzpf implements RandomAccess, zzrc {
    public static final zzrc zza;
    private static final zzrb zzb;
    private final List zzc;

    static {
        zzrb zzrbVar = new zzrb(10);
        zzb = zzrbVar;
        zzrbVar.zzb();
        zza = zzrbVar;
    }

    public zzrb() {
        this(10);
    }

    private static String zzi(Object obj) {
        return obj instanceof String ? (String) obj : obj instanceof zzpr ? ((zzpr) obj).zzm(zzqv.zzb) : zzqv.zzg((byte[]) obj);
    }

    @Override // com.google.android.gms.internal.cast.zzpf, java.util.AbstractList, java.util.List
    public final /* bridge */ /* synthetic */ void add(int i, Object obj) {
        zza();
        this.zzc.add(i, (String) obj);
        this.modCount++;
    }

    @Override // com.google.android.gms.internal.cast.zzpf, java.util.AbstractList, java.util.List
    public final boolean addAll(int i, Collection collection) {
        zza();
        if (collection instanceof zzrc) {
            collection = ((zzrc) collection).zzh();
        }
        boolean zAddAll = this.zzc.addAll(i, collection);
        this.modCount++;
        return zAddAll;
    }

    @Override // com.google.android.gms.internal.cast.zzpf, java.util.AbstractList, java.util.AbstractCollection, java.util.Collection, java.util.List
    public final void clear() {
        zza();
        this.zzc.clear();
        this.modCount++;
    }

    @Override // com.google.android.gms.internal.cast.zzpf, java.util.AbstractList, java.util.List
    public final /* bridge */ /* synthetic */ Object remove(int i) {
        zza();
        Object objRemove = this.zzc.remove(i);
        this.modCount++;
        return zzi(objRemove);
    }

    @Override // com.google.android.gms.internal.cast.zzpf, java.util.AbstractList, java.util.List
    public final /* bridge */ /* synthetic */ Object set(int i, Object obj) {
        zza();
        return zzi(this.zzc.set(i, (String) obj));
    }

    @Override // java.util.AbstractCollection, java.util.Collection, java.util.List
    public final int size() {
        return this.zzc.size();
    }

    @Override // com.google.android.gms.internal.cast.zzrc
    public final zzrc zzd() {
        return zzc() ? new zztb(this) : this;
    }

    @Override // com.google.android.gms.internal.cast.zzrc
    public final Object zze(int i) {
        return this.zzc.get(i);
    }

    @Override // java.util.AbstractList, java.util.List
    /* JADX INFO: renamed from: zzf, reason: merged with bridge method [inline-methods] */
    public final String get(int i) {
        Object obj = this.zzc.get(i);
        if (obj instanceof String) {
            return (String) obj;
        }
        if (obj instanceof zzpr) {
            zzpr zzprVar = (zzpr) obj;
            String strZzm = zzprVar.zzm(zzqv.zzb);
            if (zzprVar.zzi()) {
                this.zzc.set(i, strZzm);
            }
            return strZzm;
        }
        byte[] bArr = (byte[]) obj;
        String strZzg = zzqv.zzg(bArr);
        if (zzqv.zzh(bArr)) {
            this.zzc.set(i, strZzg);
        }
        return strZzg;
    }

    @Override // com.google.android.gms.internal.cast.zzqu
    public final /* bridge */ /* synthetic */ zzqu zzg(int i) {
        if (i < size()) {
            throw new IllegalArgumentException();
        }
        ArrayList arrayList = new ArrayList(i);
        arrayList.addAll(this.zzc);
        return new zzrb(arrayList);
    }

    @Override // com.google.android.gms.internal.cast.zzrc
    public final List zzh() {
        return Collections.unmodifiableList(this.zzc);
    }

    public zzrb(int i) {
        this.zzc = new ArrayList(i);
    }

    private zzrb(ArrayList arrayList) {
        this.zzc = arrayList;
    }

    @Override // com.google.android.gms.internal.cast.zzpf, java.util.AbstractCollection, java.util.Collection, java.util.List
    public final boolean addAll(Collection collection) {
        return addAll(size(), collection);
    }
}
