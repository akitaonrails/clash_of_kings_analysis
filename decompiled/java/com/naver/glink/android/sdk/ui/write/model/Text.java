package com.naver.glink.android.sdk.ui.write.model;

import android.os.Parcel;
import android.os.Parcelable;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.c;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class Text extends Content {
    public static final Parcelable.Creator<Text> CREATOR = new Parcelable.Creator<Text>() { // from class: com.naver.glink.android.sdk.ui.write.model.Text.1
        @Override // android.os.Parcelable.Creator
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public Text createFromParcel(Parcel parcel) {
            return new Text(parcel.readString());
        }

        @Override // android.os.Parcelable.Creator
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public Text[] newArray(int i) {
            return new Text[i];
        }
    };

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    String f521a;

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    public Text(String str) {
        super((Responses.Property.ResolvedArticle) null);
        this.f521a = str;
    }

    public Text(Responses.Property.ResolvedArticle resolvedArticle) {
        super(resolvedArticle);
        this.f521a = resolvedArticle.htmlTag;
    }

    public Text(Map<String, Object> map) {
        super(map);
        this.f521a = (String) map.get("content");
    }

    public String a() {
        return this.f521a;
    }

    public void a(String str) {
        this.f521a = str;
    }

    @Override // com.naver.glink.android.sdk.ui.write.model.Content
    Map<String, Object> b() {
        HashMap map = new HashMap();
        if (c.f()) {
            map.put("mediaType", "TEXT");
            map.put("htmlTag", this.f521a);
        } else {
            map.put("type", "text");
            map.put("content", this.f521a);
        }
        return map;
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeString(this.f521a);
    }
}
