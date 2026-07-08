package com.naver.glink.android.sdk.api.request;

import android.app.Activity;
import android.text.TextUtils;
import com.google.android.gms.actions.SearchIntents;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.naver.glink.android.sdk.a.d;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.ui.profile.image.a;
import com.naver.glink.android.sdk.ui.write.model.WritingArticle;
import com.navercorp.volleyextensions.volleyer.http.ContentType;
import com.navercorp.volleyextensions.volleyer.multipart.StringPart;
import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class GRequests {
    public static Request<GResponses.ConnectionsResponse> connectionsRequest() {
        HashMap map = new HashMap();
        map.put("serviceId", a.b);
        return new Request<>(Builders.commentBuilder(0, c.d().c.d, "/gpop/v1/connections.json", map, null, GResponses.ConnectionsResponse.class), 10000);
    }

    public static Request<Responses.CafeResponse> cafeRequest(String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.remove("channelId");
        if (!TextUtils.isEmpty(str)) {
            mapDefaultParameters.put("cafeLangCode", str);
        }
        return get("/cafe", mapDefaultParameters, Responses.CafeResponse.class);
    }

    public static Request<Responses.MenusResponse> menusRequest(boolean z) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put(FirebaseAnalytics.Event.SEARCH, String.valueOf(z));
        return get("/menus", mapDefaultParameters, Responses.MenusResponse.class);
    }

    public static Request<Responses.HomeResponse> homeRequest() {
        return get("/home", defaultParameters(), Responses.HomeResponse.class);
    }

    public static Request<Responses.ArticlesResponse> articlesRequest(int i, int i2, int i3) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        if (i != 0) {
            mapDefaultParameters.put("menuId", String.valueOf(i));
        }
        if (i2 > -1) {
            mapDefaultParameters.put("lastArticleId", String.valueOf(i2));
        }
        mapDefaultParameters.put("count", String.valueOf(i3));
        return get("/articles", mapDefaultParameters, Responses.ArticlesResponse.class);
    }

    public static Request<Responses.ArticlesResponse> searchRequest(int i, String str, int i2, int i3) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        if (i == 0) {
            mapDefaultParameters.put("menuId", String.valueOf(0));
        } else {
            mapDefaultParameters.put("menuId", String.valueOf(i));
            mapDefaultParameters.put("searchScope", "MENU");
        }
        mapDefaultParameters.put(SearchIntents.EXTRA_QUERY, str);
        mapDefaultParameters.put("page", String.valueOf(i2));
        mapDefaultParameters.put("count", String.valueOf(i3));
        return get("/search", mapDefaultParameters, Responses.ArticlesResponse.class);
    }

    public static Request<GResponses.ArticleResponse> articleRequest(int i) {
        return get("/articles/" + i, defaultParameters(), GResponses.ArticleResponse.class);
    }

    public static Request<Responses.WriteArticleResponse> writeArticleRequest() {
        return get("/write/article", defaultParameters(), Responses.WriteArticleResponse.class);
    }

    public static Request<Responses.WriteArticleResponse> modifyArticleRequest(int i) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("articleId", String.valueOf(i));
        return get("/modify/article", mapDefaultParameters, Responses.WriteArticleResponse.class);
    }

    public static Request<Responses.SaveArticleResponse> saveArticleRequest(WritingArticle writingArticle) {
        Request<Responses.SaveArticleResponse> requestPut;
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("menuId", String.valueOf(writingArticle.c()));
        mapDefaultParameters.put("subject", writingArticle.d());
        mapDefaultParameters.put("contents", writingArticle.q());
        if (writingArticle.g()) {
            requestPut = post("/articles", mapDefaultParameters, Responses.SaveArticleResponse.class);
        } else {
            requestPut = put("/articles/" + writingArticle.b(), mapDefaultParameters, Responses.SaveArticleResponse.class);
        }
        requestPut.setTimeoutMs(20000);
        return requestPut;
    }

    public static Request<Responses.SuccessResponse> deleteArticleRequest(int i) {
        return delete("/articles/" + i, defaultParameters(), Responses.SuccessResponse.class);
    }

    public static Request<Responses.SuccessResponse> reportArticleRequest(int i) {
        return post("/report/articles/" + i, defaultParameters(), Responses.SuccessResponse.class);
    }

    public static Request<Responses.MemberResponse> memberRequest() {
        return get("/member/", defaultParameters(), Responses.MemberResponse.class);
    }

    public static Request<Responses.MemberResponse> otherMemberRequest(String str) {
        return get("/members/" + str, defaultParameters(), Responses.MemberResponse.class);
    }

    public static Request<Responses.MemberArticlesResponse> memberArticleRequest(String str, String str2, String str3, String str4) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("articleType", str);
        if (!String.valueOf(-1).equals(str2)) {
            mapDefaultParameters.put(str3, str2);
        }
        mapDefaultParameters.put("count", String.valueOf(10));
        return get("/members/" + str4 + "/articles", mapDefaultParameters, Responses.MemberArticlesResponse.class);
    }

    public static Request<Responses.AvailableResponse> nicknameAvailableRequest(String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("nickname", str);
        return get("/nicknameAvailable", mapDefaultParameters, Responses.AvailableResponse.class);
    }

    public static Request<Response> membersRequest(String str, String str2, String str3, String str4) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("nickname", str2);
        mapDefaultParameters.put("profileImageStatus", str4);
        if (str3 != null) {
            mapDefaultParameters.put("profileImageUrl", str3);
        }
        return put("/members/" + str, mapDefaultParameters, Response.class);
    }

    static Request<Responses.SuccessResponse> statisticsRequest(String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("type", str);
        return post("/statistics", mapDefaultParameters, Responses.SuccessResponse.class);
    }

    public static void executeStaticsRequest(Activity activity, String str) {
        statisticsRequest(str).execute(activity, 0, null);
    }

    public static Request<Responses.SuccessResponse> gameStatisticsRequest(Map<String, String> map) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.putAll(map);
        return post("/statistics/game", mapDefaultParameters, Responses.SuccessResponse.class);
    }

    public static Request<Responses.PlayUrlResponse> playUrlRequest(String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("videoId", str);
        return get("/playurl/video", mapDefaultParameters, Responses.PlayUrlResponse.class);
    }

    public static Request<Responses.SuccessResponse> glinkUsersRequest(String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("gameUserId", str);
        Request<Responses.SuccessResponse> requestPost = post("/glinkUsers", mapDefaultParameters, Responses.SuccessResponse.class);
        requestPost.setRetryLoginError(false);
        return requestPost;
    }

    public static Request<Responses.AttachAuthResponse> photoKeyRequest() {
        return get("/uploader/photo/key", defaultParameters(), Responses.AttachAuthResponse.class);
    }

    public static Request<Responses.SuccessResponse> logoutRequest() {
        return get("/logout", defaultParameters(), Responses.SuccessResponse.class);
    }

    public static Request<GResponses.AttachImageResponse> attachImageRequest(Responses.AttachAuthResponse attachAuthResponse, File file) {
        StringBuilder sb = new StringBuilder("/");
        sb.append(attachAuthResponse.key);
        sb.append("/simpleUpload/");
        int i = attachAuthResponse.index;
        attachAuthResponse.index = i + 1;
        sb.append(i);
        String str = sb.toString() + "?extractAnimatedCnt=true";
        ArrayList arrayList = new ArrayList();
        arrayList.add(new StringPart("serviceName", a.b));
        arrayList.add(new RenameFilePart("image", file, ContentType.createContentType(d.b(file))));
        return new Request<>(Builders.commonBuilder(1, c.d().c.e, str, null, arrayList, GResponses.AttachImageResponse.class), 60000, new XmlNetworkResponseParser());
    }

    private static <T extends Response> Request<T> get(String str, Map<String, String> map, Class<T> cls) {
        return request(0, str, map, cls);
    }

    private static <T extends Response> Request<T> post(String str, Map<String, String> map, Class<T> cls) {
        return request(1, str, map, cls);
    }

    private static <T extends Response> Request<T> delete(String str, Map<String, String> map, Class<T> cls) {
        return request(3, str, map, cls);
    }

    private static <T extends Response> Request<T> put(String str, Map<String, String> map, Class<T> cls) {
        return request(2, str, map, cls);
    }

    private static <T extends Response> Request<T> request(int i, String str, Map<String, String> map, Class<T> cls) {
        return new Request<>(Builders.gBuilder(i, c.d().c.d + "/plug", str, map, null, cls), 10000);
    }

    static Map<String, String> defaultParameters() {
        HashMap map = new HashMap();
        map.put("cafeId", String.valueOf(c.d().e.f131a));
        if (CacheRequests.getChannelId() != -1) {
            map.put("channelId", String.valueOf(CacheRequests.getChannelId()));
        }
        map.put("timeZoneId", RequestHelper.getTimeZoneId());
        map.put("langCode", RequestHelper.getSystemLangCode());
        return map;
    }
}
