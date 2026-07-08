package com.elex.chatservice.emoj.model;

import com.elex.chatservice.emoj.model.Emoji;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface EmojiGroup<T extends Emoji> extends Emoji {
    int getColumnCount();

    List<T> getEmojis();

    int getPrice();

    boolean isExpired();

    boolean isSubed();
}
