package com.elex.chatservice.model;

import com.elex.timeline.view.fragment.TimelineFragment;
import com.google.gson.annotations.SerializedName;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class RoomGroupSenderInfo implements Serializable {

    @SerializedName(TimelineFragment.SORT_TYPE_HOT)
    public long lastUpdateTime;

    @SerializedName(Oauth2AccessToken.KEY_SCREEN_NAME)
    public String userName;
}
