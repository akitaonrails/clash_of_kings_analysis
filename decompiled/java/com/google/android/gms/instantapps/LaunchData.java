package com.google.android.gms.instantapps;

import android.content.Intent;
import android.graphics.Bitmap;
import android.os.Parcel;
import android.os.Parcelable;
import com.google.android.gms.common.data.BitmapTeleporter;
import com.google.android.gms.common.internal.safeparcel.AbstractSafeParcelable;
import com.google.android.gms.common.internal.safeparcel.SafeParcelWriter;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes3.dex */
public class LaunchData extends AbstractSafeParcelable {
    public static final Parcelable.Creator<LaunchData> CREATOR = new zzj();
    final BitmapTeleporter zza;
    private final Intent zzb;
    private final String zzc;
    private final String zzd;
    private final Bitmap zze;

    public LaunchData(Intent intent, String str, String str2, BitmapTeleporter bitmapTeleporter) {
        this.zzb = intent;
        this.zzc = str;
        this.zzd = str2;
        this.zza = bitmapTeleporter;
        this.zze = bitmapTeleporter != null ? bitmapTeleporter.get() : null;
    }

    public Bitmap getApplicationIcon() {
        return this.zze;
    }

    public String getApplicationLabel() {
        return this.zzd;
    }

    public Intent getIntent() {
        return this.zzb;
    }

    public String getPackageName() {
        return this.zzc;
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        int iBeginObjectHeader = SafeParcelWriter.beginObjectHeader(parcel);
        SafeParcelWriter.writeParcelable(parcel, 2, getIntent(), i, false);
        SafeParcelWriter.writeString(parcel, 3, getPackageName(), false);
        SafeParcelWriter.writeString(parcel, 4, getApplicationLabel(), false);
        SafeParcelWriter.writeParcelable(parcel, 5, this.zza, i, false);
        SafeParcelWriter.finishObjectHeader(parcel, iBeginObjectHeader);
    }
}
