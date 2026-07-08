package com.google.android.gms.internal.ads;

import android.content.Context;
import android.os.Bundle;
import com.google.android.gms.cast.CastStatusCodes;
import com.google.android.gms.wearable.WearableStatusCodes;
import dalvik.system.DexClassLoader;
import java.io.File;
import java.security.GeneralSecurityException;
import java.util.HashMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzfsp {
    private static final HashMap zza = new HashMap();
    private final Context zzb;
    private final zzfsq zzc;
    private final zzfqr zzd;
    private final zzfqm zze;
    private zzfse zzf;
    private final Object zzg = new Object();

    public zzfsp(Context context, zzfsq zzfsqVar, zzfqr zzfqrVar, zzfqm zzfqmVar) {
        this.zzb = context;
        this.zzc = zzfsqVar;
        this.zzd = zzfqrVar;
        this.zze = zzfqmVar;
    }

    private final synchronized Class zzd(zzfsf zzfsfVar) throws zzfso {
        String strZzk = zzfsfVar.zza().zzk();
        HashMap map = zza;
        Class cls = (Class) map.get(strZzk);
        if (cls != null) {
            return cls;
        }
        try {
            if (!this.zze.zza(zzfsfVar.zzc())) {
                throw new zzfso(2026, "VM did not pass signature verification");
            }
            try {
                File fileZzb = zzfsfVar.zzb();
                if (!fileZzb.exists()) {
                    fileZzb.mkdirs();
                }
                Class clsLoadClass = new DexClassLoader(zzfsfVar.zzc().getAbsolutePath(), fileZzb.getAbsolutePath(), null, this.zzb.getClassLoader()).loadClass("com.google.ccc.abuse.droidguard.DroidGuard");
                map.put(strZzk, clsLoadClass);
                return clsLoadClass;
            } catch (ClassNotFoundException | IllegalArgumentException | SecurityException e) {
                throw new zzfso(2008, e);
            }
        } catch (GeneralSecurityException e2) {
            throw new zzfso(2026, e2);
        }
    }

    public final zzfqu zza() {
        zzfse zzfseVar;
        synchronized (this.zzg) {
            zzfseVar = this.zzf;
        }
        return zzfseVar;
    }

    public final zzfsf zzb() {
        synchronized (this.zzg) {
            zzfse zzfseVar = this.zzf;
            if (zzfseVar == null) {
                return null;
            }
            return zzfseVar.zzf();
        }
    }

    public final boolean zzc(zzfsf zzfsfVar) {
        long jCurrentTimeMillis = System.currentTimeMillis();
        try {
            try {
                zzfse zzfseVar = new zzfse(zzd(zzfsfVar).getDeclaredConstructor(Context.class, String.class, byte[].class, Object.class, Bundle.class, Integer.TYPE).newInstance(this.zzb, "msa-r", zzfsfVar.zze(), null, new Bundle(), 2), zzfsfVar, this.zzc, this.zzd);
                if (!zzfseVar.zzh()) {
                    throw new zzfso(4000, "init failed");
                }
                int iZze = zzfseVar.zze();
                if (iZze != 0) {
                    throw new zzfso(4001, "ci: " + iZze);
                }
                synchronized (this.zzg) {
                    zzfse zzfseVar2 = this.zzf;
                    if (zzfseVar2 != null) {
                        try {
                            zzfseVar2.zzg();
                        } catch (zzfso e) {
                            this.zzd.zzc(e.zza(), -1L, e);
                        }
                        this.zzf = zzfseVar;
                    } else {
                        this.zzf = zzfseVar;
                    }
                }
                this.zzd.zzd(3000, System.currentTimeMillis() - jCurrentTimeMillis);
                return true;
            } catch (Exception e2) {
                throw new zzfso(CastStatusCodes.APPLICATION_NOT_FOUND, e2);
            }
        } catch (zzfso e3) {
            this.zzd.zzc(e3.zza(), System.currentTimeMillis() - jCurrentTimeMillis, e3);
            return false;
        } catch (Exception e4) {
            this.zzd.zzc(WearableStatusCodes.ACCOUNT_KEY_CREATION_FAILED, System.currentTimeMillis() - jCurrentTimeMillis, e4);
            return false;
        }
    }
}
