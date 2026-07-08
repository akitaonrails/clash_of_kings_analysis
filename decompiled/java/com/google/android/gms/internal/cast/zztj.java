package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zztj extends IllegalArgumentException {
    zztj(int i, int i2) {
        super("Unpaired surrogate at index " + i + " of " + i2);
    }
}
