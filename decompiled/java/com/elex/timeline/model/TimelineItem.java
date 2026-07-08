package com.elex.timeline.model;

import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.utils.GsonUtil;
import com.elex.timeline.utils.SpanHelper;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.google.firebase.database.DataSnapshot;
import java.io.Serializable;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes3.dex */
@JsonIgnoreProperties(ignoreUnknown = true)
public class TimelineItem extends BaseModel implements Serializable {
    private static final String TAG = "TimelineItem";
    public static final int TYPE_IMG = 2;
    public static final int TYPE_TXT = 1;
    private long commentCount;
    private long commentCountToday;
    private long complainCount;
    private long createTime;
    private String createUid;

    @JsonIgnore
    private User createUser;

    @JsonIgnore
    private String id;
    private int isDialog;
    private long lastUpdateTime;
    private long likeCount;
    private ArrayList<PhotoInfo> mediaInfo;
    private long orderValue;
    private long readCount;
    private long shareCount;
    private ArrayList<SpecialText> specialText;
    private String text;

    @JsonIgnore
    private transient SpannableStringBuilder textCache;

    @JsonIgnore
    private TopicTheme theme;
    private String themeId;
    private int topicType;

    public long getCommentCountToday() {
        return this.commentCountToday;
    }

    public void setCommentCountToday(long j) {
        this.commentCountToday = j;
    }

    public String getCreateUid() {
        return this.createUid;
    }

    public void setCreateUid(String str) {
        this.createUid = str;
    }

    public long getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(long j) {
        this.createTime = j;
    }

    public int getTopicType() {
        return this.topicType;
    }

    public void setTopicType(int i) {
        this.topicType = i;
    }

    public SpannableStringBuilder getTextSpan() {
        return getTextCache();
    }

    public String getText() {
        if (isDialog()) {
            return LanguageManager.getLangByKey(this.text);
        }
        return this.text;
    }

    public void setText(String str) {
        clearTextCache();
        this.text = str;
    }

    private SpannableStringBuilder getTextCache() {
        if (this.textCache == null) {
            this.textCache = SpanHelper.getTextSpan(this);
        }
        return this.textCache;
    }

    private void clearTextCache() {
        this.textCache = null;
    }

    public ArrayList<PhotoInfo> getMediaInfo() {
        return this.mediaInfo;
    }

    public void setMediaInfo(ArrayList<PhotoInfo> arrayList) {
        this.mediaInfo = arrayList;
    }

    public long getShareCount() {
        return this.shareCount;
    }

    public void setShareCount(long j) {
        this.shareCount = j;
    }

    public long getCommentCount() {
        return this.commentCount;
    }

    public void setCommentCount(long j) {
        this.commentCount = j;
    }

    public long getLikeCount() {
        return this.likeCount;
    }

    public void setLikeCount(long j) {
        this.likeCount = j;
    }

    public long getReadCount() {
        return this.readCount;
    }

    public void setReadCount(long j) {
        this.readCount = j;
    }

    public long getOrderValue() {
        return this.orderValue;
    }

    public void setOrderValue(long j) {
        this.orderValue = j;
    }

    public long getLastUpdateTime() {
        return this.lastUpdateTime;
    }

    public void setLastUpdateTime(long j) {
        this.lastUpdateTime = j;
    }

    public long getComplainCount() {
        return this.complainCount;
    }

    public void setComplainCount(long j) {
        this.complainCount = j;
    }

    public boolean isDialog() {
        return this.isDialog != 0;
    }

    public void setIsDialog(int i) {
        clearTextCache();
        this.isDialog = i;
    }

    public ArrayList<SpecialText> getSpecialText() {
        return this.specialText;
    }

    public void setSpecialText(ArrayList<SpecialText> arrayList) {
        clearTextCache();
        this.specialText = arrayList;
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public User getCreateUser() {
        return this.createUser;
    }

    public void setCreateUser(User user) {
        this.createUser = user;
    }

    public String getThemeId() {
        return this.themeId;
    }

    public void setThemeId(String str) {
        this.themeId = str;
    }

    public TopicTheme getTheme() {
        return this.theme;
    }

    public void setTheme(TopicTheme topicTheme) {
        this.theme = topicTheme;
    }

    public static TimelineItem wrap(DataSnapshot dataSnapshot) {
        if (dataSnapshot != null) {
            try {
                if (dataSnapshot.exists() && !TextUtils.isEmpty(dataSnapshot.getKey()) && dataSnapshot.getValue() != null) {
                    TimelineItem timelineItem = (TimelineItem) GsonUtil.fromJson(dataSnapshot, TimelineItem.class);
                    timelineItem.setId(dataSnapshot.getKey());
                    return timelineItem;
                }
                return null;
            } catch (Exception e) {
                Log.e(TAG, "wrap error:", e);
            }
        }
        return null;
    }
}
