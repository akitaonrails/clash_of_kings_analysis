package com.google.android.gms.internal.drive;

import java.io.IOException;

/* JADX INFO: loaded from: classes4.dex */
interface zzmf<T> {
    boolean equals(T t, T t2);

    int hashCode(T t);

    T newInstance();

    void zza(T t, zzns zznsVar) throws IOException;

    void zza(T t, byte[] bArr, int i, int i2, zziz zzizVar) throws IOException;

    void zzc(T t, T t2);

    void zzd(T t);

    int zzn(T t);

    boolean zzp(T t);
}
