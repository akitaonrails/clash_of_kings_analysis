package com.elex.chatservice.model;

import android.content.ContentValues;
import android.database.Cursor;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Point;
import android.text.TextUtils;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.elex.chatservice.chat.knight.KnightTeamChannelHelper;
import com.elex.chatservice.chat.knight.model.KnightRooms;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.LordShowdownHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.image.AsyncImageLoader;
import com.elex.chatservice.image.ImageLoaderListener;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.db.ChatTable;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.model.mail.battle.BattleMailContents;
import com.elex.chatservice.model.mail.battle.BattleMailData;
import com.elex.chatservice.model.mail.monster.MonsterMailContents;
import com.elex.chatservice.model.mail.monster.MonsterMailData;
import com.elex.chatservice.model.mail.newworldboss.NewWorldBossMailContents;
import com.elex.chatservice.model.mail.newworldboss.NewWorldBossMailData;
import com.elex.chatservice.model.mail.reputation.ReputationMailData;
import com.elex.chatservice.model.mail.resouce.ResourceMailContents;
import com.elex.chatservice.model.mail.resouce.ResourceMailData;
import com.elex.chatservice.model.mail.resourcehelp.ResourceHelpMailContents;
import com.elex.chatservice.model.mail.resourcehelp.ResourceHelpMailData;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.BitmapUtil;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.CombineBitmapManager;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.SortUtil;
import com.elex.chatservice.view.ChannelListFragment;
import com.facebook.internal.security.CertificateUtil;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ChatChannel extends ChannelListItem implements Serializable, Comparable<ChatChannel> {
    private static final String TAG = "ChatChannel";
    private static final long serialVersionUID = -4351092186878517042L;
    public CopyOnWriteArrayList<MsgItem> atMeMsgList;
    private boolean calculateSysMailCountInDB;
    private boolean calculateUnreadSysMailCountInDB;
    public String channelID;
    public String channelIcon;
    public UserInfo channelShowUserInfo;
    public int channelType;
    private ChannelView channelView;
    public Bitmap chatRoomBitmap;
    private boolean chatRoomImageinited;
    public ConcurrentHashMap<String, Bitmap> chatroomHeadImages;
    private boolean chatroomHeadImagesLoading;
    public String contentText;
    public int createScenes;
    public int currentShowEarliestTime;
    public String customName;
    public int customPicLoadingCnt;
    public int dbMaxSeqId;
    public int dbMinSeqId;
    public String draft;
    public List<InputAtContent> draftAt;
    public long draftTime;
    private int earliestAtMeMsgCreateTime;
    public int firstNewMsgSeqId;
    public boolean hasLoadingAllNew;
    private int hasMsgInDBStatus;
    public boolean hasRequestDataBefore;
    private KnightTeamChannelHelper helper;
    public List<MsgItem> hideMsgItemList;
    public boolean initLoaded;
    public InputDraft inputDraft;
    public boolean isLoadingAllNew;
    public boolean isLoadingEarliestAtMeMsg;
    public boolean isMember;
    public boolean isMemberUidChanged;
    public Point lastPosition;
    public String latestId;
    public long latestLoadedMailCreateTime;
    public long latestLoadedMailRecycleTime;
    public MailData latestMailData;
    public long latestModifyTime;
    public Long latestSendTime;
    public long latestTime;
    public List<MailData> mailDataList;
    public CopyOnWriteArrayList<String> mailUidList;
    public ArrayList<String> memberUidArray;
    public CopyOnWriteArrayList<MsgItem> msgList;
    private List<Integer> msgTimeIndexArray;
    public String nameText;
    public boolean noMoreDataFlag;
    public int preDBMaxSeqId;
    public int prevDBMaxSeqId;
    public int randomChatMode;
    private List<String> rewardMailUids;
    public String roomOwner;
    public CopyOnWriteArrayList<MsgItem> sendingMsgList;
    public int serverMaxSeqId;
    public long serverMaxTime;
    public int serverMinSeqId;
    public long serverMinTime;
    public String settings;
    public MsgItem showItem;
    private int sysMailCountInDB;
    private int sysUnreadMailCountInDB;
    public String timeText;
    private List<String> unreadMailUids;
    public CopyOnWriteArrayList<MsgItem> unreadSystemMsgList;
    public boolean usePersonalPic;
    public int wsNewMsgCount;

    public String getChatroomHeadPicFile(String str) {
        return str;
    }

    public ChatChannel() {
        this.channelType = -1;
        this.dbMinSeqId = -1;
        this.dbMaxSeqId = -1;
        this.memberUidArray = new ArrayList<>();
        this.isMember = false;
        this.customName = "";
        this.createScenes = 0;
        this.latestTime = -1L;
        this.latestModifyTime = -1L;
        this.latestId = "0";
        this.inputDraft = null;
        this.draft = "";
        this.draftAt = null;
        this.draftTime = -1L;
        this.msgList = new CopyOnWriteArrayList<>();
        this.sendingMsgList = new CopyOnWriteArrayList<>();
        this.hasRequestDataBefore = false;
        this.noMoreDataFlag = false;
        this.sysMailCountInDB = 0;
        this.sysUnreadMailCountInDB = 0;
        this.lastPosition = new Point(-1, -1);
        this.isLoadingAllNew = false;
        this.hasLoadingAllNew = false;
        this.latestMailData = null;
        this.isMemberUidChanged = false;
        this.nameText = "";
        this.contentText = "";
        this.channelIcon = "";
        this.channelShowUserInfo = null;
        this.timeText = "";
        this.usePersonalPic = false;
        this.showItem = null;
        this.channelView = null;
        this.mailUidList = new CopyOnWriteArrayList<>();
        this.mailDataList = new ArrayList();
        this.latestLoadedMailCreateTime = -1L;
        this.latestLoadedMailRecycleTime = -1L;
        this.msgTimeIndexArray = null;
        this.calculateSysMailCountInDB = false;
        this.calculateUnreadSysMailCountInDB = false;
        this.hideMsgItemList = new ArrayList();
        this.randomChatMode = 0;
        this.unreadMailUids = null;
        this.rewardMailUids = null;
        this.hasMsgInDBStatus = 0;
        this.earliestAtMeMsgCreateTime = -1;
        this.currentShowEarliestTime = -1;
        this.isLoadingEarliestAtMeMsg = false;
        this.atMeMsgList = new CopyOnWriteArrayList<>();
        this.unreadSystemMsgList = new CopyOnWriteArrayList<>();
        this.preDBMaxSeqId = 0;
        this.latestSendTime = 0L;
        this.helper = new KnightTeamChannelHelper(this);
        this.chatroomHeadImagesLoading = false;
        this.chatRoomImageinited = false;
        this.initLoaded = false;
    }

    public int getUnreadCountInMailList() {
        List<MailData> list = this.mailDataList;
        int i = 0;
        if (list != null && list.size() > 0) {
            for (MailData mailData : this.mailDataList) {
                if (mailData != null && mailData.isUnread()) {
                    i++;
                }
            }
        }
        return i;
    }

    public void refreshRenderData() {
        int i = this.channelType;
        if (i == 0) {
            this.nameText = LanguageManager.getLangByKey("105300");
            this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_CHAT_ROOM);
            this.timeText = TimeManager.getReadableTime(this.latestTime);
            if (this.msgList.size() > 0) {
                CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.msgList;
                MsgItem msgItem = copyOnWriteArrayList.get(copyOnWriteArrayList.size() - 1);
                if (msgItem != null) {
                    this.showItem = msgItem;
                    if (CommonMessageHelper.isCommonMessage(msgItem) || CommonMessageHelper.isGameShare(msgItem)) {
                        this.contentText = CommonMessageHelper.getMessageContent(msgItem);
                        return;
                    }
                    if (msgItem.isLordShowdownMessage()) {
                        this.contentText = LordShowdownHelper.getContent(msgItem);
                        return;
                    } else if (!msgItem.translateMsg.equals("")) {
                        this.contentText = msgItem.translateMsg;
                        return;
                    } else {
                        this.contentText = msgItem.msg;
                        return;
                    }
                }
                return;
            }
            return;
        }
        if (i == 1) {
            this.nameText = LanguageManager.getLangByKey(LanguageKeys.BTN_ALLIANCE);
            this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_CHAT_ROOM);
            this.timeText = TimeManager.getReadableTime(this.latestTime);
            if (this.msgList.size() > 0) {
                CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList2 = this.msgList;
                MsgItem msgItem2 = copyOnWriteArrayList2.get(copyOnWriteArrayList2.size() - 1);
                if (msgItem2 != null) {
                    this.showItem = msgItem2;
                    if (CommonMessageHelper.isCommonMessage(msgItem2) || CommonMessageHelper.isGameShare(msgItem2)) {
                        this.contentText = CommonMessageHelper.getMessageContent(msgItem2);
                        return;
                    }
                    if (msgItem2.isLordShowdownMessage()) {
                        this.contentText = LordShowdownHelper.getContent(msgItem2);
                        return;
                    } else if (!msgItem2.translateMsg.equals("")) {
                        this.contentText = msgItem2.translateMsg;
                        return;
                    } else {
                        this.contentText = msgItem2.msg;
                        return;
                    }
                }
                return;
            }
            return;
        }
        if (i == 2) {
            if (StringUtils.isEmpty(this.channelID)) {
                return;
            }
            if (this.channelID.equals(MailManager.CHANNELID_MOD)) {
                this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_MOD);
                this.nameText = LanguageManager.getLangByKey("132000");
                this.contentText = ChannelManager.getInstance().latestModChannelMsg;
                return;
            }
            if (this.channelID.equals("message")) {
                this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_MESSAGE);
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_NAME_MESSAGE);
                this.contentText = ChannelManager.getInstance().latestMessageChannelMsg;
                return;
            }
            if (this.channelID.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
                this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_DRIFTING_BOTTLE);
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_NAME_DRIFTING_BOTTLE);
                this.contentText = ChannelManager.getInstance().latestDrfitingBottleChannelMsg;
                return;
            }
            if (this.channelID.equals(MailManager.CHANNELID_NEAR_BY)) {
                this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_NEARBY);
                this.nameText = LanguageManager.getLangByKey("132452");
                this.contentText = ChannelManager.getInstance().latestNearbyChannelMsg;
                return;
            }
            if (TimeManager.isInValidTime(this.latestTime)) {
                this.latestTime = getLatestTime();
            }
            this.timeText = TimeManager.getReadableTime(this.latestTime);
            String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(this.channelID);
            UserManager.checkUser(actualUidFromChannelId, "", 0);
            if (StringUtils.isNotEmpty(actualUidFromChannelId)) {
                UserInfo user = UserManager.getInstance().getUser(actualUidFromChannelId);
                if (user != null) {
                    this.channelIcon = user.headPic;
                    this.channelShowUserInfo = user;
                    this.nameText = "";
                    if (StringUtils.isNotEmpty(user.asn)) {
                        this.nameText = "(" + user.asn + ")";
                    }
                    if (StringUtils.isNotEmpty(user.userName)) {
                        this.nameText += user.userName;
                    } else if (StringUtils.isNotEmpty(this.customName)) {
                        this.nameText += this.customName;
                    } else {
                        this.nameText += user.uid;
                    }
                }
                if (actualUidFromChannelId.equals(UserManager.getInstance().getCurrentUserId())) {
                    this.nameText = LanguageManager.getLangByKey(LanguageKeys.TIP_ALLIANCE);
                }
            } else {
                this.nameText = this.channelID;
            }
            if (StringUtils.isNotEmpty(this.draft)) {
                this.timeText = TimeManager.getReadableTime(this.draftTime);
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.TIP_DRAFT) + " " + this.draft;
                return;
            }
            MsgItem latestUserMail = getLatestUserMail();
            if (latestUserMail != null) {
                if (TimeManager.isInValidTime(this.latestTime)) {
                    long j = latestUserMail.createTime;
                    this.latestTime = j;
                    this.timeText = TimeManager.getReadableTime(j);
                }
                if (latestUserMail.isAudioMessage()) {
                    this.contentText = "[" + LanguageManager.getLangByKey(LanguageKeys.TIP_AUDIO) + "]";
                    return;
                }
                if (latestUserMail.isNewEmojMsg()) {
                    this.contentText = latestUserMail.parseNewEmojName();
                    return;
                }
                if (latestUserMail.isSingleChatCommon()) {
                    if (MsgItem.isSupportSingleChatCommon()) {
                        this.contentText = latestUserMail.parseExtraDialogMsg();
                        return;
                    }
                    return;
                }
                if (CommonMessageHelper.isCommonMessage(latestUserMail) || CommonMessageHelper.isGameShare(latestUserMail)) {
                    this.contentText = CommonMessageHelper.getMessageContent(latestUserMail);
                    return;
                }
                if (latestUserMail.isLordShowdownMessage()) {
                    this.contentText = LordShowdownHelper.getContent(latestUserMail);
                    return;
                }
                if (latestUserMail.isAllianceAll()) {
                    if (latestUserMail.canShowTranslateMsg()) {
                        this.contentText = LanguageManager.getLangByKey(LanguageKeys.KEY_ALL_ALLIANCE) + latestUserMail.translateMsg;
                        return;
                    }
                    this.contentText = LanguageManager.getLangByKey(LanguageKeys.KEY_ALL_ALLIANCE) + latestUserMail.msg;
                    return;
                }
                if (latestUserMail.canShowTranslateMsg()) {
                    this.contentText = latestUserMail.translateMsg;
                    return;
                } else {
                    this.contentText = latestUserMail.msg;
                    return;
                }
            }
            return;
        }
        if (i != 3 && i != 11) {
            if (i == 4) {
                if (ChatServiceController.isNewMailUIEnable) {
                    if (this.channelID.equals(MailManager.CHANNELID_FIGHT)) {
                        this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_FIGHT);
                    }
                    if (this.channelID.equals(MailManager.CHANNELID_DRAGON_TOWER)) {
                        this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_DRAGON_TOWER);
                    } else if (this.channelID.equals("alliance")) {
                        this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_ALLIANCE);
                    } else if (this.channelID.equals("message")) {
                        this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_MESSAGE);
                    } else if (this.channelID.equals("event")) {
                        this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_EVENT);
                    } else if (this.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
                        this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_RECYCLEBIN);
                    } else if (this.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS)) {
                        this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_NEW_WORLD_BOSS);
                    }
                }
                if (this.channelID.equals(MailManager.CHANNELID_STUDIO)) {
                    this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_STUDIO);
                } else if (this.channelID.equals(MailManager.CHANNELID_SYSTEM)) {
                    this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_SYSTEM);
                } else if (this.channelID.equals(MailManager.CHANNELID_RESOURCE)) {
                    this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_RESOURCE);
                } else if (this.channelID.equals(MailManager.CHANNELID_KNIGHT)) {
                    this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_KNIGHT);
                } else if (this.channelID.equals(MailManager.CHANNELID_MONSTER)) {
                    this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_MONSTER);
                } else if (this.channelID.equals(MailManager.CHANNELID_NOTICE)) {
                    this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_ANNOUNCEMENT);
                }
                this.nameText = getSystemChannelName();
                return;
            }
            return;
        }
        this.channelIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_CHAT_ROOM);
        if (TimeManager.isInValidTime(this.latestTime)) {
            this.latestTime = getLatestTime();
        }
        this.timeText = TimeManager.getReadableTime(this.latestTime);
        if (this.channelType == 11) {
            String crossServiceGroupName = CrossServiceChatHelper.getCrossServiceGroupName(this);
            this.nameText = crossServiceGroupName;
            this.customName = crossServiceGroupName;
        } else {
            this.nameText = StringUtils.isNotEmpty(this.customName) ? this.customName : LanguageManager.getLangByKey("132515");
        }
        if (StringUtils.isNotEmpty(this.draft)) {
            this.timeText = TimeManager.getReadableTime(this.draftTime);
            this.contentText = LanguageManager.getLangByKey(LanguageKeys.TIP_DRAFT) + " " + this.draft;
            return;
        }
        MsgItem latestUserMail2 = getLatestUserMail();
        if (latestUserMail2 != null) {
            if (TimeManager.isInValidTime(this.latestTime)) {
                long j2 = latestUserMail2.createTime;
                this.latestTime = j2;
                this.timeText = TimeManager.getReadableTime(j2);
            }
            if (latestUserMail2.isAudioMessage()) {
                this.contentText = "[" + LanguageManager.getLangByKey(LanguageKeys.TIP_AUDIO) + "]";
                if (latestUserMail2.isSelfMsg()) {
                    this.contentText = LanguageManager.getLangByKey("105347") + CertificateUtil.DELIMITER + this.contentText;
                    return;
                }
                this.contentText = latestUserMail2.getName() + CertificateUtil.DELIMITER + this.contentText;
                return;
            }
            if (latestUserMail2.isNewEmojMsg()) {
                this.contentText = latestUserMail2.parseNewEmojName();
                return;
            }
            if (latestUserMail2.isMemberAttributeMsg()) {
                this.contentText = CrossServiceChatHelper.getMemberAttribute(latestUserMail2).toString();
                return;
            }
            if (CommonMessageHelper.isCommonMessage(latestUserMail2) || CommonMessageHelper.isGameShare(latestUserMail2)) {
                this.contentText = CommonMessageHelper.getMessageContent(latestUserMail2);
                return;
            }
            if (latestUserMail2.isLordShowdownMessage()) {
                this.contentText = LordShowdownHelper.getContent(latestUserMail2);
                return;
            }
            if (latestUserMail2.canShowTranslateMsg()) {
                if (latestUserMail2.isTipMsg()) {
                    this.contentText = latestUserMail2.translateMsg;
                    return;
                }
                if (latestUserMail2.isSelfMsg()) {
                    this.contentText = LanguageManager.getLangByKey("105347") + CertificateUtil.DELIMITER + latestUserMail2.translateMsg;
                    return;
                }
                this.contentText = latestUserMail2.getName() + CertificateUtil.DELIMITER + latestUserMail2.translateMsg;
                return;
            }
            if (latestUserMail2.isTipMsg()) {
                this.contentText = latestUserMail2.msg;
                return;
            }
            if (latestUserMail2.isSelfMsg()) {
                this.contentText = LanguageManager.getLangByKey("105347") + CertificateUtil.DELIMITER + latestUserMail2.msg;
                return;
            }
            this.contentText = latestUserMail2.getName() + CertificateUtil.DELIMITER + latestUserMail2.msg;
        }
    }

    public MsgItem getLatestUserMail() {
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.msgList;
        if (copyOnWriteArrayList == null || copyOnWriteArrayList.size() <= 0) {
            return null;
        }
        return this.msgList.get(r0.size() - 1);
    }

    public MailData getRePutationMailData() {
        if (!StringUtils.isNotEmpty(this.channelID) || !this.channelID.equals(MailManager.CHANNELID_REPUTATION) || !hasSysMailInList()) {
            return null;
        }
        MailData mailData = this.mailDataList.get(0);
        if (mailData == null) {
            return null;
        }
        List<MailData> arrayList = new ArrayList<>();
        int i = 0;
        for (int i2 = 0; i2 < this.mailDataList.size(); i2++) {
            MailData mailDataContent = this.mailDataList.get(i2);
            if (mailDataContent != null) {
                if (!mailDataContent.hasMailOpend) {
                    mailDataContent.setNeedParseByForce(true);
                    mailDataContent = MailManager.getInstance().parseMailDataContent(mailDataContent);
                }
                if (mailDataContent.getType() == 50) {
                    if (mailDataContent.isUnread()) {
                        i++;
                    }
                    if (mailDataContent != null && !arrayList.contains(mailDataContent)) {
                        arrayList.add(mailDataContent);
                    }
                }
            }
        }
        ReputationMailData reputationMailData = new ReputationMailData();
        reputationMailData.setMailData(mailData);
        reputationMailData.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
        reputationMailData.setUnread(i);
        reputationMailData.setMailArr(arrayList);
        return reputationMailData;
    }

    public String getSystemChannelName() {
        if (this.channelID.equals(MailManager.CHANNELID_SYSTEM)) {
            return LanguageManager.getLangByKey(LanguageKeys.TIP_SYSTEM);
        }
        if (this.channelID.equals(MailManager.CHANNELID_STUDIO)) {
            return LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_STUDIO);
        }
        if (this.channelID.equals(MailManager.CHANNELID_FIGHT)) {
            return LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_FIGHT);
        }
        if (this.channelID.equals(MailManager.CHANNELID_DRAGON_TOWER)) {
            return LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_DRAGON_PVE);
        }
        if (this.channelID.equals(MailManager.CHANNELID_MOD)) {
            return LanguageManager.getLangByKey("132000");
        }
        if (this.channelID.equals("alliance")) {
            return LanguageManager.getLangByKey(LanguageKeys.BTN_ALLIANCE);
        }
        if (this.channelID.equals(MailManager.CHANNELID_NOTICE)) {
            return LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_NOTICE);
        }
        if (this.channelID.equals(MailManager.CHANNELID_RESOURCE)) {
            return LanguageManager.getLangByKey(LanguageKeys.MAIL_NAME_RESOURCE);
        }
        if (this.channelID.equals(MailManager.CHANNELID_KNIGHT)) {
            return LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_ACTIVITYREPORT);
        }
        if (this.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP)) {
            return LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_RESOURCEHELP);
        }
        if (this.channelID.equals(MailManager.CHANNELID_MONSTER)) {
            return LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_103715);
        }
        if (this.channelID.equals("event")) {
            return LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_EVENT);
        }
        if (this.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            return LanguageManager.getLangByKey(LanguageKeys.CHANNEL_NAME_RECYCLEBIN);
        }
        if (!this.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS)) {
            return "";
        }
        return LanguageManager.getLangByKey("137451");
    }

    public String getCustomName() {
        UserInfo user;
        if (this.channelType == 11) {
            String crossServiceGroupName = CrossServiceChatHelper.getCrossServiceGroupName(this);
            this.customName = crossServiceGroupName;
            return crossServiceGroupName;
        }
        if (StringUtils.isNotEmpty(this.customName)) {
            return this.customName;
        }
        if (this.channelType == 2 && (user = UserManager.getInstance().getUser(this.channelID)) != null) {
            if (StringUtils.isNotEmpty(user.userName)) {
                String str = user.userName;
                this.customName = str;
                DBManager.getInstance().updateChannel(this);
                return str;
            }
            return user.uid;
        }
        return "";
    }

    public void setCustomName(String str) {
        try {
            if (TextUtils.isEmpty(str) || str.equals(this.customName)) {
                return;
            }
            this.customName = str;
            DBManager.getInstance().updateChannel(this);
            refreshRenderData();
        } catch (Exception e) {
            SDKLog.e(TAG, "setCustomName", e);
        }
    }

    public ChatChannel(Cursor cursor) {
        this.channelType = -1;
        this.dbMinSeqId = -1;
        this.dbMaxSeqId = -1;
        this.memberUidArray = new ArrayList<>();
        this.isMember = false;
        this.customName = "";
        this.createScenes = 0;
        this.latestTime = -1L;
        this.latestModifyTime = -1L;
        this.latestId = "0";
        this.inputDraft = null;
        this.draft = "";
        this.draftAt = null;
        this.draftTime = -1L;
        this.msgList = new CopyOnWriteArrayList<>();
        this.sendingMsgList = new CopyOnWriteArrayList<>();
        this.hasRequestDataBefore = false;
        this.noMoreDataFlag = false;
        this.sysMailCountInDB = 0;
        this.sysUnreadMailCountInDB = 0;
        this.lastPosition = new Point(-1, -1);
        this.isLoadingAllNew = false;
        this.hasLoadingAllNew = false;
        this.latestMailData = null;
        this.isMemberUidChanged = false;
        this.nameText = "";
        this.contentText = "";
        this.channelIcon = "";
        this.channelShowUserInfo = null;
        this.timeText = "";
        this.usePersonalPic = false;
        this.showItem = null;
        this.channelView = null;
        this.mailUidList = new CopyOnWriteArrayList<>();
        this.mailDataList = new ArrayList();
        this.latestLoadedMailCreateTime = -1L;
        this.latestLoadedMailRecycleTime = -1L;
        this.msgTimeIndexArray = null;
        this.calculateSysMailCountInDB = false;
        this.calculateUnreadSysMailCountInDB = false;
        this.hideMsgItemList = new ArrayList();
        this.randomChatMode = 0;
        this.unreadMailUids = null;
        this.rewardMailUids = null;
        this.hasMsgInDBStatus = 0;
        this.earliestAtMeMsgCreateTime = -1;
        this.currentShowEarliestTime = -1;
        this.isLoadingEarliestAtMeMsg = false;
        this.atMeMsgList = new CopyOnWriteArrayList<>();
        this.unreadSystemMsgList = new CopyOnWriteArrayList<>();
        this.preDBMaxSeqId = 0;
        this.latestSendTime = 0L;
        this.helper = new KnightTeamChannelHelper(this);
        this.chatroomHeadImagesLoading = false;
        this.chatRoomImageinited = false;
        this.initLoaded = false;
        try {
            this.channelID = cursor.getString(cursor.getColumnIndex("ChannelID"));
            this.dbMinSeqId = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHANNEL_MIN_SEQUENCE_ID));
            this.dbMaxSeqId = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHANNEL_MAX_SEQUENCE_ID));
            this.channelType = cursor.getInt(cursor.getColumnIndex("ChannelType"));
            String string = cursor.getString(cursor.getColumnIndex(DBDefinition.CHANNEL_CHATROOM_MEMBERS));
            if (14 == this.channelType) {
                this.helper.setTeamMember(string);
            } else if (StringUtils.isNotEmpty(string)) {
                for (String str : string.split("\\|")) {
                    this.memberUidArray.add(str);
                }
            }
            this.roomOwner = cursor.getString(cursor.getColumnIndex(DBDefinition.CHANNEL_CHATROOM_OWNER));
            boolean z = true;
            if (cursor.getInt(cursor.getColumnIndex(DBDefinition.CHANNEL_IS_MEMBER)) != 1) {
                z = false;
            }
            this.isMember = z;
            this.customName = cursor.getString(cursor.getColumnIndex(DBDefinition.CHANNEL_CUSTOM_NAME));
            this.createScenes = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHANNEL_CREATE_SCENCES));
            if (ChannelManager.getInstance().isNeedCalculateUnreadCount(this.channelID)) {
                this.unreadCount = 0;
            } else {
                this.unreadCount = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHANNEL_UNREAD_COUNT));
            }
            this.latestId = cursor.getString(cursor.getColumnIndex(DBDefinition.CHANNEL_LATEST_ID));
            this.latestTime = cursor.getInt(cursor.getColumnIndex(DBDefinition.CHANNEL_LATEST_TIME));
            this.latestModifyTime = cursor.getLong(cursor.getColumnIndex(DBDefinition.CHANNEL_LATEST_MODIFY_TIME));
            String string2 = cursor.getString(cursor.getColumnIndex(DBDefinition.CHANNEL_CHAT_DRAFT));
            if (StringUtils.isNotEmpty(string2) && string2.contains("{") && string2.contains("}")) {
                InputDraft inputDraft = (InputDraft) JSON.parseObject(string2, InputDraft.class);
                this.inputDraft = inputDraft;
                if (inputDraft != null) {
                    this.draft = inputDraft.getDraft();
                    this.draftAt = this.inputDraft.getInputAt();
                }
            } else {
                this.inputDraft = null;
                this.draft = string2;
                this.draftAt = null;
            }
            this.draftTime = cursor.getLong(cursor.getColumnIndex(DBDefinition.CHANNEL_CHAT_DRAFT_TIME));
            this.settings = cursor.getString(cursor.getColumnIndex(DBDefinition.CHANNEL_SETTINGS));
            initSeqId();
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    private void initSeqId() {
        if (DBManager.getInstance().isTableExists(getChatTable().getTableName()) && hasSeqId()) {
            getMaxAndMinSeqId();
        }
    }

    private boolean hasSeqId() {
        int i = this.channelType;
        return i == 0 || i == 1 || i == 8 || i == 3 || i == 10 || i == 11;
    }

    private void getMaxAndMinSeqId() {
        boolean z;
        int maxDBSeqId = DBManager.getInstance().getMaxDBSeqId(getChatTable());
        int minDBSeqId = DBManager.getInstance().getMinDBSeqId(getChatTable());
        boolean z2 = true;
        if (maxDBSeqId != 0) {
            this.dbMaxSeqId = maxDBSeqId;
            z = true;
        } else {
            z = false;
        }
        if (minDBSeqId != 0) {
            this.dbMinSeqId = minDBSeqId;
        } else {
            z2 = z;
        }
        if (z2) {
            DBManager.getInstance().updateChannel(this);
        }
        this.prevDBMaxSeqId = this.dbMaxSeqId;
    }

    public ContentValues getContentValues() {
        ContentValues contentValues = new ContentValues();
        contentValues.put(DBDefinition.COLUMN_TABLE_VER, (Integer) 26);
        contentValues.put("ChannelID", this.channelID);
        contentValues.put(DBDefinition.CHANNEL_MIN_SEQUENCE_ID, Integer.valueOf(this.dbMinSeqId));
        contentValues.put(DBDefinition.CHANNEL_MAX_SEQUENCE_ID, Integer.valueOf(this.dbMaxSeqId));
        contentValues.put("ChannelType", Integer.valueOf(this.channelType));
        if (14 == this.channelType) {
            contentValues.put(DBDefinition.CHANNEL_CHATROOM_MEMBERS, this.helper.getTeamMember());
        } else {
            contentValues.put(DBDefinition.CHANNEL_CHATROOM_MEMBERS, getMembersString(this.memberUidArray));
        }
        contentValues.put(DBDefinition.CHANNEL_CHATROOM_OWNER, this.roomOwner);
        contentValues.put(DBDefinition.CHANNEL_IS_MEMBER, Integer.valueOf(this.isMember ? 1 : 0));
        contentValues.put(DBDefinition.CHANNEL_CUSTOM_NAME, this.customName);
        contentValues.put(DBDefinition.CHANNEL_CREATE_SCENCES, Integer.valueOf(this.createScenes));
        contentValues.put(DBDefinition.CHANNEL_UNREAD_COUNT, Integer.valueOf(this.unreadCount));
        contentValues.put(DBDefinition.CHANNEL_LATEST_ID, this.latestId);
        contentValues.put(DBDefinition.CHANNEL_LATEST_TIME, Long.valueOf(this.latestTime));
        contentValues.put(DBDefinition.CHANNEL_LATEST_MODIFY_TIME, Long.valueOf(this.latestModifyTime));
        InputDraft inputDraft = this.inputDraft;
        if (inputDraft == null) {
            contentValues.put(DBDefinition.CHANNEL_CHAT_DRAFT, this.draft);
        } else {
            try {
                contentValues.put(DBDefinition.CHANNEL_CHAT_DRAFT, JSON.toJSONString(inputDraft));
            } catch (JSONException e) {
                e.printStackTrace();
            }
        }
        contentValues.put(DBDefinition.CHANNEL_CHAT_DRAFT_TIME, Long.valueOf(this.draftTime));
        contentValues.put(DBDefinition.CHANNEL_SETTINGS, this.settings);
        return contentValues;
    }

    public int getViewMaxId() {
        int i = 0;
        for (int i2 = 0; i2 < this.msgList.size(); i2++) {
            if (this.msgList.get(i2).sequenceId > i) {
                i = this.msgList.get(i2).sequenceId;
            }
        }
        return i;
    }

    public int getViewMinId() {
        int i = this.msgList.size() > 0 ? this.msgList.get(0).sequenceId : 0;
        for (int i2 = 0; i2 < this.msgList.size(); i2++) {
            if (this.msgList.get(i2).sequenceId < i) {
                i = this.msgList.get(i2).sequenceId;
            }
        }
        return i;
    }

    public int getDBMaxId() {
        return DBManager.getInstance().getMaxDBSeqId(getChatTable());
    }

    public String getDBLatestId() {
        return DBManager.getInstance().getLatestId(getChatTable());
    }

    public int getDBMinId() {
        return DBManager.getInstance().getMinDBSeqId(getChatTable());
    }

    public boolean canLoadAllNew() {
        return (getNewMsgCount() <= 20 || getNewMsgActualCount() <= 0 || isNotInitedInDB() || this.isLoadingAllNew || this.hasLoadingAllNew) ? false : true;
    }

    public boolean hasAtMeMsg() {
        if (this.isLoadingEarliestAtMeMsg) {
            return false;
        }
        return hasAtMeMsgInChannel();
    }

    public boolean hasUnreadCountrySysMsg() {
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.unreadSystemMsgList;
        return copyOnWriteArrayList != null && copyOnWriteArrayList.size() > 0;
    }

    public boolean hasAtMeMsgInChannel() {
        if (!isCountryOrAllianceChannel()) {
            return false;
        }
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.atMeMsgList;
        if (copyOnWriteArrayList != null && copyOnWriteArrayList.size() > 0) {
            return true;
        }
        int minCreateTime = getMinCreateTime();
        int earliestAtMeMsgCreateTime = getEarliestAtMeMsgCreateTime(minCreateTime);
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "maxCreateTime", Integer.valueOf(minCreateTime), "earliestAtMeMsgTime", Integer.valueOf(earliestAtMeMsgCreateTime));
        return earliestAtMeMsgCreateTime > 0 && earliestAtMeMsgCreateTime < minCreateTime;
    }

    public boolean isNotInitedInDB() {
        return this.prevDBMaxSeqId <= 0;
    }

    public int getServerNewestId() {
        return Math.min(this.serverMinSeqId, getDBMaxId());
    }

    public int getNewMsgMinSeqId() {
        if (isNotInitedInDB()) {
            return this.serverMaxSeqId;
        }
        int i = this.serverMinSeqId;
        int i2 = this.prevDBMaxSeqId;
        return i > i2 ? i : i2 + 1;
    }

    public int getNewMsgMaxSeqId() {
        if (getChannelView() != null) {
            return getChannelView().chatChannel.getMinSeqId() - 1;
        }
        return 0;
    }

    public int getNewMsgCount() {
        return (this.serverMaxSeqId - getNewMsgMinSeqId()) + 1;
    }

    public int getNewMsgActualCount() {
        return (getNewMsgMaxSeqId() - getNewMsgMinSeqId()) + 1;
    }

    public int getServerSectionCount(int i, int i2) {
        if (this.serverMinSeqId == -1 && this.serverMaxSeqId == -1) {
            return 0;
        }
        return (Math.min(Math.max(i, i2), this.serverMaxSeqId) - Math.max(Math.min(i, i2), this.serverMinSeqId)) + 1;
    }

    public ChatTable getChatTable() {
        return ChatTable.createChatTable(this.channelType, this.channelID);
    }

    public void setChannelView(ChannelView channelView) {
        this.channelView = channelView;
    }

    public ChannelView getChannelView() {
        return this.channelView;
    }

    public static String getMembersString(ArrayList<String> arrayList) {
        if (arrayList == null) {
            return "";
        }
        int i = 0;
        String string = "";
        while (i < arrayList.size()) {
            try {
                StringBuilder sb = new StringBuilder();
                sb.append(string);
                sb.append(i > 0 ? AESEncryptionHelper.SEPARATOR : "");
                sb.append(arrayList.get(i));
                string = sb.toString();
            } catch (Exception e) {
                LogUtil.printException(e);
            }
            i++;
        }
        return string;
    }

    public void setMember(boolean z) {
        this.isMember = z;
    }

    public boolean isMember() {
        return this.isMember;
    }

    public boolean getNoMoreDataFlag(int i) {
        return this.serverMinSeqId <= getViewMinId();
    }

    public boolean containCurrentUser() {
        int i = this.channelType;
        if (i == 0 || i == 10) {
            if (StringUtils.isNotEmpty("" + UserManager.getInstance().getCurrentUser().crossFightSrcServerId)) {
                return this.channelID.equals("" + UserManager.getInstance().getCurrentUser().crossFightSrcServerId);
            }
            return this.channelID.equals("" + UserManager.getInstance().getCurrentUser().serverId);
        }
        if (i == 7) {
            if (ChatServiceController.isEatChickenBattle()) {
                return this.channelID.equals(UserManager.getInstance().getCurrentUser().serverId + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + UserManager.getInstance().getCurrentUser().worldId);
            }
            return this.channelID.equals("" + UserManager.getInstance().getCurrentUser().serverId);
        }
        if ((i == 1 || i == 8) && !this.channelID.equals(UserManager.getInstance().getCurrentUser().allianceId)) {
            return false;
        }
        int i2 = this.channelType;
        return !(i2 == 3 || i2 == 11) || this.isMember;
    }

    private boolean isInMailDataList(MailData mailData) {
        CopyOnWriteArrayList<String> copyOnWriteArrayList = this.mailUidList;
        return copyOnWriteArrayList != null && copyOnWriteArrayList.contains(mailData.getUid());
    }

    public void addInLoadMailUidList(String str) {
        if (this.mailUidList == null || !StringUtils.isNotEmpty(str) || this.mailUidList.contains(str)) {
            return;
        }
        this.mailUidList.add(str);
    }

    public void addNewMailData(final MailData mailData) {
        if (mailData.isUserMail() || isInMailDataList(mailData)) {
            return;
        }
        this.mailDataList.add(mailData);
        CopyOnWriteArrayList<String> copyOnWriteArrayList = this.mailUidList;
        if (copyOnWriteArrayList != null) {
            copyOnWriteArrayList.add(mailData.getUid());
        }
        mailData.channel = this;
        SortUtil.getInstance().refreshNewMailListOrder(this.mailDataList);
        if (ChatServiceController.getCurrentActivity() != null) {
            ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.model.ChatChannel.1
                @Override // java.lang.Runnable
                public void run() {
                    ChannelListFragment.onMailDataAdded(mailData);
                }
            });
        }
    }

    private boolean isInMsgList(MsgItem msgItem) {
        if (msgItem != null) {
            try {
                if (msgItem.msg != null) {
                    for (int i = 0; i < this.msgList.size() && this.msgList.get(i) != null && this.msgList.get(i).msg != null; i++) {
                        if (this.msgList.get(i).msg.equals(msgItem.msg)) {
                            if (msgItem.isSelfMsg() && msgItem.isVoiceMessage()) {
                                if (this.msgList.get(i).sendLocalTime == msgItem.sendLocalTime) {
                                    return true;
                                }
                            } else if (this.msgList.get(i).createTime == msgItem.createTime) {
                                return true;
                            }
                        }
                    }
                    return false;
                }
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
        return false;
    }

    private boolean isInUserMailList(MsgItem msgItem) {
        if (msgItem != null && StringUtils.isNotEmpty(msgItem.mailId)) {
            for (int i = 0; i < this.msgList.size(); i++) {
                if (StringUtils.isNotEmpty(this.msgList.get(i).mailId) && this.msgList.get(i).mailId.equals(msgItem.mailId)) {
                    return true;
                }
            }
        }
        return false;
    }

    public boolean addHistoryMsg(MsgItem msgItem) {
        int i;
        int i2;
        int i3 = this.channelType;
        if ((((i3 != 0 && i3 != 7) || msgItem.channelType != this.channelType) && ((i2 = this.channelType) == 0 || i2 == 7)) || isMsgExist(msgItem) || isMsgIgnored(msgItem) || isMsgHide(msgItem) || !isBlock(msgItem)) {
            return false;
        }
        if (msgItem.channelType != 2 && (i = this.firstNewMsgSeqId) > 0 && i == msgItem.sequenceId) {
            if (getNewMsgCount() < 200) {
                msgItem.firstNewMsgState = 1;
            } else {
                msgItem.firstNewMsgState = 2;
            }
        }
        addMsg(msgItem);
        return true;
    }

    public void initChatRoomImage() {
        if (this.chatRoomImageinited) {
            return;
        }
        refreshChatRoomChannelImage();
    }

    public void refreshChatRoomChannelImage() {
        ArrayList<String> arrayList;
        int i = this.channelType;
        if ((i != 3 && i != 11) || this.chatroomHeadImagesLoading || (arrayList = this.memberUidArray) == null || arrayList.size() == 0) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelID", this.channelID);
        ConcurrentHashMap<String, Bitmap> concurrentHashMap = this.chatroomHeadImages;
        if (concurrentHashMap == null) {
            this.chatroomHeadImages = new ConcurrentHashMap<>();
        } else {
            concurrentHashMap.clear();
        }
        this.customPicLoadingCnt = 0;
        this.chatroomHeadImagesLoading = true;
        ArrayList arrayList2 = new ArrayList();
        for (int i2 = 0; i2 < this.memberUidArray.size(); i2++) {
            UserInfo user = UserManager.getInstance().getUser(this.memberUidArray.get(i2));
            if (user != null) {
                arrayList2.add(user);
            }
            if (arrayList2.size() >= 9) {
                break;
            }
        }
        for (int i3 = 0; i3 < arrayList2.size(); i3++) {
            final UserInfo userInfo = (UserInfo) arrayList2.get(i3);
            Bitmap bitmapDecodeResource = BitmapFactory.decodeResource(ChatServiceController.hostActivity.getResources(), ImageUtil.getHeadResId(ChatServiceController.hostActivity, userInfo.headPic));
            if (bitmapDecodeResource != null) {
                this.chatroomHeadImages.put(userInfo.uid, bitmapDecodeResource);
            }
            if (userInfo.isCustomHeadImage()) {
                this.customPicLoadingCnt++;
                if (ChatServiceController.hostActivity != null) {
                    ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.model.ChatChannel.2
                        @Override // java.lang.Runnable
                        public void run() {
                            ImageUtil.getDynamicPic(userInfo.getCustomHeadPicUrl(), userInfo.getCustomHeadPic(), new ImageLoaderListener() { // from class: com.elex.chatservice.model.ChatChannel.2.1
                                @Override // com.elex.chatservice.image.ImageLoaderListener
                                public void onImageLoaded(Bitmap bitmap) {
                                    ChatChannel.this.onCustomImageLoaded(userInfo.uid, bitmap);
                                }
                            });
                        }
                    });
                }
            }
        }
        if (this.customPicLoadingCnt == 0) {
            generateCombinePic();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Removed duplicated region for block: B:7:0x0010 A[Catch: all -> 0x0015, TRY_LEAVE, TryCatch #0 {, blocks: (B:4:0x0003, B:5:0x0008, B:7:0x0010), top: B:13:0x0003 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public synchronized void onCustomImageLoaded(java.lang.String r2, android.graphics.Bitmap r3) {
        /*
            r1 = this;
            monitor-enter(r1)
            if (r3 == 0) goto L8
            java.util.concurrent.ConcurrentHashMap<java.lang.String, android.graphics.Bitmap> r0 = r1.chatroomHeadImages     // Catch: java.lang.Throwable -> L15
            r0.put(r2, r3)     // Catch: java.lang.Throwable -> L15
        L8:
            int r2 = r1.customPicLoadingCnt     // Catch: java.lang.Throwable -> L15
            int r2 = r2 + (-1)
            r1.customPicLoadingCnt = r2     // Catch: java.lang.Throwable -> L15
            if (r2 != 0) goto L13
            r1.generateCombinePic()     // Catch: java.lang.Throwable -> L15
        L13:
            monitor-exit(r1)
            return
        L15:
            r2 = move-exception
            monitor-exit(r1)     // Catch: java.lang.Throwable -> L15
            throw r2
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.ChatChannel.onCustomImageLoaded(java.lang.String, android.graphics.Bitmap):void");
    }

    private void generateCombinePic() {
        this.chatroomHeadImagesLoading = false;
        ArrayList<Bitmap> arrayList = new ArrayList<>();
        for (String str : this.chatroomHeadImages.keySet()) {
            if (StringUtils.isNotEmpty(str) && this.chatroomHeadImages.get(str) != null) {
                arrayList.add(this.chatroomHeadImages.get(str));
            }
        }
        try {
            Bitmap combinedBitmap = CombineBitmapManager.getInstance().getCombinedBitmap(arrayList);
            this.chatRoomBitmap = combinedBitmap;
            if (combinedBitmap == null || !StringUtils.isNotEmpty(this.channelID) || getChatroomHeadPicPath() == null) {
                return;
            }
            BitmapUtil.saveMyBitmap(this.chatRoomBitmap, getChatroomHeadPicPath(), getChatroomHeadPicFile(this.channelID));
            if (this.isMemberUidChanged) {
                this.isMemberUidChanged = false;
                AsyncImageLoader.removeMemoryCache(getChatroomHeadPicPath() + getChatroomHeadPicFile(this.channelID));
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        } catch (OutOfMemoryError e2) {
            e2.printStackTrace();
        }
    }

    public String getChatroomHeadPicPath() {
        return DBHelper.getHeadDirectoryPath(ChatServiceController.hostActivity) + "chatroom/";
    }

    private boolean isMsgExist(MsgItem msgItem) {
        if (msgItem.channelType == 2) {
            return isInMsgList(msgItem);
        }
        return isInMsgList(msgItem);
    }

    private boolean isMsgIgnored(MsgItem msgItem) {
        return (msgItem.channelType == 2 || WebSocketManager.isWebSocketEnabled() || msgItem.sequenceId != -1) ? false : true;
    }

    private boolean isMsgHide(MsgItem msgItem) {
        return ChatServiceController.isAllianceTreasureHiden() && msgItem.isAllianceTreasureMessage() && !msgItem.isNewMsg;
    }

    private void addMsg(MsgItem msgItem) {
        if (msgItem == null || MaskWordManager.isMaskWord(msgItem) || MaskWordManager.isCountryFilter(msgItem)) {
            return;
        }
        msgItem.initNullField();
        addMsgAndSort(msgItem);
        if (msgItem != null && !msgItem.isSelfMsg()) {
            if (isAllianceOrAllianceSysChannel()) {
                UserManager.getInstance().addAllianceLoadUid(msgItem.uid);
            } else if (isCountryOrCountrySysChannel()) {
                UserManager.getInstance().addCountryLoadUid(msgItem.uid);
            }
        }
        initMsg(msgItem);
    }

    public void addDummyMsg(MsgItem msgItem) {
        if (MaskWordManager.isMaskWord(msgItem) || MaskWordManager.isCountryFilter(msgItem)) {
            return;
        }
        if (!isMsgExist(msgItem)) {
            this.msgList.add(msgItem);
        }
        initMsg(msgItem);
    }

    public void replaceDummyMsg(MsgItem msgItem, int i) {
        if (i >= 0 && i < this.msgList.size()) {
            this.msgList.set(i, msgItem);
        }
        initMsg(msgItem);
    }

    private void initMsg(MsgItem msgItem) {
        msgItem.chatChannel = this;
        refreshRenderData();
    }

    private void addMsgAndSort(MsgItem msgItem) {
        if (msgItem == null) {
            return;
        }
        int i = 0;
        for (int i2 = 0; i2 < this.msgList.size(); i2++) {
            try {
                MsgItem msgItem2 = this.msgList.get(i2);
                if (msgItem2 != null) {
                    if (msgItem.createTime <= msgItem2.createTime && !((msgItem.channelType == 3 || msgItem.channelType == 11) && msgItem.createTime == msgItem2.createTime && msgItem.sequenceId > msgItem2.sequenceId)) {
                        break;
                    } else {
                        i = i2 + 1;
                    }
                }
            } catch (Exception e) {
                LogUtil.printException(e);
                return;
            }
        }
        this.msgList.add(i, msgItem);
        if (!msgItem.isSelfMsg() && ((msgItem.channelType == 1 || msgItem.channelType == 0) && msgItem.isAtMeMsg && msgItem.readStatus != 1 && !this.atMeMsgList.contains(msgItem))) {
            this.atMeMsgList.add(msgItem);
        }
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.unreadSystemMsgList;
        if (copyOnWriteArrayList != null) {
            int size = copyOnWriteArrayList.size();
            if (!msgItem.isSelfMsg() && ChatServiceController.countrySysChannelEnable && ((msgItem.channelType == 10 || msgItem.channelType == 0) && msgItem.isNewCountrySystem() && msgItem.readStatus != 1 && !this.unreadSystemMsgList.contains(msgItem))) {
                this.unreadSystemMsgList.add(msgItem);
                if (size == 0 && ChatServiceController.getChatFragment() != null && ChatServiceController.isInNormalOrSysCountryChannel()) {
                    ChatServiceController.getChatFragment().showNewSystemAnimation();
                }
            }
        }
        this.hasMsgInDBStatus = 1;
    }

    public boolean addNewMsg(MsgItem msgItem) {
        int i;
        int i2;
        boolean z = false;
        if (!MaskWordManager.isMaskWord(msgItem) && !MaskWordManager.isCountryFilter(msgItem) && (((((i = this.channelType) == 0 || i == 7) && msgItem.channelType == this.channelType) || ((i2 = this.channelType) != 0 && i2 != 7)) && !isMsgExist(msgItem) && !isMsgIgnored(msgItem) && isBlock(msgItem))) {
            addMsg(msgItem);
            z = true;
            if (isModChannel()) {
                ChannelManager.getInstance().latestModChannelMsg = msgItem.msg;
                ChatChannel modChannel = ChannelManager.getInstance().getModChannel();
                if (modChannel != null && this.unreadCount == 1 && !MaskWordManager.isMaskWord(msgItem) && !MaskWordManager.isCountryFilter(msgItem)) {
                    modChannel.unreadCount++;
                }
            } else if (isMessageChannel()) {
                ChannelManager.getInstance().latestMessageChannelMsg = msgItem.msg;
                ChatChannel messageChannel = ChannelManager.getInstance().getMessageChannel();
                if (messageChannel != null && this.unreadCount == 1 && !MaskWordManager.isMaskWord(msgItem) && !MaskWordManager.isCountryFilter(msgItem)) {
                    messageChannel.unreadCount++;
                }
            } else if (isDriftingBottleChannel()) {
                ChannelManager.getInstance().latestDrfitingBottleChannelMsg = msgItem.msg;
                ChatChannel driftingBottleChannel = ChannelManager.getInstance().getDriftingBottleChannel();
                if (driftingBottleChannel != null && this.unreadCount == 1 && !MaskWordManager.isMaskWord(msgItem) && !MaskWordManager.isCountryFilter(msgItem)) {
                    driftingBottleChannel.unreadCount++;
                }
            } else if (isNearbyChannel()) {
                ChannelManager.getInstance().latestNearbyChannelMsg = msgItem.msg;
                ChatChannel nearbyChannel = ChannelManager.getInstance().getNearbyChannel();
                if (nearbyChannel != null && this.unreadCount == 1 && !MaskWordManager.isMaskWord(msgItem) && !MaskWordManager.isCountryFilter(msgItem)) {
                    nearbyChannel.unreadCount++;
                }
            }
            if (msgItem.isSingleChatCommon() && MsgItem.isSupportSingleChatCommon()) {
                ChannelManager.getInstance().latestMessageChannelMsg = msgItem.parseExtraDialogMsg();
            }
        }
        return z;
    }

    public void clearFirstNewMsg() {
        try {
            if (this.msgList != null) {
                if ((WebSocketManager.isRecieveFromWebSocket(this.channelType) || (WebSocketManager.isWebSocketEnabled() && isNearbyChannel())) && this.wsNewMsgCount > 20) {
                    return;
                }
                this.firstNewMsgSeqId = 0;
                for (int i = 0; i < this.msgList.size(); i++) {
                    MsgItem msgItem = this.msgList.get(i);
                    if (msgItem != null) {
                        msgItem.firstNewMsgState = 0;
                    }
                }
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    @Override // com.elex.chatservice.model.ChannelListItem
    public boolean hasReward() {
        Iterator<MailData> it = this.mailDataList.iterator();
        while (it.hasNext()) {
            if (it.next().hasReward()) {
                return true;
            }
        }
        return false;
    }

    public List<String> getChannelRewardUidArray() {
        ArrayList arrayList = new ArrayList();
        if (this.channelType == 4 && hasSysMailInList()) {
            for (int i = 0; i < this.mailDataList.size(); i++) {
                MailData mailData = this.mailDataList.get(i);
                if (mailData.hasReward() && StringUtils.isNotEmpty(mailData.getUid()) && !arrayList.contains(mailData.getUid())) {
                    arrayList.add(mailData.getUid());
                }
            }
        }
        return arrayList;
    }

    public List<String> getChannelUnreadUidArray() {
        ArrayList arrayList = new ArrayList();
        if (this.channelType == 4 && hasSysMailInList()) {
            for (int i = 0; i < this.mailDataList.size(); i++) {
                MailData mailData = this.mailDataList.get(i);
                if (mailData.isUnread() && StringUtils.isNotEmpty(mailData.getUid()) && !arrayList.contains(mailData.getUid())) {
                    arrayList.add(mailData.getUid());
                }
            }
        }
        return arrayList;
    }

    public List<String> getChannelDeleteUidArray() {
        ArrayList arrayList = new ArrayList();
        int i = this.channelType;
        if (i != 0 && i != 7) {
            if (i != 1 && i != 8 && i != 10) {
                if (i == 2) {
                    if (isMainMsgChannel() && StringUtils.isNotEmpty(this.latestId)) {
                        arrayList.add(this.latestId);
                    } else {
                        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.msgList;
                        if (copyOnWriteArrayList != null && copyOnWriteArrayList.size() > 0) {
                            MsgItem msgItem = this.msgList.get(0);
                            for (int i2 = 1; i2 < this.msgList.size(); i2++) {
                                MsgItem msgItem2 = this.msgList.get(i2);
                                if (msgItem2.createTime > msgItem.createTime) {
                                    msgItem = msgItem2;
                                }
                            }
                            arrayList.add(msgItem.mailId);
                        }
                    }
                } else if (i == 4 && hasSysMailInList()) {
                    for (int i3 = 0; i3 < this.mailDataList.size(); i3++) {
                        MailData mailData = this.mailDataList.get(i3);
                        if (mailData.canDelete() && !mailData.getUid().equals("") && !arrayList.contains(mailData.getUid())) {
                            arrayList.add(mailData.getUid());
                        }
                    }
                }
            }
        }
        return arrayList;
    }

    public boolean cannotOperatedForMuti(int i) {
        boolean z = false;
        if (this.channelType == 4 && hasSysMailInList()) {
            for (int i2 = 0; i2 < this.mailDataList.size(); i2++) {
                MailData mailData = this.mailDataList.get(i2);
                if ((i == 1 && !mailData.canDelete()) || (i == 2 && mailData.hasReward())) {
                    z = true;
                    break;
                }
            }
        }
        return i == 2 ? !z : z;
    }

    public String getChannelRewardTypes() {
        if (this.channelType != 4 || !hasSysMailInList()) {
            return "";
        }
        String str = "";
        for (int i = 0; i < this.mailDataList.size(); i++) {
            MailData mailData = this.mailDataList.get(i);
            if (mailData.hasReward() && mailData.getType() > 0) {
                if (!str.contains("" + mailData.getType())) {
                    str = str.equals("") ? str + mailData.getType() : str + "," + mailData.getType();
                }
            }
        }
        return str;
    }

    public String getChannelDeleteTypes() {
        int i = this.channelType;
        if (i == 0 || i == 7 || i == 1 || i == 8 || i == 10) {
            return "";
        }
        if (i == 2) {
            return "0";
        }
        if (i != 4 || !hasSysMailInList()) {
            return "";
        }
        String str = "";
        for (int i2 = 0; i2 < this.mailDataList.size(); i2++) {
            MailData mailData = this.mailDataList.get(i2);
            if (mailData.canDelete() && mailData.getType() > 0) {
                if (!str.contains("" + mailData.getType())) {
                    str = str.equals("") ? str + mailData.getType() : str + "," + mailData.getType();
                }
            }
        }
        return str;
    }

    public int getMinCreateTime() {
        return getEdgeCreateTime(true);
    }

    public int getMaxCreateTime() {
        return getEdgeCreateTime(false);
    }

    public int getIndexByCreateTime(int i) {
        if (this.msgList == null) {
            return -1;
        }
        for (int i2 = 0; i2 < this.msgList.size(); i2++) {
            if (i == this.msgList.get(i2).createTime) {
                return i2;
            }
        }
        return -1;
    }

    private int getEdgeCreateTime(boolean z) {
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.msgList;
        if (copyOnWriteArrayList != null && copyOnWriteArrayList.size() != 0) {
            if (z && this.msgList.get(0) != null) {
                return this.msgList.get(0).createTime;
            }
            if (this.msgList.get(r3.size() - 1) != null) {
                return this.msgList.get(r3.size() - 1).createTime;
            }
        }
        return 0;
    }

    public int getMinSeqId() {
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.msgList;
        if (copyOnWriteArrayList == null || copyOnWriteArrayList.size() == 0) {
            return 0;
        }
        int i = this.msgList.get(0).sequenceId;
        for (int i2 = 0; i2 < this.msgList.size(); i2++) {
            if (this.msgList.get(i2).sequenceId < i) {
                i = this.msgList.get(i2).sequenceId;
            }
        }
        return i;
    }

    @Override // com.elex.chatservice.model.ChannelListItem
    public boolean isUnread() {
        return this.unreadCount > 0;
    }

    @Override // com.elex.chatservice.model.ChannelListItem
    public long getChannelTime() {
        return this.latestTime;
    }

    public void updateMailList(MailData mailData) {
        if (mailData == null || this.mailDataList == null) {
            return;
        }
        for (int i = 0; i < this.mailDataList.size(); i++) {
            MailData mailData2 = this.mailDataList.get(i);
            if (mailData2 != null && mailData2.getUid().equals(mailData.getUid())) {
                if (StringUtils.isNotEmpty(mailData.nameText)) {
                    mailData2.nameText = mailData.nameText;
                }
                if (StringUtils.isNotEmpty(mailData.contentText)) {
                    mailData2.contentText = mailData.contentText;
                    return;
                }
                return;
            }
        }
    }

    public MailData getLatestMailData() {
        if (StringUtils.isEmpty(this.latestId)) {
            String sysMailChannelLatestId = DBManager.getInstance().getSysMailChannelLatestId(this.channelID);
            if (StringUtils.isNotEmpty(sysMailChannelLatestId)) {
                this.latestId = sysMailChannelLatestId;
            }
        }
        if (StringUtils.isNotEmpty(this.latestId)) {
            MailData sysMailByID = DBManager.getInstance().getSysMailByID(this.latestId);
            if (sysMailByID != null) {
                return sysMailByID;
            }
            return null;
        }
        if (!hasSysMailInList()) {
            return null;
        }
        MailData mailData = this.mailDataList.get(r0.size() - 1);
        if (mailData != null) {
            return mailData;
        }
        return null;
    }

    public void markAsRead() {
        ChatChannel nearbyChannel;
        if (this.unreadCount > 0) {
            this.unreadCount = 0;
            this.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
            ChannelManager.getInstance().calulateAllChannelUnreadNum();
            DBManager.getInstance().updateChannel(this);
            int i = this.channelType;
            if ((i == 3 || i == 11) && ChannelManager.getInstance().hasNewestUserChat(this.channelID)) {
                ChannelManager.getInstance().getNewUserChatChannelId();
            }
            ChannelManager.getInstance().postMainChannelChangedToGame(this);
            if (!isNearbyChannel() || (nearbyChannel = ChannelManager.getInstance().getNearbyChannel()) == null) {
                return;
            }
            nearbyChannel.unreadCount--;
            if (nearbyChannel.unreadCount < 0) {
                nearbyChannel.unreadCount = 0;
            }
        }
    }

    public void hideSpecialMsg() {
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList;
        List<MsgItem> list;
        if (!ChatServiceController.isAllianceTreasureHiden() || (copyOnWriteArrayList = this.msgList) == null || copyOnWriteArrayList.size() <= 0 || (list = this.hideMsgItemList) == null || list.size() <= 0) {
            return;
        }
        for (int i = 0; i < this.hideMsgItemList.size(); i++) {
            MsgItem msgItem = this.hideMsgItemList.get(i);
            if (msgItem != null && this.msgList.contains(msgItem)) {
                this.msgList.remove(msgItem);
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "hide item:" + msgItem.msg);
            }
        }
    }

    public MailData getMonsterMailData() {
        MailData mailData;
        MonsterMailContents monsterMailContents;
        if (!StringUtils.isNotEmpty(this.channelID) || !this.channelID.equals(MailManager.CHANNELID_MONSTER) || !hasSysMailInList() || (mailData = this.mailDataList.get(0)) == null) {
            return null;
        }
        ArrayList arrayList = new ArrayList();
        int i = 0;
        for (int i2 = 0; i2 < this.mailDataList.size(); i2++) {
            MailData mailDataContent = this.mailDataList.get(i2);
            if (mailDataContent != null) {
                if (!mailDataContent.hasMailOpend) {
                    mailDataContent.setNeedParseByForce(true);
                    mailDataContent = MailManager.getInstance().parseMailDataContent(mailDataContent);
                }
                if (mailDataContent instanceof MonsterMailData) {
                    MonsterMailData monsterMailData = (MonsterMailData) mailDataContent;
                    if (monsterMailData.isUnread()) {
                        i++;
                    }
                    if (monsterMailData.getMonster() != null && monsterMailData.getMonster().size() > 0 && (monsterMailContents = monsterMailData.getMonster().get(0)) != null && !arrayList.contains(monsterMailContents)) {
                        arrayList.add(monsterMailContents);
                    }
                }
            }
        }
        MonsterMailData monsterMailData2 = new MonsterMailData();
        monsterMailData2.setMailData(mailData);
        monsterMailData2.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
        monsterMailData2.setUnread(i);
        monsterMailData2.setMonster(arrayList);
        return monsterMailData2;
    }

    public MailData getNewWorldBossMailData() {
        MailData mailData;
        NewWorldBossMailContents newWorldBossMailContents;
        if (!StringUtils.isNotEmpty(this.channelID) || !this.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS) || !hasSysMailInList() || (mailData = this.mailDataList.get(0)) == null) {
            return null;
        }
        ArrayList arrayList = new ArrayList();
        int i = 0;
        for (int i2 = 0; i2 < this.mailDataList.size(); i2++) {
            MailData mailDataContent = this.mailDataList.get(i2);
            if (mailDataContent != null) {
                if (!mailDataContent.hasMailOpend) {
                    mailDataContent.setNeedParseByForce(true);
                    mailDataContent = MailManager.getInstance().parseMailDataContent(mailDataContent);
                }
                if (mailDataContent instanceof NewWorldBossMailData) {
                    NewWorldBossMailData newWorldBossMailData = (NewWorldBossMailData) mailDataContent;
                    if (newWorldBossMailData.isUnread()) {
                        i++;
                    }
                    if (newWorldBossMailData.getWorldbosslist() != null && newWorldBossMailData.getWorldbosslist().size() > 0 && (newWorldBossMailContents = newWorldBossMailData.getWorldbosslist().get(0)) != null && !arrayList.contains(newWorldBossMailContents)) {
                        arrayList.add(newWorldBossMailContents);
                    }
                }
            }
        }
        NewWorldBossMailData newWorldBossMailData2 = new NewWorldBossMailData();
        newWorldBossMailData2.setMailData(mailData);
        newWorldBossMailData2.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
        newWorldBossMailData2.setUnread(i);
        newWorldBossMailData2.setWorldbosslist(arrayList);
        return newWorldBossMailData2;
    }

    public MailData getResourceMailData() {
        MailData mailData;
        ResourceMailContents resourceMailContents;
        if (!StringUtils.isNotEmpty(this.channelID) || !this.channelID.equals(MailManager.CHANNELID_RESOURCE) || !hasSysMailInList() || (mailData = this.mailDataList.get(0)) == null) {
            return null;
        }
        ArrayList arrayList = new ArrayList();
        int i = 0;
        for (int i2 = 0; i2 < this.mailDataList.size(); i2++) {
            MailData mailDataContent = this.mailDataList.get(i2);
            if (mailDataContent != null) {
                if (!mailDataContent.hasMailOpend) {
                    mailDataContent.setNeedParseByForce(true);
                    mailDataContent = MailManager.getInstance().parseMailDataContent(mailDataContent);
                }
                if (mailDataContent instanceof ResourceMailData) {
                    ResourceMailData resourceMailData = (ResourceMailData) mailDataContent;
                    if (resourceMailData.isUnread()) {
                        i++;
                    }
                    if (resourceMailData.getCollect() != null && resourceMailData.getCollect().size() > 0 && (resourceMailContents = resourceMailData.getCollect().get(0)) != null && !arrayList.contains(resourceMailContents)) {
                        arrayList.add(resourceMailContents);
                    }
                }
            }
        }
        ResourceMailData resourceMailData2 = new ResourceMailData();
        resourceMailData2.setMailData(mailData);
        resourceMailData2.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
        resourceMailData2.setUnread(i);
        resourceMailData2.setCollect(arrayList);
        return resourceMailData2;
    }

    public MailData getKnightMailData() {
        MailData mailData;
        BattleMailContents battleMailContents;
        if (!StringUtils.isNotEmpty(this.channelID) || !this.channelID.equals(MailManager.CHANNELID_KNIGHT) || !hasSysMailInList() || (mailData = this.mailDataList.get(0)) == null) {
            return null;
        }
        ArrayList arrayList = new ArrayList();
        int i = 0;
        int i2 = 0;
        for (int i3 = 0; i3 < this.mailDataList.size(); i3++) {
            MailData mailDataContent = this.mailDataList.get(i3);
            if (mailDataContent != null) {
                if (i == 0 && mailDataContent.isLock()) {
                    i = 1;
                }
                if (!mailDataContent.hasMailOpend) {
                    mailDataContent.setNeedParseByForce(true);
                    mailDataContent = MailManager.getInstance().parseMailDataContent(mailDataContent);
                }
                if (mailDataContent instanceof BattleMailData) {
                    BattleMailData battleMailData = (BattleMailData) mailDataContent;
                    if (battleMailData.isUnread()) {
                        i2++;
                    }
                    if (battleMailData.getKnight() != null && battleMailData.getKnight().size() > 0 && (battleMailContents = battleMailData.getKnight().get(0)) != null && !arrayList.contains(battleMailContents)) {
                        arrayList.add(battleMailContents);
                    }
                }
            }
        }
        BattleMailData battleMailData2 = new BattleMailData();
        battleMailData2.setMailData(mailData);
        battleMailData2.setIsKnightMail(true);
        battleMailData2.setHasParseForKnight(true);
        battleMailData2.setSave(i);
        battleMailData2.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
        battleMailData2.setUnread(i2);
        battleMailData2.setKnight(arrayList);
        battleMailData2.setContents("");
        battleMailData2.setDetail(null);
        return battleMailData2;
    }

    public MailData getResourceHelpMailData() {
        MailData mailData;
        ResourceHelpMailContents resourceHelpMailContents;
        if (!StringUtils.isNotEmpty(this.channelID) || !this.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP) || !hasSysMailInList() || (mailData = this.mailDataList.get(0)) == null) {
            return null;
        }
        ArrayList arrayList = new ArrayList();
        int i = 0;
        for (int i2 = 0; i2 < this.mailDataList.size(); i2++) {
            MailData mailDataContent = this.mailDataList.get(i2);
            if (mailDataContent != null) {
                if (!mailDataContent.hasMailOpend) {
                    mailDataContent.setNeedParseByForce(true);
                    mailDataContent = MailManager.getInstance().parseMailDataContent(mailDataContent);
                }
                if (mailDataContent instanceof ResourceHelpMailData) {
                    ResourceHelpMailData resourceHelpMailData = (ResourceHelpMailData) mailDataContent;
                    if (resourceHelpMailData.isUnread()) {
                        i++;
                    }
                    if (resourceHelpMailData.getCollect() != null && resourceHelpMailData.getCollect().size() > 0 && (resourceHelpMailContents = resourceHelpMailData.getCollect().get(0)) != null && !arrayList.contains(resourceHelpMailContents)) {
                        arrayList.add(resourceHelpMailContents);
                    }
                }
            }
        }
        ResourceHelpMailData resourceHelpMailData2 = new ResourceHelpMailData();
        resourceHelpMailData2.setMailData(mailData);
        resourceHelpMailData2.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
        resourceHelpMailData2.setUnread(i);
        resourceHelpMailData2.setCollect(arrayList);
        return resourceHelpMailData2;
    }

    public void setUnreadCount(int i) {
        this.unreadCount = i;
        DBManager.getInstance().updateChannel(this);
    }

    public boolean isCountryChannel() {
        return this.channelType == 0;
    }

    public boolean isInSaCampChannel() {
        return this.channelID.equals(ChatServiceController.saCampId);
    }

    public boolean isInSectForceChannel() {
        return UserManager.getInstance().getCurrentUser() != null && this.channelID.equals(UserManager.getInstance().getCurrentUser().sectForceId);
    }

    public boolean isBattleChannel() {
        return this.channelType == 7;
    }

    public boolean isAllianceChannel() {
        return this.channelType == 1;
    }

    public boolean isAllianceOrAllianceSysChannel() {
        return isAllianceChannel() || isAllianceSysChannel();
    }

    public boolean isCountryOrCountrySysChannel() {
        return isCountryChannel() || isCountrySysChannel();
    }

    public boolean isCountryOrAllianceChannel() {
        return isCountryOrCountrySysChannel() || isAllianceOrAllianceSysChannel();
    }

    public boolean isSaCampChannel() {
        return isInSaCampChannel();
    }

    public boolean isSectForceChannel() {
        return isInSectForceChannel();
    }

    public boolean isInChatChannel() {
        int i;
        int i2 = this.channelType;
        return i2 == 0 || ChannelUtils.isRandomChat(i2) || (i = this.channelType) == 1 || i == 8 || i == 10 || i == 7;
    }

    public boolean isAllianceSysChannel() {
        return this.channelType == 8;
    }

    public boolean isCountrySysChannel() {
        return this.channelType == 10;
    }

    public boolean isCustomChannelNeedSendLatestMsg() {
        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
        return isUserChannelType() && localConfig != null && this.channelType == localConfig.getCustomChannelType() && StringUtils.isNotEmpty(localConfig.getCustomChannelId()) && this.channelID.equals(localConfig.getCustomChannelId());
    }

    public boolean isModChannel() {
        return this.channelType == 2 && StringUtils.isNotEmpty(this.channelID) && this.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD) && !this.channelID.equals(MailManager.CHANNELID_MOD);
    }

    public boolean isMessageChannel() {
        int i;
        return (this.channelType == 2 && StringUtils.isNotEmpty(this.channelID) && isNotMainMsgChannel() && !this.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD) && !this.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE) && !this.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY)) || (i = this.channelType) == 3 || i == 11;
    }

    public boolean isDriftingBottleChannel() {
        return this.channelType == 2 && StringUtils.isNotEmpty(this.channelID) && this.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE) && !this.channelID.equals(MailManager.CHANNELID_DRIFTING_BOTTLE);
    }

    public boolean canUserChannelShow() {
        return hasSwitchUserChannel() || isNotSwitchUserChat();
    }

    public boolean hasSwitchUserChannel() {
        return (isDriftingBottleChannel() && MailManager.isDriftingBottleEnable) || (isNearbyChannel() && MailManager.nearbyEnable);
    }

    public boolean isNotSwitchUserChat() {
        return (isDriftingBottleChannel() || isNearbyChannel()) ? false : true;
    }

    public boolean isNearbyChannel() {
        return this.channelType == 2 && StringUtils.isNotEmpty(this.channelID) && this.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY) && !this.channelID.equals(MailManager.CHANNELID_NEAR_BY);
    }

    public boolean isTempDriftBottleChannel() {
        return StringUtils.isNotEmpty(this.settings) && this.settings.equals("0");
    }

    public boolean isUserChannelType() {
        return ChannelManager.isUserChannelType(this.channelType) && isNotMainMsgChannel();
    }

    public boolean isUserOrChatRoomChannel() {
        int i;
        return (this.channelType == 2 && StringUtils.isNotEmpty(this.channelID) && isNotMainMsgChannel()) || (i = this.channelType) == 3 || i == 11;
    }

    public boolean isUserMailChannel() {
        return this.channelType == 2 && !this.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD) && DBManager.getInstance().isUserMailExistDifferentType(getChatTable());
    }

    public boolean isUserChatChannel() {
        return this.channelType == 2 && StringUtils.isNotEmpty(this.channelID) && isNotMainMsgChannel();
    }

    public String getLatestId() {
        if (StringUtils.isNotEmpty(this.channelID)) {
            return DBManager.getInstance().getSysMailChannelLatestId(this.channelID);
        }
        return "";
    }

    public long getLatestTime() {
        if (!StringUtils.isNotEmpty(this.channelID)) {
            return 0L;
        }
        if (this.channelType == 4) {
            return DBManager.getInstance().getSysMailChannelLatestTime(this.channelID);
        }
        return DBManager.getInstance().getChatLatestTime(getChatTable());
    }

    public long getFirstTime() {
        if (!StringUtils.isNotEmpty(this.channelID)) {
            return 0L;
        }
        if (this.channelType == 4) {
            return DBManager.getInstance().getSysMailChannelFirstTime(this.channelID);
        }
        return DBManager.getInstance().getChatFirstTime(getChatTable());
    }

    public boolean hasNoItemInChannel() {
        if (ChatServiceController.isNewMailUIEnable && ((this.channelType == 4 && StringUtils.isNotEmpty(this.channelID) && !isDialogChannel()) || (this.channelType == 2 && isMainMsgChannel()))) {
            return false;
        }
        return (ChannelManager.isUserChannelType(this.channelType) && !hasMsgItemInDB()) || (this.channelType == 4 && !hasMailDataInDB());
    }

    public boolean hasSysMailInList() {
        List<MailData> list = this.mailDataList;
        return list != null && list.size() > 0;
    }

    public void clearAllSysMail() {
        if (hasSysMailInList()) {
            boolean z = false;
            for (int i = 0; i < this.mailDataList.size(); i++) {
                MailData mailData = this.mailDataList.get(i);
                if (mailData != null && StringUtils.isNotEmpty(mailData.getUid())) {
                    DBManager.getInstance().deleteSysMail(this, mailData.getUid());
                    if (!z && mailData.getType() == 8) {
                        z = true;
                    }
                }
            }
            if (z) {
                DBManager.getInstance().getDetectMailInfo();
            }
            this.mailDataList.clear();
            this.mailUidList.clear();
        }
        this.unreadCount = 0;
        ChannelListFragment.onChannelRefresh();
        this.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
        this.calculateSysMailCountInDB = false;
        this.calculateUnreadSysMailCountInDB = false;
        ChannelManager.getInstance().deleteChannel(this);
    }

    public void resetMsgChannel() {
        this.initLoaded = false;
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.msgList;
        if (copyOnWriteArrayList != null && copyOnWriteArrayList.size() > 0) {
            this.msgList.clear();
        }
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList2 = this.atMeMsgList;
        if (copyOnWriteArrayList2 != null && copyOnWriteArrayList2.size() > 0) {
            this.atMeMsgList.clear();
        }
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList3 = this.unreadSystemMsgList;
        if (copyOnWriteArrayList3 != null && copyOnWriteArrayList3.size() > 0) {
            this.unreadSystemMsgList.clear();
        }
        if (isAllianceOrAllianceSysChannel()) {
            UserManager.getInstance().resetAllianceCurrentLoadUid();
        } else if (isCountryOrCountrySysChannel()) {
            UserManager.getInstance().resetCountryCurrentLoadUid();
        }
        LogUtil.printVariables(4, LogUtil.TAG_CORE, "resetMsgChannel", Boolean.valueOf(this.initLoaded));
    }

    public void setAtMeMsgReaded(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "minCreateTime", Integer.valueOf(i));
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.atMeMsgList;
        if (copyOnWriteArrayList != null && copyOnWriteArrayList.size() > 0) {
            for (MsgItem msgItem : this.atMeMsgList) {
                if (msgItem != null && msgItem.createTime >= i) {
                    msgItem.readStatus = 1;
                }
            }
            this.atMeMsgList.clear();
        }
        DBManager.getInstance().setAtMeMsgReaded(getChatTable(), i);
        if (ChatServiceController.getCurrentActivity() != null) {
            ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.model.ChatChannel.3
                @Override // java.lang.Runnable
                public void run() {
                    if (ChatServiceController.getChatFragment() != null) {
                        ChatServiceController.getChatFragment().refreshToolTip();
                    }
                }
            });
        }
    }

    public void removeFromAtMeList(MsgItem msgItem) {
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.atMeMsgList;
        if (copyOnWriteArrayList == null || copyOnWriteArrayList.size() <= 0 || !this.atMeMsgList.contains(msgItem)) {
            return;
        }
        this.atMeMsgList.remove(msgItem);
    }

    public void removeFromCountrySysUnreadList(MsgItem msgItem) {
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.unreadSystemMsgList;
        if (copyOnWriteArrayList == null || copyOnWriteArrayList.size() <= 0 || !this.unreadSystemMsgList.contains(msgItem)) {
            return;
        }
        this.unreadSystemMsgList.remove(msgItem);
    }

    public void loadMoreMsg() {
        this.initLoaded = true;
        LogUtil.printVariables(4, LogUtil.TAG_CORE, "initLoaded", true);
        ChannelManager.getInstance().loadMoreMsgFromDB(this, -1, -1, getMinCreateTime(), true);
    }

    public boolean hasInitLoaded() {
        return this.initLoaded || this.msgList.size() > 0;
    }

    public boolean hasMsgItemInDB() {
        int i = this.channelType;
        if (i == 2 || i == 3 || i == 11) {
            return this.latestTime != -1;
        }
        if (this.hasMsgInDBStatus == 0) {
            this.hasMsgInDBStatus = DBManager.getInstance().hasMsgItemInTable(getChatTable()) ? 1 : 2;
        }
        return this.hasMsgInDBStatus == 1;
    }

    public boolean hasMessage() {
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList = this.msgList;
        if (copyOnWriteArrayList != null && !copyOnWriteArrayList.isEmpty()) {
            return true;
        }
        if (this.hasMsgInDBStatus == 0) {
            this.hasMsgInDBStatus = DBManager.getInstance().hasMsgItemInTable(getChatTable()) ? 1 : 2;
        }
        return this.hasMsgInDBStatus == 1;
    }

    public int getEarliestAtMeMsgCreateTime(int i) {
        if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OPT)) {
            if (this.earliestAtMeMsgCreateTime < i) {
                int earlistAtMeMsgCreateTime = DBManager.getInstance().getEarlistAtMeMsgCreateTime(getChatTable(), i);
                if (earlistAtMeMsgCreateTime > 0) {
                    i = earlistAtMeMsgCreateTime;
                }
                this.earliestAtMeMsgCreateTime = i;
            }
        } else {
            this.earliestAtMeMsgCreateTime = DBManager.getInstance().getEarlistAtMeMsgCreateTime(getChatTable(), i);
        }
        return this.earliestAtMeMsgCreateTime;
    }

    public void resetHasMsgItemInDB() {
        this.hasMsgInDBStatus = 0;
    }

    public boolean hasMailDataInDB() {
        return DBManager.getInstance().hasMailDataInDB(this.channelID);
    }

    public boolean hasMailDataInDBByType(int i) {
        return DBManager.getInstance().hasMailDataInDBByType(this.channelID, i);
    }

    public List<String> getMailUidArrayByConfigType(int i) {
        ArrayList arrayList = new ArrayList();
        ArrayList<MailData> sysMailFromDB = DBManager.getInstance().getSysMailFromDB(this.channelID, i);
        if (sysMailFromDB != null && sysMailFromDB.size() > 0) {
            for (int i2 = 0; i2 < sysMailFromDB.size(); i2++) {
                MailData mailData = sysMailFromDB.get(i2);
                if (StringUtils.isNotEmpty(mailData.getUid()) && !arrayList.contains(mailData.getUid())) {
                    arrayList.add(mailData.getUid());
                }
            }
        }
        return arrayList;
    }

    public String getMailUidsByConfigType(int i) {
        List<String> mailUidArrayByConfigType = getMailUidArrayByConfigType(i);
        if (mailUidArrayByConfigType != null && mailUidArrayByConfigType.size() > 0) {
            return ChannelListFragment.getUidsByArray(mailUidArrayByConfigType);
        }
        return "";
    }

    public List<String> getUnreadMailUids() {
        if (this.unreadMailUids == null) {
            this.unreadMailUids = getMailUidArrayByConfigType(1);
        }
        return this.unreadMailUids;
    }

    public List<String> getRewardMailUids() {
        if (this.rewardMailUids == null) {
            this.rewardMailUids = getMailUidArrayByConfigType(4);
        }
        return this.rewardMailUids;
    }

    public void updateMailStatus(MailData mailData) {
        if (mailData == null || StringUtils.isEmpty(mailData.getUid())) {
            return;
        }
        List<String> list = this.unreadMailUids;
        if (list != null && list.contains(mailData.getUid()) && !mailData.isUnread()) {
            this.unreadMailUids.remove(mailData.getUid());
        }
        List<String> list2 = this.rewardMailUids;
        if (list2 != null && list2.contains(mailData.getUid()) && StringUtils.isNotEmpty(mailData.getRewardId()) && mailData.getRewardStatus() == 1) {
            this.rewardMailUids.remove(mailData.getUid());
        }
    }

    public void getTimeNeedShowMsgIndex() {
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList;
        if (this.channelType == 4 || (copyOnWriteArrayList = this.msgList) == null || copyOnWriteArrayList.size() <= 0) {
            return;
        }
        List<Integer> list = this.msgTimeIndexArray;
        if (list == null) {
            this.msgTimeIndexArray = new ArrayList();
        } else {
            list.clear();
        }
        int i = 0;
        for (int i2 = 0; i2 < this.msgList.size(); i2++) {
            MsgItem msgItem = this.msgList.get(i2);
            if (msgItem.createTime - i > 300) {
                i = msgItem.createTime;
                this.msgTimeIndexArray.add(Integer.valueOf(i2));
            }
        }
    }

    public void getLoadedTimeNeedShowMsgIndex(int i) {
        CopyOnWriteArrayList<MsgItem> copyOnWriteArrayList;
        if (this.channelType == 4 || (copyOnWriteArrayList = this.msgList) == null || copyOnWriteArrayList.size() <= 0) {
            return;
        }
        List<Integer> list = this.msgTimeIndexArray;
        if (list == null) {
            getTimeNeedShowMsgIndex();
            return;
        }
        if (list.size() > 0) {
            this.msgTimeIndexArray.remove((Object) 0);
        }
        for (int i2 = 0; i2 < this.msgTimeIndexArray.size(); i2++) {
            Integer num = this.msgTimeIndexArray.get(i2);
            if (num != null) {
                this.msgTimeIndexArray.set(i2, Integer.valueOf(num.intValue() + i));
            }
        }
        int i3 = 0;
        for (int i4 = 0; i4 < this.msgList.size() && i4 < i + 1; i4++) {
            MsgItem msgItem = this.msgList.get(i4);
            if (msgItem.createTime - i3 > 300) {
                i3 = msgItem.createTime;
                this.msgTimeIndexArray.add(Integer.valueOf(i4));
            }
        }
    }

    public List<Integer> getMsgIndexArrayForTimeShow() {
        return this.msgTimeIndexArray;
    }

    public void querySysMailCountFromDB() {
        this.sysMailCountInDB = ChannelManager.getInstance().getSysMailDBCount(this);
    }

    public void updateSysMailCountFromDB(int i) {
        int i2 = this.sysMailCountInDB;
        if (i2 <= 0 || i2 + i < 0) {
            querySysMailCountFromDB();
        } else {
            this.sysMailCountInDB = i2 + i;
        }
    }

    public int getSysMailCountInDB() {
        if (!this.calculateSysMailCountInDB) {
            querySysMailCountFromDB();
        }
        return this.sysMailCountInDB;
    }

    public void queryUnreadSysMailCountFromDB() {
        this.sysUnreadMailCountInDB = ChannelManager.getInstance().getUnreadSysMailDBCount(this);
    }

    public void updateUnreadSysMailCountFromDB(int i) {
        int i2 = this.sysUnreadMailCountInDB;
        if (i2 <= 0 || i2 + i < 0) {
            queryUnreadSysMailCountFromDB();
        } else {
            this.sysUnreadMailCountInDB = i2 + i;
        }
    }

    public int getUnreadSysMailCountInDB() {
        if (!this.calculateUnreadSysMailCountInDB) {
            queryUnreadSysMailCountFromDB();
        }
        return this.sysUnreadMailCountInDB;
    }

    public boolean isDialogChannel() {
        return StringUtils.isNotEmpty(this.channelID) && (this.channelID.equals(MailManager.CHANNELID_RESOURCE) || this.channelID.equals(MailManager.CHANNELID_KNIGHT) || this.channelID.equals(MailManager.CHANNELID_MONSTER) || this.channelID.equals(MailManager.CHANNELID_REPUTATION) || this.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS));
    }

    public boolean isMainMsgChannel() {
        return ChannelManager.isMainMsgChannel(this.channelID);
    }

    public boolean isNotMainMsgChannel() {
        return ChannelManager.isNotMsgChannel(this.channelID);
    }

    public boolean isRewardAllChannel() {
        return StringUtils.isNotEmpty(this.channelID) && (this.channelID.equals("alliance") || this.channelID.equals(MailManager.CHANNELID_STUDIO) || this.channelID.equals(MailManager.CHANNELID_SYSTEM) || this.channelID.equals("event"));
    }

    @Override // java.lang.Comparable
    public int compareTo(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return -1;
        }
        if (isMessageChannel() && chatChannel.isMessageChannel()) {
            long j = chatChannel.latestTime - this.latestTime;
            if (j > 0) {
                return 1;
            }
            if (j < 0) {
                return -1;
            }
        }
        return 0;
    }

    public boolean isAllAllianceMailChannel() {
        return this.channelType == 2 && StringUtils.isNotEmpty(this.channelID) && StringUtils.isNotEmpty(UserManager.getInstance().getCurrentUserId()) && this.channelID.equals(UserManager.getInstance().getCurrentUserId());
    }

    public boolean isRandomChatRoomChannel() {
        return ChannelUtils.isRandomChat(this.channelType);
    }

    public boolean needNotSaveDB() {
        return isRandomChatRoomChannel();
    }

    public MailData getSysMailByUid(String str) {
        if (!StringUtils.isNotEmpty(str)) {
            return null;
        }
        List<MailData> list = this.mailDataList;
        if (list != null && list.size() > 0) {
            for (MailData mailData : this.mailDataList) {
                if (mailData != null && StringUtils.isNotEmpty(mailData.getUid()) && mailData.getUid().equals(str)) {
                    return mailData;
                }
            }
            return null;
        }
        MailData sysMailByID = DBManager.getInstance().getSysMailByID(str);
        if (sysMailByID != null) {
            return MailManager.getInstance().parseMailDataContent(sysMailByID);
        }
        return null;
    }

    private boolean isBlock(MsgItem msgItem) {
        if (SwitchUtils.modBlockAllEnable) {
            return !UserManager.getInstance().isInRestrictList(msgItem.uid, 1);
        }
        return !UserManager.getInstance().isInRestrictList(msgItem.uid, 1) || isModInCountry(msgItem);
    }

    public boolean isModInCountry(MsgItem msgItem) {
        return (UserManager.getInstance().getCurrentUser().mGmod == 2 || UserManager.getInstance().getCurrentUser().mGmod == 4 || UserManager.getInstance().getCurrentUser().mGmod == 5) && (msgItem.channelType == 0 || msgItem.channelType == 1);
    }

    public void setTeamMember(KnightRooms knightRooms) {
        this.helper.setTeamMember(knightRooms);
    }

    public void setTeamMember(RoomInfoPush roomInfoPush) {
        this.helper.setTeamMember(roomInfoPush);
    }

    public String[] getTeamReceiveUserArray() {
        return this.helper.getTeamReceiveUserArray();
    }
}
