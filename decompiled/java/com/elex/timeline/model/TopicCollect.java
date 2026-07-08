package com.elex.timeline.model;

import android.text.TextUtils;
import android.util.Log;
import com.google.firebase.database.DataSnapshot;

/* JADX INFO: loaded from: classes3.dex */
public class TopicCollect {
    private static final String TAG = "TopicCollect";
    private long time;
    private String topicId;

    public String getTopicId() {
        return this.topicId;
    }

    public void setTopicId(String str) {
        this.topicId = str;
    }

    public long getTime() {
        return this.time;
    }

    public void setTime(long j) {
        this.time = j;
    }

    public static TopicCollect wrap(DataSnapshot dataSnapshot) {
        long j;
        if (dataSnapshot != null) {
            try {
                if (dataSnapshot.exists() && !TextUtils.isEmpty(dataSnapshot.getKey()) && dataSnapshot.getValue() != null) {
                    TopicCollect topicCollect = new TopicCollect();
                    topicCollect.setTopicId(dataSnapshot.getKey());
                    try {
                        j = Long.parseLong((String) dataSnapshot.getValue(String.class));
                    } catch (Exception unused) {
                        j = -1;
                    }
                    topicCollect.setTime(j);
                    return topicCollect;
                }
                return null;
            } catch (Exception e) {
                Log.e(TAG, "wrap error:", e);
            }
        }
        return null;
    }
}
