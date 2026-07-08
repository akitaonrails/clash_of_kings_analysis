package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzes extends IllegalArgumentException {
    zzes(int i, int i2) {
        super("Unpaired surrogate at index " + i + " of " + i2);
    }
}
