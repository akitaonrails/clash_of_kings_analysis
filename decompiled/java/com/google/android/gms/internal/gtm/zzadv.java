package com.google.android.gms.internal.gtm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzadv implements zzbfh {
    MEDIA_FORMAT_UNSPECIFIED(0),
    MEDIA_FORMAT_PHOTO(1);

    private static final zzbfi zzc = new zzbfi() { // from class: com.google.android.gms.internal.gtm.zzadt
        @Override // com.google.android.gms.internal.gtm.zzbfi
        public final /* synthetic */ zzbfh zza(int i) {
            return zzadv.zzb(i);
        }
    };
    private final int zze;

    zzadv(int i) {
        this.zze = i;
    }

    public static zzadv zzb(int i) {
        if (i == 0) {
            return MEDIA_FORMAT_UNSPECIFIED;
        }
        if (i != 1) {
            return null;
        }
        return MEDIA_FORMAT_PHOTO;
    }

    public static zzbfj zzc() {
        return zzadu.zza;
    }

    @Override // java.lang.Enum
    public final String toString() {
        return Integer.toString(this.zze);
    }

    @Override // com.google.android.gms.internal.gtm.zzbfh
    public final int zza() {
        return this.zze;
    }
}
