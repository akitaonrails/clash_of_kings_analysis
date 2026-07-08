package com.parse.http;

import java.io.IOException;

/* JADX INFO: loaded from: classes5.dex */
public interface ParseNetworkInterceptor {

    public interface Chain {
        ParseHttpRequest getRequest();

        ParseHttpResponse proceed(ParseHttpRequest parseHttpRequest) throws IOException;
    }

    ParseHttpResponse intercept(Chain chain) throws IOException;
}
