package com.naver.glink.android.sdk.ui.write.model;

import android.net.Uri;
import android.os.Parcel;
import android.os.Parcelable;
import com.naver.glink.android.sdk.a.m;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.request.VideoUploadRequests;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class VideoAttachment extends Attachment {
    public static final Parcelable.Creator<VideoAttachment> CREATOR = new Parcelable.Creator<VideoAttachment>() { // from class: com.naver.glink.android.sdk.ui.write.model.VideoAttachment.1
        @Override // android.os.Parcelable.Creator
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public VideoAttachment createFromParcel(Parcel parcel) {
            return new VideoAttachment((Uri) parcel.readParcelable(getClass().getClassLoader()));
        }

        @Override // android.os.Parcelable.Creator
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public VideoAttachment[] newArray(int i) {
            return new VideoAttachment[i];
        }
    };
    public final Uri d;

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    public VideoAttachment(Uri uri) {
        super((Responses.Property.ResolvedArticle) null);
        this.d = uri;
    }

    VideoAttachment(Responses.Property.ResolvedArticle resolvedArticle) {
        super(resolvedArticle);
        this.d = null;
    }

    VideoAttachment(Map<String, Object> map) {
        super(map);
        this.d = null;
    }

    public String c() {
        if (this.c == null) {
            return null;
        }
        return this.c.get("vId") + "";
    }

    public String d() {
        if (this.c == null) {
            return null;
        }
        return this.c.get("logoImage") + "";
    }

    public Uri e() {
        Uri uri = this.d;
        if (uri != null) {
            return uri;
        }
        if (this.b != null) {
            return Uri.parse(this.b.thumbnail);
        }
        if (this.c == null) {
            return null;
        }
        return Uri.parse(this.c.get("logoImage") + "");
    }

    @Override // com.naver.glink.android.sdk.ui.write.model.Content
    Map<String, Object> b() {
        if (this.f520a != null) {
            if (this.f520a instanceof Responses.AttachMovieResponse) {
                Responses.AttachMovieResponse attachMovieResponse = (Responses.AttachMovieResponse) this.f520a;
                HashMap map = new HashMap();
                map.put("mediaType", "MOVIE");
                map.put("htmlTag", m.b(attachMovieResponse.movieHtmlTag));
                map.put("param", m.b(attachMovieResponse.attachmovielist));
                return map;
            }
            if (this.f520a instanceof VideoUploadRequests.VideoInfoResponse) {
                VideoUploadRequests.VideoInfoResponse videoInfoResponse = (VideoUploadRequests.VideoInfoResponse) this.f520a;
                HashMap map2 = new HashMap();
                map2.put("type", "video");
                map2.put("vId", m.b(videoInfoResponse.data.videoId));
                map2.put("authFlag", m.b("N"));
                map2.put("sourceWidth", m.b(videoInfoResponse.data.sourceWidth));
                map2.put("sourceHeight", m.b(videoInfoResponse.data.sourceHeight));
                map2.put("originalWidth", m.b(videoInfoResponse.data.sourceWidth));
                map2.put("originalHeight", m.b(videoInfoResponse.data.sourceHeight));
                map2.put("fileSize", m.b(videoInfoResponse.data.fileSize));
                map2.put("playTime", m.b(videoInfoResponse.data.playTime));
                map2.put("logoImage", m.b(videoInfoResponse.data.logoImage));
                return map2;
            }
            return new HashMap();
        }
        return super.b();
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeParcelable(this.d, i);
    }
}
