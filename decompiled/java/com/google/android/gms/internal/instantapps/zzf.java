package com.google.android.gms.internal.instantapps;

import android.content.pm.PackageInfo;
import android.os.Parcel;
import android.os.Parcelable;
import com.google.android.gms.common.internal.safeparcel.AbstractSafeParcelable;
import com.google.android.gms.common.internal.safeparcel.SafeParcelWriter;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzf extends AbstractSafeParcelable {
    public static final Parcelable.Creator<zzf> CREATOR = new zzg();
    private final String zza;
    private final String zzb;
    private final List<zzao> zzc;
    private final List<zzh> zzd;
    private final int zze;
    private final byte[] zzf;
    private final PackageInfo zzg;
    private final List<zzas> zzh;
    private final byte[] zzi;

    zzf(String str, String str2, List<zzao> list, List<zzh> list2, List<zzas> list3, int i, byte[] bArr, PackageInfo packageInfo, byte[] bArr2) {
        this.zza = str;
        this.zzb = str2;
        this.zzc = list;
        this.zzd = list2;
        this.zze = i;
        this.zzf = bArr;
        this.zzg = packageInfo;
        this.zzh = list3;
        this.zzi = bArr2;
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        int iBeginObjectHeader = SafeParcelWriter.beginObjectHeader(parcel);
        SafeParcelWriter.writeString(parcel, 2, this.zza, false);
        SafeParcelWriter.writeString(parcel, 3, this.zzb, false);
        SafeParcelWriter.writeTypedList(parcel, 5, this.zzc, false);
        SafeParcelWriter.writeTypedList(parcel, 6, this.zzd, false);
        SafeParcelWriter.writeInt(parcel, 7, this.zze);
        SafeParcelWriter.writeByteArray(parcel, 8, this.zzf, false);
        SafeParcelWriter.writeParcelable(parcel, 9, this.zzg, i, false);
        SafeParcelWriter.writeTypedList(parcel, 11, this.zzh, false);
        SafeParcelWriter.writeByteArray(parcel, 12, this.zzi, false);
        SafeParcelWriter.finishObjectHeader(parcel, iBeginObjectHeader);
    }
}
