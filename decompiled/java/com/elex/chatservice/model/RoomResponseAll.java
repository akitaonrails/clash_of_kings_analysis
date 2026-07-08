package com.elex.chatservice.model;

import com.elex.chatservice.chat.knight.model.KnightRooms;
import com.google.gson.annotations.SerializedName;
import java.io.Serializable;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class RoomResponseAll extends RoomResponse implements Serializable {

    @SerializedName("result")
    public Rooms rooms;

    public class Rooms implements Serializable {

        @SerializedName("knightRooms")
        public KnightRooms knightRooms;

        @SerializedName("rooms")
        public List<RoomInfoPush> roomInfoList;

        public Rooms() {
        }
    }
}
