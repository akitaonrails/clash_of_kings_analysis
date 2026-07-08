package com.elex.optc.log.http.interceptor;

import android.text.TextUtils;
import com.elex.optc.log.LogUtil;
import java.io.IOException;
import okhttp3.Headers;
import okhttp3.Interceptor;
import okhttp3.MediaType;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import okhttp3.ResponseBody;
import okio.Buffer;

/* JADX INFO: loaded from: classes3.dex */
public class LoggerInterceptor implements Interceptor {
    public static final String TAG = "OkHttpUtils";
    private boolean showResponse;
    private String tag;

    public LoggerInterceptor(String str, boolean z) {
        str = TextUtils.isEmpty(str) ? TAG : str;
        this.showResponse = z;
        this.tag = str;
    }

    public LoggerInterceptor(String str) {
        this(str, false);
    }

    @Override // okhttp3.Interceptor
    public Response intercept(Interceptor.Chain chain) throws IOException {
        Request request = chain.request();
        logForRequest(request);
        return logForResponse(chain.proceed(request));
    }

    private Response logForResponse(Response response) {
        ResponseBody responseBodyBody;
        MediaType mediaType;
        try {
            LogUtil.d(this.tag, "========response'log=======start");
            Response responseBuild = response.newBuilder().build();
            LogUtil.d(this.tag, "url : " + responseBuild.request().url());
            LogUtil.d(this.tag, "code : " + responseBuild.code());
            LogUtil.d(this.tag, "protocol : " + responseBuild.protocol());
            if (!TextUtils.isEmpty(responseBuild.message())) {
                LogUtil.d(this.tag, "message : " + responseBuild.message());
            }
            if (this.showResponse && (responseBodyBody = responseBuild.body()) != null && (mediaType = responseBodyBody.get$contentType()) != null) {
                LogUtil.d(this.tag, "responseBody's contentType : " + mediaType.getMediaType());
                if (isText(mediaType)) {
                    String strString = responseBodyBody.string();
                    LogUtil.d(this.tag, "responseBody's content : " + strString);
                    return response.newBuilder().body(ResponseBody.create(mediaType, strString)).build();
                }
                LogUtil.d(this.tag, "responseBody's content :  maybe [file part] , too large too print , ignored!");
            }
            LogUtil.d(this.tag, "========response'log=======end");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return response;
    }

    private void logForRequest(Request request) {
        MediaType contentType;
        try {
            String url = request.url().getUrl();
            Headers headers = request.headers();
            LogUtil.e(this.tag, "========request'log=======start");
            LogUtil.e(this.tag, "method : " + request.method());
            LogUtil.e(this.tag, "url : " + url);
            if (headers != null && headers.size() > 0) {
                LogUtil.e(this.tag, "headers : " + headers.toString());
            }
            RequestBody requestBodyBody = request.body();
            if (requestBodyBody != null && (contentType = requestBodyBody.getContentType()) != null) {
                LogUtil.e(this.tag, "requestBody's contentType : " + contentType.getMediaType());
                LogUtil.e(this.tag, "requestBody's content : " + bodyToString(request));
            }
            LogUtil.e(this.tag, "========request'log=======end");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private boolean isText(MediaType mediaType) {
        if (mediaType.type() != null && mediaType.type().equals("text")) {
            return true;
        }
        if (mediaType.subtype() != null) {
            return mediaType.subtype().equals("json") || mediaType.subtype().equals("xml") || mediaType.subtype().equals("html") || mediaType.subtype().equals("webviewhtml");
        }
        return false;
    }

    private String bodyToString(Request request) {
        try {
            Request requestBuild = request.newBuilder().build();
            Buffer buffer = new Buffer();
            requestBuild.body().writeTo(buffer);
            return buffer.readUtf8();
        } catch (IOException unused) {
            return "something error when show requestBody.";
        }
    }
}
