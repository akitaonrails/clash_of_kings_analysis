package com.elex.chatservice.emoj.model;

import android.content.Context;
import android.graphics.drawable.Drawable;

/* JADX INFO: loaded from: classes3.dex */
public interface Emoji {

    public enum Type {
        CHAT,
        GAME,
        GAME_BIG
    }

    Drawable getDrawable(Context context);

    String getGroupId();

    String getId();

    String getName();

    int getResId();

    Type getType();

    String getUnicode();

    String getUrl();

    boolean isSupportInput();
}
