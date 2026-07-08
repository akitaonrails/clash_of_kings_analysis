package com.google.android.gms.internal.ads;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzgft {
    private final InputStream zza;

    private zzgft(InputStream inputStream) {
        this.zza = inputStream;
    }

    public static zzgft zzb(byte[] bArr) {
        return new zzgft(new ByteArrayInputStream(bArr));
    }

    public final zzgvg zza() throws IOException {
        try {
            return zzgvg.zzg(this.zza, zzgzf.zza());
        } finally {
            this.zza.close();
        }
    }
}
