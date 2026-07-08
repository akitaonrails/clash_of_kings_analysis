package com.elex.ecg.chatui.view.emoji;

import android.content.Context;
import android.widget.ListAdapter;
import com.elex.chatservice.emoj.model.RecentEmoji;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiClickListener;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiLongClickListener;

/* JADX INFO: loaded from: classes3.dex */
final class RecentEmojiGridView extends EmojiGridView {
    private RecentEmoji recentEmojis;

    RecentEmojiGridView(Context context) {
        super(context, null);
    }

    public RecentEmojiGridView init(OnEmojiClickListener onEmojiClickListener, OnEmojiLongClickListener onEmojiLongClickListener, RecentEmoji recentEmoji) {
        this.recentEmojis = recentEmoji;
        this.emojiArrayAdapter = new EmojiArrayAdapter(getContext(), this.recentEmojis.getRecentEmojis(), onEmojiClickListener, onEmojiLongClickListener);
        setAdapter((ListAdapter) this.emojiArrayAdapter);
        return this;
    }

    public void invalidateEmojis() {
        this.emojiArrayAdapter.updateEmojis(this.recentEmojis.getRecentEmojis());
    }
}
