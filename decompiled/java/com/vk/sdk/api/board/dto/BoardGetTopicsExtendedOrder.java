package com.vk.sdk.api.board.dto;

import kotlin.Metadata;

/* JADX INFO: compiled from: BoardGetTopicsExtendedOrder.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\b\n\u0002\b\t\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000b¨\u0006\f"}, d2 = {"Lcom/vk/sdk/api/board/dto/BoardGetTopicsExtendedOrder;", "", "value", "", "(Ljava/lang/String;II)V", "getValue", "()I", "UPDATED_DESC", "CREATED_DESC", "UPDATED_ASC", "CREATED_ASC", "AS_BY_ADMINISTRATOR", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public enum BoardGetTopicsExtendedOrder {
    UPDATED_DESC(1),
    CREATED_DESC(2),
    UPDATED_ASC(-1),
    CREATED_ASC(-2),
    AS_BY_ADMINISTRATOR(0);

    private final int value;

    BoardGetTopicsExtendedOrder(int i) {
        this.value = i;
    }

    public final int getValue() {
        return this.value;
    }
}
