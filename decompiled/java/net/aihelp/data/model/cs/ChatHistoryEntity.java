package net.aihelp.data.model.cs;

/* JADX INFO: loaded from: classes6.dex */
public class ChatHistoryEntity implements Comparable<ChatHistoryEntity> {
    public static final int TYPE_ADMIN = 1;
    public static final int TYPE_TIMESTAMP = 3;
    public static final int TYPE_USER = 2;
    private int msgType;
    private String supportName;
    private String supportNickname;
    private long timeStamp;

    public String getSupportNickname() {
        return this.supportNickname;
    }

    public void setSupportNickname(String str) {
        this.supportNickname = str;
    }

    public String getSupportName() {
        return this.supportName;
    }

    public void setSupportName(String str) {
        this.supportName = str;
    }

    public long getTimeStamp() {
        return this.timeStamp;
    }

    public void setTimeStamp(long j) {
        this.timeStamp = j;
    }

    public int getMsgType() {
        return this.msgType;
    }

    public void setMsgType(int i) {
        this.msgType = i;
    }

    @Override // java.lang.Comparable
    public int compareTo(ChatHistoryEntity chatHistoryEntity) {
        return this.timeStamp < chatHistoryEntity.getTimeStamp() ? -1 : 1;
    }
}
