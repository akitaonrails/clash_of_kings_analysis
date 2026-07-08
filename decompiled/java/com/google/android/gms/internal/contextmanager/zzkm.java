package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.internal.contextmanager.zzkl;
import com.google.android.gms.internal.contextmanager.zzkm;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzkm<MessageType extends zzkm<MessageType, BuilderType>, BuilderType extends zzkl<MessageType, BuilderType>> implements zznn {
    protected int zzb = 0;

    /* JADX WARN: Multi-variable type inference failed */
    protected static <T> void zzr(Iterable<T> iterable, List<? super T> list) {
        zzmn.zze(iterable);
        if (list instanceof ArrayList) {
            ((ArrayList) list).ensureCapacity(list.size() + iterable.size());
        }
        int size = list.size();
        for (T t : iterable) {
            if (t == null) {
                int size2 = list.size();
                StringBuilder sb = new StringBuilder(37);
                sb.append("Element at index ");
                sb.append(size2 - size);
                sb.append(" is null.");
                String string = sb.toString();
                int size3 = list.size();
                while (true) {
                    size3--;
                    if (size3 < size) {
                        throw new NullPointerException(string);
                    }
                    list.remove(size3);
                }
            } else {
                list.add(t);
            }
        }
    }

    int zzp() {
        throw null;
    }

    @Override // com.google.android.gms.internal.contextmanager.zznn
    public final zzld zzq() {
        try {
            int iZzv = zzv();
            zzld zzldVar = zzld.zzb;
            byte[] bArr = new byte[iZzv];
            zzlk zzlkVarZzF = zzlk.zzF(bArr);
            zzL(zzlkVarZzF);
            zzlkVarZzF.zzG();
            return new zzlb(bArr);
        } catch (IOException e) {
            String name = getClass().getName();
            StringBuilder sb = new StringBuilder(String.valueOf(name).length() + 72);
            sb.append("Serializing ");
            sb.append(name);
            sb.append(" to a ByteString threw an IOException (should never happen).");
            throw new RuntimeException(sb.toString(), e);
        }
    }

    void zzs(int i) {
        throw null;
    }

    public final byte[] zzt() {
        try {
            byte[] bArr = new byte[zzv()];
            zzlk zzlkVarZzF = zzlk.zzF(bArr);
            zzL(zzlkVarZzF);
            zzlkVarZzF.zzG();
            return bArr;
        } catch (IOException e) {
            String name = getClass().getName();
            StringBuilder sb = new StringBuilder(String.valueOf(name).length() + 72);
            sb.append("Serializing ");
            sb.append(name);
            sb.append(" to a byte array threw an IOException (should never happen).");
            throw new RuntimeException(sb.toString(), e);
        }
    }
}
