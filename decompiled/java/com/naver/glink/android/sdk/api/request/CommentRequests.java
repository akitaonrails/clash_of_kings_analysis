package com.naver.glink.android.sdk.api.request;

import android.text.Html;
import android.text.TextUtils;
import com.facebook.share.internal.ShareConstants;
import com.google.gson.GsonBuilder;
import com.naver.glink.android.sdk.a.h;
import com.naver.glink.android.sdk.a.l;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.model.BaseModel;
import com.naver.glink.android.sdk.model.Comment;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import com.vk.api.sdk.exceptions.VKApiCodes;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import org.apache.http.cookie.ClientCookie;

/* JADX INFO: loaded from: classes5.dex */
public class CommentRequests {
    public static final int PAGE_SIZE = 10;

    public static class CommentPostResponse extends CommentResponse<Result> {

        public static class Result {
            public CommentsResponse.CommonComment comment;
            public CommentsResponse.Count count = CommentsResponse.Count.nullCount();
            public CommentsResponse.CommonComment parent;
        }
    }

    public static Request<CommentPostResponse> saveRequest(Comment comment, int i) {
        String string;
        Map<String, String> mapDefaultParameters = defaultParameters(comment.articleId);
        mapDefaultParameters.put("objectUrl", "http://www.naver.com");
        mapDefaultParameters.put("commentType", "txt");
        mapDefaultParameters.put("resultType", ClientCookie.COMMENT_ATTR);
        if (i != -1) {
            mapDefaultParameters.put(ShareConstants.MEDIA_EXTENSION, new CommentsResponse.Extension(i).toJsonString());
        }
        if (TextUtils.isEmpty(comment.mentionId)) {
            mapDefaultParameters.put("contents", comment.content);
        } else {
            mapDefaultParameters.put("contents", String.format("@%s %s", comment.mentionId, comment.content));
        }
        if (comment.refCommentId != -1) {
            mapDefaultParameters.put("parentCommentNo", String.valueOf(comment.refCommentId));
        }
        if (!TextUtils.isEmpty(comment.mentionId)) {
            HashMap map = new HashMap();
            map.put("mentions[" + comment.mentionId + "]", comment.mentionNickname);
            StringBuilder sb = new StringBuilder("?");
            sb.append(RequestHelper.makeQueryString(map));
            string = sb.toString();
        } else {
            string = "";
        }
        if (comment.id == -1) {
            return post("/cbox/v2_neo_create_json.json" + string, mapDefaultParameters, CommentPostResponse.class);
        }
        mapDefaultParameters.put("commentNo", String.valueOf(comment.id));
        return post("/cbox/v2_neo_update_json.json" + string, mapDefaultParameters, CommentPostResponse.class);
    }

    public static Request<CommentPostResponse> deleteRequest(int i, CommentsResponse.CommonComment commonComment) {
        Map<String, String> mapDefaultParameters = defaultParameters(i);
        mapDefaultParameters.put("commentNo", String.valueOf(commonComment.commentNo));
        mapDefaultParameters.put("resultType", ClientCookie.COMMENT_ATTR);
        return post("/cbox/v2_neo_delete_json.json", mapDefaultParameters, CommentPostResponse.class);
    }

    public static Request<CommentsResponse> commentsRequest(int i, int i2) {
        Map<String, String> mapDefaultParameters = defaultParameters(i);
        mapDefaultParameters.put("sort", "new");
        mapDefaultParameters.put("pageSize", String.valueOf(10));
        if (i2 != -1) {
            mapDefaultParameters.put("current", String.valueOf(i2));
        }
        return get("/cbox/v2_neo_list_json.json", mapDefaultParameters, CommentsResponse.class);
    }

    public static Request<CommentsResponse> repliesRequest(int i, int i2, int i3) {
        Map<String, String> mapDefaultParameters = defaultParameters(i);
        mapDefaultParameters.put("sort", "old");
        mapDefaultParameters.put("page", String.valueOf(i3));
        mapDefaultParameters.put("pageSize", String.valueOf(10));
        if (i2 != -1) {
            mapDefaultParameters.put("parentCommentNo", String.valueOf(i2));
        }
        return get("/cbox/v2_neo_list_json.json", mapDefaultParameters, CommentsResponse.class);
    }

    private static <T extends Response> Request<T> get(String str, Map<String, String> map, Class<T> cls) {
        return request(0, str, map, cls);
    }

    private static <T extends Response> Request<T> post(String str, Map<String, String> map, Class<T> cls) {
        return request(1, str, map, cls);
    }

    private static <T extends Response> Request<T> request(int i, String str, Map<String, String> map, Class<T> cls) {
        return new Request<>(Builders.commentBuilder(i, c.d().c.d + "/plug", str, map, null, cls), 10000);
    }

    static Map<String, String> defaultParameters(int i) {
        HashMap map = new HashMap();
        map.put(VKApiCodes.PARAM_LANG, RequestHelper.getSystemLangCode());
        map.put("pool", "cbox2");
        map.put("clientType", "app-android");
        map.put("ticket", "glink");
        map.put("snsCode", com.naver.glink.android.sdk.login.neoid.c.b(c.k()));
        int i2 = c.d().e.f131a;
        int channelId = CacheRequests.getChannelId();
        map.put("groupId", String.valueOf(i2));
        map.put("objectId", i2 + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + channelId);
        map.put("categoryId", String.valueOf(i));
        return map;
    }

    public static class CommentResponse<T> extends Response {
        public int code;
        public String country;
        public String date;
        public String lang;
        public T result;
        public boolean success;

        @Override // com.naver.glink.android.sdk.api.Response
        public String getMessage() {
            return this.message;
        }
    }

    public static class CommentsResponse extends CommentResponse<Result> {

        public static class Page {
            public int endRow;
            public int firstPage;
            public int indexSize;
            public int lastPage;
            public int nextPage;
            public int page;
            public int pageSize;
            public int prevPage;
            public int startIndex;
            public int startRow;
            public int totalPages;
            public int totalRows;
        }

        public static class Result {
            public Page pageModel;
            public CommonComment parent;
            public Count count = Count.nullCount();
            public List<CommonComment> commentList = Collections.emptyList();

            public int getLastCommentNo() {
                return this.commentList.get(r0.size() - 1).commentNo;
            }

            public boolean isLastRequest() {
                Page page = this.pageModel;
                if (page == null) {
                    return true;
                }
                return this.parent == null ? this.commentList.size() < this.pageModel.pageSize : page.prevPage == 0;
            }

            public List<CommonComment> getReversedComments() {
                ArrayList arrayList = new ArrayList(this.commentList);
                Collections.reverse(arrayList);
                return arrayList;
            }
        }

        public static class Count {
            public int comment;
            public int exposeCount;
            public int reply;
            public int total;

            static Count nullCount() {
                return new Count();
            }
        }

        public static class CommonComment extends BaseModel {
            public static final int INVALID_CAFE_MEMBER_LEVEL = -1;
            public int commentNo;
            private String contents;
            public boolean deleted;
            public String extension;
            public String formattedDate;
            public String lang;
            public boolean manager;
            public boolean mine;
            public boolean open;
            public int parentCommentNo;
            public String regTimeGmt;
            public int replyCount;
            public int replyLevel;
            public int status;
            private String unescapeContents;
            public String userIdNo;
            public String userName;
            public String userProfileImage;
            public boolean visible;
            public List<CommonComment> replyList = Collections.emptyList();
            public Map<String, String> mentions = Collections.emptyMap();

            public String getFormattedDate() {
                if (this.formattedDate == null) {
                    this.formattedDate = h.a(this.regTimeGmt);
                }
                return this.formattedDate;
            }

            public boolean isComment() {
                return !isReply();
            }

            public boolean isReply() {
                return this.replyLevel > 1;
            }

            public int getLastRepliesPage() {
                int i = this.replyCount;
                int i2 = i / 10;
                return i % 10 > 0 ? i2 + 1 : i2;
            }

            public String getContents() {
                if (this.unescapeContents == null) {
                    this.unescapeContents = l.b(this.contents);
                }
                return this.unescapeContents;
            }

            public String getContentsForEditing() {
                String contents = getContents();
                Map<String, String> map = this.mentions;
                if (map != null) {
                    Iterator<String> it = map.keySet().iterator();
                    while (it.hasNext()) {
                        contents = contents.replace("@" + it.next() + " ", "");
                    }
                }
                return contents;
            }

            public boolean hasMention() {
                Map<String, String> map = this.mentions;
                return (map == null || map.isEmpty()) ? false : true;
            }

            public String getMentionId() {
                if (!hasMention()) {
                    return null;
                }
                Iterator<String> it = this.mentions.keySet().iterator();
                if (it.hasNext()) {
                    return it.next();
                }
                return null;
            }

            public String getMentionNickname() {
                if (hasMention()) {
                    return this.mentions.get(getMentionId());
                }
                return null;
            }

            public int getCafeMemberLevel() {
                try {
                    String string = TextUtils.isEmpty(this.extension) ? null : Html.fromHtml(this.extension).toString();
                    if (TextUtils.isEmpty(string)) {
                        return -1;
                    }
                    return ((Extension) new GsonBuilder().create().fromJson(string, Extension.class)).cafeMemberLevel;
                } catch (Exception unused) {
                    return -1;
                }
            }
        }

        public static class Extension extends BaseModel {
            public final int cafeMemberLevel;

            Extension(int i) {
                this.cafeMemberLevel = i;
            }
        }
    }
}
