package com.elex.chatservice.emoj.model;

/* JADX INFO: loaded from: classes3.dex */
public final class EmojiRange {
    public final Emoji emoji;
    public final int end;
    public final int start;

    public EmojiRange(int i, int i2, Emoji emoji) {
        this.start = i;
        this.end = i2;
        this.emoji = emoji;
    }

    public boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj == null || getClass() != obj.getClass()) {
            return false;
        }
        EmojiRange emojiRange = (EmojiRange) obj;
        return this.start == emojiRange.start && this.end == emojiRange.end && this.emoji.equals(emojiRange.emoji);
    }

    public int hashCode() {
        return (((this.start * 31) + this.end) * 31) + this.emoji.hashCode();
    }
}
