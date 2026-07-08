package com.google.android.gms.internal.contextmanager;

import android.os.Parcel;
import android.os.Parcelable;
import com.google.android.gms.awareness.fence.FenceQueryRequest;
import com.google.android.gms.common.internal.safeparcel.SafeParcelWriter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbm extends FenceQueryRequest {
    public static final Parcelable.Creator<zzbm> CREATOR = new zzbn();
    public final zzbl zza;

    public zzbm() {
        this.zza = new zzbl(1, null);
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        int iBeginObjectHeader = SafeParcelWriter.beginObjectHeader(parcel);
        SafeParcelWriter.writeParcelable(parcel, 2, this.zza, i, false);
        SafeParcelWriter.finishObjectHeader(parcel, iBeginObjectHeader);
    }

    zzbm(zzbl zzblVar) {
        this.zza = zzblVar;
    }

    public zzbm(Collection<String> collection) {
        this.zza = new zzbl(2, new ArrayList(collection));
    }

    public zzbm(String... strArr) {
        this.zza = new zzbl(2, Arrays.asList(strArr));
    }
}
