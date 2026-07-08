package com.elex.chatservice.util.downzip;

/* JADX INFO: loaded from: classes3.dex */
public class DownloadInfo {
    private long downloadLength;
    private int downloadSuccess;
    private int taskId;
    private String url;

    public String getUrl() {
        return this.url;
    }

    public void setUrl(String str) {
        this.url = str;
    }

    public int getTaskId() {
        return this.taskId;
    }

    public void setTaskId(int i) {
        this.taskId = i;
    }

    public long getDownloadLength() {
        return this.downloadLength;
    }

    public void setDownloadLength(long j) {
        this.downloadLength = j;
    }

    public int isDownloadSuccess() {
        return this.downloadSuccess;
    }

    public void setDownloadSuccess(int i) {
        this.downloadSuccess = i;
    }
}
