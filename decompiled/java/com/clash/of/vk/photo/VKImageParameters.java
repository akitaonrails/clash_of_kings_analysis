package com.clash.of.vk.photo;

import android.os.Parcel;
import android.os.Parcelable;
import com.clash.of.vk.VKObject;

/* JADX INFO: loaded from: classes.dex */
public class VKImageParameters extends VKObject implements Parcelable {
    public static final Parcelable.Creator<VKImageParameters> CREATOR = new Parcelable.Creator<VKImageParameters>() { // from class: com.clash.of.vk.photo.VKImageParameters.1
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // android.os.Parcelable.Creator
        public VKImageParameters createFromParcel(Parcel parcel) {
            return new VKImageParameters(parcel);
        }

        /* JADX WARN: Can't rename method to resolve collision */
        @Override // android.os.Parcelable.Creator
        public VKImageParameters[] newArray(int i) {
            return new VKImageParameters[i];
        }
    };
    public VKImageType mImageType;
    public float mJpegQuality;

    enum VKImageType {
        Jpg,
        Png
    }

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    public static VKImageParameters pngImage() {
        VKImageParameters vKImageParameters = new VKImageParameters();
        vKImageParameters.mImageType = VKImageType.Png;
        return vKImageParameters;
    }

    public static VKImageParameters jpgImage(float f) {
        VKImageParameters vKImageParameters = new VKImageParameters();
        vKImageParameters.mImageType = VKImageType.Jpg;
        vKImageParameters.mJpegQuality = f;
        return vKImageParameters;
    }

    /* JADX INFO: renamed from: com.clash.of.vk.photo.VKImageParameters$2, reason: invalid class name */
    static /* synthetic */ class AnonymousClass2 {
        static final /* synthetic */ int[] $SwitchMap$com$clash$of$vk$photo$VKImageParameters$VKImageType;

        static {
            int[] iArr = new int[VKImageType.values().length];
            $SwitchMap$com$clash$of$vk$photo$VKImageParameters$VKImageType = iArr;
            try {
                iArr[VKImageType.Jpg.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$com$clash$of$vk$photo$VKImageParameters$VKImageType[VKImageType.Png.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
        }
    }

    public String fileExtension() {
        int i = AnonymousClass2.$SwitchMap$com$clash$of$vk$photo$VKImageParameters$VKImageType[this.mImageType.ordinal()];
        if (i == 1) {
            return "jpg";
        }
        if (i == 2) {
            return "png";
        }
        return "file";
    }

    public String mimeType() {
        int i = AnonymousClass2.$SwitchMap$com$clash$of$vk$photo$VKImageParameters$VKImageType[this.mImageType.ordinal()];
        if (i == 1) {
            return "image/jpeg";
        }
        if (i == 2) {
            return "image/png";
        }
        return "application/octet-stream";
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        VKImageType vKImageType = this.mImageType;
        parcel.writeInt(vKImageType == null ? -1 : vKImageType.ordinal());
        parcel.writeFloat(this.mJpegQuality);
    }

    public VKImageParameters() {
        this.mImageType = VKImageType.Png;
    }

    private VKImageParameters(Parcel parcel) {
        this.mImageType = VKImageType.Png;
        int i = parcel.readInt();
        this.mImageType = i == -1 ? null : VKImageType.values()[i];
        this.mJpegQuality = parcel.readFloat();
    }
}
