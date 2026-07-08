package com.sina.weibo.sdk.api;

import android.graphics.Bitmap;
import android.os.Parcel;
import android.os.Parcelable;
import com.sina.weibo.sdk.m;
import com.sina.weibo.sdk.n;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.util.Arrays;
import sfs2x.client.requests.BanUserRequest;

/* JADX INFO: loaded from: classes5.dex */
public class ImageObject extends MediaObject {
    private static final int CONTENT_LENGTH_LIMIT = 204800;
    private static final int PATH_LENGTH_LIMIT = 512;
    private static final long serialVersionUID = 8760548583231081050L;
    public byte[] imageData;
    public String imagePath;
    private static final String TAG = n.b;
    public static final Parcelable.Creator<ImageObject> CREATOR = new Parcelable.Creator<ImageObject>() { // from class: com.sina.weibo.sdk.api.ImageObject.1
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // android.os.Parcelable.Creator
        public ImageObject createFromParcel(Parcel parcel) {
            return new ImageObject(parcel);
        }

        /* JADX WARN: Can't rename method to resolve collision */
        @Override // android.os.Parcelable.Creator
        public ImageObject[] newArray(int i) {
            return new ImageObject[i];
        }
    };

    public ImageObject() {
    }

    private int getFileSize(String str) {
        if (str == null || str.length() == 0) {
            return 0;
        }
        File file = new File(str);
        if (file.exists()) {
            return (int) file.length();
        }
        return 0;
    }

    public static boolean isSafeContentBitmap(Bitmap bitmap) {
        try {
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            try {
                bitmap.compress(Bitmap.CompressFormat.JPEG, 85, byteArrayOutputStream);
                int length = byteArrayOutputStream.toByteArray().length;
                boolean z = length > 0 && length < CONTENT_LENGTH_LIMIT;
                byteArrayOutputStream.close();
                return z;
            } finally {
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean checkArgs() {
        String str;
        int fileSize;
        byte[] bArr = this.imageData;
        if ((bArr == null || bArr.length == 0) && ((str = this.imagePath) == null || str.length() == 0)) {
            n.a(TAG, "checkArgs fail, all arguments are null", null);
            return false;
        }
        byte[] bArr2 = this.imageData;
        if (bArr2 != null && bArr2.length > CONTENT_LENGTH_LIMIT) {
            n.a(TAG, "checkArgs fail, content is too large " + this.imageData.length + BanUserRequest.KEY_BAN_MODE, null);
            return false;
        }
        String str2 = this.imagePath;
        if (str2 != null && str2.length() > 512) {
            n.a(TAG, "checkArgs fail, path is invalid", null);
            return false;
        }
        String str3 = this.imagePath;
        if (str3 == null || (fileSize = getFileSize(str3)) <= CONTENT_LENGTH_LIMIT) {
            return true;
        }
        n.a(TAG, "checkArgs fail, image content is too large " + fileSize + BanUserRequest.KEY_BAN_MODE, null);
        return false;
    }

    @Override // com.sina.weibo.sdk.api.MediaObject, android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    public void setImageData(Bitmap bitmap) {
        try {
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            bitmap.compress(Bitmap.CompressFormat.JPEG, 85, byteArrayOutputStream);
            this.imageData = byteArrayOutputStream.toByteArray();
            byteArrayOutputStream.close();
        } catch (Exception e) {
            n.a(TAG, "ImageObject", e);
        }
    }

    public void setImagePath(String str) {
        this.imagePath = str;
    }

    @Override // com.sina.weibo.sdk.api.MediaObject
    public String toString() {
        StringBuilder sb = new StringBuilder();
        sb.append("ImageObject{imageData=");
        sb.append(Arrays.toString(this.imageData));
        sb.append(", imagePath='");
        StringBuilder sbA = m.a(m.a(m.a(m.a(m.a(m.a(sb, this.imagePath, '\'', ", actionUrl='"), this.actionUrl, '\'', ", schema='"), this.schema, '\'', ", identify='"), this.identify, '\'', ", title='"), this.title, '\'', ", description='"), this.description, '\'', ", thumbData=");
        sbA.append(Arrays.toString(this.thumbData));
        sbA.append(DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE);
        return sbA.toString();
    }

    @Override // com.sina.weibo.sdk.api.MediaObject, android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeByteArray(this.imageData);
        parcel.writeString(this.imagePath);
    }

    public ImageObject(Parcel parcel) {
        this.imageData = parcel.createByteArray();
        this.imagePath = parcel.readString();
    }
}
