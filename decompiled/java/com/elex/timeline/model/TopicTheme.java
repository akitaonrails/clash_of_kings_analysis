package com.elex.timeline.model;

import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.utils.ColorCache;
import com.elex.timeline.utils.GsonUtil;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.google.firebase.database.DataSnapshot;

/* JADX INFO: loaded from: classes3.dex */
@JsonIgnoreProperties(ignoreUnknown = true)
public class TopicTheme extends BaseModel {
    private static final String TAG = "TopicTheme";
    private String backGroundColor;

    @JsonIgnore
    private String id;
    private int isDialog;
    private int isValid;
    private long onLineTime;
    private int showOrder;
    private String title;
    private String titleColor;
    private int topicCount;

    @JsonIgnore
    private ColorCache textColorCache = new ColorCache();

    @JsonIgnore
    private ColorCache backgroundColorCache = new ColorCache();

    public boolean isDialog() {
        return this.isDialog != 0;
    }

    public void setIsDialog(int i) {
        this.isDialog = i;
    }

    public long getOnLineTime() {
        return this.onLineTime;
    }

    public void setOnLineTime(long j) {
        this.onLineTime = j;
    }

    public int getShowOrder() {
        return this.showOrder;
    }

    public void setShowOrder(int i) {
        this.showOrder = i;
    }

    public String getText() {
        if (isDialog()) {
            return LanguageManager.getLangByKey(this.title);
        }
        return this.title;
    }

    public boolean hasTextColor() {
        return !TextUtils.isEmpty(this.titleColor);
    }

    public int getTextColor() {
        return this.textColorCache.getColor(this.titleColor);
    }

    public boolean hasBackgroundColor() {
        return !TextUtils.isEmpty(this.backGroundColor);
    }

    public int getBackGroundColor() {
        return this.backgroundColorCache.getColor(this.backGroundColor);
    }

    public void setBackGroundColor(String str) {
        this.backGroundColor = str;
    }

    public int getTopicCount() {
        return this.topicCount;
    }

    public void setTopicCount(int i) {
        this.topicCount = i;
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public void setTitle(String str) {
        this.title = str;
    }

    public void setTitleColor(String str) {
        this.titleColor = str;
    }

    public boolean isValid() {
        return this.isValid != 0;
    }

    public void setIsValid(int i) {
        this.isValid = i;
    }

    public static TopicTheme wrap(DataSnapshot dataSnapshot) {
        TopicTheme topicTheme;
        if (dataSnapshot != null) {
            try {
                if (!dataSnapshot.exists() || TextUtils.isEmpty(dataSnapshot.getKey()) || dataSnapshot.getValue() == null || (topicTheme = (TopicTheme) GsonUtil.fromJson(dataSnapshot, TopicTheme.class)) == null) {
                    return null;
                }
                topicTheme.setId(dataSnapshot.getKey());
                return topicTheme;
            } catch (Exception e) {
                Log.e(TAG, "wrap error:", e);
            }
        }
        return null;
    }
}
