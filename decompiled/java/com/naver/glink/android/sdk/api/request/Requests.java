package com.naver.glink.android.sdk.api.request;

import android.app.Activity;
import android.text.TextUtils;
import com.elex.timeline.manager.TimeLineDot;
import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.google.android.gms.actions.SearchIntents;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.naver.glink.android.sdk.a.d;
import com.naver.glink.android.sdk.a.m;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.model.Comment;
import com.naver.glink.android.sdk.ui.write.a;
import com.naver.glink.android.sdk.ui.write.model.WritingArticle;
import com.navercorp.volleyextensions.volleyer.http.ContentType;
import com.navercorp.volleyextensions.volleyer.multipart.AbstractPart;
import com.navercorp.volleyextensions.volleyer.multipart.FilePart;
import com.navercorp.volleyextensions.volleyer.multipart.StringPart;
import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class Requests {
    public static final int DEFAULT_ATTACHMENT_TIMEOUT_MS = 60000;
    public static final int DEFAULT_TIMEOUT_MS = 10000;
    public static final int MINUTES = 60000;
    public static final int SECONDS = 1000;

    public static Request<Responses.CafeResponse> cafeRequest() {
        return get("/cafe", defaultParameters(), Responses.CafeResponse.class);
    }

    public static Request<Responses.MenusResponse> menusRequest(boolean z) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put(FirebaseAnalytics.Event.SEARCH, String.valueOf(z));
        return get("/menus", mapDefaultParameters, Responses.MenusResponse.class);
    }

    public static Request<Responses.AvailableResponse> nicknameAvailableRequest(String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("nickname", str);
        return get("/nicknameAvailable", mapDefaultParameters, Responses.AvailableResponse.class);
    }

    public static Request<Responses.JoinResponse> joinRequest(String str, String str2, boolean z) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("nickname", m.a(str));
        mapDefaultParameters.put("gameUserId", m.a(str2));
        mapDefaultParameters.put("agreeyn", String.valueOf(z));
        return post("/members", mapDefaultParameters, Responses.JoinResponse.class);
    }

    public static Request<Responses.MemberResponse> memberRequest(String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("articleType", m.a(str));
        return get("/member", mapDefaultParameters, Responses.MemberResponse.class);
    }

    public static Request<Response> membersRequest(String str, String str2, String str3, String str4) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("nickname", m.a(str2));
        mapDefaultParameters.put("profileImageStatus", str4);
        if (str3 != null) {
            mapDefaultParameters.put("profileImageUrl", str3);
        }
        return put("/members/" + str, mapDefaultParameters, Response.class);
    }

    public static Request<Responses.SuccessResponse> glinkUsersRequest(String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("gameUserId", str);
        Request<Responses.SuccessResponse> requestPost = post("/glinkUsers", mapDefaultParameters, Responses.SuccessResponse.class);
        requestPost.setRetryLoginError(false);
        return requestPost;
    }

    public static Request<Response> articleRequest(int i, boolean z) {
        String str = "/articles/" + i;
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("portrait", String.valueOf(z));
        return new Request<>(Builders.builder(0, c.d().c.c, resolvePath("/v1" + str), mapDefaultParameters, null, Response.class), 10000);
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
        }
        mapDefaultParameters.put(SearchIntents.EXTRA_QUERY, str);
        mapDefaultParameters.put("page", String.valueOf(i2));
        mapDefaultParameters.put("count", String.valueOf(i3));
        return get("/search", mapDefaultParameters, Responses.ArticlesResponse.class);
    }

    public static Request<Responses.WriteArticleResponse> writeArticleRequest() {
        return get("/write/article", defaultParameters(), Responses.WriteArticleResponse.class);
    }

    public static Request<Responses.SaveArticleResponse> saveArticleRequest(WritingArticle writingArticle) {
        Request<Responses.SaveArticleResponse> requestPut;
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("menuId", String.valueOf(writingArticle.c()));
        mapDefaultParameters.put("subject", m.a(writingArticle.d()));
        mapDefaultParameters.put("jSonResolvedArticle", writingArticle.p());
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

    public static Request<Responses.WriteArticleResponse> modifyArticleRequest(int i) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("articleId", String.valueOf(i));
        return get("/modify/article", mapDefaultParameters, Responses.WriteArticleResponse.class);
    }

    public static Request<Responses.ArticleMetaDataResponse> articleMetaDataRequest(int i) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("articleId", String.valueOf(i));
        return get("/articles/" + i + "/metadata", mapDefaultParameters, Responses.ArticleMetaDataResponse.class);
    }

    public static Request<Responses.AttachAuthResponse> attachAuthRequest() {
        return get("/attach/auth", defaultParameters(), Responses.AttachAuthResponse.class);
    }

    public static Request<Responses.AttachImageResponse> attachImageRequest(Responses.AttachAuthResponse attachAuthResponse, File file) {
        ArrayList arrayList = new ArrayList();
        arrayList.add(new StringPart("cafeId", String.valueOf(c.d().d.f131a)));
        arrayList.add(new StringPart(ViewHierarchyConstants.DIMENSION_WIDTH_KEY, String.valueOf(a.f480a)));
        arrayList.add(new StringPart("key", attachAuthResponse.key));
        arrayList.add(new RenameFilePart("file", file, ContentType.createContentType(d.b(file))));
        return attachRequest("/AttachImage.nhn", null, arrayList, Responses.AttachImageResponse.class);
    }

    public static Request<Responses.AttachMovieResponse> attachMovieRequest(Responses.AttachAuthResponse attachAuthResponse, File file) {
        ArrayList arrayList = new ArrayList();
        arrayList.add(new StringPart("cafeId", String.valueOf(c.d().d.f131a)));
        arrayList.add(new StringPart("key", attachAuthResponse.key));
        arrayList.add(new FilePart("file", file, ContentType.createContentType(d.b(file))));
        return attachRequest("/AttachMovie.nhn", null, arrayList, Responses.AttachMovieResponse.class);
    }

    public static Request<Responses.ArticleLikesResponse> articleLikesRequest(int i) {
        return post("/articles/" + i + "/likes", defaultParameters(), Responses.ArticleLikesResponse.class);
    }

    public static Request<Responses.CommentSaveResponse> saveCommentRequest(Comment comment) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("articleId", String.valueOf(comment.articleId));
        mapDefaultParameters.put("content", m.a(comment.content));
        if (comment.refCommentId != -1) {
            mapDefaultParameters.put("refCommentId", String.valueOf(comment.refCommentId));
        }
        if (!TextUtils.isEmpty(comment.targetMemberId)) {
            mapDefaultParameters.put("targetMemberId", comment.targetMemberId);
        }
        if (comment.id == -1) {
            return post("/articles/" + comment.articleId + "/comments", mapDefaultParameters, Responses.CommentSaveResponse.class);
        }
        mapDefaultParameters.put(TimeLineDot.COMMENT_ID, String.valueOf(comment.id));
        return put("/articles/" + comment.articleId + "/comments/" + comment.id, mapDefaultParameters, Responses.CommentSaveResponse.class);
    }

    public static Request<Responses.CommentDeleteResponse> deleteCommentRequest(Comment comment) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("articleId", String.valueOf(comment.articleId));
        mapDefaultParameters.put(TimeLineDot.COMMENT_ID, String.valueOf(comment.id));
        return delete("/articles/" + comment.articleId + "/comments/" + comment.id, mapDefaultParameters, Responses.CommentDeleteResponse.class);
    }

    public static Request<Responses.CommentsResponse> commentsRequest(int i, int i2) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("page", String.valueOf(i2));
        return get("/articles/" + i + "/comments", mapDefaultParameters, Responses.CommentsResponse.class);
    }

    public static Request<Responses.MemberArticlesResponse> memberArticleRequest(String str, String str2, String str3) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("articleType", m.a(str));
        if (!String.valueOf(-1).equals(str2)) {
            mapDefaultParameters.put(str3, str2);
        }
        mapDefaultParameters.put("count", String.valueOf(10));
        return get("/member/articles", mapDefaultParameters, Responses.MemberArticlesResponse.class);
    }

    public static Request<Responses.MemberResponse> otherMemberRequest(String str, String str2) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("articleType", m.a(str));
        return get("/members/" + str2, mapDefaultParameters, Responses.MemberResponse.class);
    }

    public static Request<Responses.MemberArticlesResponse> otherMemberArticleRequest(String str, String str2, String str3, String str4) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("articleType", m.a(str));
        if (!String.valueOf(-1).equals(str2)) {
            mapDefaultParameters.put(str3, str2);
        }
        mapDefaultParameters.put("count", String.valueOf(10));
        return get("/members/" + str4 + "/articles", mapDefaultParameters, Responses.MemberArticlesResponse.class);
    }

    public static Request<Responses.HomeResponse> homeRequest() {
        return get("/home", defaultParameters(), Responses.HomeResponse.class);
    }

    public static Request<Responses.PlayUrlResponse> playUrlRequest(String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("videoId", str);
        return get("/playurl/video", mapDefaultParameters, Responses.PlayUrlResponse.class);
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
        return new Request<>(Builders.builder(1, c.d().c.f132a, resolvePath("/plug_proxy/v1/statistics/game"), mapDefaultParameters, null, Responses.SuccessResponse.class), 10000);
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
        return new Request<>(Builders.builder(i, c.d().c.f132a, resolvePath("/v1" + str), map, null, cls), 10000);
    }

    public static String resolvePath(String str) {
        StringBuilder sb = com.naver.glink.android.sdk.login.a.a(true) ? new StringBuilder("/glink") : new StringBuilder("/glink_open");
        sb.append(str);
        return sb.toString();
    }

    private static <T extends Response> Request<T> attachRequest(String str, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
        return new Request<>(Builders.builder(1, c.d().c.b, "/glink" + str, map, list, cls), 60000);
    }

    static Map<String, String> defaultParameters() {
        HashMap map = new HashMap();
        map.put("cafeId", String.valueOf(c.d().d.f131a));
        return map;
    }
}
