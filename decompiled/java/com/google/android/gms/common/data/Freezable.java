package com.google.android.gms.common.data;

/* JADX INFO: compiled from: com.google.android.gms:play-services-base@@18.1.0 */
/* JADX INFO: loaded from: classes3.dex */
public interface Freezable<T> {
    T freeze();

    boolean isDataValid();
}
