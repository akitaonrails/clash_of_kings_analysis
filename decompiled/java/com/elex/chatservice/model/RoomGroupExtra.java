package com.elex.chatservice.model;

import com.google.gson.annotations.SerializedName;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class RoomGroupExtra implements Serializable {

    @SerializedName("media")
    public String media;

    @SerializedName("post")
    public int post;

    @SerializedName("userLang")
    public String userLang;
}
