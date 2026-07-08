package com.elex.optc.log.http.request;

import com.elex.optc.log.http.OkHttpUtils;
import com.elex.optc.log.http.callback.Callback;
import com.elex.optc.log.http.request.CountingRequestBody;
import com.elex.optc.log.http.utils.Exceptions;
import java.io.File;
import java.util.Map;
import okhttp3.MediaType;
import okhttp3.Request;
import okhttp3.RequestBody;

/* JADX INFO: loaded from: classes3.dex */
public class PostFileRequest extends OkHttpRequest {
    private static MediaType MEDIA_TYPE_STREAM = MediaType.parse("application/octet-stream");
    private File file;
    private MediaType mediaType;

    public PostFileRequest(String str, Object obj, Map<String, String> map, Map<String, String> map2, File file, MediaType mediaType, int i) {
        super(str, obj, map, map2, i);
        this.file = file;
        this.mediaType = mediaType;
        if (file == null) {
            Exceptions.illegalArgument("the file can not be null !", new Object[0]);
        }
        if (this.mediaType == null) {
            this.mediaType = MEDIA_TYPE_STREAM;
        }
    }

    @Override // com.elex.optc.log.http.request.OkHttpRequest
    protected RequestBody buildRequestBody() {
        return RequestBody.create(this.mediaType, this.file);
    }

    @Override // com.elex.optc.log.http.request.OkHttpRequest
    protected RequestBody wrapRequestBody(RequestBody requestBody, final Callback callback) {
        return callback == null ? requestBody : new CountingRequestBody(requestBody, new CountingRequestBody.Listener() { // from class: com.elex.optc.log.http.request.PostFileRequest.1
            @Override // com.elex.optc.log.http.request.CountingRequestBody.Listener
            public void onRequestProgress(final long j, final long j2) {
                OkHttpUtils.getInstance().getDelivery().execute(new Runnable() { // from class: com.elex.optc.log.http.request.PostFileRequest.1.1
                    @Override // java.lang.Runnable
                    public void run() {
                        long j3 = j2;
                        callback.inProgress((j * 1.0f) / j3, j3, PostFileRequest.this.id);
                    }
                });
            }
        });
    }

    @Override // com.elex.optc.log.http.request.OkHttpRequest
    protected Request buildRequest(RequestBody requestBody) {
        return this.builder.post(requestBody).build();
    }
}
