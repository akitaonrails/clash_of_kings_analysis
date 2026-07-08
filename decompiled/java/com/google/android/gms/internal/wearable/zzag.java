package com.google.android.gms.internal.wearable;

import com.google.android.gms.internal.wearable.zzaf;
import com.google.android.gms.internal.wearable.zzag;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzag<MessageType extends zzag<MessageType, BuilderType>, BuilderType extends zzaf<MessageType, BuilderType>> implements zzdc {
    protected int zza = 0;

    /* JADX WARN: Multi-variable type inference failed */
    protected static void zzJ(Iterable iterable, List list) {
        zzcd.zze(iterable);
        if (iterable instanceof zzck) {
            List listZzh = ((zzck) iterable).zzh();
            zzck zzckVar = (zzck) list;
            int size = list.size();
            for (Object obj : listZzh) {
                if (obj == null) {
                    String str = "Element at index " + (zzckVar.size() - size) + " is null.";
                    int size2 = zzckVar.size();
                    while (true) {
                        size2--;
                        if (size2 < size) {
                            throw new NullPointerException(str);
                        }
                        zzckVar.remove(size2);
                    }
                } else if (obj instanceof zzaw) {
                    zzckVar.zzi((zzaw) obj);
                } else {
                    zzckVar.add((String) obj);
                }
            }
            return;
        }
        if (iterable instanceof zzdj) {
            list.addAll(iterable);
            return;
        }
        if ((list instanceof ArrayList) && (iterable instanceof Collection)) {
            ((ArrayList) list).ensureCapacity(list.size() + iterable.size());
        }
        int size3 = list.size();
        for (Object obj2 : iterable) {
            if (obj2 == null) {
                String str2 = "Element at index " + (list.size() - size3) + " is null.";
                int size4 = list.size();
                while (true) {
                    size4--;
                    if (size4 < size3) {
                        throw new NullPointerException(str2);
                    }
                    list.remove(size4);
                }
            } else {
                list.add(obj2);
            }
        }
    }

    int zzH() {
        throw null;
    }

    @Override // com.google.android.gms.internal.wearable.zzdc
    public final zzaw zzI() {
        try {
            int iZzM = zzM();
            zzaw zzawVar = zzaw.zzb;
            byte[] bArr = new byte[iZzM];
            zzbe zzbeVarZzC = zzbe.zzC(bArr);
            zzaa(zzbeVarZzC);
            zzbeVarZzC.zzD();
            return new zzat(bArr);
        } catch (IOException e) {
            throw new RuntimeException("Serializing " + getClass().getName() + " to a ByteString threw an IOException (should never happen).", e);
        }
    }

    void zzK(int i) {
        throw null;
    }

    public final byte[] zzL() {
        try {
            byte[] bArr = new byte[zzM()];
            zzbe zzbeVarZzC = zzbe.zzC(bArr);
            zzaa(zzbeVarZzC);
            zzbeVarZzC.zzD();
            return bArr;
        } catch (IOException e) {
            throw new RuntimeException("Serializing " + getClass().getName() + " to a byte array threw an IOException (should never happen).", e);
        }
    }
}
