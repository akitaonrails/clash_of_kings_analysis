package com.elex.chatservice.model;

import com.google.gson.annotations.SerializedName;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class SpamCheckResult implements Serializable {

    @SerializedName("defaultMessage")
    private String defaultMessage;

    @SerializedName("forPrc")
    private String forPrc;

    @SerializedName("noForPrc")
    private String noForPrc;

    @SerializedName("originalMessage")
    private String originalMessage;

    public String getDefaultMessage() {
        return this.defaultMessage;
    }

    public void setDefaultMessage(String str) {
        this.defaultMessage = str;
    }

    public String getForPrc() {
        return this.forPrc;
    }

    public void setForPrc(String str) {
        this.forPrc = str;
    }

    public String getNoForPrc() {
        return this.noForPrc;
    }

    public void setNoForPrc(String str) {
        this.noForPrc = str;
    }

    public String getOriginalMessage() {
        return this.originalMessage;
    }

    public void setOriginalMessage(String str) {
        this.originalMessage = str;
    }
}
