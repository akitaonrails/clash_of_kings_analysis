package com.elex.chatservice.model;

import android.content.ContentValues;
import android.database.Cursor;
import android.graphics.Color;
import android.text.TextUtils;
import com.alibaba.fastjson.JSONObject;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferTable;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.util.HeadPicUtil;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.facebook.internal.security.CertificateUtil;
import java.lang.reflect.Field;
import java.lang.reflect.Modifier;
import java.util.ArrayList;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class UserInfo implements Cloneable {
    private static ArrayList<Field> databaseFields;
    private static ArrayList<Field> sReportFields;
    public int _id;
    public String allianceId;
    public int allianceRank;
    public String asn;
    public int battlefieldCampId;
    public String battlefieldIdentificationId;
    public int battlefieldOfficial;
    public int btnType;
    public int chatBgEndTime;
    public int chatBgId;
    private String chatBgTextColor;
    private int chatBgTextColorValue;
    private boolean chatBgTextColorValueValid;
    public int cityLevel;
    public int crossFightSrcServerId;
    public String flagCountry;
    public int frameCount;
    public String framePicName;
    public String headPic;
    public int headPicVer;
    public boolean isDummy;
    public boolean isPVE;
    public boolean isPositiveOfficer;
    public boolean isSelected;
    public int knightLevel;
    public int knightSubLevel;
    public String lang;
    public int lastChatTime;
    public int lastUpdateTime;
    public long last_sect_force_change_time_stamp;
    public int lordLevel;
    public int mGmod;
    public String officer;
    private boolean officerSeted;
    public String sectForceId;
    public int serverId;
    public int showBanner;
    public int svipLevel;
    public int tableVer;
    public int type;
    public String uid;
    public String userName;
    public int vipEndTime;
    public int vipLevel;
    public int worldId;
    private static String[] sNoReportFields = {TransferTable.COLUMN_ID, "tableVer", "chatBgTextColorValue", "chatBgTextColorValueValid", "isSelected", "isDummy", "btnType", "isPositiveOfficer", "officerSeted"};
    private static String[] noneDBFields = {TransferTable.COLUMN_ID, "tableVer", "chatBgTextColorValue", "chatBgTextColorValueValid", "isSelected", "isDummy", "btnType", "worldId"};

    public UserInfo() {
        this.uid = "";
        this.userName = "";
        this.allianceId = "";
        this.asn = "";
        this.allianceRank = -1;
        this.serverId = -1;
        this.crossFightSrcServerId = -2;
        this.type = 0;
        this.headPic = "";
        this.headPicVer = -1;
        this.mGmod = -1;
        this.vipLevel = -1;
        this.svipLevel = -1;
        this.vipEndTime = 0;
        this.lastUpdateTime = 0;
        this.lastChatTime = 0;
        this.lang = "";
        this.chatBgId = 0;
        this.chatBgEndTime = 0;
        this.chatBgTextColor = "";
        this.officer = "";
        this.isPositiveOfficer = true;
        this.flagCountry = "";
        this.showBanner = 0;
        this.chatBgTextColorValueValid = false;
        this.chatBgTextColorValue = -1;
        this.isSelected = false;
        this.isDummy = false;
        this.btnType = 0;
        this.worldId = -1;
        this.framePicName = "";
        this.frameCount = 0;
        this.knightLevel = -1;
        this.knightSubLevel = -1;
        this.sectForceId = "";
        this.battlefieldCampId = -1;
        this.battlefieldOfficial = -1;
        this.isPVE = false;
        this.last_sect_force_change_time_stamp = 0L;
        this.officerSeted = false;
    }

    public UserInfo(Cursor cursor) {
        this.uid = "";
        this.userName = "";
        this.allianceId = "";
        this.asn = "";
        this.allianceRank = -1;
        this.serverId = -1;
        this.crossFightSrcServerId = -2;
        this.type = 0;
        this.headPic = "";
        this.headPicVer = -1;
        this.mGmod = -1;
        this.vipLevel = -1;
        this.svipLevel = -1;
        this.vipEndTime = 0;
        this.lastUpdateTime = 0;
        this.lastChatTime = 0;
        this.lang = "";
        this.chatBgId = 0;
        this.chatBgEndTime = 0;
        this.chatBgTextColor = "";
        this.officer = "";
        this.isPositiveOfficer = true;
        this.flagCountry = "";
        this.showBanner = 0;
        this.chatBgTextColorValueValid = false;
        this.chatBgTextColorValue = -1;
        this.isSelected = false;
        this.isDummy = false;
        this.btnType = 0;
        this.worldId = -1;
        this.framePicName = "";
        this.frameCount = 0;
        this.knightLevel = -1;
        this.knightSubLevel = -1;
        this.sectForceId = "";
        this.battlefieldCampId = -1;
        this.battlefieldOfficial = -1;
        this.isPVE = false;
        this.last_sect_force_change_time_stamp = 0L;
        this.officerSeted = false;
        try {
            this._id = cursor.getInt(cursor.getColumnIndex(TransferTable.COLUMN_ID));
            this.tableVer = cursor.getInt(cursor.getColumnIndex(DBDefinition.COLUMN_TABLE_VER));
            this.uid = cursor.getString(cursor.getColumnIndex("UserID"));
            this.userName = cursor.getString(cursor.getColumnIndex(DBDefinition.USER_COLUMN_NICK_NAME));
            this.allianceId = cursor.getString(cursor.getColumnIndex(DBDefinition.USER_COLUMN_ALLIANCE_ID));
            this.asn = cursor.getString(cursor.getColumnIndex(DBDefinition.USER_COLUMN_ALLIANCE_NAME));
            this.allianceRank = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_ALLIANCE_RANK));
            this.serverId = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_SERVER_ID));
            this.crossFightSrcServerId = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_CROSS_FIGHT_SRC_SERVER_ID));
            this.type = cursor.getInt(cursor.getColumnIndex("Type"));
            this.headPic = cursor.getString(cursor.getColumnIndex(DBDefinition.USER_COLUMN_HEAD_PIC));
            this.headPicVer = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_CUSTOM_HEAD_PIC));
            this.mGmod = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_PRIVILEGE));
            this.framePicName = cursor.getString(cursor.getColumnIndex(DBDefinition.USER_COLUMN_FRAME_PIC_NAME));
            this.frameCount = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_FRAME_COUNT));
            this.vipLevel = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_VIP_LEVEL));
            this.svipLevel = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_SVIP_LEVEL));
            this.vipEndTime = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_VIP_END_TIME));
            this.lastUpdateTime = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_LAST_UPDATE_TIME));
            this.lastChatTime = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_LAST_CHAT_TIME));
            this.chatBgId = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_CHAT_BG_ID));
            this.chatBgEndTime = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_CHAT_BG_END_TIME));
            setChatBgTextColor(cursor.getString(cursor.getColumnIndex(DBDefinition.USER_COLUMN_CHAT_BG_TEXT_COLOR)));
            this.lang = cursor.getString(cursor.getColumnIndex(DBDefinition.USER_COLUMN_LANG));
            this.officer = cursor.getString(cursor.getColumnIndex(DBDefinition.USER_COLUMN_OFFICER));
            this.flagCountry = cursor.getString(cursor.getColumnIndex(DBDefinition.USER_COLUMN_FLAGCOUNTRY));
            this.showBanner = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_SHOWBANNER));
            this.knightLevel = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_KNIGHTLEVEL));
            this.knightSubLevel = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_KNIGHTSUBLEVEL));
            this.battlefieldOfficial = cursor.getInt(cursor.getColumnIndex(DBDefinition.USER_COLUMN_BATTLE_OFFICIAL));
            initNullField();
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public String getOfficerName() {
        if (StringUtils.isNotEmpty(this.officer)) {
            return UserManager.getInstance().getOfficerName(this.officer);
        }
        return "";
    }

    public void setOfficerProperty() {
        if (StringUtils.isNotEmpty(this.officer) && StringUtils.isNumeric(this.officer) && !this.officerSeted) {
            if (Integer.parseInt(this.officer) > 216008) {
                this.isPositiveOfficer = false;
            } else {
                this.isPositiveOfficer = true;
            }
            this.officerSeted = true;
        }
    }

    public ContentValues getContentValues() {
        ContentValues contentValues = new ContentValues();
        contentValues.put(DBDefinition.COLUMN_TABLE_VER, (Integer) 26);
        contentValues.put("UserID", this.uid);
        contentValues.put(DBDefinition.USER_COLUMN_NICK_NAME, this.userName);
        contentValues.put(DBDefinition.USER_COLUMN_ALLIANCE_ID, this.allianceId);
        contentValues.put(DBDefinition.USER_COLUMN_ALLIANCE_NAME, this.asn);
        contentValues.put(DBDefinition.USER_COLUMN_ALLIANCE_RANK, Integer.valueOf(this.allianceRank));
        contentValues.put(DBDefinition.USER_COLUMN_SERVER_ID, Integer.valueOf(this.serverId));
        contentValues.put(DBDefinition.USER_CROSS_FIGHT_SRC_SERVER_ID, Integer.valueOf(this.crossFightSrcServerId));
        contentValues.put("Type", Integer.valueOf(this.type));
        contentValues.put(DBDefinition.USER_COLUMN_HEAD_PIC, this.headPic);
        contentValues.put(DBDefinition.USER_COLUMN_CUSTOM_HEAD_PIC, Integer.valueOf(this.headPicVer));
        contentValues.put(DBDefinition.USER_COLUMN_PRIVILEGE, Integer.valueOf(this.mGmod));
        contentValues.put(DBDefinition.USER_COLUMN_FRAME_PIC_NAME, this.framePicName);
        contentValues.put(DBDefinition.USER_COLUMN_FRAME_COUNT, Integer.valueOf(this.frameCount));
        contentValues.put(DBDefinition.USER_COLUMN_VIP_LEVEL, Integer.valueOf(this.vipLevel));
        contentValues.put(DBDefinition.USER_COLUMN_SVIP_LEVEL, Integer.valueOf(this.svipLevel));
        contentValues.put(DBDefinition.USER_COLUMN_VIP_END_TIME, Integer.valueOf(this.vipEndTime));
        contentValues.put(DBDefinition.USER_COLUMN_LAST_UPDATE_TIME, Integer.valueOf(this.lastUpdateTime));
        contentValues.put(DBDefinition.USER_COLUMN_LAST_CHAT_TIME, Integer.valueOf(this.lastChatTime));
        contentValues.put(DBDefinition.USER_COLUMN_CHAT_BG_ID, Integer.valueOf(this.chatBgId));
        contentValues.put(DBDefinition.USER_COLUMN_CHAT_BG_END_TIME, Integer.valueOf(this.chatBgEndTime));
        contentValues.put(DBDefinition.USER_COLUMN_CHAT_BG_TEXT_COLOR, this.chatBgTextColor);
        contentValues.put(DBDefinition.USER_COLUMN_LANG, this.lang);
        contentValues.put(DBDefinition.USER_COLUMN_OFFICER, this.officer);
        contentValues.put(DBDefinition.USER_COLUMN_FLAGCOUNTRY, this.flagCountry);
        contentValues.put(DBDefinition.USER_COLUMN_SHOWBANNER, Integer.valueOf(this.showBanner));
        contentValues.put(DBDefinition.USER_COLUMN_KNIGHTLEVEL, Integer.valueOf(this.knightLevel));
        contentValues.put(DBDefinition.USER_COLUMN_KNIGHTSUBLEVEL, Integer.valueOf(this.knightSubLevel));
        contentValues.put(DBDefinition.USER_COLUMN_BATTLE_OFFICIAL, Integer.valueOf(this.battlefieldOfficial));
        return contentValues;
    }

    public UserInfo(int i, int i2, int i3, int i4, String str, String str2, String str3, String str4, int i5, int i6, int i7) {
        this.uid = "";
        this.userName = "";
        this.allianceId = "";
        this.asn = "";
        this.allianceRank = -1;
        this.serverId = -1;
        this.crossFightSrcServerId = -2;
        this.type = 0;
        this.headPic = "";
        this.headPicVer = -1;
        this.mGmod = -1;
        this.svipLevel = -1;
        this.vipEndTime = 0;
        this.lastUpdateTime = 0;
        this.lastChatTime = 0;
        this.lang = "";
        this.chatBgId = 0;
        this.chatBgEndTime = 0;
        this.chatBgTextColor = "";
        this.officer = "";
        this.isPositiveOfficer = true;
        this.flagCountry = "";
        this.showBanner = 0;
        this.chatBgTextColorValueValid = false;
        this.chatBgTextColorValue = -1;
        this.isSelected = false;
        this.isDummy = false;
        this.btnType = 0;
        this.worldId = -1;
        this.framePicName = "";
        this.frameCount = 0;
        this.knightLevel = -1;
        this.knightSubLevel = -1;
        this.sectForceId = "";
        this.battlefieldCampId = -1;
        this.battlefieldOfficial = -1;
        this.isPVE = false;
        this.last_sect_force_change_time_stamp = 0L;
        this.officerSeted = false;
        this.vipLevel = i4;
        this.vipEndTime = TimeManager.getInstance().getCurrentTime() + 60;
        this.userName = str2;
        this.headPic = str4;
        this.uid = str;
        this.asn = str3;
        this.mGmod = i;
        this.allianceRank = i2;
        this.headPicVer = i3;
        this.lastUpdateTime = i5;
        this.chatBgId = i6;
        this.chatBgEndTime = i7;
        if (StringUtils.isNotEmpty(str) && this.uid.equals(LanguageKeys.NPC_NAME)) {
            this.headPic = "guide_player_icon";
            this.userName = LanguageManager.getNPCName();
        } else {
            this.headPic = "g044";
            this.userName = "";
        }
    }

    public UserInfo(String str) {
        this.userName = "";
        this.allianceId = "";
        this.asn = "";
        this.allianceRank = -1;
        this.serverId = -1;
        this.crossFightSrcServerId = -2;
        this.type = 0;
        this.headPic = "";
        this.headPicVer = -1;
        this.mGmod = -1;
        this.vipLevel = -1;
        this.svipLevel = -1;
        this.vipEndTime = 0;
        this.lastUpdateTime = 0;
        this.lastChatTime = 0;
        this.lang = "";
        this.chatBgId = 0;
        this.chatBgEndTime = 0;
        this.chatBgTextColor = "";
        this.officer = "";
        this.isPositiveOfficer = true;
        this.flagCountry = "";
        this.showBanner = 0;
        this.chatBgTextColorValueValid = false;
        this.chatBgTextColorValue = -1;
        this.isSelected = false;
        this.isDummy = false;
        this.btnType = 0;
        this.worldId = -1;
        this.framePicName = "";
        this.frameCount = 0;
        this.knightLevel = -1;
        this.knightSubLevel = -1;
        this.sectForceId = "";
        this.battlefieldCampId = -1;
        this.battlefieldOfficial = -1;
        this.isPVE = false;
        this.last_sect_force_change_time_stamp = 0L;
        this.officerSeted = false;
        this.uid = str;
        if (StringUtils.isNotEmpty(str) && this.uid.equals(LanguageKeys.NPC_NAME)) {
            this.headPic = "guide_player_icon";
            this.userName = LanguageManager.getNPCName();
        } else {
            this.headPic = "g044";
            this.userName = "";
        }
        this.isDummy = true;
    }

    public UserInfo(String str, String str2, String str3, int i) {
        this.allianceId = "";
        this.asn = "";
        this.allianceRank = -1;
        this.serverId = -1;
        this.crossFightSrcServerId = -2;
        this.type = 0;
        this.mGmod = -1;
        this.vipLevel = -1;
        this.svipLevel = -1;
        this.vipEndTime = 0;
        this.lastUpdateTime = 0;
        this.lastChatTime = 0;
        this.lang = "";
        this.chatBgId = 0;
        this.chatBgEndTime = 0;
        this.chatBgTextColor = "";
        this.officer = "";
        this.isPositiveOfficer = true;
        this.flagCountry = "";
        this.showBanner = 0;
        this.chatBgTextColorValueValid = false;
        this.chatBgTextColorValue = -1;
        this.isSelected = false;
        this.isDummy = false;
        this.btnType = 0;
        this.worldId = -1;
        this.framePicName = "";
        this.frameCount = 0;
        this.knightLevel = -1;
        this.knightSubLevel = -1;
        this.sectForceId = "";
        this.battlefieldCampId = -1;
        this.battlefieldOfficial = -1;
        this.isPVE = false;
        this.last_sect_force_change_time_stamp = 0L;
        this.officerSeted = false;
        this.uid = str;
        this.userName = str2;
        this.headPic = str3;
        this.headPicVer = i;
        if (StringUtils.isNotEmpty(str) && str.equals(LanguageKeys.NPC_NAME)) {
            this.headPic = "guide_player_icon";
            this.userName = LanguageManager.getNPCName();
        }
        this.isDummy = true;
    }

    public String getLowcaseName() {
        if (StringUtils.isNotEmpty(this.userName)) {
            return this.userName.toLowerCase();
        }
        return "";
    }

    public boolean isNpc() {
        return StringUtils.isNotEmpty(this.uid) && (this.uid.equals("3000001") || this.uid.equals(LanguageKeys.NPC_NAME));
    }

    public String getUppercaseName() {
        if (StringUtils.isNotEmpty(this.userName)) {
            return this.userName.toUpperCase();
        }
        return "";
    }

    public JSONObject getUserJson() {
        JSONObject jSONObject = new JSONObject();
        for (Field field : getDatabaseFields()) {
            try {
                jSONObject.put(field.getName(), field.get(this));
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return jSONObject;
    }

    private boolean isReportFields(String str) {
        int i = 0;
        while (true) {
            String[] strArr = sNoReportFields;
            if (i >= strArr.length) {
                return true;
            }
            if (strArr[i].equals(str)) {
                return false;
            }
            i++;
        }
    }

    private ArrayList<Field> getReportFields() {
        ArrayList<Field> arrayList = sReportFields;
        if (arrayList != null) {
            return arrayList;
        }
        sReportFields = new ArrayList<>();
        for (Field field : UserInfo.class.getDeclaredFields()) {
            if (isReportFields(field.getName()) && !Modifier.isStatic(field.getModifiers())) {
                sReportFields.add(field);
            }
        }
        return sReportFields;
    }

    public org.json.JSONObject getCompleteUserInfo() {
        if (SwitchUtils.reportDisable) {
            org.json.JSONObject json = getJson();
            if (ChatServiceController.isEatChickenBattleEnable) {
                try {
                    json.put("worldId", this.worldId);
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
            return json;
        }
        org.json.JSONObject jSONObject = new org.json.JSONObject();
        try {
            for (Field field : getReportFields()) {
                String name = field.getName();
                if (name.equals("picfraId")) {
                    jSONObject.put(name, field.get(this) == null ? "-1" : field.get(this).toString());
                } else {
                    jSONObject.put(name, field.get(this));
                }
            }
        } catch (Exception e2) {
            e2.printStackTrace();
        }
        return jSONObject;
    }

    public org.json.JSONObject getJson() {
        org.json.JSONObject jSONObject = new org.json.JSONObject();
        for (Field field : getDatabaseFields()) {
            try {
                jSONObject.put(field.getName(), field.get(this));
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return jSONObject;
    }

    private ArrayList<Field> getDatabaseFields() {
        ArrayList<Field> arrayList = databaseFields;
        if (arrayList != null) {
            return arrayList;
        }
        databaseFields = new ArrayList<>();
        for (Field field : UserInfo.class.getDeclaredFields()) {
            if (isDBFields(field.getName()) && !Modifier.isStatic(field.getModifiers())) {
                databaseFields.add(field);
            }
        }
        return databaseFields;
    }

    private boolean isDBFields(String str) {
        int i = 0;
        while (true) {
            String[] strArr = noneDBFields;
            if (i >= strArr.length) {
                return true;
            }
            if (strArr[i].equals(str)) {
                return false;
            }
            i++;
        }
    }

    public void setFromJson(org.json.JSONObject jSONObject) {
        if (jSONObject == null) {
            return;
        }
        for (Field field : getDatabaseFields()) {
            String name = field.getName();
            String string = field.getGenericType().toString();
            try {
                if (getValue(string, name, jSONObject) != null) {
                    field.set(this, getValue(string, name, jSONObject));
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private Object getValue(String str, String str2, org.json.JSONObject jSONObject) {
        if (str.equals("class java.lang.String")) {
            return jSONObject.optString(str2);
        }
        if (str.equals("int") || str.equals("class java.lang.Integer")) {
            return Integer.valueOf(jSONObject.optInt(str2));
        }
        return null;
    }

    public boolean equalsLogically(Object obj) {
        String str;
        String str2;
        String str3;
        String str4;
        String str5;
        String str6;
        if (obj == null || getClass() != obj.getClass()) {
            return false;
        }
        if (obj == this) {
            return true;
        }
        UserInfo userInfo = (UserInfo) obj;
        return this.uid.equals(userInfo.uid) && this.userName.equals(userInfo.userName) && this.allianceId.equals(userInfo.allianceId) && this.asn.equals(userInfo.asn) && this.allianceRank == userInfo.allianceRank && this.serverId == userInfo.serverId && this.crossFightSrcServerId == userInfo.crossFightSrcServerId && this.type == userInfo.type && this.headPic.equals(userInfo.headPic) && this.headPicVer == userInfo.headPicVer && this.mGmod == userInfo.mGmod && this.vipLevel == userInfo.vipLevel && this.svipLevel == userInfo.svipLevel && this.vipEndTime == userInfo.vipEndTime && this.lastUpdateTime == userInfo.lastUpdateTime && this.lastChatTime == userInfo.lastChatTime && this.chatBgId == userInfo.chatBgId && this.chatBgEndTime == userInfo.chatBgEndTime && (str = this.chatBgTextColor) != null && (str2 = userInfo.chatBgTextColor) != null && str.equals(str2) && (str3 = this.lang) != null && (str4 = userInfo.lang) != null && str3.equals(str4) && (str5 = this.officer) != null && (str6 = userInfo.officer) != null && str5.equals(str6);
    }

    public Object clone() {
        try {
            return (UserInfo) super.clone();
        } catch (CloneNotSupportedException e) {
            e.printStackTrace();
            return null;
        }
    }

    public String getVipInfo() {
        if (this.vipEndTime - TimeManager.getInstance().getCurrentTime() > 0) {
            int i = this.svipLevel;
            if (i > 0) {
                return LanguageManager.getLangByKey(LanguageKeys.SVIP_INFO, String.valueOf(i));
            }
            int i2 = this.vipLevel;
            if (i2 > 0) {
                return LanguageManager.getLangByKey(LanguageKeys.VIP_INFO, String.valueOf(i2));
            }
        }
        return "";
    }

    public boolean isSVIP() {
        return this.vipEndTime - TimeManager.getInstance().getCurrentTime() > 0 && this.svipLevel > 0;
    }

    public boolean isVIP() {
        return this.vipEndTime - TimeManager.getInstance().getCurrentTime() > 0 && this.vipLevel > 0;
    }

    public int getVipLevel() {
        int currentTime = this.vipEndTime - TimeManager.getInstance().getCurrentTime();
        int i = this.vipLevel;
        if (i <= 0 || currentTime <= 0) {
            return 0;
        }
        return i;
    }

    public int getSVipLevel() {
        int currentTime = this.vipEndTime - TimeManager.getInstance().getCurrentTime();
        int i = this.svipLevel;
        if (i <= 0 || currentTime <= 0) {
            return 0;
        }
        return i;
    }

    public boolean isCustomHeadImage() {
        int i;
        return !this.isDummy && MaskWordManager.isSupportCustomHead(this) && (i = this.headPicVer) > 0 && i < 1000000;
    }

    public String getCustomHeadPicUrl() {
        if (!MaskWordManager.isSupportCustomHead(this)) {
            return "";
        }
        return HeadPicUtil.getCustomPicUrl(this.uid, this.headPicVer);
    }

    public String getCustomHeadPic() {
        return HeadPicUtil.getCustomPic(getCustomHeadPicUrl());
    }

    public int getHeadPicVer() {
        return this.headPicVer;
    }

    public String getHeadUrl() {
        String str;
        String customHeadPicUrl = getCustomHeadPicUrl();
        if (!TextUtils.isEmpty(customHeadPicUrl)) {
            return customHeadPicUrl;
        }
        String str2 = this.headPic;
        if (str2 == null || TextUtils.isEmpty(str2.trim())) {
            str = "g044.png";
        } else if (this.headPic.endsWith(".png")) {
            str = this.headPic;
        } else {
            str = this.headPic + ".png";
        }
        return ConfigManager.getCDNUrl(str);
    }

    public boolean isCustomHeadPicExist() {
        return ImageUtil.isPicExist(getCustomHeadPic());
    }

    public void initNullField() {
        if (this.userName == null) {
            this.userName = "";
        }
        if (this.allianceId == null) {
            this.allianceId = "";
        }
        if (this.asn == null) {
            this.asn = "";
        }
        if (this.headPic == null) {
            this.headPic = "";
        }
    }

    public boolean isValid() {
        return isChannelUser() || this.mGmod != -1;
    }

    public boolean isChannelUser() {
        return this.uid.contains("@");
    }

    public int getCustomChatBg() {
        int currentTime = this.chatBgEndTime - TimeManager.getInstance().getCurrentTime();
        int i = this.chatBgId;
        if (i <= 0 || currentTime <= 0) {
            return 0;
        }
        return i;
    }

    public int getCustomChatBgTextColor() {
        return this.chatBgTextColorValue;
    }

    public boolean isChatBgTextColorValid() {
        return this.chatBgTextColorValueValid;
    }

    public void setChatBgTextColor(String str) {
        this.chatBgTextColor = str;
        initChatBgTextColor();
    }

    private void initChatBgTextColor() {
        if (TextUtils.isEmpty(this.chatBgTextColor)) {
            this.chatBgTextColorValueValid = false;
            this.chatBgTextColorValue = -1;
            return;
        }
        String[] strArrSplit = this.chatBgTextColor.split(CertificateUtil.DELIMITER);
        if (strArrSplit == null || strArrSplit.length != 3) {
            this.chatBgTextColorValueValid = false;
            this.chatBgTextColorValue = -2;
            return;
        }
        if (StringUtils.isNumeric(strArrSplit[0]) && StringUtils.isNumeric(strArrSplit[1]) && StringUtils.isNumeric(strArrSplit[2])) {
            int i = Integer.parseInt(strArrSplit[0]);
            int i2 = Integer.parseInt(strArrSplit[1]);
            int i3 = Integer.parseInt(strArrSplit[2]);
            if (i >= 0 && i <= 255 && i2 >= 0 && i2 <= 255 && i3 >= 0 && i3 <= 255) {
                this.chatBgTextColorValueValid = true;
                this.chatBgTextColorValue = Color.rgb(i, i2, i3);
                return;
            } else {
                this.chatBgTextColorValueValid = false;
                this.chatBgTextColorValue = -2;
                return;
            }
        }
        this.chatBgTextColorValueValid = false;
        this.chatBgTextColorValue = -2;
    }

    public boolean isGmod() {
        int i = this.mGmod;
        return i == 2 || i == 4 || i == 5 || i == 7;
    }

    public boolean isInAlliance() {
        return StringUtils.isNotEmpty(this.allianceId);
    }

    public boolean isInBattleCamp() {
        return !TextUtils.isEmpty(this.battlefieldIdentificationId);
    }

    public boolean isAccountDestroy() {
        return UserManager.getInstance().isAccountDestroyed(this.uid);
    }

    public boolean isBattleCampCivilian() {
        return this.battlefieldOfficial <= 0;
    }
}
