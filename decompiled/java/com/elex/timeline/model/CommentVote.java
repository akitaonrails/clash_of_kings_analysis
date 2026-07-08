package com.elex.timeline.model;

import android.text.TextUtils;
import android.util.Log;
import com.google.firebase.database.DataSnapshot;

/* JADX INFO: loaded from: classes3.dex */
public class CommentVote extends BaseModel {
    private static final String TAG = "CommentVote";
    private String id;
    private long time;

    public CommentVote() {
    }

    public CommentVote(String str) {
        this.id = str;
        this.time = System.currentTimeMillis();
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public long getTime() {
        return this.time;
    }

    public void setTime(long j) {
        this.time = j;
    }

    public static CommentVote wrap(DataSnapshot dataSnapshot) {
        if (dataSnapshot != null) {
            try {
                if (!dataSnapshot.exists() || TextUtils.isEmpty(dataSnapshot.getKey())) {
                    return null;
                }
                Long l = (Long) dataSnapshot.getValue(Long.class);
                CommentVote commentVote = new CommentVote();
                commentVote.setId(dataSnapshot.getKey());
                commentVote.setTime(l.longValue());
                return commentVote;
            } catch (Exception e) {
                Log.e(TAG, "wrap error:", e);
            }
        }
        return null;
    }
}
