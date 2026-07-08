package com.naver.glink.android.sdk.ui.write.model;

import android.net.Uri;
import android.os.Parcel;
import android.os.Parcelable;
import android.text.TextUtils;
import com.google.gson.GsonBuilder;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.l;
import com.naver.glink.android.sdk.a.m;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.model.BaseModel;
import com.naver.glink.android.sdk.model.Menu;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
public class WritingArticle extends BaseModel implements Parcelable {
    public static final Parcelable.Creator<WritingArticle> CREATOR = new Parcelable.Creator<WritingArticle>() { // from class: com.naver.glink.android.sdk.ui.write.model.WritingArticle.1
        @Override // android.os.Parcelable.Creator
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public WritingArticle createFromParcel(Parcel parcel) {
            WritingArticle writingArticle = new WritingArticle();
            writingArticle.b = parcel.readInt();
            writingArticle.c = parcel.readInt();
            writingArticle.d = parcel.readString();
            ArrayList arrayList = new ArrayList();
            for (Parcelable parcelable : parcel.readParcelableArray(getClass().getClassLoader())) {
                arrayList.add((Content) parcelable);
            }
            writingArticle.e = arrayList;
            return writingArticle;
        }

        @Override // android.os.Parcelable.Creator
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public WritingArticle[] newArray(int i) {
            return new WritingArticle[i];
        }
    };

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final int f522a = 4;
    private int b;
    private int c;
    private String d;
    private List<Content> e;
    private int f;

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    private WritingArticle() {
        this.b = -1;
        this.c = -1;
        this.e = new ArrayList();
    }

    public static a a() {
        return a(-1, -1);
    }

    public static a a(int i, int i2) {
        return new a(i, i2, 4);
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeInt(this.b);
        parcel.writeInt(this.c);
        parcel.writeString(this.d);
        List<Content> list = this.e;
        parcel.writeParcelableArray((Parcelable[]) list.toArray(new Content[list.size()]), i);
    }

    public int b() {
        return this.c;
    }

    public int c() {
        return this.b;
    }

    public void a(int i) {
        this.b = i;
    }

    public String d() {
        return this.d;
    }

    public void a(String str) {
        this.d = str;
    }

    public List<Content> e() {
        return this.e;
    }

    public int f() {
        return this.f;
    }

    public void b(int i) {
        this.f = i;
    }

    public void a(Responses.WriteArticleResponse writeArticleResponse) {
        if (g()) {
            Menu menu = writeArticleResponse.getMenu(this.b);
            if (menu == null) {
                this.b = -1;
                return;
            } else {
                this.b = menu.getMenuId();
                return;
            }
        }
        this.d = writeArticleResponse.property.subject;
        this.b = writeArticleResponse.getMenu().getMenuId();
        this.e = writeArticleResponse.getContents();
    }

    public void a(Content content) {
        this.e.add(content);
    }

    public void b(Content content) {
        this.e.remove(content);
    }

    public void a(Content content, Content content2) {
        int iIndexOf = this.e.indexOf(content);
        if (iIndexOf != -1) {
            this.e.set(iIndexOf, content2);
        }
    }

    public boolean g() {
        return this.c == -1;
    }

    public String h() {
        if (this.b == -1) {
            return c.a(R.string.save_error_menu);
        }
        if (l.a(d())) {
            return c.a(R.string.save_error_subject);
        }
        if (l.a(j())) {
            return c.a(R.string.save_error_contents);
        }
        return null;
    }

    public boolean i() {
        if (TextUtils.isEmpty(d()) && TextUtils.isEmpty(j())) {
            return k().isEmpty();
        }
        return false;
    }

    String j() {
        for (Content content : this.e) {
            if (content instanceof Text) {
                return ((Text) content).a();
            }
        }
        return null;
    }

    public List<Attachment> k() {
        return com.naver.glink.android.sdk.ui.write.model.a.b(this.e);
    }

    public List<Attachment> l() {
        ArrayList arrayList = new ArrayList();
        for (Attachment attachment : k()) {
            if (attachment.a()) {
                arrayList.add(attachment);
            }
        }
        return arrayList;
    }

    public List<ImageAttachment> m() {
        return com.naver.glink.android.sdk.ui.write.model.a.c(this.e);
    }

    public List<VideoAttachment> n() {
        return com.naver.glink.android.sdk.ui.write.model.a.d(this.e);
    }

    public int o() {
        int size = k().size();
        int i = this.f;
        return (size / i) + (size % i > 0 ? 1 : 0);
    }

    public List<Attachment> c(int i) {
        if (i < 0 || i >= o()) {
            return Collections.emptyList();
        }
        List<Attachment> listK = k();
        int i2 = this.f;
        int i3 = i * i2;
        int size = i2 + i3;
        if (size >= listK.size()) {
            size = listK.size();
        }
        return listK.subList(i3, size);
    }

    public String p() {
        return m.a(q());
    }

    public String q() {
        ArrayList arrayList = new ArrayList();
        Iterator<Content> it = this.e.iterator();
        while (it.hasNext()) {
            arrayList.add(it.next().b());
        }
        return new GsonBuilder().create().toJson(arrayList);
    }

    public static class a {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private final int f523a;
        private final int b;
        private String c;
        private List<Content> d;
        private int e;

        a(int i, int i2, int i3) {
            ArrayList arrayList = new ArrayList();
            this.d = arrayList;
            this.f523a = i;
            this.b = i2;
            this.e = i3;
            arrayList.add(new Text(""));
        }

        public a a(String str) {
            this.c = str;
            return this;
        }

        public a b(String str) {
            ((Text) this.d.get(0)).a(str);
            return this;
        }

        public a c(String str) {
            a(Uri.parse(str));
            return this;
        }

        public a a(Uri uri) {
            this.d.add(new ImageAttachment(uri));
            return this;
        }

        public a a(ImageAttachment imageAttachment) {
            this.d.add(imageAttachment);
            return this;
        }

        public a d(String str) {
            b(Uri.parse(str));
            return this;
        }

        public a b(Uri uri) {
            this.d.add(new VideoAttachment(uri));
            return this;
        }

        public WritingArticle a() {
            WritingArticle writingArticle = new WritingArticle();
            writingArticle.b = this.f523a;
            writingArticle.c = this.b;
            writingArticle.d = this.c;
            writingArticle.e = this.d;
            writingArticle.f = this.e;
            return writingArticle;
        }
    }
}
