package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.internal.contextmanager.zzlz;
import com.google.android.gms.internal.contextmanager.zzmf;
import java.io.IOException;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzmf<MessageType extends zzmf<MessageType, BuilderType>, BuilderType extends zzlz<MessageType, BuilderType>> extends zzkm<MessageType, BuilderType> {
    private static final Map<Object, zzmf<?, ?>> zza = new ConcurrentHashMap();
    protected zzoo zzc = zzoo.zzc();
    protected int zzd = -1;

    protected static <T extends zzmf<T, ?>> T zzA(T t, byte[] bArr, zzlp zzlpVar) throws zzmp {
        T t2 = (T) zzB(t, bArr, 0, bArr.length, zzlpVar);
        if (t2 == null || t2.zzw()) {
            return t2;
        }
        zzmp zzmpVar = new zzmp(new zzom(t2).getMessage());
        zzmpVar.zzf(t2);
        throw zzmpVar;
    }

    static <T extends zzmf<T, ?>> T zzB(T t, byte[] bArr, int i, int i2, zzlp zzlpVar) throws zzmp {
        T t2 = (T) t.zzf(4, null, null);
        try {
            zznz zznzVarZzb = zznw.zza().zzb(t2.getClass());
            zznzVarZzb.zzh(t2, bArr, 0, i2, new zzkq(zzlpVar));
            zznzVarZzb.zzf(t2);
            if (t2.zzb == 0) {
                return t2;
            }
            throw new RuntimeException();
        } catch (zzmp e) {
            e.zzf(t2);
            throw e;
        } catch (IOException e2) {
            if (e2.getCause() instanceof zzmp) {
                throw ((zzmp) e2.getCause());
            }
            zzmp zzmpVar = new zzmp(e2);
            zzmpVar.zzf(t2);
            throw zzmpVar;
        } catch (IndexOutOfBoundsException unused) {
            zzmp zzmpVarZzg = zzmp.zzg();
            zzmpVarZzg.zzf(t2);
            throw zzmpVarZzg;
        }
    }

    protected static zzmk zzC() {
        return zzmg.zzf();
    }

    protected static <E> zzmm<E> zzD() {
        return zznx.zze();
    }

    protected static <E> zzmm<E> zzE(zzmm<E> zzmmVar) {
        int size = zzmmVar.size();
        return zzmmVar.zzd(size == 0 ? 10 : size + size);
    }

    static Object zzF(Method method, Object obj, Object... objArr) {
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

    protected static Object zzG(zznn zznnVar, String str, Object[] objArr) {
        return new zzny(zznnVar, str, objArr);
    }

    protected static <T extends zzmf> void zzH(Class<T> cls, T t) {
        zza.put(cls, t);
    }

    public static <ContainingType extends zznn, Type> zzmd<ContainingType, Type> zzy(ContainingType containingtype, Type type, zznn zznnVar, zzmi zzmiVar, int i, zzpd zzpdVar, Class cls) {
        return new zzmd<>(containingtype, type, zznnVar, new zzmc(null, 106879161, zzpdVar, false, false), cls);
    }

    static <T extends zzmf> T zzz(Class<T> cls) {
        Map<Object, zzmf<?, ?>> map = zza;
        zzmf<?, ?> zzmfVar = map.get(cls);
        if (zzmfVar == null) {
            try {
                Class.forName(cls.getName(), true, cls.getClassLoader());
                zzmfVar = map.get(cls);
            } catch (ClassNotFoundException e) {
                throw new IllegalStateException("Class initialization cannot fail.", e);
            }
        }
        if (zzmfVar == null) {
            zzmfVar = (zzmf) ((zzmf) zzox.zze(cls)).zzf(6, null, null);
            if (zzmfVar == null) {
                throw new IllegalStateException();
            }
            map.put(cls, zzmfVar);
        }
        return zzmfVar;
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj != null && getClass() == obj.getClass()) {
            return zznw.zza().zzb(getClass()).zzi(this, (zzmf) obj);
        }
        return false;
    }

    public final int hashCode() {
        int i = this.zzb;
        if (i != 0) {
            return i;
        }
        int iZzb = zznw.zza().zzb(getClass()).zzb(this);
        this.zzb = iZzb;
        return iZzb;
    }

    public final String toString() {
        return zznp.zza(this, super.toString());
    }

    @Override // com.google.android.gms.internal.contextmanager.zznn
    public final /* bridge */ /* synthetic */ zznm zzJ() {
        return (zzlz) zzf(5, null, null);
    }

    @Override // com.google.android.gms.internal.contextmanager.zznn
    public final /* bridge */ /* synthetic */ zznm zzK() {
        zzlz zzlzVar = (zzlz) zzf(5, null, null);
        zzlzVar.zzp(this);
        return zzlzVar;
    }

    @Override // com.google.android.gms.internal.contextmanager.zznn
    public final void zzL(zzlk zzlkVar) throws IOException {
        zznw.zza().zzb(getClass()).zzm(this, zzll.zza(zzlkVar));
    }

    protected abstract Object zzf(int i, Object obj, Object obj2);

    @Override // com.google.android.gms.internal.contextmanager.zzkm
    final int zzp() {
        return this.zzd;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzkm
    final void zzs(int i) {
        this.zzd = i;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzno
    public final /* bridge */ /* synthetic */ zznn zzu() {
        return (zzmf) zzf(6, null, null);
    }

    @Override // com.google.android.gms.internal.contextmanager.zznn
    public final int zzv() {
        int i = this.zzd;
        if (i != -1) {
            return i;
        }
        int iZza = zznw.zza().zzb(getClass()).zza(this);
        this.zzd = iZza;
        return iZza;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzno
    public final boolean zzw() {
        boolean zBooleanValue = Boolean.TRUE.booleanValue();
        byte bByteValue = ((Byte) zzf(1, null, null)).byteValue();
        if (bByteValue == 1) {
            return true;
        }
        if (bByteValue == 0) {
            return false;
        }
        boolean zZzj = zznw.zza().zzb(getClass()).zzj(this);
        if (!zBooleanValue) {
            return zZzj;
        }
        zzf(2, true != zZzj ? null : this, null);
        return zZzj;
    }

    protected final <MessageType extends zzmf<MessageType, BuilderType>, BuilderType extends zzlz<MessageType, BuilderType>> BuilderType zzx() {
        return (BuilderType) zzf(5, null, null);
    }
}
