package com.elex.chatservice.model;

import com.google.android.gcm.GCMConstants;
import com.google.gson.annotations.SerializedName;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class RoomPushData implements Serializable {

    @SerializedName("appId")
    public String appId;
    public RoomGroupExtra extra;

    @SerializedName("group")
    public String group;

    @SerializedName("msg")
    public String msg;

    @SerializedName("originalLang")
    public String originalLang;

    @SerializedName("roomId")
    public String roomId;

    @SerializedName("room_info")
    public RoomInfoPush roomInfo;

    @SerializedName("sendTime")
    public long sendTime;

    @SerializedName(GCMConstants.EXTRA_SENDER)
    public String sender;

    @SerializedName("senderInfo")
    public RoomGroupSenderInfo senderInfo;

    @SerializedName("seqId")
    public String seqId;

    @SerializedName("serverTime")
    public long serverTime;

    @SerializedName("spamCheckResult")
    public SpamCheckResult spamCheckResult;

    @SerializedName("type")
    public int type;
}
