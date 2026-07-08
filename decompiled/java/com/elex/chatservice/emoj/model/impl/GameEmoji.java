package com.elex.chatservice.emoj.model.impl;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.text.TextUtils;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.elex.chatservice.emoj.model.Emoji;

/* JADX INFO: loaded from: classes3.dex */
public class GameEmoji implements Emoji {
    private int dt = 1;
    private String groupId;
    private String id;
    private String name;
    private int resId;
    private Emoji.Type type;
    private String unicode;
    private String url;

    @Override // com.elex.chatservice.emoj.model.Emoji
    public Drawable getDrawable(Context context) {
        return null;
    }

    @Override // com.elex.chatservice.emoj.model.Emoji
    public boolean isSupportInput() {
        return false;
    }

    @Override // com.elex.chatservice.emoj.model.Emoji
    public String getGroupId() {
        return this.groupId;
    }

    @Override // com.elex.chatservice.emoj.model.Emoji
    public String getId() {
        return this.id;
    }

    @Override // com.elex.chatservice.emoj.model.Emoji
    public String getName() {
        return this.name;
    }

    @Override // com.elex.chatservice.emoj.model.Emoji
    public String getUnicode() {
        StringBuffer stringBuffer = new StringBuffer();
        stringBuffer.append(this.groupId).append(AESEncryptionHelper.SEPARATOR).append(this.id).append(AESEncryptionHelper.SEPARATOR).append(this.dt).append(AESEncryptionHelper.SEPARATOR);
        if (!TextUtils.isEmpty(this.name)) {
            stringBuffer.append(this.name);
        }
        return stringBuffer.toString();
    }

    @Override // com.elex.chatservice.emoj.model.Emoji
    public int getResId() {
        return this.resId;
    }

    @Override // com.elex.chatservice.emoj.model.Emoji
    public String getUrl() {
        return this.url;
    }

    @Override // com.elex.chatservice.emoj.model.Emoji
    public Emoji.Type getType() {
        return this.type;
    }

    public void setGroupId(String str) {
        this.groupId = str;
    }

    public void setId(String str) {
        this.id = str;
    }

    public void setName(String str) {
        this.name = str;
    }

    public void setResId(int i) {
        this.resId = i;
    }

    public void setUrl(String str) {
        this.url = str;
    }

    public void setDt(int i) {
        this.dt = i;
    }

    public void setUnicode(String str) {
        this.unicode = str;
    }

    public void setType(Emoji.Type type) {
        this.type = type;
    }
}
