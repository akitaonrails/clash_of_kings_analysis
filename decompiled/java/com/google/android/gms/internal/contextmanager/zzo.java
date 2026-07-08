package com.google.android.gms.internal.contextmanager;

import android.os.Parcel;
import android.os.Parcelable;
import android.text.TextUtils;
import com.amazonaws.services.s3.internal.Constants;
import com.google.android.gms.awareness.state.BeaconState;
import com.google.android.gms.common.internal.Objects;
import com.google.android.gms.common.internal.Preconditions;
import com.google.android.gms.common.internal.safeparcel.SafeParcelWriter;
import java.util.Arrays;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzo extends BeaconState.TypeFilter {
    public static final Parcelable.Creator<zzo> CREATOR = new zzat();
    private final zzdj zza;

    public zzo(String str, String str2) {
        zzdi zzdiVarZza = zzdj.zza();
        zzdiVarZza.zzb(Preconditions.checkNotEmpty(str));
        zzdiVarZza.zzc(Preconditions.checkNotEmpty(str2));
        this.zza = zzdiVarZza.zzs();
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (!(obj instanceof zzo)) {
            return false;
        }
        zzo zzoVar = (zzo) obj;
        return TextUtils.equals(zzb(), zzoVar.zzb()) && TextUtils.equals(zzc(), zzoVar.zzc()) && Arrays.equals(zzd(), zzoVar.zzd());
    }

    public final int hashCode() {
        return Objects.hashCode(zzb(), zzc(), Integer.valueOf(zzd() == null ? 0 : Arrays.hashCode(zzd())));
    }

    public final String toString() {
        byte[] bArrZzd = zzd();
        String strZzb = zzb();
        String strZzc = zzc();
        String str = bArrZzd == null ? Constants.NULL_VERSION_ID : new String(bArrZzd);
        StringBuilder sb = new StringBuilder(String.valueOf(strZzb).length() + 4 + String.valueOf(strZzc).length() + str.length());
        sb.append("(");
        sb.append(strZzb);
        sb.append(",");
        sb.append(strZzc);
        sb.append(",");
        sb.append(str);
        sb.append(")");
        return sb.toString();
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        int iBeginObjectHeader = SafeParcelWriter.beginObjectHeader(parcel);
        SafeParcelWriter.writeByteArray(parcel, 2, this.zza.zzt(), false);
        SafeParcelWriter.finishObjectHeader(parcel, iBeginObjectHeader);
    }

    public final zzdj zza() {
        return this.zza;
    }

    public final String zzb() {
        zzdj zzdjVar = this.zza;
        if (zzdjVar == null) {
            return null;
        }
        return zzdjVar.zze();
    }

    public final String zzc() {
        zzdj zzdjVar = this.zza;
        if (zzdjVar == null) {
            return null;
        }
        return zzdjVar.zzg();
    }

    public final byte[] zzd() {
        zzdj zzdjVar = this.zza;
        if (zzdjVar == null || zzdjVar.zzd().zzd() == 0) {
            return null;
        }
        return this.zza.zzd().zzq();
    }

    public zzo(String str, String str2, byte[] bArr) {
        zzdi zzdiVarZza = zzdj.zza();
        zzdiVarZza.zzb(Preconditions.checkNotEmpty(str));
        zzdiVarZza.zzc(Preconditions.checkNotEmpty(str2));
        zzdiVarZza.zza(zzld.zzm(bArr));
        this.zza = zzdiVarZza.zzs();
    }

    zzo(byte[] bArr) {
        zzdj zzdjVarZzc;
        try {
            zzdjVarZzc = zzdj.zzc(bArr, zzlp.zzb());
        } catch (zzmp unused) {
            zzj.zza("BeaconStateImpl", "Could not deserialize BeaconFence.BeaconTypeFilter");
            zzdjVarZzc = null;
        }
        this.zza = (zzdj) Preconditions.checkNotNull(zzdjVarZzc);
    }
}
