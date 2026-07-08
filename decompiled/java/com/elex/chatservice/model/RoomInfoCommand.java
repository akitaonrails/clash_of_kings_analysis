package com.elex.chatservice.model;

import com.google.gson.annotations.SerializedName;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class RoomInfoCommand extends RoomInfo implements Serializable {

    @SerializedName("members")
    public String members;
}
