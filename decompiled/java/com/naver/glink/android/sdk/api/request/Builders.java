package com.naver.glink.android.sdk.api.request;

import android.text.TextUtils;
import android.util.Log;
import com.android.volley.RequestQueue;
import com.android.volley.Response;
import com.naver.api.security.HmacUtil;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.configure.SdkBuildPhase;
import com.naver.glink.android.sdk.login.a;
import com.naver.glink.android.sdk.login.neoid.NeoIdSdkManager;
import com.navercorp.volleyextensions.volleyer.Volleyer;
import com.navercorp.volleyextensions.volleyer.builder.DeleteBuilder;
import com.navercorp.volleyextensions.volleyer.builder.GetBuilder;
import com.navercorp.volleyextensions.volleyer.builder.PostBuilder;
import com.navercorp.volleyextensions.volleyer.builder.PutBuilder;
import com.navercorp.volleyextensions.volleyer.multipart.AbstractPart;
import com.navercorp.volleyextensions.volleyer.response.parser.NetworkResponseParser;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class Builders {
    static final String TAG = "Builders";

    interface Builder<T extends Response> {
        com.android.volley.Request<T> buildRequest(RequestQueue requestQueue, Response.Listener<T> listener, Response.ErrorListener errorListener, NetworkResponseParser networkResponseParser);

        Map<String, String> headers();

        String url();
    }

    static <T extends com.naver.glink.android.sdk.api.Response> Builder<T> builder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
        return new CafeBuilder(i, str, str2, map, list, cls);
    }

    static <T extends com.naver.glink.android.sdk.api.Response> Builder<T> gBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
        return new GBuilder(i, str, str2, map, list, cls);
    }

    static <T extends com.naver.glink.android.sdk.api.Response> Builder<T> commonBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
        return new CommonBuilder(i, str, str2, map, list, cls);
    }

    static <T extends com.naver.glink.android.sdk.api.Response> Builder<T> commentBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
        return new CommonBuilder(i, str, str2, map, list, cls);
    }

    static <T extends com.naver.glink.android.sdk.api.Response> Builder<T> likeBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
        return new LikeBuilder(i, str, str2, map, list, cls);
    }

    static <T extends com.naver.glink.android.sdk.api.Response> Builder<T> videoUploadBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
        return new VideoUploadBuilder(i, str, str2, map, list, cls);
    }

    static <T extends com.naver.glink.android.sdk.api.Response> Builder<T> VideoPlayLogBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
        return new VideoPlayLogBuilder(i, str, str2, map, list, cls);
    }

    private static abstract class AbstractBuilder<T extends com.naver.glink.android.sdk.api.Response> implements Builder<T> {
        final String host;
        final int method;
        final Map<String, String> parameters;
        final List<AbstractPart> parts;
        final String path;
        final Class<T> responseClass;

        AbstractBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
            this.method = i;
            this.host = str;
            this.path = str2;
            this.parameters = map;
            this.parts = list;
            this.responseClass = cls;
        }

        public String queryString() {
            return RequestHelper.makeQueryString(this.parameters);
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public com.android.volley.Request<T> buildRequest(RequestQueue requestQueue, Response.Listener<T> listener, Response.ErrorListener errorListener, NetworkResponseParser networkResponseParser) {
            int i = this.method;
            if (i == 0) {
                GetBuilder getBuilder = Volleyer.volleyer(requestQueue).get(url());
                for (Map.Entry<String, String> entry : headers().entrySet()) {
                    getBuilder.addHeader(entry.getKey(), entry.getValue());
                }
                return getBuilder.withTargetClass(this.responseClass).withResponseParser(networkResponseParser).withListener(listener).withErrorListener(errorListener).execute();
            }
            if (i == 1) {
                PostBuilder postBuilderPost = Volleyer.volleyer(requestQueue).post(url());
                for (Map.Entry<String, String> entry2 : headers().entrySet()) {
                    postBuilderPost.addHeader(entry2.getKey(), entry2.getValue());
                }
                String strQueryString = queryString();
                if (!TextUtils.isEmpty(strQueryString)) {
                    postBuilderPost.withBody(strQueryString.getBytes());
                }
                List<AbstractPart> list = this.parts;
                if (list != null) {
                    Iterator<AbstractPart> it = list.iterator();
                    while (it.hasNext()) {
                        postBuilderPost.addPart(it.next());
                    }
                }
                return postBuilderPost.withTargetClass(this.responseClass).withResponseParser(networkResponseParser).withListener(listener).withErrorListener(errorListener).execute();
            }
            if (i != 2) {
                if (i == 3) {
                    DeleteBuilder deleteBuilderDelete = Volleyer.volleyer(requestQueue).delete(url());
                    for (Map.Entry<String, String> entry3 : headers().entrySet()) {
                        deleteBuilderDelete.addHeader(entry3.getKey(), entry3.getValue());
                    }
                    return deleteBuilderDelete.withTargetClass(this.responseClass).withResponseParser(networkResponseParser).withListener(listener).withErrorListener(errorListener).execute();
                }
                throw new IllegalArgumentException("지원하지 않는 method 입니다.");
            }
            PutBuilder putBuilderPut = Volleyer.volleyer(requestQueue).put(url());
            for (Map.Entry<String, String> entry4 : headers().entrySet()) {
                putBuilderPut.addHeader(entry4.getKey(), entry4.getValue());
            }
            String strQueryString2 = queryString();
            if (!TextUtils.isEmpty(strQueryString2)) {
                putBuilderPut.withBody(strQueryString2.getBytes());
            }
            return putBuilderPut.withTargetClass(this.responseClass).withResponseParser(networkResponseParser).withListener(listener).withErrorListener(errorListener).execute();
        }
    }

    private static class CafeBuilder<T extends com.naver.glink.android.sdk.api.Response> extends AbstractBuilder<T> {
        CafeBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
            super(i, str, str2, map, list, cls);
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public Map<String, String> headers() {
            HashMap map = new HashMap();
            map.put("User-Agent", RequestHelper.getUserAgent());
            map.put("X-Naver-Client-Id", c.d().d.b);
            map.put("X-Naver-Client-Secret", c.d().d.c);
            String strB = a.b(true);
            if (!TextUtils.isEmpty(strB)) {
                map.put("Authorization", "bearer " + strB);
            }
            return map;
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public String url() {
            if (this.method == 1 || this.method == 2) {
                return this.host + this.path;
            }
            return this.host + this.path + "?" + queryString();
        }
    }

    private static class GBuilder<T extends com.naver.glink.android.sdk.api.Response> extends AbstractBuilder<T> {
        private static final String API_VERSION = "v1";
        private static final String DEV_SERVICE_ID = "e690624732fa43af9f82a6c95a6df852";
        private static final String DEV_SERVICE_KEY = "230d0f2e495042dba9f6786eca86104c";
        private static final String SERVICE_ID = "a753903ee18a4ae590337e987e5f501b";
        private static final String SERVICE_KEY = "f5690df635e24427b75dfc29b733ccdc";

        GBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
            super(i, str, str2, map, list, cls);
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public Map<String, String> headers() {
            HashMap map = new HashMap();
            map.put("User-Agent", RequestHelper.getUserAgent());
            map.put("X-NEOID-service-id", getServiceId());
            map.put("X-NEOID-service-key", getServiceKey());
            map.put("X-NEOID-consumer-key", c.d().e.b);
            String strB = a.b(false);
            if (!TextUtils.isEmpty(strB)) {
                map.put("X-NEOID-access-token", strB);
            }
            return map;
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public String url() {
            if (this.method == 1 || this.method == 2) {
                return this.host + resolvePath();
            }
            return this.host + resolvePath() + "?" + queryString();
        }

        public String resolvePath() {
            return "/plug/v1" + this.path;
        }

        private static String getServiceKey() {
            if (c.d().b == SdkBuildPhase.DEV) {
                return DEV_SERVICE_KEY;
            }
            return SERVICE_KEY;
        }

        private static String getServiceId() {
            if (c.d().b == SdkBuildPhase.DEV) {
                return DEV_SERVICE_ID;
            }
            return SERVICE_ID;
        }
    }

    private static abstract class HMACBuilder<T extends com.naver.glink.android.sdk.api.Response> extends AbstractBuilder<T> {
        private String hmackKey;

        HMACBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
            super(i, str, str2, map, list, cls);
            this.hmackKey = "KBSieWl2uyyEP4pbttFODqkT9oNmZoBbwIsY2q6Tu9DxTOgJnflwBaojawCKTY5k";
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public String url() {
            String str;
            if (this.method == 1 || this.method == 2) {
                str = this.host + this.path;
            } else {
                str = this.host + this.path + "?" + queryString();
            }
            if (TextUtils.isEmpty(this.hmackKey)) {
                return str;
            }
            try {
                return HmacUtil.makeEncryptUrl(HmacUtil.getMac(this.hmackKey), str);
            } catch (Exception e) {
                Log.d(Builders.TAG, "exception: " + e);
                return str;
            }
        }
    }

    private static class CommonBuilder<T extends com.naver.glink.android.sdk.api.Response> extends HMACBuilder<T> {
        CommonBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
            super(i, str, str2, map, list, cls);
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public Map<String, String> headers() {
            HashMap map = new HashMap();
            map.put("User-Agent", RequestHelper.getUserAgent());
            map.put("consumerKey", c.d().e.b);
            if (NeoIdSdkManager.NeoIdTokenState.OK == NeoIdSdkManager.c()) {
                String strD = NeoIdSdkManager.d();
                if (!TextUtils.isEmpty(strD)) {
                    map.put("Authorization", "Bearer " + strD);
                }
            }
            return map;
        }
    }

    private static class LikeBuilder<T extends com.naver.glink.android.sdk.api.Response> extends HMACBuilder<T> {
        LikeBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
            super(i, str, str2, map, list, cls);
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public Map<String, String> headers() {
            HashMap map = new HashMap();
            map.put("Referer", "http://cafe.naver.com");
            return map;
        }
    }

    private static class VideoUploadBuilder<T extends com.naver.glink.android.sdk.api.Response> extends AbstractBuilder<T> {
        public VideoUploadBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
            super(i, str, str2, map, list, cls);
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public Map<String, String> headers() {
            HashMap map = new HashMap();
            map.put("User-Agent", RequestHelper.getUserAgent());
            map.put("Connection", "close");
            return map;
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public String url() {
            if (this.method == 1 || this.method == 2) {
                return this.host + resolvePath();
            }
            return this.host + resolvePath() + "?" + queryString();
        }

        public String resolvePath() {
            return "/upload/" + this.path;
        }
    }

    private static class VideoPlayLogBuilder<T extends com.naver.glink.android.sdk.api.Response> extends AbstractBuilder<T> {
        public VideoPlayLogBuilder(int i, String str, String str2, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
            super(i, str, str2, map, list, cls);
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public Map<String, String> headers() {
            return new HashMap();
        }

        @Override // com.naver.glink.android.sdk.api.request.Builders.Builder
        public String url() {
            if (this.method == 1 || this.method == 2) {
                return this.host + resolvePath();
            }
            return this.host + resolvePath() + "?" + queryString();
        }

        public String resolvePath() {
            return "/etc" + this.path;
        }
    }
}
