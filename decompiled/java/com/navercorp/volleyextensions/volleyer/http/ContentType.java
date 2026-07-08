package com.navercorp.volleyextensions.volleyer.http;

import com.alibaba.fastjson.support.spring.FastJsonJsonView;
import com.navercorp.volleyextensions.volleyer.util.Assert;
import com.navercorp.volleyextensions.volleyer.util.StringUtils;
import java.util.HashMap;
import java.util.Map;
import org.apache.http.protocol.HTTP;

/* JADX INFO: loaded from: classes5.dex */
public final class ContentType {
    public static final ContentType CONTENT_TYPE_APPLICATION_JSON;
    public static final ContentType CONTENT_TYPE_APPLICATION_XML;
    public static final ContentType CONTENT_TYPE_TEXT_JSON;
    public static final ContentType CONTENT_TYPE_TEXT_PLAIN;
    public static final ContentType CONTENT_TYPE_TEXT_XML;
    private static final Map<String, ContentType> DEFAULT_CONTENT_TYPES;
    private static final char SEPERATOR_CHARACTER_OF_CONTENT_TYPE_HEADER = ';';
    private String contentTypeString;

    static {
        ContentType contentType = new ContentType(FastJsonJsonView.DEFAULT_CONTENT_TYPE);
        CONTENT_TYPE_APPLICATION_JSON = contentType;
        ContentType contentType2 = new ContentType("application/xml");
        CONTENT_TYPE_APPLICATION_XML = contentType2;
        ContentType contentType3 = new ContentType("text/json");
        CONTENT_TYPE_TEXT_JSON = contentType3;
        ContentType contentType4 = new ContentType("text/xml");
        CONTENT_TYPE_TEXT_XML = contentType4;
        ContentType contentType5 = new ContentType(HTTP.PLAIN_TEXT_TYPE);
        CONTENT_TYPE_TEXT_PLAIN = contentType5;
        HashMap map = new HashMap();
        DEFAULT_CONTENT_TYPES = map;
        map.put(contentType.contentTypeString, contentType);
        map.put(contentType3.contentTypeString, contentType3);
        map.put(contentType2.contentTypeString, contentType2);
        map.put(contentType4.contentTypeString, contentType4);
        map.put(contentType5.contentTypeString, contentType5);
    }

    private ContentType(String str) {
        Assert.notNull(str, "Content type");
        assertContentTypeString(str);
        this.contentTypeString = filterContentTypeString(str);
    }

    private void assertContentTypeString(String str) {
        if (StringUtils.isEmpty(str)) {
            throw new IllegalArgumentException("Content type must not be empty.");
        }
    }

    public String toString() {
        return this.contentTypeString;
    }

    public boolean equals(Object obj) {
        if (!(obj instanceof ContentType)) {
            return false;
        }
        ContentType contentType = (ContentType) obj;
        return this == contentType || this.contentTypeString.equals(contentType.contentTypeString);
    }

    public int hashCode() {
        return this.contentTypeString.hashCode();
    }

    public static ContentType createContentType(String str) {
        ContentType defaultContentType = getDefaultContentType(str);
        return defaultContentType != null ? defaultContentType : new ContentType(str);
    }

    private static ContentType getDefaultContentType(String str) {
        if (str == null || str.isEmpty()) {
            return null;
        }
        return DEFAULT_CONTENT_TYPES.get(filterContentTypeString(str));
    }

    private static String filterContentTypeString(String str) {
        return deleteSpaces(deleteCharset(str)).toLowerCase();
    }

    private static String deleteCharset(String str) {
        int iIndexOf = str.indexOf(59);
        return iIndexOf < 0 ? str : str.substring(0, iIndexOf);
    }

    private static String deleteSpaces(String str) {
        return str.replaceAll(" ", "");
    }
}
