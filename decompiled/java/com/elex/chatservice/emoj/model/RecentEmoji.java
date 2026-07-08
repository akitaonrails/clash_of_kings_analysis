package com.elex.chatservice.emoj.model;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface RecentEmoji extends EmojiGroup {
    void addEmoji(Emoji emoji);

    List<Emoji> getRecentEmojis();

    void persist();
}
