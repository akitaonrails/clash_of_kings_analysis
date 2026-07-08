package com.naver.glink.android.sdk.ui.write.model;

import android.net.Uri;
import android.os.Parcel;
import android.os.Parcelable;
import android.text.TextUtils;
import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.facebook.share.internal.ShareConstants;
import com.naver.glink.android.sdk.a.m;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.c;
import java.util.HashMap;
import java.util.Map;
import org.apache.http.cookie.ClientCookie;

/* JADX INFO: loaded from: classes5.dex */
public class ImageAttachment extends Attachment {
    public static final Parcelable.Creator<ImageAttachment> CREATOR = new Parcelable.Creator<ImageAttachment>() { // from class: com.naver.glink.android.sdk.ui.write.model.ImageAttachment.1
        @Override // android.os.Parcelable.Creator
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public ImageAttachment createFromParcel(Parcel parcel) {
            return new ImageAttachment((Uri) parcel.readParcelable(getClass().getClassLoader()));
        }

        @Override // android.os.Parcelable.Creator
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public ImageAttachment[] newArray(int i) {
            return new ImageAttachment[i];
        }
    };
    public final Uri d;

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    public ImageAttachment(Uri uri) {
        super((Responses.Property.ResolvedArticle) null);
        this.d = uri;
    }

    public ImageAttachment(Responses.Property.ResolvedArticle resolvedArticle) {
        super(resolvedArticle);
        this.d = null;
    }

    public ImageAttachment(Map<String, Object> map) {
        super(map);
        this.d = null;
    }

    public int c() {
        if (this.c == null) {
            return 0;
        }
        Object obj = this.c.get(ViewHierarchyConstants.DIMENSION_WIDTH_KEY);
        if (obj instanceof Integer) {
            return ((Integer) obj).intValue();
        }
        return 0;
    }

    public int d() {
        if (this.c == null) {
            return 0;
        }
        Object obj = this.c.get(ViewHierarchyConstants.DIMENSION_HEIGHT_KEY);
        if (obj instanceof Integer) {
            return ((Integer) obj).intValue();
        }
        return 0;
    }

    public int e() {
        if (this.c == null) {
            return 0;
        }
        Object obj = this.c.get("animatedCnt");
        if (obj instanceof Integer) {
            return ((Integer) obj).intValue();
        }
        return 0;
    }

    public boolean f() {
        return e() > 1;
    }

    private Uri a(String str) {
        String str2;
        if (this.c == null) {
            return null;
        }
        if (TextUtils.isEmpty(str)) {
            str2 = "";
        } else {
            str2 = "?type=" + str;
        }
        return Uri.parse(c.d().c.f + this.c.get("thumbnail") + str2);
    }

    public Uri g() {
        return a("wa1280");
    }

    public Uri h() {
        return a("w968");
    }

    public Uri i() {
        Uri uri = this.d;
        if (uri != null) {
            return uri;
        }
        if (this.b != null) {
            return Uri.parse(this.b.thumbnail.replace("type=f1", "type=s3"));
        }
        if (this.c != null) {
            return a("w968");
        }
        return null;
    }

    @Override // com.naver.glink.android.sdk.ui.write.model.Content
    Map<String, Object> b() {
        if (this.f520a != null) {
            if (this.f520a instanceof Responses.AttachImageResponse) {
                Responses.AttachImageResponse attachImageResponse = (Responses.AttachImageResponse) this.f520a;
                HashMap map = new HashMap();
                map.put("mediaType", ShareConstants.IMAGE_URL);
                map.put("htmlTag", m.b(attachImageResponse.imageHtmlTag));
                map.put("param", m.b(attachImageResponse.attachfiles));
                return map;
            }
            GResponses.AttachImageResponse attachImageResponse2 = (GResponses.AttachImageResponse) this.f520a;
            HashMap map2 = new HashMap();
            map2.put("type", "photo");
            map2.put("url", attachImageResponse2.url);
            map2.put(ClientCookie.PATH_ATTR, attachImageResponse2.path);
            map2.put("fileName", attachImageResponse2.fileName);
            map2.put(ViewHierarchyConstants.DIMENSION_WIDTH_KEY, Integer.valueOf(attachImageResponse2.width));
            map2.put(ViewHierarchyConstants.DIMENSION_HEIGHT_KEY, Integer.valueOf(attachImageResponse2.height));
            map2.put("colorSpace", attachImageResponse2.colorSpace);
            map2.put("fileSize", Integer.valueOf(attachImageResponse2.fileSize));
            map2.put("thumbnail", attachImageResponse2.thumbnail);
            map2.put("animatedCnt", Integer.valueOf(attachImageResponse2.animatedCnt));
            return map2;
        }
        return super.b();
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeParcelable(this.d, i);
    }
}
