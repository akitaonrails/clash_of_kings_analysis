package com.google.android.gms.internal.contextmanager;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public class zzmp extends IOException {
    private zznn zza;

    public zzmp(IOException iOException) {
        super(iOException.getMessage(), iOException);
        this.zza = null;
    }

    static zzmo zza() {
        return new zzmo("Protocol message tag had invalid wire type.");
    }

    static zzmp zzb() {
        return new zzmp("Protocol message contained an invalid tag (zero).");
    }

    static zzmp zzc() {
        return new zzmp("Protocol message had invalid UTF-8.");
    }

    static zzmp zzd() {
        return new zzmp("CodedInputStream encountered an embedded string or message which claimed to have negative size.");
    }

    static zzmp zze() {
        return new zzmp("Failed to parse the message.");
    }

    static zzmp zzg() {
        return new zzmp("While parsing a protocol message, the input ended unexpectedly in the middle of a field.  This could mean either that the input has been truncated or that an embedded message misreported its own length.");
    }

    public final zzmp zzf(zznn zznnVar) {
        this.zza = zznnVar;
        return this;
    }

    public zzmp(String str) {
        super(str);
        this.zza = null;
    }
}
