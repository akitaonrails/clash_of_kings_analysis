package com.google.android.gms.internal.wearable;

import com.google.android.gms.internal.wearable.zzbs;
import com.google.android.gms.internal.wearable.zzbv;
import java.io.IOException;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzbv<MessageType extends zzbv<MessageType, BuilderType>, BuilderType extends zzbs<MessageType, BuilderType>> extends zzag<MessageType, BuilderType> {
    private static final Map zzb = new ConcurrentHashMap();
    protected zzef zzc = zzef.zzc();
    protected int zzd = -1;

    static zzbv zzO(Class cls) {
        Map map = zzb;
        zzbv zzbvVar = (zzbv) map.get(cls);
        if (zzbvVar == null) {
            try {
                Class.forName(cls.getName(), true, cls.getClassLoader());
                zzbvVar = (zzbv) map.get(cls);
            } catch (ClassNotFoundException e) {
                throw new IllegalStateException("Class initialization cannot fail.", e);
            }
        }
        if (zzbvVar == null) {
            zzbvVar = (zzbv) ((zzbv) zzeo.zze(cls)).zzG(6, null, null);
            if (zzbvVar == null) {
                throw new IllegalStateException();
            }
            map.put(cls, zzbvVar);
        }
        return zzbvVar;
    }

    protected static zzbv zzP(zzbv zzbvVar, byte[] bArr) throws zzcf {
        zzbv zzbvVarZzb = zzb(zzbvVar, bArr, 0, bArr.length, zzbj.zza());
        zza(zzbvVarZzb);
        return zzbvVarZzb;
    }

    protected static zzbv zzQ(zzbv zzbvVar, byte[] bArr, zzbj zzbjVar) throws zzcf {
        zzbv zzbvVarZzb = zzb(zzbvVar, bArr, 0, bArr.length, zzbjVar);
        zza(zzbvVarZzb);
        return zzbvVarZzb;
    }

    protected static zzca zzR() {
        return zzbq.zze();
    }

    protected static zzcb zzS() {
        return zzcr.zzf();
    }

    protected static zzcc zzT() {
        return zzdl.zze();
    }

    protected static zzcc zzU(zzcc zzccVar) {
        int size = zzccVar.size();
        return zzccVar.zzd(size == 0 ? 10 : size + size);
    }

    static Object zzX(Method method, Object obj, Object... objArr) {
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

    protected static Object zzY(zzdc zzdcVar, String str, Object[] objArr) {
        return new zzdm(zzdcVar, str, objArr);
    }

    protected static void zzZ(Class cls, zzbv zzbvVar) {
        zzb.put(cls, zzbvVar);
    }

    private static zzbv zza(zzbv zzbvVar) throws zzcf {
        if (zzbvVar == null || zzbvVar.zzab()) {
            return zzbvVar;
        }
        zzcf zzcfVarZza = new zzed(zzbvVar).zza();
        zzcfVarZza.zzf(zzbvVar);
        throw zzcfVarZza;
    }

    private static zzbv zzb(zzbv zzbvVar, byte[] bArr, int i, int i2, zzbj zzbjVar) throws zzcf {
        zzbv zzbvVar2 = (zzbv) zzbvVar.zzG(4, null, null);
        try {
            zzdn zzdnVarZzb = zzdk.zza().zzb(zzbvVar2.getClass());
            zzdnVarZzb.zzh(zzbvVar2, bArr, 0, i2, new zzaj(zzbjVar));
            zzdnVarZzb.zzf(zzbvVar2);
            if (zzbvVar2.zza == 0) {
                return zzbvVar2;
            }
            throw new RuntimeException();
        } catch (zzcf e) {
            e.zzf(zzbvVar2);
            throw e;
        } catch (zzed e2) {
            zzcf zzcfVarZza = e2.zza();
            zzcfVarZza.zzf(zzbvVar2);
            throw zzcfVarZza;
        } catch (IOException e3) {
            if (e3.getCause() instanceof zzcf) {
                throw ((zzcf) e3.getCause());
            }
            zzcf zzcfVar = new zzcf(e3);
            zzcfVar.zzf(zzbvVar2);
            throw zzcfVar;
        } catch (IndexOutOfBoundsException unused) {
            zzcf zzcfVarZzg = zzcf.zzg();
            zzcfVarZzg.zzf(zzbvVar2);
            throw zzcfVarZzg;
        }
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj != null && getClass() == obj.getClass()) {
            return zzdk.zza().zzb(getClass()).zzj(this, (zzbv) obj);
        }
        return false;
    }

    public final int hashCode() {
        int i = this.zza;
        if (i != 0) {
            return i;
        }
        int iZzb = zzdk.zza().zzb(getClass()).zzb(this);
        this.zza = iZzb;
        return iZzb;
    }

    public final String toString() {
        return zzde.zza(this, super.toString());
    }

    protected abstract Object zzG(int i, Object obj, Object obj2);

    @Override // com.google.android.gms.internal.wearable.zzag
    final int zzH() {
        return this.zzd;
    }

    @Override // com.google.android.gms.internal.wearable.zzag
    final void zzK(int i) {
        this.zzd = i;
    }

    @Override // com.google.android.gms.internal.wearable.zzdc
    public final int zzM() {
        int i = this.zzd;
        if (i != -1) {
            return i;
        }
        int iZza = zzdk.zza().zzb(getClass()).zza(this);
        this.zzd = iZza;
        return iZza;
    }

    protected final zzbs zzN() {
        return (zzbs) zzG(5, null, null);
    }

    @Override // com.google.android.gms.internal.wearable.zzdc
    public final /* synthetic */ zzdb zzV() {
        return (zzbs) zzG(5, null, null);
    }

    @Override // com.google.android.gms.internal.wearable.zzdc
    public final /* synthetic */ zzdb zzW() {
        zzbs zzbsVar = (zzbs) zzG(5, null, null);
        zzbsVar.zzs(this);
        return zzbsVar;
    }

    @Override // com.google.android.gms.internal.wearable.zzdc
    public final void zzaa(zzbe zzbeVar) throws IOException {
        zzdk.zza().zzb(getClass()).zzi(this, zzbf.zza(zzbeVar));
    }

    public final boolean zzab() {
        boolean zBooleanValue = Boolean.TRUE.booleanValue();
        byte bByteValue = ((Byte) zzG(1, null, null)).byteValue();
        if (bByteValue == 1) {
            return true;
        }
        if (bByteValue == 0) {
            return false;
        }
        boolean zZzk = zzdk.zza().zzb(getClass()).zzk(this);
        if (!zBooleanValue) {
            return zZzk;
        }
        zzG(2, true != zZzk ? null : this, null);
        return zZzk;
    }

    @Override // com.google.android.gms.internal.wearable.zzdd
    public final /* synthetic */ zzdc zzac() {
        return (zzbv) zzG(6, null, null);
    }
}
