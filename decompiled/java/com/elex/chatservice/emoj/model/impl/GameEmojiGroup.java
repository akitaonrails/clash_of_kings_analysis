package com.elex.chatservice.emoj.model.impl;

import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.emoj.model.EmojiGroup;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.view.emoj.DefaultEmojDatas;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class GameEmojiGroup extends GameEmoji implements EmojiGroup {
    private static final int BIG_EMOJI_COLUMN = 4;
    private static final int EMOJI_COLUMN = 7;
    private String description;
    private ArrayList<GameEmoji> emojis;
    private long endTime;
    private String price;

    @Override // com.elex.chatservice.emoj.model.EmojiGroup
    public int getPrice() {
        return 0;
    }

    @Override // com.elex.chatservice.emoj.model.EmojiGroup
    public boolean isExpired() {
        return false;
    }

    @Override // com.elex.chatservice.emoj.model.impl.GameEmoji, com.elex.chatservice.emoj.model.Emoji
    public String getUrl() {
        return EmojSubscribeManager.getEmojTabLocalPath(getId());
    }

    @Override // com.elex.chatservice.emoj.model.EmojiGroup
    public int getColumnCount() {
        return getType() == Emoji.Type.GAME ? 7 : 4;
    }

    public void setPrice(String str) {
        this.price = str;
    }

    @Override // com.elex.chatservice.emoj.model.EmojiGroup
    public List<GameEmoji> getEmojis() {
        ArrayList<GameEmoji> arrayList = this.emojis;
        return arrayList == null ? new ArrayList() : arrayList;
    }

    public void addEmojis(GameEmoji gameEmoji) {
        if (gameEmoji == null) {
            return;
        }
        if (this.emojis == null) {
            this.emojis = new ArrayList<>();
        }
        this.emojis.add(gameEmoji);
    }

    @Override // com.elex.chatservice.emoj.model.EmojiGroup
    public boolean isSubed() {
        return getId() == DefaultEmojDatas.DEFAULT_EMOJ_GROUP_ID || EmojSubscribeManager.getInstance().getSubedEmojMap().containsKey(getId());
    }
}
