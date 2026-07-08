package com.elex.timeline.model;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Iterator;

/* JADX INFO: loaded from: classes3.dex */
public class CommentItem extends BaseModel implements Serializable {
    private ArrayList<CommentItem> childList;
    private String commentContent;
    private long createTime;
    private String createUid;
    private String createUsername;
    private int downvoteCount;
    private String id;
    private long lastUpdateTime;
    private String likeCount;
    private String parentCommentId;
    private String replyToCommentId;
    private String replyToUserId;
    private String replyToUsername;
    private String topicId;
    private int upvoteCount;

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

    public String getTopicId() {
        return this.topicId;
    }

    public void setTopicId(String str) {
        this.topicId = str;
    }

    public String getCommentContent() {
        return this.commentContent;
    }

    public void setCommentContent(String str) {
        this.commentContent = str;
    }

    public String getReplyToCommentId() {
        return this.replyToCommentId;
    }

    public void setReplyToCommentId(String str) {
        this.replyToCommentId = str;
    }

    public long getLastUpdateTime() {
        return this.lastUpdateTime;
    }

    public void setLastUpdateTime(long j) {
        this.lastUpdateTime = j;
    }

    public String getParentCommentId() {
        return this.parentCommentId;
    }

    public void setParentCommentId(String str) {
        this.parentCommentId = str;
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String getCreateUsername() {
        return this.createUsername;
    }

    public void setCreateUsername(String str) {
        this.createUsername = str;
    }

    public String getReplyToUserId() {
        return this.replyToUserId;
    }

    public void setReplyToUserId(String str) {
        this.replyToUserId = str;
    }

    public String getReplyToUsername() {
        return this.replyToUsername;
    }

    public void setReplyToUsername(String str) {
        this.replyToUsername = str;
    }

    public String getLikeCount() {
        return this.likeCount;
    }

    public void setLikeCount(String str) {
        this.likeCount = str;
    }

    public ArrayList<CommentItem> getChildList() {
        return this.childList;
    }

    public void setChildList(ArrayList<CommentItem> arrayList) {
        this.childList = arrayList;
    }

    public int getCommentCount() {
        ArrayList<CommentItem> arrayList = this.childList;
        if (arrayList == null || arrayList.isEmpty()) {
            return 0;
        }
        int size = this.childList.size();
        Iterator<CommentItem> it = this.childList.iterator();
        while (it.hasNext()) {
            size += it.next().getCommentCount();
        }
        return size;
    }

    public int getUpvoteCount() {
        return this.upvoteCount;
    }

    public void setUpvoteCount(int i) {
        this.upvoteCount = i;
    }

    public int getDownvoteCount() {
        return this.downvoteCount;
    }

    public void setDownvoteCount(int i) {
        this.downvoteCount = i;
    }
}
