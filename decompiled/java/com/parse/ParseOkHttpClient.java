package com.parse;

import android.net.SSLCertificateSocketFactory;
import android.net.SSLSessionCache;
import bolts.Capture;
import com.parse.http.ParseHttpBody;
import com.parse.http.ParseHttpRequest;
import com.parse.http.ParseHttpResponse;
import com.parse.http.ParseNetworkInterceptor;
import com.squareup.okhttp.Headers;
import com.squareup.okhttp.Interceptor;
import com.squareup.okhttp.MediaType;
import com.squareup.okhttp.OkHttpClient;
import com.squareup.okhttp.Request;
import com.squareup.okhttp.RequestBody;
import com.squareup.okhttp.Response;
import com.squareup.okhttp.ResponseBody;
import java.io.IOException;
import java.io.InputStream;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.TimeUnit;
import okio.BufferedSink;
import okio.BufferedSource;
import okio.Okio;

/* JADX INFO: loaded from: classes5.dex */
class ParseOkHttpClient extends ParseHttpClient<Request, Response> {
    private static final String OKHTTP_DELETE = "DELETE";
    private static final String OKHTTP_GET = "GET";
    private static final String OKHTTP_POST = "POST";
    private static final String OKHTTP_PUT = "PUT";
    private OkHttpClient okHttpClient;

    public ParseOkHttpClient(int i, SSLSessionCache sSLSessionCache) {
        OkHttpClient okHttpClient = new OkHttpClient();
        this.okHttpClient = okHttpClient;
        long j = i;
        okHttpClient.setConnectTimeout(j, TimeUnit.MILLISECONDS);
        this.okHttpClient.setReadTimeout(j, TimeUnit.MILLISECONDS);
        this.okHttpClient.setFollowRedirects(false);
        this.okHttpClient.setSslSocketFactory(SSLCertificateSocketFactory.getDefault(i, sSLSessionCache));
    }

    @Override // com.parse.ParseHttpClient
    ParseHttpResponse executeInternal(ParseHttpRequest parseHttpRequest) throws IOException {
        return getResponse(this.okHttpClient.newCall(getRequest(parseHttpRequest)).execute());
    }

    /* JADX INFO: Access modifiers changed from: package-private */
    @Override // com.parse.ParseHttpClient
    public ParseHttpResponse getResponse(Response response) throws IOException {
        int iCode = response.code();
        InputStream inputStreamByteStream = response.body().byteStream();
        int iContentLength = (int) response.body().contentLength();
        String strMessage = response.message();
        HashMap map = new HashMap();
        for (String str : response.headers().names()) {
            map.put(str, response.header(str));
        }
        ResponseBody responseBodyBody = response.body();
        return new ParseHttpResponse.Builder().setStatusCode(iCode).setContent(inputStreamByteStream).setTotalSize(iContentLength).setReasonPhrase(strMessage).setHeaders(map).setContentType((responseBodyBody == null || responseBodyBody.contentType() == null) ? null : responseBodyBody.contentType().toString()).build();
    }

    /* JADX INFO: Access modifiers changed from: package-private */
    /* JADX WARN: Can't rename method to resolve collision */
    @Override // com.parse.ParseHttpClient
    public Request getRequest(ParseHttpRequest parseHttpRequest) throws IOException {
        Request.Builder builder = new Request.Builder();
        ParseHttpRequest.Method method = parseHttpRequest.getMethod();
        int i = AnonymousClass2.$SwitchMap$com$parse$http$ParseHttpRequest$Method[method.ordinal()];
        if (i == 1) {
            builder.get();
        } else if (i == 2) {
            builder.delete();
        } else if (i != 3 && i != 4) {
            throw new IllegalStateException("Unsupported http method " + method.toString());
        }
        builder.url(parseHttpRequest.getUrl());
        Headers.Builder builder2 = new Headers.Builder();
        for (Map.Entry<String, String> entry : parseHttpRequest.getAllHeaders().entrySet()) {
            builder2.add(entry.getKey(), entry.getValue());
        }
        builder.headers(builder2.build());
        ParseHttpBody body = parseHttpRequest.getBody();
        ParseOkHttpRequestBody parseOkHttpRequestBody = body instanceof ParseByteArrayHttpBody ? new ParseOkHttpRequestBody(body) : null;
        int i2 = AnonymousClass2.$SwitchMap$com$parse$http$ParseHttpRequest$Method[method.ordinal()];
        if (i2 == 3) {
            builder.post(parseOkHttpRequestBody);
        } else if (i2 == 4) {
            builder.put(parseOkHttpRequestBody);
        }
        return builder.build();
    }

    /* JADX INFO: renamed from: com.parse.ParseOkHttpClient$2, reason: invalid class name */
    static /* synthetic */ class AnonymousClass2 {
        static final /* synthetic */ int[] $SwitchMap$com$parse$http$ParseHttpRequest$Method;

        static {
            int[] iArr = new int[ParseHttpRequest.Method.values().length];
            $SwitchMap$com$parse$http$ParseHttpRequest$Method = iArr;
            try {
                iArr[ParseHttpRequest.Method.GET.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$com$parse$http$ParseHttpRequest$Method[ParseHttpRequest.Method.DELETE.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                $SwitchMap$com$parse$http$ParseHttpRequest$Method[ParseHttpRequest.Method.POST.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                $SwitchMap$com$parse$http$ParseHttpRequest$Method[ParseHttpRequest.Method.PUT.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public ParseHttpRequest getParseHttpRequest(Request request) {
        ParseHttpRequest.Builder builder;
        builder = new ParseHttpRequest.Builder();
        String strMethod = request.method();
        strMethod.hashCode();
        switch (strMethod) {
            case "GET":
                builder.setMethod(ParseHttpRequest.Method.GET);
                break;
            case "PUT":
                builder.setMethod(ParseHttpRequest.Method.PUT);
                break;
            case "POST":
                builder.setMethod(ParseHttpRequest.Method.POST);
                break;
            case "DELETE":
                builder.setMethod(ParseHttpRequest.Method.DELETE);
                break;
            default:
                throw new IllegalArgumentException("Invalid http method " + request.method());
        }
        builder.setUrl(request.urlString());
        for (Map.Entry entry : request.headers().toMultimap().entrySet()) {
            builder.addHeader((String) entry.getKey(), (String) ((List) entry.getValue()).get(0));
        }
        ParseOkHttpRequestBody parseOkHttpRequestBody = (ParseOkHttpRequestBody) request.body();
        if (parseOkHttpRequestBody != null) {
            builder.setBody(parseOkHttpRequestBody.getParseHttpBody());
        }
        return builder.build();
    }

    @Override // com.parse.ParseHttpClient
    void addExternalInterceptor(final ParseNetworkInterceptor parseNetworkInterceptor) {
        this.okHttpClient.networkInterceptors().add(new Interceptor() { // from class: com.parse.ParseOkHttpClient.1
            public Response intercept(final Interceptor.Chain chain) throws IOException {
                final ParseHttpRequest parseHttpRequest = ParseOkHttpClient.this.getParseHttpRequest(chain.request());
                final Capture capture = new Capture();
                final ParseHttpResponse parseHttpResponseIntercept = parseNetworkInterceptor.intercept(new ParseNetworkInterceptor.Chain() { // from class: com.parse.ParseOkHttpClient.1.1
                    @Override // com.parse.http.ParseNetworkInterceptor.Chain
                    public ParseHttpRequest getRequest() {
                        return parseHttpRequest;
                    }

                    @Override // com.parse.http.ParseNetworkInterceptor.Chain
                    public ParseHttpResponse proceed(ParseHttpRequest parseHttpRequest2) throws IOException {
                        Response responseProceed = chain.proceed(ParseOkHttpClient.this.getRequest(parseHttpRequest2));
                        capture.set(responseProceed);
                        return ParseOkHttpClient.this.getResponse(responseProceed);
                    }
                });
                Response.Builder builderNewBuilder = ((Response) capture.get()).newBuilder();
                builderNewBuilder.code(parseHttpResponseIntercept.getStatusCode()).message(parseHttpResponseIntercept.getReasonPhrase());
                if (parseHttpResponseIntercept.getAllHeaders() != null) {
                    for (Map.Entry<String, String> entry : parseHttpResponseIntercept.getAllHeaders().entrySet()) {
                        builderNewBuilder.header(entry.getKey(), entry.getValue());
                    }
                }
                builderNewBuilder.body(new ResponseBody() { // from class: com.parse.ParseOkHttpClient.1.2
                    public MediaType contentType() {
                        if (parseHttpResponseIntercept.getContentType() == null) {
                            return null;
                        }
                        return MediaType.parse(parseHttpResponseIntercept.getContentType());
                    }

                    public long contentLength() throws IOException {
                        return parseHttpResponseIntercept.getTotalSize();
                    }

                    public BufferedSource source() throws IOException {
                        if (parseHttpResponseIntercept.getContent() == null) {
                            return null;
                        }
                        return Okio.buffer(Okio.source(parseHttpResponseIntercept.getContent()));
                    }
                });
                return builderNewBuilder.build();
            }
        });
    }

    private static class ParseOkHttpRequestBody extends RequestBody {
        private ParseHttpBody parseBody;

        public ParseOkHttpRequestBody(ParseHttpBody parseHttpBody) {
            this.parseBody = parseHttpBody;
        }

        public long contentLength() throws IOException {
            return this.parseBody.getContentLength();
        }

        public MediaType contentType() {
            if (this.parseBody.getContentType() == null) {
                return null;
            }
            return MediaType.parse(this.parseBody.getContentType());
        }

        public void writeTo(BufferedSink bufferedSink) throws IOException {
            this.parseBody.writeTo(bufferedSink.outputStream());
        }

        public ParseHttpBody getParseHttpBody() {
            return this.parseBody;
        }
    }
}
