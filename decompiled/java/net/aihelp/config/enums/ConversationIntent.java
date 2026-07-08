package net.aihelp.config.enums;

/* JADX INFO: loaded from: classes6.dex */
public enum ConversationIntent {
    BOT_SUPPORT(1),
    HUMAN_SUPPORT(2);

    private int value;

    ConversationIntent(int i) {
        this.value = i;
    }

    public int getValue() {
        return this.value;
    }
}
