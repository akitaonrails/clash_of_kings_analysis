package com.vk.sdk.api.wall.dto;

import kotlin.Metadata;
import org.hcg.util.Constants;
import sfs2x.client.requests.HandshakeRequest;

/* JADX INFO: compiled from: WallPostSourceType.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\n\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000bj\u0002\b\f¨\u0006\r"}, d2 = {"Lcom/vk/sdk/api/wall/dto/WallPostSourceType;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "VK", "WIDGET", "API", "RSS", "SMS", "MVK", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public enum WallPostSourceType {
    VK(Constants.Platform.VK),
    WIDGET("widget"),
    API(HandshakeRequest.KEY_API),
    RSS("rss"),
    SMS("sms"),
    MVK("mvk");

    private final String value;

    WallPostSourceType(String str) {
        this.value = str;
    }

    public final String getValue() {
        return this.value;
    }
}
