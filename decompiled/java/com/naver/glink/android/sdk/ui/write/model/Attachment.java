package com.naver.glink.android.sdk.ui.write.model;

import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public abstract class Attachment extends Content {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public Response f520a;

    Attachment(Responses.Property.ResolvedArticle resolvedArticle) {
        super(resolvedArticle);
    }

    Attachment(Map<String, Object> map) {
        super(map);
    }

    public void a(Response response) {
        this.f520a = response;
    }

    boolean a() {
        return this.f520a == null && this.b == null && this.c == null;
    }
}
