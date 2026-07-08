package com.naver.glink.android.sdk.ui.write.model;

import android.os.Parcelable;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.model.BaseModel;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public abstract class Content extends BaseModel implements Parcelable {
    public final Responses.Property.ResolvedArticle b;
    public final Map<String, Object> c;

    Content(Responses.Property.ResolvedArticle resolvedArticle) {
        this.b = resolvedArticle;
        this.c = null;
    }

    Content(Map<String, Object> map) {
        this.b = null;
        this.c = map;
    }

    Map<String, Object> b() {
        if (this.b != null) {
            HashMap map = new HashMap();
            map.put("mediaType", this.b.mediaType);
            map.put("htmlTag", this.b.htmlTag);
            map.put("param", this.b.param);
            return map;
        }
        Map<String, Object> map2 = this.c;
        return map2 != null ? map2 : new HashMap();
    }
}
