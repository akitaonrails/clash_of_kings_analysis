package com.elex.chatservice.util.downzip;

import android.os.Parcel;
import android.os.Parcelable;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class DownLoadEntity implements Serializable, Parcelable {
    public static final Parcelable.Creator<DownLoadEntity> CREATOR = new Parcelable.Creator<DownLoadEntity>() { // from class: com.elex.chatservice.util.downzip.DownLoadEntity.1
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // android.os.Parcelable.Creator
        public DownLoadEntity createFromParcel(Parcel parcel) {
            String string = parcel.readString();
            String string2 = parcel.readString();
            int i = parcel.readInt();
            Status status = (Status) parcel.readValue(new ClassLoader() { // from class: com.elex.chatservice.util.downzip.DownLoadEntity.1.1
            });
            DownLoadEntity downLoadEntity = new DownLoadEntity(string, string2);
            downLoadEntity.setDownloadPercent(i);
            downLoadEntity.setStatus(status);
            return downLoadEntity;
        }

        /* JADX WARN: Can't rename method to resolve collision */
        @Override // android.os.Parcelable.Creator
        public DownLoadEntity[] newArray(int i) {
            return new DownLoadEntity[i];
        }
    };
    private String groupId;
    private String url;
    private int downloadPercent = 0;
    private Status status = Status.PENDING;

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    public DownLoadEntity(String str, String str2) {
        this.groupId = str;
        this.url = str2;
    }

    public String getGroupId() {
        return this.groupId;
    }

    public void setGroupId(String str) {
        this.groupId = str;
    }

    public String getUrl() {
        return this.url;
    }

    public void setUrl(String str) {
        this.url = str;
    }

    public int getDownloadPercent() {
        return this.downloadPercent;
    }

    public void setDownloadPercent(int i) {
        this.downloadPercent = i;
    }

    public Status getStatus() {
        return this.status;
    }

    public void setStatus(Status status) {
        this.status = status;
    }

    public String toString() {
        return this.groupId;
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeString(this.groupId);
        parcel.writeString(this.url);
        parcel.writeInt(this.downloadPercent);
        parcel.writeValue(this.status);
    }

    public enum Status {
        PENDING(1),
        WAITING(2),
        DOWNLOADING(3),
        PAUSED(4),
        FINISHED(5);

        private int value;

        Status(int i) {
            this.value = i;
        }

        public int getValue() {
            return this.value;
        }

        public static Status getByValue(int i) {
            if (i == 1) {
                return PENDING;
            }
            if (i == 2) {
                return WAITING;
            }
            if (i == 3) {
                return DOWNLOADING;
            }
            if (i == 4) {
                return PAUSED;
            }
            if (i == 5) {
                return FINISHED;
            }
            return PENDING;
        }
    }
}
