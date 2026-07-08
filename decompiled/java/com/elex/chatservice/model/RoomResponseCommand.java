package com.elex.chatservice.model;

import com.google.gson.annotations.SerializedName;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class RoomResponseCommand extends RoomResponse implements Serializable {

    @SerializedName("result")
    public RoomInfoCommand roomInfo;

    @SerializedName("uid")
    public String uid;
}
