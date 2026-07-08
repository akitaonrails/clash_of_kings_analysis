package com.elex.ecg.chatui.data.model.impl.redpackage;

import com.elex.chatservice.util.JsonUtils;
import com.google.gson.annotations.SerializedName;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class CommonRedPackageEntry {
    long addingTime;
    EnvelopeInfo envelopeInfo;
    List<ReceiverInfo> receiveInfos;

    static CommonRedPackageEntry parse(String str) {
        return (CommonRedPackageEntry) JsonUtils.fromJson(str, CommonRedPackageEntry.class);
    }

    static class EnvelopeInfo {
        int curSize;
        long expiredTime;
        int gotCount;
        String id;
        String itemId;
        int itemType;
        int maxSize;
        long sendTime;
        int sendType;
        Info senderInfo;
        int totalCount;
        int type;

        EnvelopeInfo() {
        }
    }

    static class Info {

        @SerializedName("pic")
        String headPic;

        @SerializedName("picVer")
        int headPicVer;
        String name;
        String picfraId;
        String uid;

        Info() {
        }
    }

    static class ReceiverInfo {
        int gotCount;
        long receiveTime;
        Info receiverInfo;

        ReceiverInfo() {
        }
    }
}
