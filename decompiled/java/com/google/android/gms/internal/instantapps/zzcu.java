package com.google.android.gms.internal.instantapps;

import com.google.android.gms.internal.instantapps.zzcr;
import com.google.android.gms.internal.instantapps.zzcu;
import java.io.IOException;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzcu<MessageType extends zzcu<MessageType, BuilderType>, BuilderType extends zzcr<MessageType, BuilderType>> extends zzbg<MessageType, BuilderType> {
    private static final Map<Object, zzcu<?, ?>> zzb = new ConcurrentHashMap();
    protected zzex zzc = zzex.zzc();
    protected int zzd = -1;

    static <T extends zzcu> T zzl(Class<T> cls) {
        Map<Object, zzcu<?, ?>> map = zzb;
        zzcu<?, ?> zzcuVar = map.get(cls);
        if (zzcuVar == null) {
            try {
                Class.forName(cls.getName(), true, cls.getClassLoader());
                zzcuVar = map.get(cls);
            } catch (ClassNotFoundException e) {
                throw new IllegalStateException("Class initialization cannot fail.", e);
            }
        }
        if (zzcuVar == null) {
            zzcuVar = (zzcu) ((zzcu) zzfg.zze(cls)).zzf(6, null, null);
            if (zzcuVar == null) {
                throw new IllegalStateException();
            }
            map.put(cls, zzcuVar);
        }
        return zzcuVar;
    }

    protected static <E> zzcz<E> zzn() {
        return zzeg.zze();
    }

    static Object zzq(Method method, Object obj, Object... objArr) {
        try {
            return method.invoke(obj, objArr);
        } catch (IllegalAccessException e) {
            throw new RuntimeException("Couldn't use Java reflection to implement protocol message reflection.", e);
        } catch (InvocationTargetException e2) {
            Throwable cause = e2.getCause();
            if (cause instanceof RuntimeException) {
                throw ((RuntimeException) cause);
            }
            if (cause instanceof Error) {
                throw ((Error) cause);
            }
            throw new RuntimeException("Unexpected exception thrown by generated accessor method.", cause);
        }
    }

    protected static Object zzr(zzdx zzdxVar, String str, Object[] objArr) {
        return new zzeh(zzdxVar, str, objArr);
    }

    protected static <T extends zzcu> void zzs(Class<T> cls, T t) {
        zzb.put(cls, t);
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj != null && getClass() == obj.getClass()) {
            return zzef.zza().zzb(getClass()).zzi(this, (zzcu) obj);
        }
        return false;
    }

    public final int hashCode() {
        int i = this.zza;
        if (i != 0) {
            return i;
        }
        int iZzb = zzef.zza().zzb(getClass()).zzb(this);
        this.zza = iZzb;
        return iZzb;
    }

    public final String toString() {
        return zzdz.zza(this, super.toString());
    }

    protected abstract Object zzf(int i, Object obj, Object obj2);

    @Override // com.google.android.gms.internal.instantapps.zzbg
    final int zzg() {
        return this.zzd;
    }

    @Override // com.google.android.gms.internal.instantapps.zzbg
    final void zzi(int i) {
        this.zzd = i;
    }

    @Override // com.google.android.gms.internal.instantapps.zzdx
    public final int zzj() {
        int i = this.zzd;
        if (i != -1) {
            return i;
        }
        int iZza = zzef.zza().zzb(getClass()).zza(this);
        this.zzd = iZza;
        return iZza;
    }

    protected final <MessageType extends zzcu<MessageType, BuilderType>, BuilderType extends zzcr<MessageType, BuilderType>> BuilderType zzk() {
        return (BuilderType) zzf(5, null, null);
    }

    @Override // com.google.android.gms.internal.instantapps.zzdy
    public final /* bridge */ /* synthetic */ zzdx zzm() {
        return (zzcu) zzf(6, null, null);
    }

    @Override // com.google.android.gms.internal.instantapps.zzdx
    public final /* bridge */ /* synthetic */ zzdw zzo() {
        return (zzcr) zzf(5, null, null);
    }

    @Override // com.google.android.gms.internal.instantapps.zzdx
    public final /* bridge */ /* synthetic */ zzdw zzp() {
        zzcr zzcrVar = (zzcr) zzf(5, null, null);
        zzcrVar.zzh(this);
        return zzcrVar;
    }

    @Override // com.google.android.gms.internal.instantapps.zzdx
    public final void zzt(zzcd zzcdVar) throws IOException {
        zzef.zza().zzb(getClass()).zzm(this, zzce.zza(zzcdVar));
    }
}
