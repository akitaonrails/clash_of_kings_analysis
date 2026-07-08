package com.elex.chatservice.model;

import com.alibaba.fastjson.annotation.JSONField;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class InputAtContent {
    private String atNameText;
    private String atUidText;
    private String lang;
    private int startPos;
    private String uid;

    public String getAtNameText() {
        return this.atNameText;
    }

    public void setAtNameText(String str) {
        this.atNameText = str;
    }

    public String getAtUidText() {
        return this.atUidText;
    }

    public void setAtUidText(String str) {
        this.atUidText = str;
    }

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public int getStartPos() {
        return this.startPos;
    }

    public void setStartPos(int i) {
        this.startPos = i;
    }

    public String getLang() {
        return this.lang;
    }

    public void setLang(String str) {
        this.lang = str;
    }

    @JSONField(serialize = false)
    public boolean isNpcAt() {
        return StringUtils.isNotEmpty(this.uid) && (this.uid.equals("3000001") || this.uid.equals(LanguageKeys.NPC_NAME));
    }
}
