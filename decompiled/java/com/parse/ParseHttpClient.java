package com.parse;

import android.net.SSLSessionCache;
import com.parse.http.ParseHttpRequest;
import com.parse.http.ParseHttpResponse;
import com.parse.http.ParseNetworkInterceptor;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
abstract class ParseHttpClient<LibraryRequest, LibraryResponse> {
    private static final String APACHE_HTTPCLIENT_NAME = "org.apache.http";
    private static final String KEEP_ALIVE_PROPERTY_NAME = "http.keepAlive";
    private static final String MAX_CONNECTIONS_PROPERTY_NAME = "http.maxConnections";
    private static final String OKHTTPCLIENT_PATH = "com.squareup.okhttp.OkHttpClient";
    private static final String OKHTTP_NAME = "com.squareup.okhttp";
    private static final String TAG = "com.parse.ParseHttpClient";
    private static final String URLCONNECTION_NAME = "net.java.URLConnection";
    private List<ParseNetworkInterceptor> externalInterceptors;
    private boolean hasExecuted;
    private List<ParseNetworkInterceptor> internalInterceptors;

    abstract ParseHttpResponse executeInternal(ParseHttpRequest parseHttpRequest) throws IOException;

    abstract LibraryRequest getRequest(ParseHttpRequest parseHttpRequest) throws IOException;

    abstract ParseHttpResponse getResponse(LibraryResponse libraryresponse) throws IOException;

    ParseHttpClient() {
    }

    public static ParseHttpClient createClient(int i, SSLSessionCache sSLSessionCache) {
        ParseHttpClient parseURLConnectionHttpClient;
        String str;
        if (hasOkHttpOnClasspath()) {
            parseURLConnectionHttpClient = new ParseOkHttpClient(i, sSLSessionCache);
            str = OKHTTP_NAME;
        } else {
            parseURLConnectionHttpClient = new ParseURLConnectionHttpClient(i, sSLSessionCache);
            str = URLCONNECTION_NAME;
        }
        PLog.i(TAG, "Using " + str + " library for networking communication.");
        return parseURLConnectionHttpClient;
    }

    public static void setMaxConnections(int i) {
        if (i <= 0) {
            throw new IllegalArgumentException("Max connections should be large than 0");
        }
        System.setProperty(MAX_CONNECTIONS_PROPERTY_NAME, String.valueOf(i));
    }

    public static void setKeepAlive(boolean z) {
        System.setProperty(KEEP_ALIVE_PROPERTY_NAME, String.valueOf(z));
    }

    private static boolean hasOkHttpOnClasspath() {
        try {
            Class.forName(OKHTTPCLIENT_PATH);
            return true;
        } catch (ClassNotFoundException unused) {
            return false;
        }
    }

    void addInternalInterceptor(ParseNetworkInterceptor parseNetworkInterceptor) {
        if (this.hasExecuted) {
            throw new IllegalStateException("`ParseHttpClient#addInternalInterceptor(ParseNetworkInterceptor)` can only be invoked before `ParseHttpClient` execute any request");
        }
        if (this.internalInterceptors == null) {
            this.internalInterceptors = new ArrayList();
        }
        this.internalInterceptors.add(parseNetworkInterceptor);
    }

    void addExternalInterceptor(ParseNetworkInterceptor parseNetworkInterceptor) {
        if (this.externalInterceptors == null) {
            this.externalInterceptors = new ArrayList();
        }
        this.externalInterceptors.add(parseNetworkInterceptor);
    }

    public final ParseHttpResponse execute(ParseHttpRequest parseHttpRequest) throws IOException {
        if (!this.hasExecuted) {
            this.hasExecuted = true;
        }
        return new ParseNetworkInterceptorChain(0, 0, parseHttpRequest).proceed(parseHttpRequest);
    }

    private class ParseNetworkInterceptorChain implements ParseNetworkInterceptor.Chain {
        private final int externalIndex;
        private final int internalIndex;
        private final ParseHttpRequest request;

        ParseNetworkInterceptorChain(int i, int i2, ParseHttpRequest parseHttpRequest) {
            this.internalIndex = i;
            this.externalIndex = i2;
            this.request = parseHttpRequest;
        }

        @Override // com.parse.http.ParseNetworkInterceptor.Chain
        public ParseHttpRequest getRequest() {
            return this.request;
        }

        @Override // com.parse.http.ParseNetworkInterceptor.Chain
        public ParseHttpResponse proceed(ParseHttpRequest parseHttpRequest) throws IOException {
            if (ParseHttpClient.this.internalInterceptors == null || this.internalIndex >= ParseHttpClient.this.internalInterceptors.size()) {
                if (ParseHttpClient.this.externalInterceptors != null && this.externalIndex < ParseHttpClient.this.externalInterceptors.size()) {
                    return ((ParseNetworkInterceptor) ParseHttpClient.this.externalInterceptors.get(this.externalIndex)).intercept(new ParseNetworkInterceptorChain(this.internalIndex, this.externalIndex + 1, parseHttpRequest));
                }
                return ParseHttpClient.this.executeInternal(parseHttpRequest);
            }
            return ((ParseNetworkInterceptor) ParseHttpClient.this.internalInterceptors.get(this.internalIndex)).intercept(new ParseNetworkInterceptorChain(this.internalIndex + 1, this.externalIndex, parseHttpRequest));
        }
    }

    boolean disableHttpLibraryAutoDecompress() {
        List<ParseNetworkInterceptor> list = this.externalInterceptors;
        return list != null && list.size() > 0;
    }
}
