package com.vk.sdk.api.polls.dto;

import kotlin.Metadata;
import net.aihelp.ui.helper.LogoutMqttHelper;

/* JADX INFO: compiled from: PollsEditBackgroundId.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\f\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000bj\u0002\b\fj\u0002\b\rj\u0002\b\u000e¨\u0006\u000f"}, d2 = {"Lcom/vk/sdk/api/polls/dto/PollsEditBackgroundId;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "ZERO_", "ONE_", "TWO_", "THREE_", "FOUR_", "SIX_", "EIGHT_", "NINE_", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public enum PollsEditBackgroundId {
    ZERO_("0"),
    ONE_("1"),
    TWO_("2"),
    THREE_("3"),
    FOUR_(LogoutMqttHelper.LOGOUT_TYPE_FORM_DISPLAY),
    SIX_(LogoutMqttHelper.LOGOUT_TYPE_ACTION_DISPLAY),
    EIGHT_(LogoutMqttHelper.LOGOUT_TYPE_FORM_SUBMIT),
    NINE_("9");

    private final String value;

    PollsEditBackgroundId(String str) {
        this.value = str;
    }

    public final String getValue() {
        return this.value;
    }
}
