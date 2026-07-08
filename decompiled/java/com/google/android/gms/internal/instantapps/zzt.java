package com.google.android.gms.internal.instantapps;

import android.content.Intent;
import android.os.Bundle;
import android.os.Parcel;
import android.os.Parcelable;
import com.google.android.gms.common.internal.safeparcel.AbstractSafeParcelable;
import com.google.android.gms.common.internal.safeparcel.SafeParcelWriter;
import javax.annotation.Nullable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzt extends AbstractSafeParcelable {
    public static final Parcelable.Creator<zzt> CREATOR = new zzu();
    private final int zza;

    @Nullable
    private final String zzb;
    private final boolean zzc;

    @Nullable
    private final Intent zzd;
    private final Intent zze;

    @Nullable
    private final zzf zzf;

    @Nullable
    private final zzao zzg;
    private final boolean zzh;
    private final byte[] zzi;

    @Nullable
    private final String zzj;
    private final int zzk;
    private final int zzl;

    @Nullable
    private final String zzm;

    @Nullable
    private final byte[] zzn;

    @Nullable
    private final Bundle zzo;

    zzt(int i, @Nullable String str, boolean z, @Nullable Intent intent, Intent intent2, @Nullable zzf zzfVar, @Nullable zzao zzaoVar, boolean z2, byte[] bArr, @Nullable String str2, int i2, int i3, @Nullable String str3, @Nullable byte[] bArr2, @Nullable Bundle bundle) {
        this.zza = i;
        this.zzb = str;
        this.zzc = z;
        this.zzd = intent;
        this.zze = intent2;
        this.zzf = zzfVar;
        this.zzg = zzaoVar;
        this.zzh = z2;
        this.zzi = bArr;
        this.zzj = str2;
        this.zzk = i2;
        this.zzm = str3;
        this.zzl = i3;
        this.zzn = bArr2;
        this.zzo = bundle;
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        int iBeginObjectHeader = SafeParcelWriter.beginObjectHeader(parcel);
        SafeParcelWriter.writeInt(parcel, 2, this.zza);
        SafeParcelWriter.writeString(parcel, 3, this.zzb, false);
        SafeParcelWriter.writeBoolean(parcel, 4, this.zzc);
        SafeParcelWriter.writeParcelable(parcel, 5, this.zzd, i, false);
        SafeParcelWriter.writeParcelable(parcel, 6, this.zze, i, false);
        SafeParcelWriter.writeParcelable(parcel, 8, this.zzf, i, false);
        SafeParcelWriter.writeParcelable(parcel, 9, this.zzg, i, false);
        SafeParcelWriter.writeBoolean(parcel, 10, this.zzh);
        SafeParcelWriter.writeByteArray(parcel, 11, this.zzi, false);
        SafeParcelWriter.writeString(parcel, 12, this.zzj, false);
        SafeParcelWriter.writeInt(parcel, 13, this.zzk);
        SafeParcelWriter.writeString(parcel, 14, this.zzm, false);
        SafeParcelWriter.writeBundle(parcel, 15, this.zzo, false);
        SafeParcelWriter.writeInt(parcel, 16, this.zzl);
        SafeParcelWriter.writeByteArray(parcel, 17, this.zzn, false);
        SafeParcelWriter.finishObjectHeader(parcel, iBeginObjectHeader);
    }
}
