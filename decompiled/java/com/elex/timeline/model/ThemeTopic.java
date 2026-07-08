package com.elex.timeline.model;

import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.util.LogUtil;
import com.elex.timeline.utils.GsonUtil;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.google.firebase.database.DataSnapshot;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
@JsonIgnoreProperties(ignoreUnknown = true)
public class ThemeTopic extends BaseModel {
    private static final String TAG = "ThemeTopic";
    private long createTime;

    @JsonIgnore
    private String topicId;

    public String getTopicId() {
        return this.topicId;
    }

    public void setTopicId(String str) {
        this.topicId = str;
    }

    public long getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(long j) {
        this.createTime = j;
    }

    public static List<ThemeTopic> wrap(DataSnapshot dataSnapshot) {
        ThemeTopic themeTopic;
        if (dataSnapshot != null) {
            try {
                if (dataSnapshot.exists()) {
                    LogUtil.printVariablesWithFuctionName(3, TAG, "dataSnapshot count:", Integer.valueOf((int) dataSnapshot.getChildrenCount()));
                    ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (!TextUtils.isEmpty(dataSnapshot2.getKey()) && dataSnapshot2.getValue() != null && (themeTopic = (ThemeTopic) GsonUtil.fromJson(dataSnapshot, ThemeTopic.class)) != null) {
                            themeTopic.setTopicId(dataSnapshot2.getKey());
                            arrayList.add(themeTopic);
                        }
                    }
                    return arrayList;
                }
            } catch (Exception e) {
                Log.e(TAG, "wrap error:", e);
                return new ArrayList();
            }
        }
        throw new IllegalArgumentException("DataSnapshot is null or not exist!!!");
    }
}
