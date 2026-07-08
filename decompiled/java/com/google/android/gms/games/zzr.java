package com.google.android.gms.games;

import android.net.Uri;
import android.os.Parcel;

/* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
/* JADX INFO: loaded from: classes3.dex */
final class zzr extends zzs {
    zzr() {
    }

    @Override // com.google.android.gms.games.zzs, android.os.Parcelable.Creator
    public final /* bridge */ /* synthetic */ Object createFromParcel(Parcel parcel) {
        return createFromParcel(parcel);
    }

    @Override // com.google.android.gms.games.zzs
    /* JADX INFO: renamed from: zza */
    public final PlayerEntity createFromParcel(Parcel parcel) {
        if (PlayerEntity.zzp(PlayerEntity.getUnparcelClientVersion()) || PlayerEntity.canUnparcelSafely(PlayerEntity.class.getCanonicalName())) {
            return super.createFromParcel(parcel);
        }
        String string = parcel.readString();
        String string2 = parcel.readString();
        String string3 = parcel.readString();
        String string4 = parcel.readString();
        return new PlayerEntity(string, string2, string3 == null ? null : Uri.parse(string3), string4 == null ? null : Uri.parse(string4), parcel.readLong(), -1, -1L, null, null, null, null, null, true, false, parcel.readString(), parcel.readString(), null, null, null, null, -1L, null, null, false, null);
    }
}
