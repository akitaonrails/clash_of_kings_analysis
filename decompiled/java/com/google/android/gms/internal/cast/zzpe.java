package com.google.android.gms.internal.cast;

import com.google.android.gms.internal.cast.zzpd;
import com.google.android.gms.internal.cast.zzpe;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzpe<MessageType extends zzpe<MessageType, BuilderType>, BuilderType extends zzpd<MessageType, BuilderType>> implements zzru {
    protected int zza = 0;

    /* JADX WARN: Multi-variable type inference failed */
    protected static void zzr(Iterable iterable, List list) {
        zzqv.zze(iterable);
        if (list instanceof ArrayList) {
            ((ArrayList) list).ensureCapacity(list.size() + iterable.size());
        }
        int size = list.size();
        for (Object obj : iterable) {
            if (obj == null) {
                String str = "Element at index " + (list.size() - size) + " is null.";
                int size2 = list.size();
                while (true) {
                    size2--;
                    if (size2 < size) {
                        throw new NullPointerException(str);
                    }
                    list.remove(size2);
                }
            } else {
                list.add(obj);
            }
        }
    }

    int zzp(zzsf zzsfVar) {
        throw null;
    }

    @Override // com.google.android.gms.internal.cast.zzru
    public final zzpr zzq() {
        try {
            int iZzu = zzu();
            zzpr zzprVar = zzpr.zzb;
            byte[] bArr = new byte[iZzu];
            zzpz zzpzVarZzC = zzpz.zzC(bArr);
            zzJ(zzpzVarZzC);
            zzpzVarZzC.zzD();
            return new zzpo(bArr);
        } catch (IOException e) {
            throw new RuntimeException("Serializing " + getClass().getName() + " to a ByteString threw an IOException (should never happen).", e);
        }
    }
}
