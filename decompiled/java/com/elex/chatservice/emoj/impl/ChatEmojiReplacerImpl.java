package com.elex.chatservice.emoj.impl;

import android.content.Context;
import android.text.Spannable;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.chatservice.emoj.EmojiReplacer;
import com.elex.chatservice.emoj.model.EmojiRange;
import com.elex.chatservice.emoj.model.EmojiSpan;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ChatEmojiReplacerImpl implements EmojiReplacer {
    @Override // com.elex.chatservice.emoj.EmojiReplacer
    public void replaceWithImages(Context context, Spannable spannable, float f, float f2, EmojiReplacer emojiReplacer) {
        EmojiManager emojiManager = EmojiManager.getInstance();
        EmojiSpan[] emojiSpanArr = (EmojiSpan[]) spannable.getSpans(0, spannable.length(), EmojiSpan.class);
        ArrayList arrayList = new ArrayList(emojiSpanArr.length);
        for (EmojiSpan emojiSpan : emojiSpanArr) {
            arrayList.add(Integer.valueOf(spannable.getSpanStart(emojiSpan)));
        }
        List<EmojiRange> listFindAllEmojis = emojiManager.findAllEmojis(spannable);
        for (int i = 0; i < listFindAllEmojis.size(); i++) {
            EmojiRange emojiRange = listFindAllEmojis.get(i);
            if (!arrayList.contains(Integer.valueOf(emojiRange.start)) && new EmojiSpan(context, emojiRange.emoji, f).getDrawable() != null) {
                spannable.setSpan(new EmojiSpan(context, emojiRange.emoji, f), emojiRange.start, emojiRange.end, 33);
            }
        }
    }
}
