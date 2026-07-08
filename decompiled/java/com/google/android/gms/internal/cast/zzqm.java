package com.google.android.gms.internal.cast;

import com.google.android.gms.internal.cast.zzqj;
import com.google.android.gms.internal.cast.zzqm;
import java.io.IOException;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzqm<MessageType extends zzqm<MessageType, BuilderType>, BuilderType extends zzqj<MessageType, BuilderType>> extends zzpe<MessageType, BuilderType> {
    private static final Map zzb = new ConcurrentHashMap();
    private int zzd = -1;
    protected zzsx zzc = zzsx.zzc();

    protected static zzqu zzA() {
        return zzsd.zzd();
    }

    protected static zzqu zzB(zzqu zzquVar) {
        int size = zzquVar.size();
        return zzquVar.zzg(size == 0 ? 10 : size + size);
    }

    static Object zzD(Method method, Object obj, Object... objArr) {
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

    protected static Object zzE(zzru zzruVar, String str, Object[] objArr) {
        return new zzse(zzruVar, str, objArr);
    }

    protected static void zzH(Class cls, zzqm zzqmVar) {
        zzb.put(cls, zzqmVar);
        zzqmVar.zzF();
    }

    private final int zza(zzsf zzsfVar) {
        return zzsfVar == null ? zzsc.zza().zzb(getClass()).zza(this) : zzsfVar.zza(this);
    }

    static zzqm zzw(Class cls) {
        Map map = zzb;
        zzqm zzqmVar = (zzqm) map.get(cls);
        if (zzqmVar == null) {
            try {
                Class.forName(cls.getName(), true, cls.getClassLoader());
                zzqmVar = (zzqm) map.get(cls);
            } catch (ClassNotFoundException e) {
                throw new IllegalStateException("Class initialization cannot fail.", e);
            }
        }
        if (zzqmVar == null) {
            zzqmVar = (zzqm) ((zzqm) zztg.zze(cls)).zzb(6, null, null);
            if (zzqmVar == null) {
                throw new IllegalStateException();
            }
            map.put(cls, zzqmVar);
        }
        return zzqmVar;
    }

    protected static zzqr zzy() {
        return zzqn.zze();
    }

    protected static zzqt zzz() {
        return zzrj.zze();
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj != null && getClass() == obj.getClass()) {
            return zzsc.zza().zzb(getClass()).zzg(this, (zzqm) obj);
        }
        return false;
    }

    public final int hashCode() {
        if (zzK()) {
            return zzt();
        }
        int i = this.zza;
        if (i != 0) {
            return i;
        }
        int iZzt = zzt();
        this.zza = iZzt;
        return iZzt;
    }

    public final String toString() {
        return zzrw.zza(this, super.toString());
    }

    @Override // com.google.android.gms.internal.cast.zzru
    public final /* synthetic */ zzrt zzC() {
        return (zzqj) zzb(5, null, null);
    }

    protected final void zzF() {
        zzsc.zza().zzb(getClass()).zzd(this);
        zzG();
    }

    final void zzG() {
        this.zzd &= Integer.MAX_VALUE;
    }

    final void zzI(int i) {
        this.zzd = (this.zzd & Integer.MIN_VALUE) | Integer.MAX_VALUE;
    }

    @Override // com.google.android.gms.internal.cast.zzru
    public final void zzJ(zzpz zzpzVar) throws IOException {
        zzsc.zza().zzb(getClass()).zzf(this, zzqa.zza(zzpzVar));
    }

    final boolean zzK() {
        return (this.zzd & Integer.MIN_VALUE) != 0;
    }

    protected abstract Object zzb(int i, Object obj, Object obj2);

    @Override // com.google.android.gms.internal.cast.zzrv
    public final /* synthetic */ zzru zzs() {
        return (zzqm) zzb(6, null, null);
    }

    final int zzt() {
        return zzsc.zza().zzb(getClass()).zzb(this);
    }

    protected final zzqj zzv() {
        return (zzqj) zzb(5, null, null);
    }

    final zzqm zzx() {
        return (zzqm) zzb(4, null, null);
    }

    @Override // com.google.android.gms.internal.cast.zzpe
    final int zzp(zzsf zzsfVar) {
        if (zzK()) {
            int iZza = zza(zzsfVar);
            if (iZza >= 0) {
                return iZza;
            }
            throw new IllegalStateException("serialized size must be non-negative, was " + iZza);
        }
        int i = this.zzd & Integer.MAX_VALUE;
        if (i != Integer.MAX_VALUE) {
            return i;
        }
        int iZza2 = zza(zzsfVar);
        if (iZza2 >= 0) {
            this.zzd = (this.zzd & Integer.MIN_VALUE) | iZza2;
            return iZza2;
        }
        throw new IllegalStateException("serialized size must be non-negative, was " + iZza2);
    }

    @Override // com.google.android.gms.internal.cast.zzru
    public final int zzu() {
        int iZza;
        if (zzK()) {
            iZza = zza(null);
            if (iZza < 0) {
                throw new IllegalStateException("serialized size must be non-negative, was " + iZza);
            }
        } else {
            iZza = this.zzd & Integer.MAX_VALUE;
            if (iZza == Integer.MAX_VALUE) {
                iZza = zza(null);
                if (iZza < 0) {
                    throw new IllegalStateException("serialized size must be non-negative, was " + iZza);
                }
                this.zzd = (this.zzd & Integer.MIN_VALUE) | iZza;
            }
        }
        return iZza;
    }
}
