package com.elex.ecg.chatui.view.emoji;

import android.content.Context;
import android.content.res.Resources;
import android.widget.GridView;
import android.widget.ListAdapter;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.emoj.model.EmojiGroup;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiClickListener;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiLongClickListener;

/* JADX INFO: loaded from: classes3.dex */
class EmojiGridView extends GridView {
    protected EmojiArrayAdapter emojiArrayAdapter;
    private final EmojiGroup emojiGroup;

    EmojiGridView(Context context, EmojiGroup emojiGroup) {
        super(context);
        this.emojiGroup = emojiGroup;
        Resources resources = getResources();
        if (emojiGroup.getColumnCount() > 0) {
            setColumnWidth(resources.getDimensionPixelSize(R.dimen.ecg_chatui_chat_emoji_grid_view_game_column_width));
            setGravity(17);
            setNumColumns(emojiGroup.getColumnCount());
        } else {
            int dimensionPixelSize = resources.getDimensionPixelSize(R.dimen.ecg_chatui_chat_emoji_grid_view_chat_column_width);
            int dimensionPixelSize2 = resources.getDimensionPixelSize(R.dimen.ecg_chatui_chat_emoji_grid_view_horizontal);
            int dimensionPixelSize3 = resources.getDimensionPixelSize(R.dimen.ecg_chatui_chat_emoji_grid_view_spacing);
            if (emojiGroup.getType() == Emoji.Type.CHAT) {
                setPadding(dimensionPixelSize2, dimensionPixelSize3, dimensionPixelSize2, 0);
            } else {
                setPadding(dimensionPixelSize2, 0, dimensionPixelSize2, 0);
            }
            setColumnWidth(dimensionPixelSize);
            setNumColumns(-1);
        }
        setClipToPadding(false);
        setVerticalScrollBarEnabled(false);
    }

    public EmojiGridView init(OnEmojiClickListener onEmojiClickListener, OnEmojiLongClickListener onEmojiLongClickListener) {
        EmojiArrayAdapter emojiArrayAdapter = new EmojiArrayAdapter(getContext(), this.emojiGroup.getEmojis(), onEmojiClickListener, onEmojiLongClickListener);
        this.emojiArrayAdapter = emojiArrayAdapter;
        setAdapter((ListAdapter) emojiArrayAdapter);
        return this;
    }
}
