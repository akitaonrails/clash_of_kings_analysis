package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzig extends IllegalStateException {
    public zzig(int i, int i2) {
        super("Buffer too small (" + i + " < " + i2 + ")");
    }
}
