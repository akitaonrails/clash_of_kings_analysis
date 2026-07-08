package com.elex.ecg.chatui.view.emoji;

import android.view.View;
import android.view.ViewGroup;
import androidx.viewpager.widget.PagerAdapter;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiClickListener;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiLongClickListener;

/* JADX INFO: loaded from: classes3.dex */
public class EmojiPagerAdapter extends PagerAdapter {
    private static final int RECENT_POSITION = 0;
    private final EmojiManager emojiManager;
    private final OnEmojiClickListener listener;
    private final OnEmojiLongClickListener longListener;
    private RecentEmojiGridView recentEmojiGridView = null;

    EmojiPagerAdapter(OnEmojiClickListener onEmojiClickListener, OnEmojiLongClickListener onEmojiLongClickListener, EmojiManager emojiManager) {
        this.listener = onEmojiClickListener;
        this.longListener = onEmojiLongClickListener;
        this.emojiManager = emojiManager;
    }

    @Override // androidx.viewpager.widget.PagerAdapter
    public int getCount() {
        if (this.emojiManager.isSupportRecentEmoji()) {
            return this.emojiManager.getEmojis().size() + 1;
        }
        return this.emojiManager.getEmojis().size();
    }

    @Override // androidx.viewpager.widget.PagerAdapter
    public Object instantiateItem(ViewGroup viewGroup, int i) {
        View viewInit;
        if (!this.emojiManager.isSupportRecentEmoji()) {
            viewInit = new EmojiGridView(viewGroup.getContext(), this.emojiManager.getEmojis().get(i)).init(this.listener, this.longListener);
        } else if (i == 0) {
            RecentEmojiGridView recentEmojiGridViewInit = new RecentEmojiGridView(viewGroup.getContext()).init(this.listener, this.longListener, this.emojiManager.getRecentEmoji());
            this.recentEmojiGridView = recentEmojiGridViewInit;
            viewInit = recentEmojiGridViewInit;
        } else {
            viewInit = new EmojiGridView(viewGroup.getContext(), this.emojiManager.getEmojis().get(i - 1)).init(this.listener, this.longListener);
        }
        viewGroup.addView(viewInit);
        return viewInit;
    }

    @Override // androidx.viewpager.widget.PagerAdapter
    public void destroyItem(ViewGroup viewGroup, int i, Object obj) {
        viewGroup.removeView((View) obj);
        if (i == 0) {
            this.recentEmojiGridView = null;
        }
    }

    @Override // androidx.viewpager.widget.PagerAdapter
    public boolean isViewFromObject(View view, Object obj) {
        return view.equals(obj);
    }

    int numberOfRecentEmojis() {
        return this.emojiManager.getRecentEmoji().getRecentEmojis().size();
    }

    void invalidateRecentEmojis() {
        RecentEmojiGridView recentEmojiGridView = this.recentEmojiGridView;
        if (recentEmojiGridView != null) {
            recentEmojiGridView.invalidateEmojis();
        }
    }
}
