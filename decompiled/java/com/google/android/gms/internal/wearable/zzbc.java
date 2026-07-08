package com.google.android.gms.internal.wearable;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbc extends IOException {
    zzbc() {
        super("CodedOutputStream was writing to a flat byte array and ran out of space.");
    }

    zzbc(String str, Throwable th) {
        super("CodedOutputStream was writing to a flat byte array and ran out of space.: ".concat(String.valueOf(str)), th);
    }

    zzbc(Throwable th) {
        super("CodedOutputStream was writing to a flat byte array and ran out of space.", th);
    }
}
