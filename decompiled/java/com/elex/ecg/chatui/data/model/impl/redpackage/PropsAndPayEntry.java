package com.elex.ecg.chatui.data.model.impl.redpackage;

import com.elex.chatservice.util.JsonUtils;
import com.google.gson.annotations.SerializedName;
import com.twitter.sdk.android.core.internal.VineCardUtils;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
class PropsAndPayEntry {
    long addingTime;

    @SerializedName("infoDic")
    InfoExt ext;

    @SerializedName("key_goldSum")
    String goldSum;
    Info info;
    int recordGold;
    List<Record> records;
    int status;

    PropsAndPayEntry() {
    }

    static PropsAndPayEntry parse(String str) {
        return (PropsAndPayEntry) JsonUtils.fromJson(str, PropsAndPayEntry.class);
    }

    static class Record {

        @SerializedName("pic")
        String headPic;

        @SerializedName("picVer")
        int headPicVer;
        String name;
        long time;

        @SerializedName(VineCardUtils.PLAYER_CARD)
        String uid;
        int value;

        Record() {
        }
    }

    static class Info {

        @SerializedName("totalNum")
        int count;

        @SerializedName("goldTotal")
        int goldCount;

        @SerializedName("pic")
        String headPic;

        @SerializedName("picVer")
        int headPicVer;

        @SerializedName("uid")
        String id;

        @SerializedName("senderName")
        String name;

        @SerializedName("getNum")
        int receiveCount;

        @SerializedName("sendTime")
        long time;

        @SerializedName("senderUid")
        String uid;

        Info() {
        }
    }

    static class InfoExt {

        @SerializedName("uid")
        String id;
        int info;
        int serverId;

        InfoExt() {
        }
    }
}
