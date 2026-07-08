package com.elex.chatservice.model;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.text.TextUtils;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONArray;
import com.alibaba.fastjson.JSONException;
import com.alibaba.fastjson.JSONObject;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferTable;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.chatui.database.ChatDBManager;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.RallyMessageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.message.MessageExtra;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ResUtil;
import com.elex.chatservice.util.RoomUtils;
import com.google.gson.Gson;
import com.naver.glink.android.sdk.ChannelCodes;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.apache.commons.lang3.StringUtils;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: loaded from: classes3.dex */
public final class MsgItem {
    public static final int ACTIVITY_CLOSE = 5;
    public static final String CHAT_CUSTOM_BACKGROUND_LEFT_NORMAL = "chat_background_left_normal_";
    public static final String CHAT_CUSTOM_BACKGROUND_LEFT_PRESSED = "chat_background_left_pressed_";
    public static final String CHAT_CUSTOM_BACKGROUND_RIGHT_NORMAL = "chat_background_right_normal_";
    public static final String CHAT_CUSTOM_BACKGROUND_RIGHT_PRESSED = "chat_background_right_pressed_";
    public static final int DIFFERENT_ALLIANCE = 7;
    public static final int FINISH = 3;
    public static final int HANDLED = 0;
    public static final int HANDLEDISABLE = 4;
    public static final int MSGITEM_TYPE_AUDIO = 6;
    public static final int MSGITEM_TYPE_CHATROM_TIP = 4;
    public static final int MSGITEM_TYPE_GIF = 1;
    public static final int MSGITEM_TYPE_MEMBER_ATTRIBUTE = 8;
    public static final int MSGITEM_TYPE_MESSAGE = 0;
    public static final int MSGITEM_TYPE_NEW_MESSAGE_TIP = 5;
    public static final int MSGITEM_TYPE_PIC = 2;
    public static final int MSGITEM_TYPE_REDPACKAGE = 3;
    public static final int MSGITEM_TYPE_SHARE = 7;
    public static final int MSG_TYPE_ACTIVITY = 29;
    public static final int MSG_TYPE_ALLIANCE = 2;
    public static final int MSG_TYPE_ALLIANCEHELP = 16;
    public static final int MSG_TYPE_ALLIANCETASK_SHARE = 11;
    public static final int MSG_TYPE_ALLIANCE_ALL = 999999;
    public static final int MSG_TYPE_ALLIANCE_INVITE = 3;
    public static final int MSG_TYPE_ALLIANCE_JOIN = 8;
    public static final int MSG_TYPE_ALLIANCE_OFFICER = 17;
    public static final int MSG_TYPE_ALLIANCE_RALLY = 9;
    public static final int MSG_TYPE_ALLIANCE_SKILL = 18;
    public static final int MSG_TYPE_ALLIANCE_TREASURE = 14;
    public static final int MSG_TYPE_AUDIO = 15;
    public static final int MSG_TYPE_BATTLE_REPORT = 4;
    public static final int MSG_TYPE_CANNON = 26;
    public static final int MSG_TYPE_CHATROOM_TIP = 100;
    public static final int MSG_TYPE_COMMON = 39;
    public static final int MSG_TYPE_COMMON_ALLIANCE_SYS = 37;
    public static final int MSG_TYPE_COMMON_COUNTRY_SYS = 38;
    public static final int MSG_TYPE_COMMON_SHARED = 32;
    public static final int MSG_TYPE_COMMON_SYS = 40;
    public static final int MSG_TYPE_COR_SHARE = 13;
    public static final int MSG_TYPE_DETECT_REPORT = 5;
    public static final int MSG_TYPE_DRAGON_SHARE = 30;
    public static final int MSG_TYPE_DRIFTING_BOTTLE = 300;
    public static final int MSG_TYPE_DRIFTING_BOTTLE_AUDIO = 301;
    public static final int MSG_TYPE_EMOJ = 303;
    public static final int MSG_TYPE_EQUIP_SHARE = 7;
    public static final int MSG_TYPE_GAME_SHARE = 41;
    public static final int MSG_TYPE_GAME_SHARE_WAIT = 43;
    public static final int MSG_TYPE_GOLDEN_BOX = 33;
    public static final int MSG_TYPE_GOLD_COIN_ALLIANCE = 34;
    public static final int MSG_TYPE_GOLD_COIN_COUNTRY = 35;
    public static final int MSG_TYPE_HORN = 6;
    public static final int MSG_TYPE_KING = 25;
    public static final int MSG_TYPE_LORD_SHOWDOWN = 42;
    public static final int MSG_TYPE_LOTTERY_SHARE = 10;
    public static final int MSG_TYPE_MAX_VALUE = 43;
    public static final int MSG_TYPE_MEMBER_ATTRIBUTE = 106;
    public static final int MSG_TYPE_MID_SYSTEM_TIP = 24;
    public static final int MSG_TYPE_MOD = 200;
    public static final int MSG_TYPE_MOD_AUDIO = 201;
    public static final int MSG_TYPE_MONSTER_FIRST_KILL = 21;
    public static final int MSG_TYPE_NEARBY_LIKE = 302;
    public static final int MSG_TYPE_NEW_BATTLE_REPORT = 22;
    public static final int MSG_TYPE_NEW_RALLY = 31;
    public static final int MSG_TYPE_NPC_TIP = 27;
    public static final int MSG_TYPE_RANKING_LIST = 28;
    public static final int MSG_TYPE_RED_PACKAGE = 12;
    public static final int MSG_TYPE_SELF = 1;
    public static final int MSG_TYPE_SHOT = 20;
    public static final int MSG_TYPE_SINGLE_CHAT_COMMON = 500;
    public static final int MSG_TYPE_STEAL_FAILED = 19;
    public static final int MSG_TYPE_VIP_LOTTERY_SHARE = 23;
    public static final int MSG_TYPE_VOICE = 501;
    public static final int NONE_MONEY = 2;
    public static final int NOT_IN_ALLIANCE = 6;
    public static final int REACHED_MAX_COUNT = 8;
    public static final int SENDING = 0;
    public static final int SEND_FAILED = 1;
    public static final int SEND_SUCCESS = 2;
    private static final String TAG = "MsgItem";
    public static final int UNHANDLE = 1;
    public static final int VOICE_READ = 1;
    public static final int VOICE_UNREAD = 0;
    public int _id;
    public String actionArgs;
    public String asn;
    public String atUids;
    public String attachmentId;
    private String attachmentParseLang;
    private boolean attachmentParsed;
    private int canNotShowTranslateMenuState;
    private int canNotShowTranslateQuickActionState;
    public int channelType;
    public ChatChannel chatChannel;
    public long chatEvent_pushTime;
    public long chatEvent_sendLocalTime;
    public long chatEvent_serverTime;
    public int createTime;
    public String currentText;
    public String description;
    public List<ColorFragment> descriptionColorFragmentList;
    private String expressionName;
    public int firstNewMsgState;
    public int gmod;
    public boolean hasTranslated;
    public boolean hasTranslatedByForce;
    public String headPic;
    public int headPicVer;
    public String icon;
    public List<InputAtContent> inputAtList;
    public boolean isAtMeMsg;
    public boolean isAudioDownloading;
    public boolean isClicked;
    public boolean isFirstBottleMsg;
    public boolean isFirstNewMsg;
    public boolean isNewMsg;
    public boolean isOriginalLangByForce;
    public boolean isSelfMsg;
    public boolean isSendDataShowed;
    public boolean isTrackAble;
    public boolean isTranslateByGoogle;
    public boolean isTranslatedByForce;
    public boolean isTranslating;
    public int lastUpdateTime;
    public String localFilePath;
    public String localUuid;
    public String mailId;
    public String media;
    public int mediaDuration;
    public String mediaMd5;
    public int mediaTime;
    public int mediaType;
    public String mediaUrl;
    private MessageExtra messageExtra;
    public int messageState;
    public String msg;
    public String name;
    public String originalLang;
    public String originalMsg;
    public int post;
    public int readStateBefore;
    public int readStatus;
    private List<String> replaceEmojArray;
    private String replaceTranslateMsg;
    public long sendErrorBanTime;
    public String sendErrorCode;
    public int sendLocalTime;
    public int sendState;
    public int sequenceId;
    public String sourceLogo;
    public String sourceName;
    public int tableVer;
    public String title;
    public String translateMsg;
    public String translatedLang;
    public String uid;
    public String vip;

    public static boolean isCommonMsg(int i) {
        return i == 39;
    }

    public static boolean isCommonSys(int i) {
        return i == 37 || i == 38;
    }

    public static boolean isCommonSysMsg(int i) {
        return i == 40;
    }

    public static boolean isGoldCoinFountain(int i) {
        return i == 34 || i == 35;
    }

    public static boolean isLordShowndownMessage(int i) {
        return i == 42;
    }

    public static boolean isSingleChatCommon(int i) {
        return i == 500;
    }

    public static boolean isSupportCommon() {
        return true;
    }

    public static boolean isSupportLordShowndown() {
        return true;
    }

    public void initNullField() {
        if (this.currentText == null) {
            this.currentText = "";
        }
    }

    public MsgItem() {
        this.uid = "";
        this.channelType = -1;
        this.createTime = 0;
        this.post = -1;
        this.msg = "";
        this.originalMsg = "";
        this.translateMsg = "";
        this.originalLang = "";
        this.translatedLang = "";
        this.sendState = -1;
        this.readStateBefore = -1;
        this.attachmentId = "";
        this.media = "";
        this.inputAtList = null;
        this.atUids = "";
        this.readStatus = 0;
        this.isAtMeMsg = false;
        this.currentText = "";
        this.isSendDataShowed = false;
        this.lastUpdateTime = 0;
        this.sendLocalTime = 0;
        this.isTranslateByGoogle = false;
        this.isFirstNewMsg = false;
        this.firstNewMsgState = 0;
        this.chatChannel = null;
        this.isTranslatedByForce = false;
        this.hasTranslatedByForce = false;
        this.isOriginalLangByForce = false;
        this.isAudioDownloading = false;
        this.isTranslating = false;
        this.canNotShowTranslateMenuState = -1;
        this.canNotShowTranslateQuickActionState = -1;
        this.replaceEmojArray = null;
        this.replaceTranslateMsg = "";
        this.isFirstBottleMsg = false;
        this.attachmentParsed = false;
        this.attachmentParseLang = "";
        this.icon = "";
        this.title = "";
        this.description = "";
        this.descriptionColorFragmentList = null;
        this.mediaType = -1;
        this.mediaTime = 0;
        this.sourceName = "";
        this.sourceLogo = "";
        this.actionArgs = "";
        this.sendErrorCode = "";
        this.sendErrorBanTime = 0L;
        this.expressionName = "";
        this.localUuid = "";
        this.localFilePath = "";
        this.mediaMd5 = "";
        this.mediaUrl = "";
        this.isClicked = false;
        this.messageState = 1;
        this.isTrackAble = false;
    }

    public UserInfo getUser() {
        UserManager.checkUser(this.uid, "", 0);
        return UserManager.getInstance().getUser(this.uid);
    }

    public String getName() {
        try {
            return UserManager.getInstance().getNameStr(getUser().uid);
        } catch (Exception unused) {
            return "";
        }
    }

    public void parseInputAtList() {
        if (StringUtils.isNotEmpty(this.atUids)) {
            try {
                List<InputAtContent> array = JSON.parseArray(this.atUids, InputAtContent.class);
                this.inputAtList = array;
                if (array != null) {
                    for (InputAtContent inputAtContent : array) {
                        if (inputAtContent != null && StringUtils.isNotEmpty(inputAtContent.getUid()) && inputAtContent.getUid().equals(UserManager.getInstance().getCurrentUserId())) {
                            this.isAtMeMsg = true;
                            return;
                        }
                    }
                }
            } catch (JSONException e) {
                e.printStackTrace();
            }
        } else {
            this.inputAtList = null;
        }
        this.isAtMeMsg = false;
    }

    public int getCustomChatBgId() {
        UserInfo user = getUser();
        if (user == null) {
            return 0;
        }
        return user.getCustomChatBg();
    }

    public int getCustomChatBgTextColor() {
        UserInfo user = getUser();
        if (user == null) {
            return -1;
        }
        return user.getCustomChatBgTextColor();
    }

    public boolean isChatBgTextColorValid() {
        UserInfo user = getUser();
        if (user == null) {
            return false;
        }
        return user.isChatBgTextColorValid();
    }

    public String getCustomChatBgNormalName() {
        int customChatBgId = getCustomChatBgId();
        if (customChatBgId <= 0) {
            return "";
        }
        boolean zNeedRTL = ConfigManager.getInstance().needRTL();
        String str = CHAT_CUSTOM_BACKGROUND_LEFT_NORMAL;
        if (zNeedRTL ? !isSelfMsg() : isSelfMsg()) {
            str = CHAT_CUSTOM_BACKGROUND_RIGHT_NORMAL;
        }
        return str + customChatBgId;
    }

    public String getCustomChatBgPressedName() {
        int customChatBgId = getCustomChatBgId();
        if (customChatBgId <= 0) {
            return "";
        }
        boolean zNeedRTL = ConfigManager.getInstance().needRTL();
        String str = CHAT_CUSTOM_BACKGROUND_LEFT_PRESSED;
        if (zNeedRTL ? !isSelfMsg() : isSelfMsg()) {
            str = CHAT_CUSTOM_BACKGROUND_RIGHT_PRESSED;
        }
        return str + customChatBgId;
    }

    public String getLang() {
        String str = this.originalLang;
        return (StringUtils.isEmpty(str) && StringUtils.isNotEmpty(getUser().lang)) ? getUser().lang : str;
    }

    public int getSrcServerId() {
        UserInfo user = getUser();
        if (user != null) {
            return user.crossFightSrcServerId;
        }
        return -1;
    }

    public int getServerId() {
        UserInfo user = getUser();
        if (user != null) {
            return user.serverId;
        }
        return -1;
    }

    public String getASN() {
        UserInfo user = getUser();
        if (user != null) {
            return user.asn;
        }
        return "";
    }

    public String getAllianceId() {
        UserInfo user = getUser();
        if (user != null) {
            return user.allianceId;
        }
        return "";
    }

    public String getVip() {
        UserInfo user = getUser();
        if (user != null) {
            return user.getVipInfo();
        }
        return "";
    }

    public int getVipLevel() {
        UserInfo user = getUser();
        if (user != null) {
            return user.getVipLevel();
        }
        return 0;
    }

    public int getSVipLevel() {
        UserInfo user = getUser();
        if (user != null) {
            return user.getSVipLevel();
        }
        return 0;
    }

    public String getHeadPic() {
        UserInfo user = getUser();
        if (user != null) {
            return user.headPic;
        }
        return "";
    }

    public int getGmod() {
        UserInfo user = getUser();
        if (user != null) {
            return user.mGmod;
        }
        return -1;
    }

    public String getFramePicName() {
        UserInfo user = getUser();
        if (user != null) {
            return user.framePicName;
        }
        return "";
    }

    public int getFrameCount() {
        UserInfo user = getUser();
        if (user != null) {
            return user.frameCount;
        }
        return 0;
    }

    public String getOfficerName() {
        UserInfo user = getUser();
        if (user != null) {
            return user.getOfficerName();
        }
        return "";
    }

    public String getBannerIcon() {
        if (SwitchManager.isDisable(Constant.CHAT_SHOW_COUNTRY_FLAG)) {
            return "";
        }
        String flagCountry = getFlagCountry();
        if (TextUtils.isEmpty(flagCountry)) {
            return "";
        }
        return "fl_" + flagCountry;
    }

    private String getFlagCountry() {
        UserInfo user = getUser();
        if (user == null || user.showBanner != 1 || TextUtils.isEmpty(user.flagCountry)) {
            return null;
        }
        String lowerCase = user.flagCountry.toLowerCase();
        if (!isTWReg()) {
            return ("hk".equals(lowerCase) || "tw".equals(lowerCase) || "mo".equals(lowerCase)) ? "cn" : lowerCase;
        }
        if (isTWUser(user)) {
            return "cok";
        }
        return ("hk".equals(lowerCase) || "mo".equals(lowerCase)) ? "cn" : lowerCase;
    }

    private boolean isTWReg() {
        return isTWUser(UserManager.getInstance().getCurrentUser());
    }

    private boolean isTWUser(UserInfo userInfo) {
        if (userInfo == null || TextUtils.isEmpty(userInfo.flagCountry)) {
            return false;
        }
        return "tw".equals(userInfo.flagCountry.toLowerCase());
    }

    public void initOfficer() {
        UserInfo user = getUser();
        if (user != null) {
            user.setOfficerProperty();
        }
    }

    public boolean isPositiveOfficer() {
        UserInfo user = getUser();
        if (user != null) {
            return user.isPositiveOfficer;
        }
        return true;
    }

    public int getHeadPicVer() {
        UserInfo user = getUser();
        if (user != null) {
            return user.headPicVer;
        }
        return -1;
    }

    public void initUserForReceivedMsg(String str, String str2) {
        if (this.lastUpdateTime > TimeManager.getInstance().getCurrentTime()) {
            LogUtil.printVariables(5, LogUtil.TAG_MSG, "invalid lastUpdateTime msg:\n" + LogUtil.typeToString(this));
        }
        String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(str);
        if (this.channelType == 2 && StringUtils.isNotEmpty(actualUidFromChannelId) && !actualUidFromChannelId.equals(this.uid) && !isSelfMsg()) {
            UserManager.checkUser(actualUidFromChannelId, str2, this.lastUpdateTime);
        } else {
            UserManager.checkUser(this.uid, "", this.lastUpdateTime);
        }
    }

    public void initUserForSendedMsg() {
        UserManager.getInstance().getCurrentUser();
    }

    public MsgItem(Cursor cursor) {
        this.uid = "";
        this.channelType = -1;
        this.createTime = 0;
        this.post = -1;
        this.msg = "";
        this.originalMsg = "";
        this.translateMsg = "";
        this.originalLang = "";
        this.translatedLang = "";
        this.sendState = -1;
        this.readStateBefore = -1;
        this.attachmentId = "";
        this.media = "";
        this.inputAtList = null;
        this.atUids = "";
        this.readStatus = 0;
        this.isAtMeMsg = false;
        this.currentText = "";
        this.isSendDataShowed = false;
        this.lastUpdateTime = 0;
        this.sendLocalTime = 0;
        this.isTranslateByGoogle = false;
        this.isFirstNewMsg = false;
        this.firstNewMsgState = 0;
        this.chatChannel = null;
        this.isTranslatedByForce = false;
        this.hasTranslatedByForce = false;
        this.isOriginalLangByForce = false;
        this.isAudioDownloading = false;
        this.isTranslating = false;
        this.canNotShowTranslateMenuState = -1;
        this.canNotShowTranslateQuickActionState = -1;
        this.replaceEmojArray = null;
        this.replaceTranslateMsg = "";
        this.isFirstBottleMsg = false;
        this.attachmentParsed = false;
        this.attachmentParseLang = "";
        this.icon = "";
        this.title = "";
        this.description = "";
        this.descriptionColorFragmentList = null;
        this.mediaType = -1;
        this.mediaTime = 0;
        this.sourceName = "";
        this.sourceLogo = "";
        this.actionArgs = "";
        this.sendErrorCode = "";
        this.sendErrorBanTime = 0L;
        this.expressionName = "";
        this.localUuid = "";
        this.localFilePath = "";
        this.mediaMd5 = "";
        this.mediaUrl = "";
        this.isClicked = false;
        this.messageState = 1;
        this.isTrackAble = false;
        try {
            this._id = cursor.getInt(cursor.getColumnIndex(TransferTable.COLUMN_ID));
            this.tableVer = cursor.getInt(cursor.getColumnIndex(DBDefinition.COLUMN_TABLE_VER));
            this.sequenceId = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_SEQUENCE_ID));
            this.uid = cursor.getString(cursor.getColumnIndex("UserID"));
            this.mailId = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_MAIL_ID));
            this.createTime = cursor.getInt(cursor.getColumnIndex("CreateTime"));
            this.sendLocalTime = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_LOCAL_SEND_TIME));
            this.post = cursor.getInt(cursor.getColumnIndex("Type"));
            this.channelType = cursor.getInt(cursor.getColumnIndex("ChannelType"));
            this.msg = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_MSG));
            this.originalMsg = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_ORIGINAL_MSG));
            this.translateMsg = cursor.getString(cursor.getColumnIndex("Translation"));
            this.originalLang = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_ORIGINAL_LANGUAGE));
            this.translatedLang = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_TRANSLATED_LANGUAGE));
            int i = cursor.getInt(cursor.getColumnIndex("Status"));
            this.sendState = i;
            if (i < 0) {
                if (isRedPackageMessage()) {
                    this.sendState = 1;
                } else if (isAudioMessage()) {
                    this.sendState = 0;
                }
            }
            this.attachmentId = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_ATTACHMENT_ID));
            this.media = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_MEDIA));
            this.isSelfMsg = this.uid.equals(UserManager.getInstance().getCurrentUserId());
            this.atUids = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_AT_UIDS));
            this.readStatus = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_AT_READ_STATUS));
            this.localUuid = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_LOCAL_UUID));
            this.localFilePath = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_LOCAL_FILE_PATH));
            this.mediaMd5 = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_MEDIA_MD5));
            this.mediaUrl = cursor.getString(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_MEDIA_URL));
            this.mediaDuration = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_MEDIA_DURATION));
            this.isClicked = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_IS_CLICKED)) == 1;
            int i2 = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHAT_COLUMN_MESSAGE_STATE));
            this.messageState = i2;
            if (i2 < 0) {
                this.messageState = 1;
            }
            parseInputAtList();
            if (this.isSelfMsg) {
                this.readStatus = 1;
            }
            UserManager.getInstance().getUser(this.uid);
            this.isNewMsg = false;
            if (hasTranslated()) {
                this.hasTranslated = true;
            } else {
                this.hasTranslated = false;
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public ContentValues getContentValues() {
        ContentValues contentValues = new ContentValues();
        contentValues.put(DBDefinition.COLUMN_TABLE_VER, (Integer) 26);
        contentValues.put(DBDefinition.CHAT_COLUMN_SEQUENCE_ID, Integer.valueOf(this.sequenceId));
        contentValues.put("UserID", this.uid);
        contentValues.put(DBDefinition.CHAT_COLUMN_MAIL_ID, this.mailId);
        contentValues.put("CreateTime", Integer.valueOf(this.createTime));
        contentValues.put(DBDefinition.CHAT_COLUMN_LOCAL_SEND_TIME, Integer.valueOf(this.sendLocalTime));
        contentValues.put("Type", Integer.valueOf(this.post));
        contentValues.put("ChannelType", Integer.valueOf(this.channelType));
        contentValues.put(DBDefinition.CHAT_COLUMN_MSG, this.msg);
        contentValues.put(DBDefinition.CHAT_COLUMN_ORIGINAL_MSG, this.originalMsg);
        contentValues.put("Translation", this.translateMsg);
        contentValues.put(DBDefinition.CHAT_COLUMN_ORIGINAL_LANGUAGE, this.originalLang);
        contentValues.put(DBDefinition.CHAT_COLUMN_TRANSLATED_LANGUAGE, this.translatedLang);
        if (isRedPackageMessage() && this.sendState < 0) {
            this.sendState = 1;
        }
        contentValues.put("Status", Integer.valueOf(this.sendState));
        contentValues.put(DBDefinition.CHAT_COLUMN_ATTACHMENT_ID, this.attachmentId);
        contentValues.put(DBDefinition.CHAT_COLUMN_MEDIA, this.media);
        contentValues.put(DBDefinition.CHAT_COLUMN_AT_UIDS, this.atUids);
        contentValues.put(DBDefinition.CHAT_COLUMN_AT_READ_STATUS, Integer.valueOf(this.readStatus));
        contentValues.put(DBDefinition.CHAT_COLUMN_LOCAL_UUID, this.localUuid);
        contentValues.put(DBDefinition.CHAT_COLUMN_LOCAL_FILE_PATH, this.localFilePath);
        contentValues.put(DBDefinition.CHAT_COLUMN_MEDIA_MD5, this.mediaMd5);
        contentValues.put(DBDefinition.CHAT_COLUMN_MEDIA_URL, this.mediaUrl);
        contentValues.put(DBDefinition.CHAT_COLUMN_MEDIA_DURATION, Integer.valueOf(this.mediaDuration));
        contentValues.put(DBDefinition.CHAT_COLUMN_IS_CLICKED, Integer.valueOf(this.isClicked ? 1 : 0));
        contentValues.put(DBDefinition.CHAT_COLUMN_MESSAGE_STATE, Integer.valueOf(this.messageState));
        return contentValues;
    }

    public MsgItem(String str, boolean z, boolean z2, int i, int i2, String str2, int i3) {
        this.channelType = -1;
        this.createTime = 0;
        this.post = -1;
        this.msg = "";
        this.originalMsg = "";
        this.translateMsg = "";
        this.originalLang = "";
        this.translatedLang = "";
        this.sendState = -1;
        this.readStateBefore = -1;
        this.attachmentId = "";
        this.media = "";
        this.inputAtList = null;
        this.atUids = "";
        this.readStatus = 0;
        this.isAtMeMsg = false;
        this.currentText = "";
        this.isSendDataShowed = false;
        this.lastUpdateTime = 0;
        this.sendLocalTime = 0;
        this.isTranslateByGoogle = false;
        this.isFirstNewMsg = false;
        this.firstNewMsgState = 0;
        this.chatChannel = null;
        this.isTranslatedByForce = false;
        this.hasTranslatedByForce = false;
        this.isOriginalLangByForce = false;
        this.isAudioDownloading = false;
        this.isTranslating = false;
        this.canNotShowTranslateMenuState = -1;
        this.canNotShowTranslateQuickActionState = -1;
        this.replaceEmojArray = null;
        this.replaceTranslateMsg = "";
        this.isFirstBottleMsg = false;
        this.attachmentParsed = false;
        this.attachmentParseLang = "";
        this.icon = "";
        this.title = "";
        this.description = "";
        this.descriptionColorFragmentList = null;
        this.mediaType = -1;
        this.mediaTime = 0;
        this.sourceName = "";
        this.sourceLogo = "";
        this.actionArgs = "";
        this.sendErrorCode = "";
        this.sendErrorBanTime = 0L;
        this.expressionName = "";
        this.localUuid = "";
        this.localFilePath = "";
        this.mediaMd5 = "";
        this.mediaUrl = "";
        this.isClicked = false;
        this.messageState = 1;
        this.isTrackAble = false;
        this.uid = str;
        this.isNewMsg = z;
        this.isSelfMsg = z2 && i2 != 100;
        this.channelType = i;
        this.post = i2;
        this.msg = str2;
        this.originalMsg = str2;
        if (hasTranslated()) {
            this.hasTranslated = true;
        } else {
            this.hasTranslated = false;
        }
        this.sendLocalTime = i3;
    }

    public MsgItem(int i, boolean z, boolean z2, int i2, int i3, String str, String str2, String str3, String str4, int i4) {
        this.uid = "";
        this.channelType = -1;
        boolean z3 = false;
        this.createTime = 0;
        this.post = -1;
        this.msg = "";
        this.originalMsg = "";
        this.translateMsg = "";
        this.originalLang = "";
        this.translatedLang = "";
        this.sendState = -1;
        this.readStateBefore = -1;
        this.attachmentId = "";
        this.media = "";
        this.inputAtList = null;
        this.atUids = "";
        this.readStatus = 0;
        this.isAtMeMsg = false;
        this.currentText = "";
        this.isSendDataShowed = false;
        this.lastUpdateTime = 0;
        this.sendLocalTime = 0;
        this.isTranslateByGoogle = false;
        this.isFirstNewMsg = false;
        this.firstNewMsgState = 0;
        this.chatChannel = null;
        this.isTranslatedByForce = false;
        this.hasTranslatedByForce = false;
        this.isOriginalLangByForce = false;
        this.isAudioDownloading = false;
        this.isTranslating = false;
        this.canNotShowTranslateMenuState = -1;
        this.canNotShowTranslateQuickActionState = -1;
        this.replaceEmojArray = null;
        this.replaceTranslateMsg = "";
        this.isFirstBottleMsg = false;
        this.attachmentParsed = false;
        this.attachmentParseLang = "";
        this.icon = "";
        this.title = "";
        this.description = "";
        this.descriptionColorFragmentList = null;
        this.mediaType = -1;
        this.mediaTime = 0;
        this.sourceName = "";
        this.sourceLogo = "";
        this.actionArgs = "";
        this.sendErrorCode = "";
        this.sendErrorBanTime = 0L;
        this.expressionName = "";
        this.localUuid = "";
        this.localFilePath = "";
        this.mediaMd5 = "";
        this.mediaUrl = "";
        this.isClicked = false;
        this.messageState = 1;
        this.isTrackAble = false;
        this.sequenceId = i;
        this.isNewMsg = z;
        if (z2 && i3 != 100) {
            z3 = true;
        }
        this.isSelfMsg = z3;
        this.channelType = i2;
        this.msg = str2;
        this.uid = str;
        this.post = i3;
        this.originalMsg = str2;
        this.translateMsg = str3;
        this.originalLang = str4;
        this.sendLocalTime = i4;
        setExternalInfo();
    }

    public static MsgItem createMsgItem(RoomPushData roomPushData, boolean z, String str) {
        MsgItem msgItem = new MsgItem();
        msgItem.channelType = WebSocketManager.group2channelType(roomPushData.group, roomPushData.roomId);
        msgItem.isNewMsg = true;
        msgItem.sequenceId = -1;
        msgItem.uid = roomPushData.sender;
        if (str != null) {
            msgItem.msg = str;
        } else {
            msgItem.msg = roomPushData.msg;
        }
        msgItem.isSelfMsg = msgItem.isSelfMsg();
        msgItem.sendLocalTime = RoomUtils.getSecond(roomPushData.sendTime);
        msgItem.createTime = RoomUtils.getSecond(roomPushData.serverTime);
        msgItem.originalLang = roomPushData.originalLang;
        if (z) {
            msgItem.post = 100;
        } else if (roomPushData.extra != null) {
            msgItem.post = roomPushData.extra.post;
            msgItem.media = roomPushData.extra.media;
            msgItem.originalLang = roomPushData.extra.userLang;
        }
        if (CrossServiceChatHelper.isCrossServiceGroup(msgItem.channelType) && roomPushData.extra != null) {
            msgItem.attachmentId = new Gson().toJson(roomPushData.extra);
        }
        msgItem.mailId = "";
        if (!TextUtils.isEmpty(roomPushData.seqId)) {
            try {
                msgItem.sequenceId = Integer.parseInt(roomPushData.seqId);
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
        }
        msgItem.lastUpdateTime = RoomUtils.getSecond(roomPushData.senderInfo.lastUpdateTime);
        if (!msgItem.isRedPackageMessage() && (msgItem.isSelfMsg() || !msgItem.isAudioMessage())) {
            msgItem.sendState = 2;
        }
        if (!z && roomPushData.spamCheckResult != null) {
            msgItem.originalMsg = roomPushData.spamCheckResult.getOriginalMessage();
        } else {
            msgItem.originalMsg = msgItem.msg;
        }
        return msgItem;
    }

    public static MsgItem createMsgItem(RoomResponseCommand roomResponseCommand, String str, boolean z) {
        MsgItem msgItem = new MsgItem();
        if (roomResponseCommand != null && roomResponseCommand.roomInfo != null && CrossServiceChatHelper.isCrossServiceGroup(roomResponseCommand.roomInfo.id)) {
            msgItem.channelType = 11;
        } else {
            msgItem.channelType = 3;
        }
        msgItem.isNewMsg = true;
        msgItem.sequenceId = -1;
        msgItem.uid = roomResponseCommand.uid;
        msgItem.msg = str;
        msgItem.originalMsg = str;
        msgItem.isSelfMsg = msgItem.isSelfMsg();
        msgItem.sendLocalTime = RoomUtils.getSecond(roomResponseCommand.sendTime);
        msgItem.createTime = RoomUtils.getSecond(roomResponseCommand.serverTime);
        if (z) {
            msgItem.post = 100;
        } else {
            msgItem.post = 0;
        }
        msgItem.mailId = "";
        if (!msgItem.isRedPackageMessage() && (msgItem.isSelfMsg() || !msgItem.isAudioMessage())) {
            msgItem.sendState = 2;
        }
        return msgItem;
    }

    public static MsgItem createVoiceItem(int i, String str, String str2, String str3, String str4, int i2) {
        MsgItem msgItem = new MsgItem();
        msgItem.uid = str;
        msgItem.isNewMsg = true;
        msgItem.isSelfMsg = true;
        msgItem.channelType = i;
        msgItem.post = 501;
        msgItem.msg = str2;
        msgItem.hasTranslated = false;
        int currentTime = TimeManager.getInstance().getCurrentTime();
        msgItem.sendLocalTime = currentTime;
        msgItem.createTime = currentTime;
        msgItem.sendState = 0;
        msgItem.localUuid = UUID.randomUUID().toString();
        msgItem.localFilePath = str3;
        msgItem.mediaMd5 = str4;
        msgItem.mediaDuration = i2;
        msgItem.initUserForSendedMsg();
        return msgItem;
    }

    public void setExternalInfo() {
        if (hasTranslated()) {
            this.hasTranslated = true;
        } else {
            this.hasTranslated = false;
        }
        if (isSystemHornMsg()) {
            this.headPic = "guide_player_icon";
        }
    }

    public boolean isSelfMsg() {
        boolean z = StringUtils.isNotEmpty(this.uid) && StringUtils.isNotEmpty(UserManager.getInstance().getCurrentUserId()) && this.uid.equals(UserManager.getInstance().getCurrentUserId()) && this.post != 100;
        this.isSelfMsg = z;
        return z;
    }

    public boolean isInAlliance() {
        return StringUtils.isNotEmpty(getAllianceId());
    }

    public boolean isSystemHornMsg() {
        return (isHornMessage() || isStealFailedMessage()) && (this.uid.equals("3000001") || this.uid.equals(LanguageKeys.NPC_NAME));
    }

    public boolean isTranlateDisable() {
        boolean zIsContainsLang;
        if (StringUtils.isNotEmpty(this.originalLang) && StringUtils.isNotEmpty(TranslateManager.getInstance().disableLang)) {
            if (this.originalLang.contains(",")) {
                String[] strArrSplit = this.originalLang.split(",");
                int i = 0;
                while (true) {
                    if (i >= strArrSplit.length) {
                        zIsContainsLang = false;
                        break;
                    }
                    if (!strArrSplit[i].equals("") && isContainsLang(TranslateManager.getInstance().disableLang, strArrSplit[i])) {
                        zIsContainsLang = true;
                        break;
                    }
                    i++;
                }
            } else {
                zIsContainsLang = isContainsLang(TranslateManager.getInstance().disableLang, this.originalLang);
            }
            if (zIsContainsLang) {
                return true;
            }
        }
        return false;
    }

    private boolean isContainsLang(String str, String str2) {
        if (StringUtils.isNotEmpty(str) && StringUtils.isNotEmpty(this.originalLang)) {
            if (str.contains(str2)) {
                return true;
            }
            if (str.contains("zh-CN") || str.contains(ChannelCodes.CHINESE_SIMPLIFIED) || str.contains("zh-Hans")) {
                TranslateManager.getInstance();
                if (TranslateManager.isZh_CN(str2)) {
                    return true;
                }
            }
            if (str.contains("zh-TW") || str.contains(ChannelCodes.CHINESE_TRADITIONAL) || str.contains("zh-Hant")) {
                TranslateManager.getInstance();
                if (TranslateManager.isZh_TW(str2)) {
                    return true;
                }
            }
        }
        return false;
    }

    public boolean isCustomHeadImage() {
        try {
            if (!MaskWordManager.isSupportCustomHead(getUser()) || getUser().getHeadPicVer() <= 0 || getUser().getHeadPicVer() >= 1000000) {
                return false;
            }
            return !getUser().getCustomHeadPic().equals("");
        } catch (Exception e) {
            LogUtil.printException(e);
            return false;
        }
    }

    public boolean isTipMsg() {
        return this.post == 100 || isMidSystemTip();
    }

    public boolean isModMsg() {
        return this.post == 200;
    }

    public boolean isDriftingBottleMsg() {
        int i = this.post;
        return i == 300 || i == 301;
    }

    public boolean isMemberAttributeMsg() {
        return this.post == 106;
    }

    public String getAllianceLabel() {
        if (isInAlliance() && StringUtils.isNotEmpty(getASN())) {
            return "(" + getASN() + ") ";
        }
        return "";
    }

    public String getVipLabel() {
        return getVip() + " ";
    }

    public boolean isBattleReport() {
        return this.post == 4;
    }

    public boolean isDetectReport() {
        return this.post == 5;
    }

    public boolean isAllianceMessage() {
        return this.post == 2;
    }

    public boolean isCountrySystemMessage() {
        return this.post == 1;
    }

    public boolean isAllianceInviteMessage() {
        return this.post == 3;
    }

    public boolean isHornMessage() {
        return this.post == 6;
    }

    public boolean isEquipMessage() {
        return this.post == 7;
    }

    public boolean isAllianceJoinMessage() {
        return this.post == 8;
    }

    public boolean isRallyMessage() {
        return this.post == 9;
    }

    public boolean isLotteryMessage() {
        return this.post == 10;
    }

    public boolean isCordinateShareMessage() {
        return this.post == 13;
    }

    public boolean isAllianceTreasureMessage() {
        return this.post == 14;
    }

    public boolean isAllianceHelpMessage() {
        return this.post == 16;
    }

    public boolean isAllianceOfficerMessage() {
        return this.post == 17;
    }

    public boolean isAllianceSkillMessage() {
        return this.post == 18;
    }

    public boolean isStealFailedMessage() {
        return this.post == 19;
    }

    public boolean isMonsterFirstKillMessage() {
        return this.post == 21;
    }

    public boolean isNewBattleReport() {
        return this.post == 22;
    }

    public boolean isVipLotteryShare() {
        return this.post == 23;
    }

    public boolean isMidSystemTip() {
        return this.post == 24;
    }

    public boolean isNpcMessage() {
        return isStealFailedMessage() || isMonsterFirstKillMessage() || this.uid.equals("3000001") || this.uid.equals(LanguageKeys.NPC_NAME) || isKingTip() || isCannonTip() || isNpcTip() || isActivityTip() || isRankingListTip();
    }

    public boolean isKingTip() {
        return this.post == 25;
    }

    public boolean isCannonTip() {
        return this.post == 26;
    }

    public boolean isNpcTip() {
        return this.post == 27;
    }

    public boolean isActivityTip() {
        return this.post == 29;
    }

    public boolean isDragonShareMsg() {
        return this.post == 30;
    }

    public boolean isNewRallyMsg() {
        return this.post == 31;
    }

    public boolean isCommonSharedMsg() {
        return this.post == 32;
    }

    public boolean isGoldenBoxMsg() {
        return this.post == 33;
    }

    public boolean isGoldCoinFountain() {
        return isGoldCoinFountain(this.post);
    }

    public static boolean isSupportGoldCoin() {
        return SwitchUtils.goldFountain;
    }

    public boolean isCommonSys() {
        return isCommonSys(this.post);
    }

    public boolean isCommonMsg() {
        return isCommonMsg(this.post);
    }

    public boolean isCommonSysMsg() {
        return isCommonSysMsg(this.post);
    }

    public static boolean isSupportCommonMsg() {
        return SwitchManager.isEnable(Constant.CHAT_COMMON_MESSAGE);
    }

    public boolean isSingleChatCommon() {
        return isSingleChatCommon(this.post);
    }

    public static boolean isSupportSingleChatCommon() {
        return ECGUtils.envelopeMessageEnable();
    }

    public boolean isRankingListTip() {
        return this.post == 28;
    }

    public boolean isNeedParseDialog() {
        return isCountrySystemMessage() || isAllianceMessage() || isAllianceInviteMessage() || isBattleReport() || isDetectReport() || isRallyMessage() || isStealFailedMessage() || isMonsterFirstKillMessage() || isNewBattleReport() || isVipLotteryShare() || isMidSystemTip() || isKingTip() || isCannonTip() || isNpcTip() || isRankingListTip() || isActivityTip() || isNearbyLikeMsg() || isDragonShareMsg() || isNewRallyMsg() || isCommonSharedMsg() || isGoldenBoxMsg() || (isSupportGoldCoin() && isGoldCoinFountain()) || ((isSupportSingleChatCommon() && isSingleChatCommon()) || (isSupportCommon() && isCommonSys()));
    }

    public boolean isOldDialogMessage() {
        return isBattleReport() || isDetectReport() || isHornMessage() || isEquipMessage() || isAllianceJoinMessage() || isRallyMessage() || isLotteryMessage() || isAllianceTaskMessage() || isRedPackageMessage() || isCordinateShareMessage() || isAllianceTreasureMessage() || isAudioMessage() || isAllianceHelpMessage() || isAllianceOfficerMessage() || isAllianceSkillMessage() || isShotMessage();
    }

    public boolean isShotMessage() {
        return this.post == 20;
    }

    public boolean isAudioMessage() {
        int i = this.post;
        return i == 15 || i == 201 || i == 301;
    }

    public boolean isVoiceMessage() {
        return this.post == 501;
    }

    public static boolean isSupportVoiceMessage() {
        return SwitchManager.isEnable(Constant.CHAT_VOICE_MESSAGE_SUPPORT);
    }

    public boolean isGameShareMessage() {
        int i = this.post;
        return i == 41 || i == 43;
    }

    public static boolean isSupportGameShare() {
        return SwitchManager.isEnable(Constant.CHAT_BUILD_UP_MESSAGE);
    }

    public boolean isGameShareWaitMessage() {
        return this.post == 43;
    }

    public boolean isLordShowdownMessage() {
        return isLordShowndownMessage(this.post);
    }

    public boolean isAllianceMemberChangedMsg() {
        return isAllianceJoinMessage() || isAllianceMessage();
    }

    public boolean isSystemMessage() {
        return (this.post <= 0 || isTipMsg() || isModMsg() || isAudioMessage() || isDriftingBottleMsg() || isNearbyLikeMsg() || isNewEmojMsg() || isCommonMsg() || isAllianceAll() || isVoiceMessage() || isGameShareMessage() || isLordShowdownMessage()) ? false : true;
    }

    public boolean isNewAllianceSystem() {
        int i = this.post;
        return i > 0 && ChatDBManager.isAllianceSystem(i, this.channelType);
    }

    public boolean isNewCountrySystem() {
        int i = this.post;
        return i > 0 && ChatDBManager.isCountrySystem(i, this.channelType);
    }

    public boolean isAllianceTaskMessage() {
        return this.post == 11;
    }

    public boolean isRedPackageMessage() {
        return this.post == 12;
    }

    private Date getSendUtcDate() {
        int i = this.createTime;
        if (i <= 0) {
            i = this.sendLocalTime;
        }
        return new Date(((long) i) * 1000);
    }

    public String getSendTime() {
        return new SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.getDefault()).format(getSendUtcDate());
    }

    public String getSendTimeYMD() {
        return new SimpleDateFormat("yyyy-MM-dd", Locale.getDefault()).format(getSendUtcDate());
    }

    public String getSendTimeHM() {
        return new SimpleDateFormat("HH:mm", Locale.getDefault()).format(getSendUtcDate());
    }

    public String getSendTimeToShow() {
        if (TimeManager.getInstance().isToday(this.createTime)) {
            return getSendTimeHM();
        }
        return getSendTime();
    }

    public boolean hasTranslation() {
        return StringUtils.isNotEmpty(this.translateMsg) && !this.translateMsg.startsWith("{\"code\":{");
    }

    public boolean needTranslatePreProcess() {
        List<String> list;
        return StringUtils.isNotEmpty(this.replaceTranslateMsg) && (list = this.replaceEmojArray) != null && list.size() > 0;
    }

    public String getProcessedMsg() {
        return this.replaceTranslateMsg;
    }

    public void postProcessTranslateMsg() {
        if (!StringUtils.isNotEmpty(this.translateMsg) || this.replaceEmojArray == null) {
            return;
        }
        for (int i = 0; i < this.replaceEmojArray.size(); i++) {
            String strReplace = this.translateMsg.replace("| " + i + " |", this.replaceEmojArray.get(i));
            this.translateMsg = strReplace;
            String strReplace2 = strReplace.replace(AESEncryptionHelper.SEPARATOR + i + AESEncryptionHelper.SEPARATOR, this.replaceEmojArray.get(i));
            this.translateMsg = strReplace2;
            this.translateMsg = strReplace2.replace(i + " | |", this.replaceEmojArray.get(i));
        }
    }

    public boolean canShowTranslateMsg() {
        return StringUtils.isNotEmpty(this.msg) && !StringUtils.isNumeric(this.msg) && isTranslateMsgValid() && !((isTranlateDisable() && !this.isTranslatedByForce) || isOriginalSameAsTargetLang() || this.isOriginalLangByForce);
    }

    public boolean isOriginalLangInValid() {
        return isOriginalSameAsTargetLang() && StringUtils.isEmpty(this.translateMsg);
    }

    public boolean isOriginalSameAsTargetLang() {
        if (SwitchManager.isEnable(Constant.CHAT_TRANSLATE_OP) || !StringUtils.isNotEmpty(this.originalLang) || !StringUtils.isNotEmpty(ConfigManager.getInstance().gameLang)) {
            return false;
        }
        if (!ConfigManager.getInstance().gameLang.equals(this.originalLang)) {
            TranslateManager.getInstance();
            if (!TranslateManager.isSameZhLang(this.originalLang, ConfigManager.getInstance().gameLang)) {
                return false;
            }
        }
        return true;
    }

    public boolean isTranslateMsgValid() {
        return (StringUtils.isEmpty(this.translateMsg) || this.translateMsg.startsWith("{\"code\":{") || StringUtils.isEmpty(this.translatedLang) || !TranslateManager.isLangSameAsTargetLang(this.translatedLang)) ? false : true;
    }

    public boolean isNearbyLikeMsg() {
        return this.post == 302;
    }

    public boolean isNewEmojMsg() {
        return this.post == 303;
    }

    public boolean isVersionInvalid() {
        if (isSingleChatCommon()) {
            return !isSupportSingleChatCommon();
        }
        if (isGoldCoinFountain()) {
            return !isSupportGoldCoin();
        }
        if (isCommonSys()) {
            return !isSupportCommon();
        }
        if (isCommonMsg() || isCommonSysMsg()) {
            return !isSupportCommonMsg();
        }
        if (isVoiceMessage()) {
            return !isSupportVoiceMessage();
        }
        if (isAllianceAll()) {
            return false;
        }
        if (isGameShareMessage()) {
            return !isSupportGameShare();
        }
        if (isLordShowdownMessage()) {
            return !isSupportLordShowndown();
        }
        return (this.post <= 43 || isTipMsg() || isModMsg() || isNearbyLikeMsg() || isNewEmojMsg() || isDriftingBottleMsg() || this.post == 23 || isMemberAttributeMsg()) ? false : true;
    }

    public boolean isAllianceAll() {
        return this.post == 999999;
    }

    public ChatChannel getChatChannel() {
        int i = this.channelType;
        if (i == 0) {
            return ChannelManager.getInstance().getCountryChannel();
        }
        if (i == 1) {
            return ChannelManager.getInstance().getAllianceChannel();
        }
        if (i == 7) {
            return ChannelManager.getInstance().getBattleFieldChannel();
        }
        if (i == 1001) {
            return ChannelManager.getInstance().getSectForceChannel();
        }
        if (i == 1000) {
            return ChannelManager.getInstance().getSaCampChannel();
        }
        if (i == 1002) {
            return ChannelManager.getInstance().getBattleChannel();
        }
        if (i == 1003) {
            return ChannelManager.getInstance().getBattleCampChannel();
        }
        return null;
    }

    public void handleRedPackageFinishState() {
        if (isRedPackageMessage() && this.messageState == 1 && isRedPackageFinish()) {
            this.messageState = 3;
            if (SwitchManager.isEnable(Constant.CHAT_UNREAD_RED_ENVELOPE)) {
                ChannelManager.getInstance().removeRedPackage(this.attachmentId);
            }
            ChatChannel chatChannel = getChatChannel();
            if (chatChannel != null) {
                if (SwitchManager.isEnable(Constant.CHAT_MESSAGE_UPDATE_DISABLE_OPT)) {
                    DBManager.getInstance().updateMessage(this, chatChannel.getChatTable());
                } else {
                    updateMessageAync(this, chatChannel);
                }
            }
        }
    }

    public boolean isRedPackageFinish() {
        int redPackageExpireTime;
        if (!isRedPackageMessage()) {
            return false;
        }
        int currentTime = TimeManager.getInstance().getCurrentTime();
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_RED_ENVELOPE)) {
            redPackageExpireTime = ECGNativeJniWrapper.getRedPackageExpireTime(this.attachmentId) * 60;
        } else {
            redPackageExpireTime = ChatServiceController.red_package_during_time * 3600;
        }
        return this.createTime + redPackageExpireTime < currentTime;
    }

    public boolean isKingMsg() {
        return StringUtils.isNotEmpty(this.uid) && StringUtils.isNotEmpty(ChatServiceController.kingUid) && ChatServiceController.kingUid.equals(this.uid);
    }

    public boolean isBattleMsg() {
        return ChatServiceController.getInstance().isInKingdomBattleField() && ChatServiceController.getCurrentChannelType() == 7 && getUser() != null && getUser().crossFightSrcServerId > 0;
    }

    public boolean isBattleOfficialMsg() {
        return ChatServiceController.isBattleChatEnable() && !getUser().isBattleCampCivilian();
    }

    public int getMsgItemType(Context context) {
        int i;
        if (!ChatUIManager.enableChatUI() && ((i = this.firstNewMsgState) == 1 || i == 2)) {
            return 5;
        }
        if (isNewEmojMsg()) {
            return 2;
        }
        if (isMemberAttributeMsg()) {
            return 8;
        }
        String predefinedEmoj = StickManager.getPredefinedEmoj(this.msg);
        if (predefinedEmoj != null) {
            return getPicType(context, predefinedEmoj);
        }
        if (isRedPackageMessage()) {
            return 3;
        }
        if (isAudioMessage() || isVoiceMessage()) {
            return 6;
        }
        if (isNewBattleReport()) {
            return 7;
        }
        return getMessageType();
    }

    public int getMessageType() {
        return isTipMsg() ? 4 : 0;
    }

    public int getPicType(Context context, String str) {
        int id;
        if (str == null || (id = ResUtil.getId(context, "drawable", str)) == 0) {
            return -1;
        }
        return context.getString(id).endsWith(".gif") ? 1 : 2;
    }

    public boolean isSVIPMsg() {
        if (getUser() != null) {
            return getUser().isSVIP();
        }
        return false;
    }

    public boolean isVIPMsg() {
        if (getUser() != null) {
            return getUser().isVIP();
        }
        return false;
    }

    public boolean isNotInRestrictList() {
        return !(isSystemMessage() || UserManager.getInstance().isInRestrictList(this.uid, 2)) || ((isHornMessage() || isStealFailedMessage()) && !UserManager.getInstance().isInRestrictList(this.uid, 6));
    }

    public boolean isInRestrictList() {
        return (!isSystemMessage() && UserManager.getInstance().isInRestrictList(this.uid, 2)) || ((isHornMessage() || isStealFailedMessage()) && UserManager.getInstance().isInRestrictList(this.uid, 6));
    }

    public String getAllianceTreasureInfo(int i) {
        if (isAllianceTreasureMessage() && StringUtils.isNotEmpty(this.attachmentId)) {
            String[] strArrSplit = this.attachmentId.split("\\|");
            if (strArrSplit.length == 3 && i < 3 && i >= 0) {
                return strArrSplit[i];
            }
            return "";
        }
        return "";
    }

    public void setVoiceRecordReadState() {
        if (!isAudioMessage() || isSelfMsg()) {
            return;
        }
        this.sendState = 1;
        ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
        if (channel != null) {
            DBManager.getInstance().updateMessage(this, channel.getChatTable());
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:94:0x0212  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private com.elex.chatservice.model.ParseResult parseTextFromExtra(com.alibaba.fastjson.JSONObject r20) {
        /*
            Method dump skipped, instruction units count: 533
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.MsgItem.parseTextFromExtra(com.alibaba.fastjson.JSONObject):com.elex.chatservice.model.ParseResult");
    }

    private String parseNewPostMsg(JSONObject jSONObject) {
        ParseResult textFromExtra;
        ParseResult textFromExtra2;
        JSONObject jSONObject2;
        try {
            boolean z = StringUtils.isNotEmpty(this.attachmentParseLang) && !this.attachmentParseLang.equals(ConfigManager.getInstance().gameLang);
            boolean z2 = this.attachmentParsed;
            if (!z2 || z) {
                if (!z2) {
                    if (jSONObject.containsKey("icon")) {
                        this.icon = jSONObject.getString("icon");
                    }
                    if (jSONObject.containsKey("source") && (jSONObject2 = jSONObject.getJSONObject("source")) != null) {
                        if (jSONObject2.containsKey("logo")) {
                            this.sourceLogo = jSONObject2.getString("logo");
                        }
                        if (jSONObject2.containsKey("name")) {
                            this.sourceName = jSONObject2.getString("name");
                        }
                    }
                    if (jSONObject.containsKey("mediaContent")) {
                        JSONObject jSONObject3 = jSONObject.getJSONObject("mediaContent");
                        if (jSONObject3.containsKey("type")) {
                            this.mediaType = jSONObject3.getIntValue("type");
                        }
                        if (this.mediaType > -1) {
                            if (jSONObject3.containsKey("url")) {
                                this.media = jSONObject3.getString("url");
                            }
                            if (jSONObject3.containsKey(RtspHeaders.Values.TIME)) {
                                this.mediaTime = jSONObject3.getIntValue(RtspHeaders.Values.TIME);
                            }
                        }
                    }
                    if (jSONObject.containsKey("actionArgs")) {
                        this.actionArgs = jSONObject.getString("actionArgs");
                    }
                }
                if (jSONObject.containsKey("title") && (textFromExtra2 = parseTextFromExtra(jSONObject.getJSONObject("title"))) != null) {
                    this.title = textFromExtra2.getText();
                }
                if (jSONObject.containsKey("description") && (textFromExtra = parseTextFromExtra(jSONObject.getJSONObject("description"))) != null) {
                    this.description = textFromExtra.getText();
                    this.descriptionColorFragmentList = textFromExtra.getColorExtraList();
                }
                this.attachmentParsed = true;
                this.attachmentParseLang = ConfigManager.getInstance().gameLang;
            }
            return this.description;
        } catch (JSONException e) {
            e.printStackTrace();
            return "";
        }
    }

    private String parseOldPostMsg(JSONObject jSONObject) {
        JSONArray jSONArray;
        try {
            boolean z = StringUtils.isNotEmpty(this.attachmentParseLang) && !this.attachmentParseLang.equals(ConfigManager.getInstance().gameLang);
            if (!this.attachmentParsed || z) {
                if (jSONObject.containsKey("dialog")) {
                    String string = jSONObject.getString("dialog");
                    if (StringUtils.isNotEmpty(string)) {
                        if (jSONObject.containsKey("msgarr") && (jSONArray = jSONObject.getJSONArray("msgarr")) != null && jSONArray.size() > 0) {
                            if (jSONArray.size() == 1) {
                                this.description = LanguageManager.getLangByKey(string, jSONArray.getString(0));
                            } else if (jSONArray.size() == 2) {
                                if (isMonsterFirstKillMessage()) {
                                    this.description = LanguageManager.getLangByKey(string, jSONArray.getString(0), (String) JniController.getInstance().excuteJNIMethod("getNameById", new Object[]{jSONArray.getString(1)}));
                                } else {
                                    this.description = LanguageManager.getLangByKey(string, jSONArray.getString(0), jSONArray.getString(1));
                                }
                            } else if (jSONArray.size() == 3) {
                                if (isMonsterFirstKillMessage()) {
                                    String str = (String) JniController.getInstance().excuteJNIMethod("getNameById", new Object[]{jSONArray.getString(1)});
                                    this.description = LanguageManager.getLangByKey(string, jSONArray.getString(0), str, str);
                                } else {
                                    this.description = LanguageManager.getLangByKey(string, jSONArray.getString(0), jSONArray.getString(1), jSONArray.getString(2));
                                }
                            } else if (jSONArray.size() == 4) {
                                this.description = LanguageManager.getLangByKey(string, jSONArray.getString(0), jSONArray.getString(1), jSONArray.getString(2), jSONArray.getString(3));
                            }
                        } else {
                            this.description = LanguageManager.getLangByKey(string);
                        }
                    }
                }
                this.attachmentParsed = true;
                this.attachmentParseLang = ConfigManager.getInstance().gameLang;
            }
            return this.description;
        } catch (JSONException e) {
            e.printStackTrace();
            return "";
        }
    }

    public String parseExtraDialogMsg() {
        JSONObject jSONObject;
        if (!StringUtils.isNotEmpty(this.attachmentId) || isAudioMessage()) {
            return "";
        }
        if (this.attachmentId.contains("{") || this.attachmentId.contains("[")) {
            try {
                JSONObject object = JSON.parseObject(this.attachmentId);
                if (object != null) {
                    if (isNewBattleReport()) {
                        if (object.containsKey("shareExtra") && (jSONObject = object.getJSONObject("shareExtra")) != null) {
                            return parseNewPostMsg(jSONObject);
                        }
                        return "";
                    }
                    if (object.containsKey("description")) {
                        return parseNewPostMsg(object);
                    }
                    return parseOldPostMsg(object);
                }
                return "";
            } catch (JSONException e) {
                e.printStackTrace();
                return "";
            } catch (Exception e2) {
                e2.printStackTrace();
                return "";
            }
        }
        return "";
    }

    public boolean neednotTranslate() {
        return canNotShowTranslateMenu() || isTranslateMsgValid();
    }

    public boolean canNotShowTranslateMenu() {
        if (!SwitchManager.isEnable(Constant.CHAT_TRANSLATE)) {
            return true;
        }
        if (this.canNotShowTranslateMenuState == -1) {
            this.canNotShowTranslateMenuState = ((StringUtils.isNotEmpty(this.msg) && isOriginalSameAsTargetLang()) || canNotShowTranslateQuickActionMenu()) ? 1 : 0;
        }
        return this.canNotShowTranslateMenuState == 1;
    }

    public boolean canNotShowTranslateQuickActionMenu() {
        if (!SwitchManager.isEnable(Constant.CHAT_TRANSLATE)) {
            return true;
        }
        if (this.canNotShowTranslateQuickActionState == -1) {
            this.canNotShowTranslateQuickActionState = (StringUtils.isEmpty(this.msg) || isSelfMsg() || (isSystemMessage() && !isHornMessage()) || isNearbyLikeMsg() || isNewEmojMsg() || isAudioMessage() || isVoiceMessage() || !TranslateManager.isNeedTranslateChar(this.msg) || ((StringUtils.isNotEmpty(this.translateMsg) && isOriginalSameAsTargetLang()) || isSpecialChar() || isCanNotTranslateMessage())) ? 1 : 0;
        }
        return this.canNotShowTranslateQuickActionState == 1;
    }

    public boolean hasTranslated() {
        return isTranslateMsgValid() && !isTranlateDisable() && !isOriginalSameAsTargetLang() && (ChatServiceController.isDefaultTranslateEnable || (!ChatServiceController.isDefaultTranslateEnable && this.hasTranslatedByForce));
    }

    public boolean isCordinateMessage() {
        return StringUtils.isNotEmpty(this.msg) && Pattern.compile("(1200|[1][0-1][0-9]{2}|[1-9][0-9]{2}|[1-9][0-9]|[0-9])(:|：|: |： )(1200|[1][0-1][0-9]{2}|[1-9][0-9]{2}|[1-9][0-9]|[0-9])").matcher(this.msg).matches();
    }

    public static String toUnicodeString(String str) {
        StringBuffer stringBuffer = new StringBuffer();
        for (int i = 0; i < str.length(); i++) {
            char cCharAt = str.charAt(i);
            if (cCharAt >= 0 && cCharAt <= 255) {
                stringBuffer.append(cCharAt);
            } else {
                stringBuffer.append("\\u" + Integer.toHexString(cCharAt));
            }
        }
        return stringBuffer.toString();
    }

    public static String stringtounicode(String str) {
        StringBuffer stringBuffer = new StringBuffer();
        for (int i = 0; i < str.length(); i++) {
            char cCharAt = str.charAt(i);
            if (cCharAt >= 0 && cCharAt <= 255) {
                stringBuffer.append(cCharAt);
            } else {
                String str2 = "\\u" + Integer.toHexString(cCharAt);
                if (Pattern.compile("\\\\ud83[c-d]{1}|\\\\ud[c-f]{1}[0-9|a-f]{2}").matcher(str2).find()) {
                    stringBuffer.append(str2);
                } else {
                    stringBuffer.append(cCharAt);
                }
            }
        }
        return stringBuffer.toString();
    }

    public static String unicode2string(String str) {
        ArrayList arrayList = new ArrayList();
        Matcher matcher = Pattern.compile("\\\\u[0-9,a-z,A-Z]{4}").matcher(str);
        while (matcher.find()) {
            arrayList.add(matcher.group());
        }
        for (int i = 0; i < arrayList.size(); i++) {
            str = str.replace((CharSequence) arrayList.get(i), String.valueOf((char) Integer.parseInt(((String) arrayList.get(i)).substring(2, 6), 16)));
        }
        return str;
    }

    public boolean isEmojMessage() {
        List<String> list;
        if ((!StringUtils.isNotEmpty(this.replaceTranslateMsg) || (list = this.replaceEmojArray) == null || list.size() <= 0) && StringUtils.isNotEmpty(this.msg)) {
            try {
                String strStringtounicode = stringtounicode(this.msg);
                Matcher matcher = Pattern.compile("\\\\ud83[c-d]{1}\\\\ud[c-f]{1}[0-9|a-f]{2}").matcher(strStringtounicode);
                if (!matcher.find()) {
                    return false;
                }
                int i = 1;
                if (!StringUtils.isNotEmpty(strStringtounicode.replaceAll("\\\\ud83[c-d]{1}\\\\ud[c-f]{1}[0-9|a-f]{2}", "").trim())) {
                    return true;
                }
                this.replaceEmojArray = new ArrayList();
                String strGroup = matcher.group(0);
                if (strStringtounicode.contains(strGroup)) {
                    this.replaceEmojArray.add(unicode2string(strGroup));
                    strStringtounicode = strStringtounicode.replace(strGroup, toUnicodeString("|0|"));
                } else {
                    i = 0;
                }
                while (matcher.find()) {
                    String strGroup2 = matcher.group(0);
                    if (strStringtounicode.contains(strGroup2)) {
                        this.replaceEmojArray.add(unicode2string(strGroup2));
                        strStringtounicode = strStringtounicode.replace(strGroup2, toUnicodeString(AESEncryptionHelper.SEPARATOR + i + AESEncryptionHelper.SEPARATOR));
                        i++;
                    }
                }
                this.replaceTranslateMsg = unicode2string(strStringtounicode);
                return false;
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return false;
    }

    public boolean isNumberMessage() {
        return StringUtils.isNotEmpty(this.msg) && Pattern.compile("-?[0-9]+.*[0-9]*").matcher(this.msg).matches();
    }

    public boolean isCanNotTranslateMessage() {
        if (StringUtils.isNotEmpty(this.msg)) {
            try {
                String strStringtounicode = stringtounicode(this.msg.replaceAll("/\\/|\\~|\\!|\\@|\\#|\\$|\\%|\\￥|\\^|\\&|\\*|\\“|\\？|\\……|\\【|\\】|\\”|\\(|\\)|\\_|\\+|\\{|\\}|\\:|\\<|\\>|\\\"|\\?|\\[|\\]|\\,|\\.|\\/|\\;|\\'|\\`|\\-|\\=|\\\\|\\|", "").replaceAll("[0-9]", ""));
                String strUnicode2string = unicode2string(strStringtounicode.replaceAll("\\\\ud83[c-d]{1}\\\\ud[c-f]{1}[0-9|a-f]{2}", ""));
                Matcher matcher = Pattern.compile("\\\\ud83[c-d]{1}\\\\ud[c-f]{1}[0-9|a-f]{2}").matcher(strStringtounicode);
                if (!StringUtils.isNotEmpty(strUnicode2string.trim())) {
                    return true;
                }
                if (matcher.find()) {
                    this.replaceEmojArray = new ArrayList();
                    Pattern patternCompile = Pattern.compile("\\\\ud83[c-d]{1}\\\\ud[c-f]{1}[0-9|a-f]{2}");
                    String strStringtounicode2 = stringtounicode(this.msg);
                    Matcher matcher2 = patternCompile.matcher(strStringtounicode2);
                    int i = 0;
                    while (matcher2.find()) {
                        String strGroup = matcher2.group(0);
                        if (strStringtounicode2.contains(strGroup)) {
                            this.replaceEmojArray.add(unicode2string(strGroup));
                            strStringtounicode2 = strStringtounicode2.replace(strGroup, toUnicodeString(AESEncryptionHelper.SEPARATOR + i + AESEncryptionHelper.SEPARATOR));
                            i++;
                        }
                    }
                    this.replaceTranslateMsg = unicode2string(strStringtounicode2);
                }
                return false;
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return false;
    }

    public boolean isSpecialChar() {
        if (StringUtils.isNotEmpty(this.msg)) {
            try {
                return !StringUtils.isNotEmpty(this.msg.replaceAll("/\\/|\\~|\\!|\\@|\\#|\\$|\\%|\\￥|\\^|\\&|\\*|\\“|\\？|\\……|\\【|\\】|\\”|\\(|\\)|\\_|\\+|\\{|\\}|\\:|\\<|\\>|\\\"|\\?|\\[|\\]|\\,|\\.|\\/|\\;|\\'|\\`|\\-|\\=|\\\\|\\|", "").trim());
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return false;
    }

    public String parseShotMsg() {
        if (isShotMessage() && StringUtils.isNotEmpty(this.attachmentId)) {
            try {
                JSONObject object = JSON.parseObject(this.attachmentId);
                if (object != null && object.containsKey("point") && object.containsKey("dialog")) {
                    if (object.containsKey("name")) {
                        return LanguageManager.getLangByKey("164278", object.getString("point"), LanguageManager.getLangByKey(object.getString("dialog")), object.getString("name"));
                    }
                    return LanguageManager.getLangByKey(LanguageKeys.TIP_SHOT, object.getString("point"), LanguageManager.getLangByKey(object.getString("dialog")));
                }
                return "";
            } catch (JSONException e) {
                e.printStackTrace();
                return "";
            }
        }
        return "";
    }

    public String parseNewEmojName() {
        String str;
        if (StringUtils.isEmpty(this.expressionName)) {
            this.expressionName = "[" + LanguageManager.getLangByKey(LanguageKeys.TITLE_EXEPRESSION) + "]";
            if (isNewEmojMsg() && StringUtils.isNotEmpty(this.msg)) {
                String[] strArrSplit = this.msg.split("\\|");
                if (strArrSplit.length >= 2) {
                    if (strArrSplit.length == 4 && StringUtils.isNotEmpty(strArrSplit[3])) {
                        str = strArrSplit[3];
                    } else {
                        str = "";
                    }
                    if (StringUtils.isNotEmpty(str)) {
                        this.expressionName = "[" + LanguageManager.getLangByKey(str) + "]";
                    }
                }
            }
        }
        return this.expressionName;
    }

    public boolean canEnterScrollTextQueue() {
        return ((isHornMessage() || CommonMessageHelper.isCommonHorn(this)) && (StringUtils.isNotEmpty(this.msg) || StringUtils.isNotEmpty(this.translateMsg))) || (isStealFailedMessage() && StringUtils.isNotEmpty(this.attachmentId));
    }

    public boolean isUserChatChannelMsg() {
        return ChannelManager.isUserChannelType(this.channelType);
    }

    public MessageExtra getMessageExtra() {
        if ((isCommonMsg() || isCommonSysMsg() || isGameShareMessage() || isLordShowdownMessage()) && this.messageExtra == null) {
            this.messageExtra = new MessageExtra(this, this.msg, this.attachmentId);
        }
        return this.messageExtra;
    }

    public void invalidMessageExtra() {
        this.messageExtra = null;
    }

    public void maskAsClick() {
        if (this.isClicked) {
            return;
        }
        this.isClicked = true;
        if (this.chatChannel != null) {
            DBManager.getInstance().updateMessage(this, this.chatChannel.getChatTable());
        }
    }

    public void updateMessageState(int i) {
        Map<String, MsgItem> unHandleRedPackageMap;
        MsgItem msgItem;
        try {
            this.messageState = i;
            if (SwitchManager.isEnable(Constant.CHAT_UNREAD_RED_ENVELOPE) && (unHandleRedPackageMap = ChannelManager.getInstance().getUnHandleRedPackageMap()) != null && (msgItem = unHandleRedPackageMap.get(this.attachmentId)) != null) {
                msgItem.messageState = i;
            }
            if (this.chatChannel != null) {
                DBManager.getInstance().updateMessage(this, this.chatChannel.getChatTable());
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "updateMessageState err:", e);
        }
    }

    public String getOriginal() {
        if (TextUtils.isEmpty(this.originalMsg)) {
            return this.msg;
        }
        return this.originalMsg;
    }

    /* JADX WARN: Removed duplicated region for block: B:9:0x0012  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public boolean setTranslate(java.lang.String r4, java.lang.String r5, java.lang.String r6) {
        /*
            r3 = this;
            r0 = 0
            r1 = 1
            if (r4 == 0) goto L12
            java.lang.String r2 = r3.originalLang     // Catch: java.lang.Exception -> L10
            boolean r2 = r4.equals(r2)     // Catch: java.lang.Exception -> L10
            if (r2 != 0) goto L12
            r3.originalLang = r4     // Catch: java.lang.Exception -> L10
            r4 = 1
            goto L13
        L10:
            r4 = move-exception
            goto L55
        L12:
            r4 = 0
        L13:
            if (r5 == 0) goto L20
            java.lang.String r2 = r3.translatedLang     // Catch: java.lang.Exception -> L10
            boolean r2 = r5.equals(r2)     // Catch: java.lang.Exception -> L10
            if (r2 != 0) goto L20
            r3.translatedLang = r5     // Catch: java.lang.Exception -> L10
            r4 = 1
        L20:
            if (r6 == 0) goto L2d
            java.lang.String r5 = r3.translateMsg     // Catch: java.lang.Exception -> L10
            boolean r5 = r6.equals(r5)     // Catch: java.lang.Exception -> L10
            if (r5 != 0) goto L2d
            r3.translateMsg = r6     // Catch: java.lang.Exception -> L10
            r4 = 1
        L2d:
            if (r4 == 0) goto L5c
            int r4 = r3.channelType     // Catch: java.lang.Exception -> L10
            r5 = 12
            if (r4 == r5) goto L54
            r5 = 13
            if (r4 != r5) goto L3a
            goto L54
        L3a:
            java.lang.String r4 = "ecg_message_update_op_disable_android"
            boolean r4 = com.elex.chatservice.gswitch.SwitchManager.isEnable(r4)     // Catch: java.lang.Exception -> L10
            if (r4 == 0) goto L53
            com.elex.chatservice.model.ChatChannel r4 = r3.chatChannel     // Catch: java.lang.Exception -> L10
            if (r4 == 0) goto L53
            com.elex.chatservice.model.db.DBManager r4 = com.elex.chatservice.model.db.DBManager.getInstance()     // Catch: java.lang.Exception -> L10
            com.elex.chatservice.model.ChatChannel r5 = r3.chatChannel     // Catch: java.lang.Exception -> L10
            com.elex.chatservice.model.db.ChatTable r5 = r5.getChatTable()     // Catch: java.lang.Exception -> L10
            r4.updateMessage(r3, r5)     // Catch: java.lang.Exception -> L10
        L53:
            return r1
        L54:
            return r0
        L55:
            java.lang.String r5 = "MsgItem"
            java.lang.String r6 = "setTranslate err:"
            com.elex.chatservice.chatui.log.SDKLog.e(r5, r6, r4)
        L5c:
            return r0
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.MsgItem.setTranslate(java.lang.String, java.lang.String, java.lang.String):boolean");
    }

    private static void updateMessageAync(MsgItem msgItem, final ChatChannel chatChannel) {
        DBManager.getInstance().getExecutorService().execute(new Runnable() { // from class: com.elex.chatservice.model.MsgItem.1
            @Override // java.lang.Runnable
            public void run() {
                if (MsgItem.this == null || chatChannel == null) {
                    return;
                }
                DBManager.getInstance().updateMessage(MsgItem.this, chatChannel.getChatTable());
            }
        });
    }

    public boolean isExpire() {
        RallyMessageHelper.BuildUpExtra buildUpExtra;
        return isGameShareMessage() ? CommonMessageHelper.isSupportExpire(this) && CommonMessageHelper.getExpireDuration(this) <= 0 : (TextUtils.isEmpty(this.attachmentId) || !RallyMessageHelper.isRallyMessage(this) || (buildUpExtra = RallyMessageHelper.BuildUpExtra.parse(this.attachmentId)) == null || buildUpExtra.getEndTime() == 0 || buildUpExtra.getEndTime() - TimeManager.getInstance().getCurrentTime() > 0) ? false : true;
    }
}
