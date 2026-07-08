package com.google.android.gms.internal.contextmanager;

import android.os.Parcel;
import android.os.Parcelable;
import com.google.android.gms.common.internal.safeparcel.AbstractSafeParcelable;
import com.google.android.gms.common.internal.safeparcel.SafeParcelWriter;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzt extends AbstractSafeParcelable {
    public static final Parcelable.Creator<zzt> CREATOR = new zzu();
    private final int zza;
    private final int zzb;

    public zzt(int i, int i2) {
        this.zza = i;
        this.zzb = i2;
    }

    public final String toString() {
        String string = Integer.toString(this.zza);
        String string2 = Integer.toString(this.zzb);
        StringBuilder sb = new StringBuilder(String.valueOf(string).length() + 41 + String.valueOf(string2).length());
        sb.append("ConnectionState = ");
        sb.append(string);
        sb.append(" NetworkMeteredState = ");
        sb.append(string2);
        return sb.toString();
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        int iBeginObjectHeader = SafeParcelWriter.beginObjectHeader(parcel);
        SafeParcelWriter.writeInt(parcel, 2, this.zza);
        SafeParcelWriter.writeInt(parcel, 3, this.zzb);
        SafeParcelWriter.finishObjectHeader(parcel, iBeginObjectHeader);
    }
}
