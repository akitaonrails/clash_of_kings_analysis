package com.elex.timeline.manager;

import android.text.TextUtils;
import com.elex.optc.log.OPTCLogInstance;
import com.elex.optc.log.http.OkHttpUtils;
import com.elex.optc.log.http.interceptor.LoggerInterceptor;
import com.elex.timeline.model.BaseModel;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.model.FansItem;
import com.elex.timeline.model.InformItem;
import com.elex.timeline.model.LikeItem;
import com.elex.timeline.model.MsgInfo;
import com.elex.timeline.model.TimelineItem;
import com.elex.timeline.model.UpdatePersonInfo;
import com.elex.timeline.model.User;
import com.elex.timeline.model.VisitItem;
import com.google.gson.Gson;
import java.util.HashMap;
import java.util.concurrent.TimeUnit;
import okhttp3.MediaType;
import okhttp3.OkHttpClient;

/* JADX INFO: loaded from: classes3.dex */
public class HttpController {
    private static final String CANCEL_COLLECT_TOPIC = "collection/remove";
    private static final String CHANNEL_REMOVE = "channel/remove";
    private static final String COLLECT_TOPIC = "collection/create";
    private static final String COMMENT_CANCAL_DOWNVOTEE = "comment/canceldownvote";
    private static final String COMMENT_CANCAL_UPVOTEE = "comment/cancelupvote";
    private static final String COMMENT_CREATE = "comment/create";
    private static final String COMMENT_DOWNVOTE = "comment/downvote";
    private static final String COMMENT_UPVOTE = "comment/upvote";
    private static final int DEFAULT_MAX_REQUEST = 5;
    private static final int DEFAULT_MAX_RETRY = 3;
    private static final long DEFAULT_TIMEOUT = 10000;
    private static final String FANS_FOLLOW = "fans/follow";
    private static final String FANS_UNFOLLOW = "fans/unfollow";
    public static final String Firebase_BaseUrl = "https://microblog.service.cok.chat/microblog/";
    private static final String LIKE_CREATE = "like/create";
    private static final String LIKE_REMOVE = "like/remove";
    public static final String MEDIA_TYPE_JSON = "application/json; charset=utf-8";
    private static final String MESSAGE_READ = "message/read";
    private static final String MESSAGE_SEND = "message/send";
    public static final String TAG = "OPT.HTTP";
    private static final String TOPIC_COMPLAIN = "topic/complain";
    protected static final String TOPIC_CREATE = "topic/create";
    private static final String TOPIC_READ = "topic/read";
    private static final String USER_CREATE = "user/create";
    private static final String USER_READ_BECOMMENT = "user/readBeComment";
    private static final String USER_UPDATE = "user/update";
    private static final String USER_VISIT = "user/visit";
    private static HttpController mInstance;
    private String appId;

    public void complainUser() {
    }

    public static HttpController getInstance() {
        if (mInstance == null) {
            synchronized (HttpController.class) {
                if (mInstance == null) {
                    mInstance = new HttpController();
                }
            }
        }
        return mInstance;
    }

    public HttpController() {
        initHttp();
    }

    public static void initHttp() {
        OkHttpUtils.initClient(new OkHttpClient.Builder().connectTimeout(10000L, TimeUnit.MILLISECONDS).readTimeout(10000L, TimeUnit.MILLISECONDS).addInterceptor(new LoggerInterceptor("OPT.HTTP", true)).build());
        OPTCLogInstance.getInstance().setDebugEnable(true);
        OkHttpUtils.getInstance().getOkHttpClient().dispatcher().setMaxRequests(5);
    }

    public void post(String str, HashMap<String, Object> map, TimelineCallback timelineCallback) {
        if (TextUtils.isEmpty(str) || map == null || map.size() == 0) {
            return;
        }
        map.put("appId", this.appId);
        OkHttpUtils.postString().url(str).content(new Gson().toJson(map)).mediaType(MediaType.parse("application/json; charset=utf-8")).build().execute(timelineCallback);
    }

    public void postString(String str, HashMap<String, String> map, TimelineCallback timelineCallback) {
        if (TextUtils.isEmpty(str) || map == null || map.size() == 0) {
            return;
        }
        map.put("appId", this.appId);
        OkHttpUtils.postString().url(str).content(new Gson().toJson(map)).mediaType(MediaType.parse("application/json; charset=utf-8")).build().execute(timelineCallback);
    }

    public void post(String str, BaseModel baseModel, TimelineCallback timelineCallback) {
        if (TextUtils.isEmpty(str) || baseModel == null) {
            return;
        }
        baseModel.setAppId(this.appId);
        OkHttpUtils.postString().url(str).content(new Gson().toJson(baseModel)).mediaType(MediaType.parse("application/json; charset=utf-8")).build().execute(timelineCallback);
    }

    public void registerUser(HashMap<String, Object> map, TimelineCallback timelineCallback) {
        getInstance().post("https://microblog.service.cok.chat/microblog/user/create", map, timelineCallback);
    }

    public void registerUser(User user, TimelineCallback timelineCallback) {
        getInstance().post("https://microblog.service.cok.chat/microblog/user/create", user, timelineCallback);
    }

    public void addComment(CommentItem commentItem, TimelineCallback timelineCallback) {
        HashMap map = new HashMap();
        map.put(TimeLineDot.URL_PATH, COMMENT_CREATE);
        map.put(TimeLineDot.TOPIC_ID, commentItem.getTopicId());
        TimeLineDot.dot(map);
        getInstance().post("https://microblog.service.cok.chat/microblog/comment/create", commentItem, timelineCallback);
    }

    public void addLike(LikeItem likeItem, TimelineCallback timelineCallback) {
        HashMap map = new HashMap();
        map.put(TimeLineDot.URL_PATH, LIKE_CREATE);
        if (likeItem != null && !TextUtils.isEmpty(likeItem.getTopicId())) {
            map.put(TimeLineDot.TOPIC_ID, likeItem.getTopicId());
        }
        TimeLineDot.dot(map);
        getInstance().post("https://microblog.service.cok.chat/microblog/like/create", likeItem, timelineCallback);
    }

    public void informperson(InformItem informItem, TimelineCallback timelineCallback) {
        TimeLineDot.dot(TimeLineDot.URL_PATH, TOPIC_COMPLAIN);
        getInstance().post("https://microblog.service.cok.chat/microblog/topic/complain", informItem, timelineCallback);
    }

    public void cancelLike(LikeItem likeItem, TimelineCallback timelineCallback) {
        getInstance().post("https://microblog.service.cok.chat/microblog/like/remove", likeItem, timelineCallback);
    }

    public void createTopic(TimelineItem timelineItem, TimelineCallback timelineCallback) {
        HashMap map = new HashMap();
        map.put(TimeLineDot.URL_PATH, "topic/create");
        if (timelineItem != null && !TextUtils.isEmpty(timelineItem.getThemeId())) {
            map.put(TimeLineDot.THEME_ID, timelineItem.getThemeId());
        }
        TimeLineDot.dot(map);
        getInstance().post("https://microblog.service.cok.chat/microblog/topic/create", timelineItem, timelineCallback);
    }

    public void updateUser(UpdatePersonInfo updatePersonInfo, TimelineCallback timelineCallback) {
        getInstance().post("https://microblog.service.cok.chat/microblog/user/update", updatePersonInfo, timelineCallback);
    }

    public void channelRemove(String str) {
        HashMap<String, String> map = new HashMap<>();
        map.put("oppositeUid", str);
        map.put("uid", UserManager.getInstance().user.getUid());
        getInstance().postString("https://microblog.service.cok.chat/microblog/channel/remove", map, new TimelineCallback() { // from class: com.elex.timeline.manager.HttpController.1
            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFailed(int i, String str2) {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFinish() {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onSuccess(String str2) {
            }
        });
    }

    public void messageRead(String str) {
        HashMap<String, String> map = new HashMap<>();
        map.put("oppositeUid", str);
        map.put("uid", UserManager.getInstance().user.getUid());
        getInstance().postString("https://microblog.service.cok.chat/microblog/message/read", map, new TimelineCallback() { // from class: com.elex.timeline.manager.HttpController.2
            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFailed(int i, String str2) {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFinish() {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onSuccess(String str2) {
            }
        });
    }

    public void messageSend(MsgInfo msgInfo, TimelineCallback timelineCallback) {
        TimeLineDot.dot(TimeLineDot.URL_PATH, MESSAGE_SEND);
        msgInfo.setVersion(1);
        getInstance().post("https://microblog.service.cok.chat/microblog/message/send", msgInfo, timelineCallback);
    }

    public void readBeComment() {
        HashMap<String, String> map = new HashMap<>();
        map.put("uid", UserManager.getInstance().user.getUid());
        getInstance().postString("https://microblog.service.cok.chat/microblog/user/readBeComment", map, new TimelineCallback() { // from class: com.elex.timeline.manager.HttpController.3
            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFailed(int i, String str) {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFinish() {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onSuccess(String str) {
            }
        });
    }

    public void unFollow(FansItem fansItem, TimelineCallback timelineCallback) {
        getInstance().post("https://microblog.service.cok.chat/microblog/fans/unfollow", fansItem, timelineCallback);
    }

    public void follow(FansItem fansItem, TimelineCallback timelineCallback) {
        TimeLineDot.dot(TimeLineDot.URL_PATH, FANS_FOLLOW);
        getInstance().post("https://microblog.service.cok.chat/microblog/fans/follow", fansItem, timelineCallback);
    }

    public void visit(VisitItem visitItem, TimelineCallback timelineCallback) {
        TimeLineDot.dot(TimeLineDot.URL_PATH, USER_VISIT);
        getInstance().post("https://microblog.service.cok.chat/microblog/user/visit", visitItem, timelineCallback);
    }

    public void readTopic(String str) {
        HashMap map = new HashMap();
        map.put(TimeLineDot.URL_PATH, TOPIC_READ);
        map.put(TimeLineDot.TOPIC_ID, str);
        TimeLineDot.dot(map);
        HashMap<String, String> map2 = new HashMap<>();
        map2.put(TimeLineDot.TOPIC_ID, str);
        map2.put("uid", UserManager.getInstance().user.getUid());
        postString("https://microblog.service.cok.chat/microblog/topic/read", map2, new TimelineCallback() { // from class: com.elex.timeline.manager.HttpController.4
            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFailed(int i, String str2) {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFinish() {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onSuccess(String str2) {
            }
        });
    }

    public void setAppId(String str) {
        this.appId = str;
    }

    public void registerUser(String str, String str2, String str3, TimelineCallback timelineCallback) {
        HashMap<String, String> map = new HashMap<>();
        map.put("gameUid", str);
        map.put("serverId", str2);
        map.put("nickName", str3);
        getInstance().postString("https://microblog.service.cok.chat/microblog/user/create", map, timelineCallback);
    }

    public void upVote(CommentItem commentItem, TimelineCallback timelineCallback) {
        String uid = UserManager.getInstance().user.getUid();
        HashMap map = new HashMap();
        map.put(TimeLineDot.URL_PATH, COMMENT_UPVOTE);
        map.put(TimeLineDot.TOPIC_ID, commentItem.getTopicId());
        map.put("createUid", uid);
        map.put(TimeLineDot.COMMENT_ID, commentItem.getId());
        TimeLineDot.dot(map);
        HashMap<String, String> map2 = new HashMap<>();
        map2.put("appId", this.appId);
        map2.put("createUid", uid);
        map2.put(TimeLineDot.COMMENT_ID, commentItem.getId());
        getInstance().postString("https://microblog.service.cok.chat/microblog/comment/upvote", map2, timelineCallback);
    }

    public void cancelUpVote(CommentItem commentItem, TimelineCallback timelineCallback) {
        String uid = UserManager.getInstance().user.getUid();
        HashMap map = new HashMap();
        map.put(TimeLineDot.URL_PATH, COMMENT_CANCAL_UPVOTEE);
        map.put(TimeLineDot.TOPIC_ID, commentItem.getTopicId());
        map.put("createUid", uid);
        map.put(TimeLineDot.COMMENT_ID, commentItem.getId());
        TimeLineDot.dot(map);
        HashMap<String, String> map2 = new HashMap<>();
        map2.put("appId", this.appId);
        map2.put("createUid", uid);
        map2.put(TimeLineDot.COMMENT_ID, commentItem.getId());
        getInstance().postString("https://microblog.service.cok.chat/microblog/comment/cancelupvote", map2, timelineCallback);
    }

    public void downVote(CommentItem commentItem, TimelineCallback timelineCallback) {
        String uid = UserManager.getInstance().user.getUid();
        HashMap map = new HashMap();
        map.put(TimeLineDot.URL_PATH, COMMENT_DOWNVOTE);
        map.put(TimeLineDot.TOPIC_ID, commentItem.getTopicId());
        map.put("createUid", uid);
        map.put(TimeLineDot.COMMENT_ID, commentItem.getId());
        HashMap<String, String> map2 = new HashMap<>();
        map2.put("appId", this.appId);
        map2.put("createUid", uid);
        map2.put(TimeLineDot.COMMENT_ID, commentItem.getId());
        getInstance().postString("https://microblog.service.cok.chat/microblog/comment/downvote", map2, timelineCallback);
    }

    public void cancelDownVote(CommentItem commentItem, TimelineCallback timelineCallback) {
        String uid = UserManager.getInstance().user.getUid();
        HashMap map = new HashMap();
        map.put(TimeLineDot.URL_PATH, COMMENT_CANCAL_DOWNVOTEE);
        map.put(TimeLineDot.TOPIC_ID, commentItem.getTopicId());
        map.put("createUid", uid);
        map.put(TimeLineDot.COMMENT_ID, commentItem.getId());
        HashMap<String, String> map2 = new HashMap<>();
        map2.put("appId", this.appId);
        map2.put("createUid", uid);
        map2.put(TimeLineDot.COMMENT_ID, commentItem.getId());
        getInstance().postString("https://microblog.service.cok.chat/microblog/comment/canceldownvote", map2, timelineCallback);
    }

    public void favoTopic(TimelineItem timelineItem, TimelineCallback timelineCallback) {
        String uid = UserManager.getInstance().user.getUid();
        HashMap<String, String> map = new HashMap<>();
        map.put("appId", this.appId);
        map.put("userId", uid);
        map.put(TimeLineDot.TOPIC_ID, timelineItem.getId());
        getInstance().postString("https://microblog.service.cok.chat/microblog/collection/create", map, timelineCallback);
    }

    public void cancelFavoTopic(TimelineItem timelineItem, TimelineCallback timelineCallback) {
        String uid = UserManager.getInstance().user.getUid();
        HashMap<String, String> map = new HashMap<>();
        map.put("appId", this.appId);
        map.put("userId", uid);
        map.put(TimeLineDot.TOPIC_ID, timelineItem.getId());
        getInstance().postString("https://microblog.service.cok.chat/microblog/collection/remove", map, timelineCallback);
    }
}
