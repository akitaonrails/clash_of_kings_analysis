package com.google.android.gms.internal.cast;

import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.io.Serializable;
import java.util.Collection;
import java.util.Map;
import java.util.Set;
import javax.annotation.CheckForNull;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzeu implements Map, Serializable {

    @CheckForNull
    private transient zzev zza;

    @CheckForNull
    private transient zzev zzb;

    @CheckForNull
    private transient zzen zzc;

    zzeu() {
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static zzeu zzc(Iterable iterable) {
        zzet zzetVar = new zzet(iterable instanceof Collection ? iterable.size() : 4);
        zzetVar.zza(iterable);
        zzes zzesVar = zzetVar.zzc;
        if (zzesVar != null) {
            throw zzesVar.zza();
        }
        zzfd zzfdVarZzh = zzfd.zzh(zzetVar.zzb, zzetVar.zza, zzetVar);
        zzes zzesVar2 = zzetVar.zzc;
        if (zzesVar2 == null) {
            return zzfdVarZzh;
        }
        throw zzesVar2.zza();
    }

    public static zzeu zzd() {
        return zzfd.zza;
    }

    @Override // java.util.Map
    @Deprecated
    public final void clear() {
        throw new UnsupportedOperationException();
    }

    @Override // java.util.Map
    public final boolean containsKey(@CheckForNull Object obj) {
        return get(obj) != null;
    }

    @Override // java.util.Map
    public final boolean containsValue(@CheckForNull Object obj) {
        return values().contains(obj);
    }

    @Override // java.util.Map
    public final boolean equals(@CheckForNull Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj instanceof Map) {
            return entrySet().equals(((Map) obj).entrySet());
        }
        return false;
    }

    @Override // java.util.Map
    @CheckForNull
    public abstract Object get(@CheckForNull Object obj);

    @Override // java.util.Map
    @CheckForNull
    public final Object getOrDefault(@CheckForNull Object obj, @CheckForNull Object obj2) {
        Object obj3 = get(obj);
        return obj3 != null ? obj3 : obj2;
    }

    @Override // java.util.Map
    public final int hashCode() {
        return zzff.zza(entrySet());
    }

    @Override // java.util.Map
    public final boolean isEmpty() {
        return size() == 0;
    }

    @Override // java.util.Map
    public final /* bridge */ /* synthetic */ Set keySet() {
        zzev zzevVar = this.zzb;
        if (zzevVar != null) {
            return zzevVar;
        }
        zzev zzevVarZzf = zzf();
        this.zzb = zzevVarZzf;
        return zzevVarZzf;
    }

    @Override // java.util.Map
    @CheckForNull
    @Deprecated
    public final Object put(Object obj, Object obj2) {
        throw new UnsupportedOperationException();
    }

    @Override // java.util.Map
    @Deprecated
    public final void putAll(Map map) {
        throw new UnsupportedOperationException();
    }

    @Override // java.util.Map
    @CheckForNull
    @Deprecated
    public final Object remove(@CheckForNull Object obj) {
        throw new UnsupportedOperationException();
    }

    public final String toString() {
        int size = size();
        if (size < 0) {
            throw new IllegalArgumentException("size cannot be negative but was: " + size);
        }
        StringBuilder sb = new StringBuilder((int) Math.min(((long) size) * 8, 1073741824L));
        sb.append(DefaultObjectDumpFormatter.TOKEN_INDENT_OPEN);
        boolean z = true;
        for (Map.Entry entry : entrySet()) {
            if (!z) {
                sb.append(", ");
            }
            sb.append(entry.getKey());
            sb.append('=');
            sb.append(entry.getValue());
            z = false;
        }
        sb.append(DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE);
        return sb.toString();
    }

    abstract zzen zza();

    @Override // java.util.Map
    /* JADX INFO: renamed from: zzb, reason: merged with bridge method [inline-methods] */
    public final zzen values() {
        zzen zzenVar = this.zzc;
        if (zzenVar != null) {
            return zzenVar;
        }
        zzen zzenVarZza = zza();
        this.zzc = zzenVarZza;
        return zzenVarZza;
    }

    abstract zzev zze();

    abstract zzev zzf();

    @Override // java.util.Map
    /* JADX INFO: renamed from: zzg, reason: merged with bridge method [inline-methods] */
    public final zzev entrySet() {
        zzev zzevVar = this.zza;
        if (zzevVar != null) {
            return zzevVar;
        }
        zzev zzevVarZze = zze();
        this.zza = zzevVarZze;
        return zzevVarZze;
    }
}
