package com.elex.chatservice.model;

import com.elex.chatservice.model.db.DBDefinition;
import com.google.gson.annotations.SerializedName;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class RoomInfo implements Serializable {

    @SerializedName(DBDefinition.CHANNEL_CREATE_SCENCES)
    public String createScenes;

    @SerializedName("founder")
    public String founder;

    @SerializedName("id")
    public String id;

    @SerializedName("name")
    public String name;
}
