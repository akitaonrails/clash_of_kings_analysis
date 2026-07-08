package com.google.android.gms.internal.ads;

import com.google.android.gms.cast.CastStatusCodes;
import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzho extends zzhp {
    public zzho(IOException iOException, zzhb zzhbVar) {
        super("Cleartext HTTP traffic not permitted. See https://developer.android.com/guide/topics/media/issues/cleartext-not-permitted", iOException, zzhbVar, CastStatusCodes.MESSAGE_SEND_BUFFER_TOO_FULL, 1);
    }
}
