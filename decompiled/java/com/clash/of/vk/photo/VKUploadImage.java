package com.clash.of.vk.photo;

import android.content.Context;
import android.graphics.Bitmap;
import android.os.Parcel;
import android.os.Parcelable;
import android.util.Log;
import com.clash.of.vk.VKObject;
import com.clash.of.vk.photo.VKImageParameters;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import org.hcg.IF.IF;

/* JADX INFO: loaded from: classes.dex */
public class VKUploadImage extends VKObject implements Parcelable {
    public static final Parcelable.Creator<VKUploadImage> CREATOR = new Parcelable.Creator<VKUploadImage>() { // from class: com.clash.of.vk.photo.VKUploadImage.1
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // android.os.Parcelable.Creator
        public VKUploadImage createFromParcel(Parcel parcel) {
            return new VKUploadImage(parcel);
        }

        /* JADX WARN: Can't rename method to resolve collision */
        @Override // android.os.Parcelable.Creator
        public VKUploadImage[] newArray(int i) {
            return new VKUploadImage[i];
        }
    };
    public final Bitmap mImageData;
    public final VKImageParameters mParameters;

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    public VKUploadImage(Bitmap bitmap, VKImageParameters vKImageParameters) {
        this.mImageData = bitmap;
        this.mParameters = vKImageParameters;
    }

    public File getTmpFile() {
        File externalCacheDir;
        Context applicationContext = IF.getContext().getApplicationContext();
        File fileCreateTempFile = null;
        if (applicationContext != null) {
            externalCacheDir = applicationContext.getExternalCacheDir();
            if (externalCacheDir == null || !externalCacheDir.canWrite()) {
                externalCacheDir = applicationContext.getCacheDir();
            }
        } else {
            externalCacheDir = null;
        }
        try {
            fileCreateTempFile = File.createTempFile("tmpImg", String.format(".%s", this.mParameters.fileExtension()), externalCacheDir);
            FileOutputStream fileOutputStream = new FileOutputStream(fileCreateTempFile);
            if (this.mParameters.mImageType == VKImageParameters.VKImageType.Png) {
                this.mImageData.compress(Bitmap.CompressFormat.PNG, 100, fileOutputStream);
            } else {
                this.mImageData.compress(Bitmap.CompressFormat.JPEG, (int) (this.mParameters.mJpegQuality * 100.0f), fileOutputStream);
            }
            fileOutputStream.close();
        } catch (IOException e) {
            Log.d("VkUploadImage", "IOException" + e.getMessage());
        }
        return fileCreateTempFile;
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeParcelable(this.mImageData, 0);
        parcel.writeParcelable(this.mParameters, 0);
    }

    private VKUploadImage(Parcel parcel) {
        this.mImageData = (Bitmap) parcel.readParcelable(Bitmap.class.getClassLoader());
        this.mParameters = (VKImageParameters) parcel.readParcelable(VKImageParameters.class.getClassLoader());
    }
}
