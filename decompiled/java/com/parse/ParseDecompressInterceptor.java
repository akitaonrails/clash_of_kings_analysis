package com.parse;

import com.parse.http.ParseHttpResponse;
import com.parse.http.ParseNetworkInterceptor;
import java.io.IOException;
import java.util.HashMap;
import java.util.zip.GZIPInputStream;

/* JADX INFO: loaded from: classes5.dex */
class ParseDecompressInterceptor implements ParseNetworkInterceptor {
    private static final String CONTENT_ENCODING_HEADER = "Content-Encoding";
    private static final String CONTENT_LENGTH_HEADER = "Content-Length";
    private static final String GZIP_ENCODING = "gzip";

    ParseDecompressInterceptor() {
    }

    @Override // com.parse.http.ParseNetworkInterceptor
    public ParseHttpResponse intercept(ParseNetworkInterceptor.Chain chain) throws IOException {
        ParseHttpResponse parseHttpResponseProceed = chain.proceed(chain.getRequest());
        if (!"gzip".equalsIgnoreCase(parseHttpResponseProceed.getHeader("Content-Encoding"))) {
            return parseHttpResponseProceed;
        }
        HashMap map = new HashMap(parseHttpResponseProceed.getAllHeaders());
        map.remove("Content-Encoding");
        map.put("Content-Length", "-1");
        return new ParseHttpResponse.Builder(parseHttpResponseProceed).setTotalSize(-1L).setHeaders(map).setContent(new GZIPInputStream(parseHttpResponseProceed.getContent())).build();
    }
}
