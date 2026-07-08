package com.navercorp.volleyextensions.volleyer.multipart.stack;

import com.android.volley.AuthFailureError;
import com.android.volley.Request;
import com.android.volley.toolbox.HttpStack;
import com.navercorp.volleyextensions.volleyer.multipart.MultipartContainer;
import com.navercorp.volleyextensions.volleyer.util.Assert;
import java.io.IOException;
import java.util.Map;
import org.apache.http.HttpResponse;

/* JADX INFO: loaded from: classes5.dex */
public class MultipartHttpStackWrapper implements HttpStack {
    private MultipartHttpStack multipartStack;
    private final HttpStack stack;

    public MultipartHttpStackWrapper(HttpStack httpStack) {
        this(httpStack, new DefaultMultipartHttpStack());
    }

    public MultipartHttpStackWrapper(HttpStack httpStack, MultipartHttpStack multipartHttpStack) {
        Assert.notNull(httpStack, "HttpStack");
        Assert.notNull(multipartHttpStack, "MultipartHttpStack");
        this.stack = httpStack;
        this.multipartStack = multipartHttpStack;
    }

    @Override // com.android.volley.toolbox.HttpStack
    public HttpResponse performRequest(Request<?> request, Map<String, String> map) throws IOException, AuthFailureError {
        if (hasMultipart(request)) {
            return this.multipartStack.performRequest(request, map);
        }
        return this.stack.performRequest(request, map);
    }

    /* JADX WARN: Multi-variable type inference failed */
    private boolean hasMultipart(Request<?> request) {
        return (request instanceof MultipartContainer) && ((MultipartContainer) request).hasMultipart();
    }
}
