package com.elex.optc.log.http.builder;

import com.elex.optc.log.http.request.OtherRequest;
import com.elex.optc.log.http.request.RequestCall;

/* JADX INFO: loaded from: classes3.dex */
public class HeadBuilder extends GetBuilder {
    @Override // com.elex.optc.log.http.builder.GetBuilder, com.elex.optc.log.http.builder.OkHttpRequestBuilder
    public RequestCall build() {
        return new OtherRequest(null, null, "HEAD", this.url, this.tag, this.params, this.headers, this.id).build();
    }
}
