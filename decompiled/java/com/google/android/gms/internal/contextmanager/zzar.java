package com.google.android.gms.internal.contextmanager;

import android.os.Parcel;
import android.os.Parcelable;
import com.google.android.gms.awareness.state.TimeIntervals;
import com.google.android.gms.common.internal.safeparcel.AbstractSafeParcelable;
import com.google.android.gms.common.internal.safeparcel.SafeParcelWriter;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzar extends AbstractSafeParcelable implements TimeIntervals {
    public static final Parcelable.Creator<zzar> CREATOR = new zzas();
    private final int[] zza;

    public zzar(int[] iArr) {
        this.zza = iArr;
    }

    @Override // com.google.android.gms.awareness.state.TimeIntervals
    public final int[] getTimeIntervals() {
        return this.zza;
    }

    @Override // com.google.android.gms.awareness.state.TimeIntervals
    public final boolean hasTimeInterval(int i) {
        int[] iArr = this.zza;
        if (iArr == null) {
            return false;
        }
        for (int i2 : iArr) {
            if (i2 == i) {
                return true;
            }
        }
        return false;
    }

    public final String toString() {
        StringBuilder sb = new StringBuilder("TimeIntervals=");
        if (this.zza == null) {
            sb.append("unknown");
        } else {
            sb.append("[");
            int[] iArr = this.zza;
            int length = iArr.length;
            boolean z = true;
            int i = 0;
            while (i < length) {
                int i2 = iArr[i];
                if (!z) {
                    sb.append(", ");
                }
                sb.append(i2);
                i++;
                z = false;
            }
            sb.append("]");
        }
        return sb.toString();
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        int iBeginObjectHeader = SafeParcelWriter.beginObjectHeader(parcel);
        SafeParcelWriter.writeIntArray(parcel, 2, this.zza, false);
        SafeParcelWriter.finishObjectHeader(parcel, iBeginObjectHeader);
    }
}
