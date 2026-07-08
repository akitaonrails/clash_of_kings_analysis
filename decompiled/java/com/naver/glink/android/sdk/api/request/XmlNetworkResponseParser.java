package com.naver.glink.android.sdk.api.request;

import com.android.volley.NetworkResponse;
import com.android.volley.ParseError;
import com.android.volley.Response;
import com.android.volley.toolbox.HttpHeaderParser;
import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.naver.glink.android.sdk.api.GResponses;
import com.navercorp.volleyextensions.volleyer.response.parser.NetworkResponseParser;
import com.navercorp.volleyextensions.volleyer.util.Assert;
import java.io.ByteArrayInputStream;
import java.io.UnsupportedEncodingException;
import javax.xml.parsers.DocumentBuilderFactory;
import org.apache.http.cookie.ClientCookie;
import org.w3c.dom.Element;
import org.w3c.dom.NodeList;

/* JADX INFO: loaded from: classes5.dex */
public class XmlNetworkResponseParser implements NetworkResponseParser {
    static String getString(Element element, String str) {
        NodeList elementsByTagName = element.getElementsByTagName(str);
        if (elementsByTagName == null || elementsByTagName.getLength() == 0) {
            return null;
        }
        return elementsByTagName.item(0).getFirstChild().getNodeValue();
    }

    static int getInt(Element element, String str) {
        String string = getString(element, str);
        if (string == null) {
            return 0;
        }
        return Integer.valueOf(string).intValue();
    }

    /* JADX WARN: Type inference failed for: r4v2, types: [T, com.naver.glink.android.sdk.api.GResponses$AttachImageResponse] */
    public static <T> T parseBodyString(String str, Class<T> cls) {
        if (!cls.equals(GResponses.AttachImageResponse.class)) {
            return null;
        }
        ?? r4 = (T) new GResponses.AttachImageResponse();
        try {
            DocumentBuilderFactory documentBuilderFactoryNewInstance = DocumentBuilderFactory.newInstance();
            Element documentElement = documentBuilderFactoryNewInstance.newDocumentBuilder().parse(new ByteArrayInputStream(str.getBytes("utf-8"))).getDocumentElement();
            r4.index = getInt(documentElement, FirebaseAnalytics.Param.INDEX);
            r4.url = getString(documentElement, "url");
            r4.path = getString(documentElement, ClientCookie.PATH_ATTR);
            r4.fileName = getString(documentElement, "fileName");
            r4.width = getInt(documentElement, ViewHierarchyConstants.DIMENSION_WIDTH_KEY);
            r4.height = getInt(documentElement, ViewHierarchyConstants.DIMENSION_HEIGHT_KEY);
            r4.colorSpace = getString(documentElement, "colorSpace");
            r4.fileSize = getInt(documentElement, "fileSize");
            r4.thumbnail = getString(documentElement, "thumbnail");
            r4.animatedCnt = getInt(documentElement, "animatedCnt");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return r4;
    }

    protected final String getBodyString(NetworkResponse networkResponse) {
        return new String(networkResponse.data, HttpHeaderParser.parseCharset(networkResponse.headers));
    }

    @Override // com.navercorp.volleyextensions.volleyer.response.parser.NetworkResponseParser
    public <T> Response<T> parseNetworkResponse(NetworkResponse networkResponse, Class<T> cls) {
        Assert.notNull(networkResponse, "The response");
        Assert.notNull(cls, "The class token");
        try {
            return Response.success(parseBodyString(getBodyString(networkResponse), cls), HttpHeaderParser.parseCacheHeaders(networkResponse));
        } catch (UnsupportedEncodingException e) {
            return Response.error(new ParseError(e));
        }
    }
}
