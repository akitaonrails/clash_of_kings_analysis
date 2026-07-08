package com.elex.ecg.chatui.view.emoji;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AbsListView;
import android.widget.ArrayAdapter;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiClickListener;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiLongClickListener;
import java.util.Collection;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
final class EmojiArrayAdapter extends ArrayAdapter<Emoji> {
    private final OnEmojiClickListener listener;
    private final OnEmojiLongClickListener longListener;

    EmojiArrayAdapter(Context context, List<Emoji> list, OnEmojiClickListener onEmojiClickListener, OnEmojiLongClickListener onEmojiLongClickListener) {
        super(context, 0, list);
        this.listener = onEmojiClickListener;
        this.longListener = onEmojiLongClickListener;
    }

    @Override // android.widget.ArrayAdapter, android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        Context context = getContext();
        EmojiImageView emojiImageView = (EmojiImageView) view;
        if (emojiImageView == null) {
            emojiImageView = (EmojiImageView) LayoutInflater.from(context).inflate(R.layout.ecg_chatui_emoji_adapter_item, viewGroup, false);
            emojiImageView.setOnEmojiClickListener(this.listener);
            emojiImageView.setOnEmojiLongClickListener(this.longListener);
        }
        Emoji item = getItem(i);
        if (item != null) {
            emojiImageView.setContentDescription(item.getName());
            emojiImageView.setEmoji(item);
            AbsListView.LayoutParams layoutParams = (AbsListView.LayoutParams) emojiImageView.getLayoutParams();
            if (item.getType() == Emoji.Type.CHAT) {
                int dimensionPixelSize = context.getResources().getDimensionPixelSize(com.elex.ecg.chatui.skin.R.dimen.ecg_chatui_chat_emoji_image_view_chat_size);
                int dimensionPixelSize2 = context.getResources().getDimensionPixelSize(com.elex.ecg.chatui.skin.R.dimen.ecg_chatui_chat_emoji_image_view_chat_padding);
                layoutParams.width = dimensionPixelSize;
                layoutParams.height = dimensionPixelSize;
                emojiImageView.setPadding(dimensionPixelSize2, dimensionPixelSize2, dimensionPixelSize2, dimensionPixelSize2);
            } else {
                int dimensionPixelSize3 = context.getResources().getDimensionPixelSize(com.elex.ecg.chatui.skin.R.dimen.ecg_chatui_chat_emoji_image_view_game_size);
                int dimensionPixelSize4 = context.getResources().getDimensionPixelSize(com.elex.ecg.chatui.skin.R.dimen.ecg_chatui_chat_emoji_image_view_game_padding);
                int i2 = dimensionPixelSize3 + (dimensionPixelSize4 * 2);
                layoutParams.width = i2;
                layoutParams.height = i2;
                emojiImageView.setPadding(dimensionPixelSize4, dimensionPixelSize4, dimensionPixelSize4, dimensionPixelSize4);
            }
            emojiImageView.setLayoutParams(layoutParams);
        }
        return emojiImageView;
    }

    void updateEmojis(Collection<Emoji> collection) {
        clear();
        addAll(collection);
        notifyDataSetChanged();
    }
}
