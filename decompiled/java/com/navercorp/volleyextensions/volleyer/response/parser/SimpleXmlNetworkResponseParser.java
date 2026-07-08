package com.navercorp.volleyextensions.volleyer.response.parser;

import com.android.volley.NetworkResponse;
import com.android.volley.ParseError;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.android.volley.toolbox.HttpHeaderParser;
import com.navercorp.volleyextensions.volleyer.http.ContentType;
import com.navercorp.volleyextensions.volleyer.http.ContentTypes;
import com.navercorp.volleyextensions.volleyer.util.Assert;
import com.navercorp.volleyextensions.volleyer.util.IoUtils;
import java.io.ByteArrayInputStream;
import java.io.InputStreamReader;
import java.io.UnsupportedEncodingException;
import org.simpleframework.xml.core.ElementException;
import org.simpleframework.xml.core.Persister;
import org.xmlpull.v1.XmlPullParserException;

/* JADX INFO: loaded from: classes5.dex */
public class SimpleXmlNetworkResponseParser implements TypedNetworkResponseParser {
    private Persister persister;

    private static class PersisterHolder {
        private static final Persister persister = new Persister();

        private PersisterHolder() {
        }

        /* JADX INFO: Access modifiers changed from: private */
        public static Persister getPersister() {
            return persister;
        }
    }

    public SimpleXmlNetworkResponseParser() {
        this(PersisterHolder.getPersister());
    }

    public SimpleXmlNetworkResponseParser(Persister persister) {
        Assert.notNull(persister, "Persister");
        this.persister = persister;
    }

    @Override // com.navercorp.volleyextensions.volleyer.response.parser.NetworkResponseParser
    public <T> Response<T> parseNetworkResponse(NetworkResponse networkResponse, Class<T> cls) throws Throwable {
        InputStreamReader inputStreamReader;
        InputStreamReader inputStreamReader2 = null;
        try {
            try {
                inputStreamReader = new InputStreamReader(new ByteArrayInputStream(networkResponse.data), HttpHeaderParser.parseCharset(networkResponse.headers));
            } catch (Throwable th) {
                th = th;
            }
            try {
                Response<T> responseSuccess = Response.success(this.persister.read(cls, inputStreamReader), HttpHeaderParser.parseCacheHeaders(networkResponse));
                IoUtils.closeQuietly(inputStreamReader);
                return responseSuccess;
            } catch (UnsupportedEncodingException e) {
                e = e;
                inputStreamReader2 = inputStreamReader;
                Response<T> responseError = Response.error(new ParseError(e));
                IoUtils.closeQuietly(inputStreamReader2);
                return responseError;
            } catch (XmlPullParserException e2) {
                e = e2;
                inputStreamReader2 = inputStreamReader;
                Response<T> responseError2 = Response.error(new ParseError(e));
                IoUtils.closeQuietly(inputStreamReader2);
                return responseError2;
            } catch (Exception e3) {
                e = e3;
                inputStreamReader2 = inputStreamReader;
                Response<T> responseError3 = Response.error(new VolleyError(e));
                IoUtils.closeQuietly(inputStreamReader2);
                return responseError3;
            } catch (ElementException e4) {
                e = e4;
                inputStreamReader2 = inputStreamReader;
                Response<T> responseError4 = Response.error(new ParseError((Throwable) e));
                IoUtils.closeQuietly(inputStreamReader2);
                return responseError4;
            } catch (Throwable th2) {
                th = th2;
                inputStreamReader2 = inputStreamReader;
                IoUtils.closeQuietly(inputStreamReader2);
                throw th;
            }
        } catch (XmlPullParserException e5) {
            e = e5;
        } catch (ElementException e6) {
            e = e6;
        } catch (UnsupportedEncodingException e7) {
            e = e7;
        } catch (Exception e8) {
            e = e8;
        }
    }

    @Override // com.navercorp.volleyextensions.volleyer.response.parser.TypedNetworkResponseParser
    public ContentTypes getContentTypes() {
        return new ContentTypes(ContentType.CONTENT_TYPE_APPLICATION_XML, ContentType.CONTENT_TYPE_TEXT_XML);
    }
}
