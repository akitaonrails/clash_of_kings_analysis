package com.google.android.gms.internal.places;

import com.google.android.gms.internal.places.zzm;
import com.google.android.gms.internal.places.zzo;
import java.io.IOException;

/* JADX INFO: loaded from: classes4.dex */
public abstract class zzm<MessageType extends zzm<MessageType, BuilderType>, BuilderType extends zzo<MessageType, BuilderType>> implements zzck {
    private static boolean zzdu = false;
    protected int zzdt = 0;

    @Override // com.google.android.gms.internal.places.zzck
    public final zzw zzv() {
        try {
            zzae zzaeVarZzk = zzw.zzk(zzbh());
            zzc(zzaeVarZzk.zzai());
            return zzaeVarZzk.zzah();
        } catch (IOException e) {
            String name = getClass().getName();
            StringBuilder sb = new StringBuilder(String.valueOf(name).length() + 72);
            sb.append("Serializing ");
            sb.append(name);
            sb.append(" to a ByteString threw an IOException (should never happen).");
            throw new RuntimeException(sb.toString(), e);
        }
    }

    int zzw() {
        throw new UnsupportedOperationException();
    }

    void zze(int i) {
        throw new UnsupportedOperationException();
    }
}
