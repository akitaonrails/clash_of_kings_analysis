package com.google.android.gms.internal.contextmanager;

import android.os.Parcel;
import android.os.Parcelable;
import com.google.android.gms.common.internal.Objects;
import com.google.android.gms.common.internal.safeparcel.AbstractSafeParcelable;
import com.google.android.gms.common.internal.safeparcel.SafeParcelWriter;
import java.util.ArrayList;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzao extends AbstractSafeParcelable {
    public static final Parcelable.Creator<zzao> CREATOR = new zzap();
    private final int zza;
    private final ArrayList<zzo> zzb;
    private final int zzc;

    public zzao(int i, ArrayList<zzo> arrayList) {
        this.zza = i;
        this.zzb = arrayList;
        this.zzc = 0;
    }

    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (!(obj instanceof zzao)) {
            return false;
        }
        zzao zzaoVar = (zzao) obj;
        if (this.zzc != zzaoVar.zzc || this.zza != zzaoVar.zza) {
            return false;
        }
        ArrayList<zzo> arrayList = zzaoVar.zzb;
        ArrayList<zzo> arrayList2 = this.zzb;
        if ((arrayList2 == null) ^ (arrayList == null)) {
            return false;
        }
        if (arrayList2 != null) {
            if (arrayList2.size() != arrayList.size()) {
                return false;
            }
            ArrayList<zzo> arrayList3 = this.zzb;
            int size = arrayList3.size();
            int i = 0;
            while (i < size) {
                int i2 = i + 1;
                if (!arrayList.contains(arrayList3.get(i))) {
                    return false;
                }
                i = i2;
            }
        }
        return true;
    }

    public final int hashCode() {
        int iHashCode;
        ArrayList<zzo> arrayList = this.zzb;
        if (arrayList != null) {
            int size = arrayList.size();
            iHashCode = 0;
            for (int i = 0; i < size; i++) {
                iHashCode += arrayList.get(i).hashCode() * 13;
            }
        } else {
            iHashCode = 0;
        }
        return Objects.hashCode(Integer.valueOf(this.zza), Integer.valueOf(iHashCode), Integer.valueOf(this.zzc));
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        int iBeginObjectHeader = SafeParcelWriter.beginObjectHeader(parcel);
        SafeParcelWriter.writeInt(parcel, 2, this.zza);
        SafeParcelWriter.writeTypedList(parcel, 3, this.zzb, false);
        SafeParcelWriter.writeInt(parcel, 4, this.zzc);
        SafeParcelWriter.finishObjectHeader(parcel, iBeginObjectHeader);
    }

    public zzao(int i, ArrayList<zzo> arrayList, int i2) {
        this.zza = i;
        this.zzb = arrayList;
        this.zzc = i2;
    }
}
