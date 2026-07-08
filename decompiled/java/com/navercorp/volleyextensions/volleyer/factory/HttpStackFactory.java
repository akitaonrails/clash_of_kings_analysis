package com.navercorp.volleyextensions.volleyer.factory;

import android.net.http.AndroidHttpClient;
import com.android.volley.toolbox.HttpClientStack;
import com.android.volley.toolbox.HttpStack;
import com.android.volley.toolbox.HurlStack;
import com.navercorp.volleyextensions.volleyer.multipart.stack.DefaultMultipartHttpStack;
import com.navercorp.volleyextensions.volleyer.multipart.stack.MultipartHttpStackWrapper;
import org.apache.http.client.HttpClient;

/* JADX INFO: loaded from: classes5.dex */
public class HttpStackFactory {
    private static final String DEFAULT_USER_AGENT = "volleyer";

    public static HttpStack createDefaultHttpStack() {
        return new MultipartHttpStackWrapper(createHurlStack(), new DefaultMultipartHttpStack((HttpClient) null));
    }

    public static HurlStack createHurlStack() {
        return new HurlStack();
    }

    public static HttpClientStack createHttpClientStack(HttpClient httpClient) {
        return new HttpClientStack(httpClient);
    }

    private static HttpClient createAndroidHttpClient(String str) {
        return AndroidHttpClient.newInstance(str);
    }
}
