package com.google.android.gms.internal.instantapps;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public class zzdc extends IOException {
    public zzdc(String str) {
        super(str);
    }

    static zzdb zza() {
        return new zzdb("Protocol message tag had invalid wire type.");
    }

    static zzdc zzb() {
        return new zzdc("Protocol message contained an invalid tag (zero).");
    }

    static zzdc zzc() {
        return new zzdc("Protocol message had invalid UTF-8.");
    }

    static zzdc zzd() {
        return new zzdc("CodedInputStream encountered an embedded string or message which claimed to have negative size.");
    }

    static zzdc zze() {
        return new zzdc("Failed to parse the message.");
    }

    static zzdc zzf() {
        return new zzdc("While parsing a protocol message, the input ended unexpectedly in the middle of a field.  This could mean either that the input has been truncated or that an embedded message misreported its own length.");
    }
}
