package com.elex.ecg.chatui.data.model.impl.redpackage;

import com.elex.chatservice.util.JsonUtils;
import com.google.gson.annotations.SerializedName;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class HolidayEntry {
    long addingTime;
    int count;

    @SerializedName("infoDic")
    InfoExt ext;
    int gold;
    List<Info> infos;
    int itemCount;
    String itemId;
    int itemMax;
    int max;

    @SerializedName("redPic")
    String sendHeadPic;

    @SerializedName("redPicver")
    int sendHeadPicVer;

    @SerializedName("redName")
    String sendName;
    String sendUid;
    int state;
    int total;

    static HolidayEntry parse(String str) {
        return (HolidayEntry) JsonUtils.fromJson(str, HolidayEntry.class);
    }

    static class Info {

        @SerializedName("pic")
        String headPic;

        @SerializedName("picVer")
        int headPicVer;
        String name;
        long time;

        @SerializedName("receiveUid")
        String uid;

        @SerializedName("getCount")
        int value;

        Info() {
        }
    }

    static class InfoExt {
        String activityId;
        String redId;

        InfoExt() {
        }
    }
}
