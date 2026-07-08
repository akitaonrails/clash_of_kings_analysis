package com.google.android.gms.internal.instantapps;

import com.google.android.gms.internal.instantapps.zzbf;
import com.google.android.gms.internal.instantapps.zzbg;
import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzbg<MessageType extends zzbg<MessageType, BuilderType>, BuilderType extends zzbf<MessageType, BuilderType>> implements zzdx {
    protected int zza = 0;

    int zzg() {
        throw null;
    }

    @Override // com.google.android.gms.internal.instantapps.zzdx
    public final zzbw zzh() {
        try {
            int iZzj = zzj();
            zzbw zzbwVar = zzbw.zzb;
            byte[] bArr = new byte[iZzj];
            zzcd zzcdVarZzC = zzcd.zzC(bArr);
            zzt(zzcdVarZzC);
            zzcdVarZzC.zzD();
            return new zzbu(bArr);
        } catch (IOException e) {
            String name = getClass().getName();
            StringBuilder sb = new StringBuilder(String.valueOf(name).length() + 72);
            sb.append("Serializing ");
            sb.append(name);
            sb.append(" to a ByteString threw an IOException (should never happen).");
            throw new RuntimeException(sb.toString(), e);
        }
    }

    void zzi(int i) {
        throw null;
    }
}
