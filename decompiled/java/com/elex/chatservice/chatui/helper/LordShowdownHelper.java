package com.elex.chatservice.chatui.helper;

import android.text.TextUtils;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.HeadPicUtil;
import com.elex.chatservice.util.JsonUtils;
import com.google.gson.annotations.SerializedName;
import java.lang.reflect.Method;

/* JADX INFO: loaded from: classes.dex */
public class LordShowdownHelper {
    private static final String TAG = "LordShowdownHelper";
    public static final int TYPE_END = 2;
    public static final int TYPE_FIGHT = 1;
    public static final int TYPE_GIVE = 0;

    public static String getTitle() {
        return LanguageManager.getLangByKey(LanguageKeys.KEY_LORD_SHOWDOWN);
    }

    public static String getContent(MsgItem msgItem) {
        if (MsgItem.isSupportLordShowndown()) {
            return LanguageManager.getLangByKey(LanguageKeys.KEY_LORD_SHOWDOWN);
        }
        return LanguageManager.getLangByKey(LanguageKeys.MSG_VERSION_NO_SUPPORT);
    }

    public static void gotoGame(MsgItem msgItem) {
        gotoGame(getEntry(msgItem));
    }

    public static void gotoGame(Entry entry) {
        if (entry == null || !entry.isCanClick()) {
            return;
        }
        String clickParam = entry.getClickParam();
        SDKLog.d(TAG, "gotoGame clickParam:" + clickParam);
        if (TextUtils.isEmpty(clickParam)) {
            return;
        }
        if (ChatUIManager.enableChatUI()) {
            try {
                Method declaredMethod = Class.forName("com.elex.ecg.chatui.helper.GameAction").getDeclaredMethod("commonMessageClick", String.class);
                if (declaredMethod != null) {
                    declaredMethod.invoke(null, clickParam);
                    return;
                }
                return;
            } catch (Exception e) {
                SDKLog.d(TAG, "commonMessageClick err:", e);
                return;
            }
        }
        ChatServiceController.doHostAction("commonMessageClick", "", "", clickParam, true);
    }

    public static Entry getEntry(MsgItem msgItem) {
        if (msgItem != null) {
            try {
                if (msgItem.isLordShowdownMessage()) {
                    return (Entry) JsonUtils.fromJson(msgItem.attachmentId, Entry.class);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getEntry err:", e);
            }
        }
        return null;
    }

    public static class Entry {
        String clickParam;
        long endTime;
        UserEntry initiate;
        int isCanClick;
        int lapseTime;
        UserEntry receive;
        long startTime;
        int type;

        public int getType() {
            return this.type;
        }

        public void setType(int i) {
            this.type = i;
        }

        public UserEntry getInitiate() {
            return this.initiate;
        }

        public void setInitiate(UserEntry userEntry) {
            this.initiate = userEntry;
        }

        public UserEntry getReceive() {
            return this.receive;
        }

        public void setReceive(UserEntry userEntry) {
            this.receive = userEntry;
        }

        public long getStartTime() {
            return this.startTime;
        }

        public void setStartTime(long j) {
            this.startTime = j;
        }

        public long getEndTime() {
            return this.endTime;
        }

        public void setEndTime(long j) {
            this.endTime = j;
        }

        public boolean isCanClick() {
            return this.isCanClick == 1;
        }

        public void setCanClick(int i) {
            this.isCanClick = i;
        }

        public String getClickParam() {
            return this.clickParam;
        }

        public void setClickParam(String str) {
            this.clickParam = str;
        }

        public int getLapseTime() {
            return this.lapseTime;
        }

        public void setLapseTime(int i) {
            this.lapseTime = i;
        }
    }

    public static class UserEntry {
        String allianceName;

        @SerializedName("pic")
        String headUrl;
        String level;

        @SerializedName("picfraId")
        String picFraId;
        int picVer;
        String power;
        String uid;
        String userName;

        @SerializedName("isVictory")
        int victory;

        public void setVictory(int i) {
        }

        public String getUid() {
            return this.uid;
        }

        public void setUid(String str) {
            this.uid = str;
        }

        public String getHeadUrl() {
            String str;
            String customHeadPicUrl = getCustomHeadPicUrl();
            if (!TextUtils.isEmpty(customHeadPicUrl)) {
                return customHeadPicUrl;
            }
            String str2 = this.headUrl;
            if (str2 == null || TextUtils.isEmpty(str2.trim())) {
                str = "g044.png";
            } else if (this.headUrl.endsWith(".png")) {
                str = this.headUrl;
            } else {
                str = this.headUrl + ".png";
            }
            return ConfigManager.getCDNUrl(str);
        }

        public void setHeadUrl(String str) {
            this.headUrl = str;
        }

        public String getUserName() {
            return this.userName;
        }

        public void setUserName(String str) {
            this.userName = str;
        }

        public boolean isVictory() {
            return this.victory == 1;
        }

        public String getLevel() {
            return this.level;
        }

        public void setLevel(String str) {
            this.level = str;
        }

        public String getPower() {
            return this.power;
        }

        public void setPower(String str) {
            this.power = str;
        }

        public String getAllianceName() {
            return this.allianceName;
        }

        public void setAllianceName(String str) {
            this.allianceName = str;
        }

        public String getPicFraId() {
            return this.picFraId;
        }

        public void setPicFraId(String str) {
            this.picFraId = str;
        }

        public int getPicVer() {
            return this.picVer;
        }

        public void setPicVer(int i) {
            this.picVer = i;
        }

        private String getCustomHeadPicUrl() {
            if (isSupportCustomHead(this.uid)) {
                return HeadPicUtil.getCustomPicUrl(this.uid, this.picVer);
            }
            return "";
        }

        private static boolean isSupportCustomHead(String str) {
            if (TextUtils.isEmpty(str)) {
                return false;
            }
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            if (TextUtils.isEmpty(currentUserId) || !currentUserId.equals(str)) {
                return SwitchManager.isEnable(Constant.CHAT_SHOW_CUSTOM_HEAD_PIC);
            }
            return true;
        }
    }
}
