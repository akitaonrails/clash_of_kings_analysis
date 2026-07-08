package com.navercorp.volleyextensions.volleyer.response.parser;

import com.android.volley.NetworkResponse;
import com.android.volley.ParseError;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.android.volley.toolbox.HttpHeaderParser;
import com.navercorp.volleyextensions.volleyer.http.ContentType;
import com.navercorp.volleyextensions.volleyer.http.ContentTypes;
import com.navercorp.volleyextensions.volleyer.util.Assert;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import org.codehaus.jackson.JsonParseException;
import org.codehaus.jackson.JsonParser;
import org.codehaus.jackson.map.DeserializationConfig;
import org.codehaus.jackson.map.JsonMappingException;
import org.codehaus.jackson.map.ObjectMapper;

/* JADX INFO: loaded from: classes5.dex */
public class JacksonNetworkResponseParser implements TypedNetworkResponseParser {
    private final ObjectMapper objectMapper;

    private static class ObjectMapperHolder {
        private static final ObjectMapper objectMapper;

        private ObjectMapperHolder() {
        }

        static {
            ObjectMapper objectMapper2 = new ObjectMapper();
            objectMapper = objectMapper2;
            objectMapper2.configure(DeserializationConfig.Feature.FAIL_ON_UNKNOWN_PROPERTIES, false);
            objectMapper2.configure(JsonParser.Feature.ALLOW_UNQUOTED_CONTROL_CHARS, true);
        }

        /* JADX INFO: Access modifiers changed from: private */
        public static ObjectMapper defaultObjectMapper() {
            return objectMapper;
        }
    }

    public JacksonNetworkResponseParser() {
        this(ObjectMapperHolder.defaultObjectMapper());
    }

    public JacksonNetworkResponseParser(ObjectMapper objectMapper) {
        Assert.notNull(objectMapper, "ObjectMapper");
        this.objectMapper = objectMapper;
    }

    protected final String getBodyString(NetworkResponse networkResponse) throws UnsupportedEncodingException {
        return new String(networkResponse.data, HttpHeaderParser.parseCharset(networkResponse.headers));
    }

    @Override // com.navercorp.volleyextensions.volleyer.response.parser.NetworkResponseParser
    public <T> Response<T> parseNetworkResponse(NetworkResponse networkResponse, Class<T> cls) {
        Assert.notNull(networkResponse, "Response");
        Assert.notNull(cls, "Class token");
        try {
            return Response.success(this.objectMapper.readValue(getBodyString(networkResponse), cls), HttpHeaderParser.parseCacheHeaders(networkResponse));
        } catch (Exception e) {
            return Response.error(new VolleyError(e));
        } catch (JsonMappingException e2) {
            return Response.error(new ParseError((Throwable) e2));
        } catch (JsonParseException e3) {
            return Response.error(new ParseError((Throwable) e3));
        } catch (UnsupportedEncodingException e4) {
            return Response.error(new ParseError(e4));
        } catch (IOException e5) {
            return Response.error(new VolleyError(e5));
        }
    }

    @Override // com.navercorp.volleyextensions.volleyer.response.parser.TypedNetworkResponseParser
    public ContentTypes getContentTypes() {
        return new ContentTypes(ContentType.CONTENT_TYPE_APPLICATION_JSON, ContentType.CONTENT_TYPE_TEXT_JSON);
    }
}
