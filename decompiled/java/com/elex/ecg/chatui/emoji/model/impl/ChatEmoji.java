package com.elex.ecg.chatui.emoji.model.impl;

import android.content.Context;
import android.graphics.drawable.Drawable;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.emoj.model.Emoji;
import com.google.gson.annotations.SerializedName;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class ChatEmoji implements Emoji {
    private static final String TAG = "ChatEmoji";
    protected String groupId;

    @SerializedName("expressStr")
    protected String id;
    protected String name;
    protected int resId;

    @SerializedName("imageName")
    protected String url;

    @Override // com.elex.chatservice.emoj.model.Emoji
    public boolean isSupportInput() {
        return true;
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
        return "[" + this.name + "]";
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
        return Emoji.Type.CHAT;
    }

    @Override // com.elex.chatservice.emoj.model.Emoji
    public Drawable getDrawable(Context context) {
        Drawable drawable;
        try {
            drawable = SkinCompatResources.getDrawable(context, getResId());
        } catch (Exception e) {
            SDKLog.d(TAG, "getDrawable err:", e);
            drawable = null;
        }
        if (drawable != null) {
            return drawable;
        }
        try {
            return context.getResources().getDrawable(getResId());
        } catch (Exception e2) {
            SDKLog.d(TAG, "getDrawable err:", e2);
            return drawable;
        }
    }

    public void setId(String str) {
        this.id = str;
        this.name = str;
        this.resId = UIManager.getDrawableId(str);
    }

    public void setUrl(String str) {
        this.url = str;
        if (str.startsWith("http") || str.startsWith("https")) {
            this.resId = 0;
        } else {
            this.resId = UIManager.getDrawableId(str);
        }
    }

    public void setGroupId(String str) {
        this.groupId = str;
    }
}
