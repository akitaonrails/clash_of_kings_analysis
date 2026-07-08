package com.google.android.gms.internal.places;

import java.io.IOException;

/* JADX INFO: loaded from: classes4.dex */
public class zzbk extends IOException {
    private zzck zzje;

    public zzbk(String str) {
        super(str);
        this.zzje = null;
    }

    public final zzbk zzh(zzck zzckVar) {
        this.zzje = zzckVar;
        return this;
    }

    static zzbk zzbp() {
        return new zzbk("While parsing a protocol message, the input ended unexpectedly in the middle of a field.  This could mean either that the input has been truncated or that an embedded message misreported its own length.");
    }

    static zzbk zzbq() {
        return new zzbk("CodedInputStream encountered an embedded string or message which claimed to have negative size.");
    }

    static zzbk zzbr() {
        return new zzbk("Protocol message contained an invalid tag (zero).");
    }

    static zzbj zzbs() {
        return new zzbj("Protocol message tag had invalid wire type.");
    }

    static zzbk zzbt() {
        return new zzbk("Failed to parse the message.");
    }

    static zzbk zzbu() {
        return new zzbk("Protocol message had invalid UTF-8.");
    }
}
