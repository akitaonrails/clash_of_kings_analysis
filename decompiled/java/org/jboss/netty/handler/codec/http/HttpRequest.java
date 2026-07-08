package org.jboss.netty.handler.codec.http;

/* JADX INFO: loaded from: classes7.dex */
public interface HttpRequest extends HttpMessage {
    HttpMethod getMethod();

    String getUri();

    void setMethod(HttpMethod httpMethod);

    void setUri(String str);
}
