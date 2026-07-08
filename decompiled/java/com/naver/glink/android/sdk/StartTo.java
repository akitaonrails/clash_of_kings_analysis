package com.naver.glink.android.sdk;

import android.os.Parcel;
import android.os.Parcelable;
import com.naver.glink.android.sdk.ui.tabs.Tab;

/* JADX INFO: loaded from: classes5.dex */
public class StartTo implements Parcelable {
    public static final Parcelable.Creator<StartTo> CREATOR = new Parcelable.Creator<StartTo>() { // from class: com.naver.glink.android.sdk.StartTo.1
        @Override // android.os.Parcelable.Creator
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public StartTo createFromParcel(Parcel parcel) {
            return new StartTo(Tab.Type.values()[parcel.readInt()], parcel.readInt(), parcel.readInt());
        }

        @Override // android.os.Parcelable.Creator
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public StartTo[] newArray(int i) {
            return new StartTo[i];
        }
    };

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public final Tab.Type f93a;
    public final int b;
    public final int c;

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    private StartTo(Tab.Type type, int i, int i2) {
        this.f93a = type;
        this.b = i;
        this.c = i2;
    }

    public static StartTo a(Tab.Type type) {
        return new StartTo(type, -1, -1);
    }

    static StartTo a(int i) {
        return new StartTo(Tab.Type.MENU, i, -1);
    }

    static StartTo b(int i) {
        return new StartTo(Tab.Type.HOME, -1, i);
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeInt(this.f93a.ordinal());
        parcel.writeInt(this.b);
        parcel.writeInt(this.c);
    }
}
