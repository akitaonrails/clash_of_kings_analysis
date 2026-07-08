package com.elex.optc.log.http.builder;

import com.elex.optc.log.http.request.PostFileRequest;
import com.elex.optc.log.http.request.RequestCall;
import java.io.File;
import okhttp3.MediaType;

/* JADX INFO: loaded from: classes3.dex */
public class PostFileBuilder extends OkHttpRequestBuilder<PostFileBuilder> {
    private File file;
    private MediaType mediaType;

    public OkHttpRequestBuilder file(File file) {
        this.file = file;
        return this;
    }

    public OkHttpRequestBuilder mediaType(MediaType mediaType) {
        this.mediaType = mediaType;
        return this;
    }

    @Override // com.elex.optc.log.http.builder.OkHttpRequestBuilder
    public RequestCall build() {
        return new PostFileRequest(this.url, this.tag, this.params, this.headers, this.file, this.mediaType, this.id).build();
    }
}
