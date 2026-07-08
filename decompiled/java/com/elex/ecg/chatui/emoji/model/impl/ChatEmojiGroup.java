package com.elex.ecg.chatui.emoji.model.impl;

import com.elex.chatservice.emoj.model.EmojiGroup;
import com.google.gson.annotations.SerializedName;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ChatEmojiGroup extends ChatEmoji implements EmojiGroup {
    protected int columnCount;

    @SerializedName("expressArray")
    protected ArrayList<ChatEmoji> emojis;

    @Override // com.elex.chatservice.emoj.model.EmojiGroup
    public int getPrice() {
        return 0;
    }

    @Override // com.elex.chatservice.emoj.model.EmojiGroup
    public boolean isExpired() {
        return false;
    }

    @Override // com.elex.chatservice.emoj.model.EmojiGroup
    public boolean isSubed() {
        return true;
    }

    @Override // com.elex.chatservice.emoj.model.EmojiGroup
    public List<ChatEmoji> getEmojis() {
        ArrayList<ChatEmoji> arrayList = this.emojis;
        return arrayList == null ? new ArrayList() : arrayList;
    }

    @Override // com.elex.chatservice.emoj.model.EmojiGroup
    public int getColumnCount() {
        return this.columnCount;
    }

    public void setEmojis(ArrayList<ChatEmoji> arrayList) {
        this.emojis = arrayList;
    }
}
