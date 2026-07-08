package com.elex.timeline.model;

/* JADX INFO: loaded from: classes3.dex */
public class CommentConfig {
    public int circlePosition;
    public int commentPosition;
    public Type commentType;
    public String parentCommentId;
    public String replyCommentId;
    public String replyUser;
    public String replyUserNickname;
    public String topicId;

    public enum Type {
        PUBLIC("public"),
        REPLY("reply");

        private String value;

        Type(String str) {
            this.value = str;
        }
    }

    public String toString() {
        String string;
        String str = this.replyUser;
        if (str == null) {
            string = "";
        } else {
            string = str.toString();
        }
        return "circlePosition = " + this.circlePosition + "; commentPosition = " + this.commentPosition + "; commentType ＝ " + this.commentType + "; replyUser = " + string;
    }
}
