package com.google.android.gms.internal.contextmanager;

import android.os.Parcel;
import android.os.Parcelable;
import android.util.Log;
import com.google.android.gms.common.internal.Objects;
import com.google.android.gms.common.internal.Preconditions;
import com.google.android.gms.common.internal.safeparcel.AbstractSafeParcelable;
import com.google.android.gms.common.internal.safeparcel.SafeParcelWriter;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzaw extends AbstractSafeParcelable {
    public static final Parcelable.Creator<zzaw> CREATOR = new zzax();
    private zzdu zza = null;
    private byte[] zzb;

    public zzaw(byte[] bArr) {
        this.zzb = (byte[]) Preconditions.checkNotNull(bArr);
    }

    private final void zzb() {
        byte[] bArr;
        if (this.zza == null && (bArr = this.zzb) != null) {
            try {
                this.zza = zzdu.zzb(bArr, zzlp.zzb());
                this.zzb = null;
            } catch (zzmp e) {
                Log.e("ContextData", "Could not deserialize context bytes.", e);
                throw new IllegalStateException(e);
            }
        }
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (!(obj instanceof zzaw)) {
            return false;
        }
        zzaw zzawVar = (zzaw) obj;
        zzb();
        zzawVar.zzb();
        return zza().equals(zzawVar.zza()) && ((zzdu) Preconditions.checkNotNull(this.zza)).zzc().zza() == ((zzdu) Preconditions.checkNotNull(zzawVar.zza)).zzc().zza();
    }

    public final int hashCode() {
        zzb();
        return Objects.hashCode(zza(), Integer.valueOf(((zzdu) Preconditions.checkNotNull(this.zza)).zzc().zza()));
    }

    public final String toString() {
        zzb();
        Preconditions.checkNotNull(this.zza);
        return this.zza.toString();
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        int iBeginObjectHeader = SafeParcelWriter.beginObjectHeader(parcel);
        byte[] bArrZzt = this.zzb;
        if (bArrZzt == null) {
            bArrZzt = ((zzdu) Preconditions.checkNotNull(this.zza)).zzt();
        }
        SafeParcelWriter.writeByteArray(parcel, 2, bArrZzt, false);
        SafeParcelWriter.finishObjectHeader(parcel, iBeginObjectHeader);
    }

    public final String zza() {
        zzb();
        return ((zzdu) Preconditions.checkNotNull(this.zza)).zzd();
    }
}
