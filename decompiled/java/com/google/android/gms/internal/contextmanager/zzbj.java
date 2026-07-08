package com.google.android.gms.internal.contextmanager;

import android.os.Parcel;
import android.os.Parcelable;
import com.google.android.gms.awareness.fence.AwarenessFence;
import com.google.android.gms.common.internal.Preconditions;
import com.google.android.gms.common.internal.safeparcel.SafeParcelWriter;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Iterator;
import java.util.List;
import javax.annotation.Nullable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbj extends AwarenessFence {
    public static final Parcelable.Creator<zzbj> CREATOR = new zzbk();

    @Nullable
    private zzeg zza;

    @Nullable
    private byte[] zzb;

    public zzbj(zzeg zzegVar) {
        this.zza = (zzeg) Preconditions.checkNotNull(zzegVar);
        this.zzb = null;
        zzl();
    }

    public static zzbj zza(zzaz zzazVar) {
        Preconditions.checkNotNull(zzazVar);
        zzec zzecVarZza = zzeg.zza();
        zzecVarZza.zzk(zzef.ACTIVITY_FENCE);
        zzecVarZza.zzc(zzazVar.zzb());
        return new zzbj(zzecVarZza.zzs());
    }

    public static zzbj zzb(zzba zzbaVar) {
        Preconditions.checkNotNull(zzbaVar);
        zzec zzecVarZza = zzeg.zza();
        zzecVarZza.zzk(zzef.AUDIO_STATE_FENCE);
        zzecVarZza.zzd(zzbaVar.zzd());
        return new zzbj(zzecVarZza.zzs());
    }

    public static zzbj zzc(zzbe zzbeVar) {
        Preconditions.checkNotNull(zzbeVar);
        zzec zzecVarZza = zzeg.zza();
        zzecVarZza.zzk(zzef.BEACON_FENCE);
        zzecVarZza.zze(zzbeVar.zzd());
        return new zzbj(zzecVarZza.zzs());
    }

    public static zzbj zzd(zzbx zzbxVar) {
        Preconditions.checkNotNull(zzbxVar);
        zzec zzecVarZza = zzeg.zza();
        zzecVarZza.zzk(zzef.LOCATION_FENCE);
        zzecVarZza.zzg(zzbxVar.zzd());
        return new zzbj(zzecVarZza.zzs());
    }

    public static zzbj zze(zzbz zzbzVar) {
        Preconditions.checkNotNull(zzbzVar);
        zzec zzecVarZza = zzeg.zza();
        zzecVarZza.zzk(zzef.SUN_STATE_FENCE);
        zzecVarZza.zzh(zzbzVar.zzc());
        return new zzbj(zzecVarZza.zzs());
    }

    public static zzbj zzf(zzca zzcaVar) {
        zzec zzecVarZza;
        Preconditions.checkNotNull(zzcaVar);
        if (zzcaVar.zzd().zzi()) {
            zzecVarZza = zzeg.zza();
            zzecVarZza.zzk(zzef.LOCAL_TIME_FENCE);
            zzecVarZza.zzf(zzcaVar.zzd());
        } else {
            zzecVarZza = zzeg.zza();
            zzecVarZza.zzk(zzef.TIME_FENCE);
            zzecVarZza.zzi(zzcaVar.zzd());
        }
        return new zzbj(zzecVarZza.zzs());
    }

    public static zzbj zzg(Collection<zzbj> collection) {
        Preconditions.checkNotNull(collection);
        Preconditions.checkArgument(!collection.isEmpty());
        zzec zzecVarZza = zzeg.zza();
        zzecVarZza.zzk(zzef.AND);
        zzecVarZza.zza(zzj(collection));
        return new zzbj(zzecVarZza.zzs());
    }

    public static zzbj zzh(Collection<zzbj> collection) {
        Preconditions.checkNotNull(collection);
        Preconditions.checkArgument(!collection.isEmpty());
        zzec zzecVarZza = zzeg.zza();
        zzecVarZza.zzk(zzef.OR);
        zzecVarZza.zza(zzj(collection));
        return new zzbj(zzecVarZza.zzs());
    }

    private static List<zzeg> zzj(Collection<zzbj> collection) {
        ArrayList arrayList = new ArrayList(collection.size());
        Iterator<zzbj> it = collection.iterator();
        while (it.hasNext()) {
            arrayList.add(it.next().zzi());
        }
        return arrayList;
    }

    private final void zzk() {
        if (this.zza == null) {
            try {
                this.zza = zzeg.zzc((byte[]) Preconditions.checkNotNull(this.zzb), zzlp.zzb());
                this.zzb = null;
            } catch (zzmp e) {
                zzj.zzb("ContextFenceStub", "Could not deserialize context fence bytes.", e);
                throw new IllegalStateException(e);
            }
        }
        zzl();
    }

    private final void zzl() {
        zzeg zzegVar = this.zza;
        if (zzegVar != null || this.zzb == null) {
            if (zzegVar == null || this.zzb != null) {
                if (zzegVar != null && this.zzb != null) {
                    throw new IllegalStateException("Invalid internal representation - full");
                }
                if (zzegVar != null || this.zzb != null) {
                    throw new IllegalStateException("Impossible");
                }
                throw new IllegalStateException("Invalid internal representation - empty");
            }
        }
    }

    public final String toString() {
        zzk();
        return ((zzeg) Preconditions.checkNotNull(this.zza)).toString();
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        int iBeginObjectHeader = SafeParcelWriter.beginObjectHeader(parcel);
        byte[] bArrZzt = this.zzb;
        if (bArrZzt == null) {
            bArrZzt = ((zzeg) Preconditions.checkNotNull(this.zza)).zzt();
        }
        SafeParcelWriter.writeByteArray(parcel, 2, bArrZzt, false);
        SafeParcelWriter.finishObjectHeader(parcel, iBeginObjectHeader);
    }

    public final zzeg zzi() {
        zzk();
        return (zzeg) Preconditions.checkNotNull(this.zza);
    }

    public zzbj(byte[] bArr) {
        this.zza = null;
        this.zzb = bArr;
        zzl();
    }
}
