package com.elex.chatservice.model;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.model.mail.allianceapply.AllianceApplyMailData;
import com.elex.chatservice.model.mail.allianceinvite.AllianceInviteMailData;
import com.elex.chatservice.model.mail.alliancekickout.AllianceKickOutMailData;
import com.elex.chatservice.model.mail.battle.BattleMailContents;
import com.elex.chatservice.model.mail.battle.BattleMailData;
import com.elex.chatservice.model.mail.detectreport.DetectReportMailData;
import com.elex.chatservice.model.mail.inviteteleport.InviteTeleportMailData;
import com.elex.chatservice.model.mail.monster.MonsterMailContents;
import com.elex.chatservice.model.mail.monster.MonsterMailData;
import com.elex.chatservice.model.mail.newworldboss.NewWorldBossMailContents;
import com.elex.chatservice.model.mail.newworldboss.NewWorldBossMailData;
import com.elex.chatservice.model.mail.ocupy.OcupyMailData;
import com.elex.chatservice.model.mail.refuseallreply.RefuseAllReplyMailData;
import com.elex.chatservice.model.mail.reputation.ReputationMailData;
import com.elex.chatservice.model.mail.resouce.ResourceMailContents;
import com.elex.chatservice.model.mail.resouce.ResourceMailData;
import com.elex.chatservice.model.mail.resourcehelp.ResourceHelpMailData;
import com.elex.chatservice.model.mail.worldboss.WorldBossMailData;
import com.elex.chatservice.model.mail.worldexplore.WorldExploreMailData;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.IAnalyticTracker;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.view.ChannelListFragment;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class MailManager {
    public static final int ALL_SERVICE = 13;
    public static final int ActBossTile = 15;
    public static final int ActBossTileRange = 17;
    public static final int Alliance_Tree = 42;
    public static final int Alliance_TreeRange = 43;
    public static final int Armory = 26;
    public static final int Armory_Range = 27;
    public static final int Barbarian = 44;
    public static final int Barbarian_Range = 45;
    public static final int Barracks = 34;
    public static final int Barracks_Range = 35;
    public static final int BattleTile = 5;
    public static final int BessingTower = 31;
    public static final String CHANNELID_ALLIANCE = "alliance";
    public static final String CHANNELID_DRAGON_TOWER = "dragonTower";
    public static final String CHANNELID_DRIFTING_BOTTLE = "driftingbottle";
    public static final String CHANNELID_EVENT = "event";
    public static final String CHANNELID_FIGHT = "fight";
    public static final String CHANNELID_KNIGHT = "knight";
    public static final String CHANNELID_MESSAGE = "message";
    public static final String CHANNELID_MOD = "mod";
    public static final String CHANNELID_MONSTER = "monster";
    public static final String CHANNELID_NEAR_BY = "nearby";
    public static final String CHANNELID_NEW_WORLD_BOSS = "newworldboss";
    public static final String CHANNELID_NOTICE = "notice";
    public static final String CHANNELID_RECYCLE_BIN = "recyclebin";
    public static final String CHANNELID_REPUTATION = "reputation";
    public static final String CHANNELID_RESOURCE = "resource";
    public static final String CHANNELID_RESOURCE_HELP = "resourcehelp";
    public static final String CHANNELID_STUDIO = "studio";
    public static final String CHANNELID_SYSTEM = "system";
    public static final int CHATROOM_EXPRESSION = 47;
    public static final int CHAT_ROOM = 31;
    public static final int CHAT_ROOM_AUDIO = 41;
    public static final int CampTile = 2;
    public static final int CityRange = 8;
    public static final int CityTile = 1;
    public static final int Crystal = 24;
    public static final int Crystal_Range = 25;
    public static final int DragonTower = 33;
    public static final int FieldMonster = 9;
    public static final int ITEM_BG_COLOR_ALLIANCE = -13080257;
    public static final int ITEM_BG_COLOR_BATTLE = -8050648;
    public static final int ITEM_BG_COLOR_MESSAGE = -13746855;
    public static final int ITEM_BG_COLOR_STUDIO = -12631739;
    public static final int ITEM_BG_COLOR_SYSTEM = -8430573;
    public static final int KingTile = 4;
    public static final int Little_Crystal = 41;
    public static final int MAILTAB_FIGHT = 4;
    public static final int MAILTAB_MOD = 5;
    public static final int MAILTAB_NOTICE = 2;
    public static final int MAILTAB_STUDIO = 3;
    public static final int MAILTAB_SYSTEM = 1;
    public static final int MAILTAB_USER = 0;
    public static final int MAIL_ACTIVITY = 32;
    public static final int MAIL_ALLIANCEAPPLY = 25;
    public static final int MAIL_ALLIANCEINVITE = 17;
    public static final int MAIL_ALLIANCE_BOSS = 48;
    public static final int MAIL_ALLIANCE_KICKOUT = 27;
    public static final int MAIL_ALLIANCE_OFFICER = 36;
    public static final int MAIL_ALLIANCE_PACKAGE = 34;
    public static final int MAIL_ALLIANCE_RANKCHANGE = 35;
    public static final int MAIL_ATTACKMONSTER = 18;
    public static final int MAIL_AUDIO_OTHER_SEND = 38;
    public static final int MAIL_AUDIO_SELF_SEND = 37;
    public static final int MAIL_Alliance_ALL = 20;
    public static final int MAIL_BATTLE_REPORT = 4;
    public static final int MAIL_DETECT = 6;
    public static final int MAIL_DETECT_REPORT = 8;
    public static final int MAIL_DIGONG = 12;
    public static final int MAIL_DONATE = 29;
    public static final int MAIL_DRIFTING_BOTTLE_OTHER_SEND = 44;
    public static final int MAIL_DRIFTING_BOTTLE_SELF_SEND = 43;
    public static final int MAIL_ENCAMP = 9;
    public static final int MAIL_EXPRESSION_USER_OTHER_SEND = 46;
    public static final int MAIL_EXPRESSION_USER_SELF_SEND = 45;
    public static final int MAIL_FRESHER = 10;
    public static final int MAIL_GENERAL_TRAIN = 7;
    public static final int MAIL_GIFT = 28;
    public static final int MAIL_INVITE_TELEPORT = 26;
    public static final int MAIL_MOD_AUDIO_OTHER_SEND = 40;
    public static final int MAIL_MOD_AUDIO_SELF_SEND = 39;
    public static final int MAIL_MOD_PERSONAL = 23;
    public static final int MAIL_MOD_SEND = 24;
    public static final int MAIL_NEW_ACTION_TYPE = 51;
    public static final int MAIL_NEW_WORLD_BOSS = 42;
    public static final int MAIL_PERSONAL = 22;
    public static final int MAIL_PRESIGITION = 50;
    public static final int MAIL_REFUSE_ALL_APPLY = 33;
    public static final int MAIL_RESOURCE = 5;
    public static final int MAIL_RESOURCE_HELP = 21;
    public static final int MAIL_SELF_SEND = 0;
    public static final int MAIL_SERVICE = 3;
    public static final int MAIL_SYSNOTICE = 15;
    public static final int MAIL_SYSTEM = 2;
    public static final int MAIL_SYSUPDATE = 16;
    public static final int MAIL_TYPE_COUNT = 48;
    public static final int MAIL_USER = 1;
    public static final int MAIL_WORLD_BOSS = 30;
    public static final int MAIL_WOUNDED = 11;
    public static final int MedicalTower = 32;
    public static final int MonsterRange = 7;
    public static final int MonsterTile = 6;
    public static final int OriginTile = 0;
    public static final int ResourceTile = 3;
    public static final int Resource_new = 37;
    public static final int Resource_newRang = 38;
    public static final int SERVER_BATTLE_FIELD = 2;
    public static final int SHOW_ITEM_ACTIVITY = 2;
    public static final int SHOW_ITEM_DETECT_REPORT = 1;
    public static final int SHOW_ITEM_NONE = 0;
    public static final int SupplyPoint = 30;
    private static final String TAG = "MailManager";
    public static final int Throne = 10;
    public static final int ThroneRange = 11;
    public static final int Tile_allianceArea = 14;
    public static final int Tile_allianceRange = 16;
    public static final int TrainingField = 28;
    public static final int TrainingField_Range = 29;
    public static final int TransferPoint = 36;
    public static final int Trebuchet = 12;
    public static final int TrebuchetRange = 13;
    public static final int WORLD_MONSTER_SPECIAL = 19;
    public static final int WORLD_NEW_EXPLORE = 14;
    private static MailManager _instance = null;
    public static boolean cocosMailListEnable = false;
    public static boolean dragonTowerMailEnable = false;
    public static boolean hasMoreNewMailToGet = false;
    public static boolean isDriftingBottleEnable = false;
    public static String latestMailUidFromGetNew = "";
    public static boolean nearbyEnable = false;
    public static boolean nearbyLikeEnable = false;
    public static final int tile_banner = 23;
    public static final int tile_flagsbuilding = 46;
    public static final int tile_flagsbuildingRange = 47;
    public static final int tile_superMine = 18;
    public static final int tile_superMineRange = 19;
    public static final int tile_tower = 20;
    public static final int tile_wareHouse = 21;
    public static final int tile_wareHouseRange = 22;
    public static IAnalyticTracker tracker;
    private ExecutorService executorService;
    private List<String> transportedMailUidList;
    public int leastestUserMailCreateTime = 0;
    public String leastestUserMailUid = "";
    public int leastestSystemMailCreateTime = 0;
    public String leastestSystemMailUid = "";
    private String showingMailUid = "";
    public String needDelayShowActivityMailUid = "";

    public static int getColorByChannelId(String str) {
        return str.equals("message") ? ITEM_BG_COLOR_MESSAGE : str.equals("alliance") ? ITEM_BG_COLOR_ALLIANCE : (str.equals(CHANNELID_FIGHT) || str.equals(CHANNELID_DRAGON_TOWER)) ? ITEM_BG_COLOR_BATTLE : str.equals(CHANNELID_STUDIO) ? ITEM_BG_COLOR_STUDIO : str.equals(CHANNELID_SYSTEM) ? ITEM_BG_COLOR_SYSTEM : (str.equals(CHANNELID_MOD) || str.equals(CHANNELID_DRIFTING_BOTTLE) || str.equals(CHANNELID_NEAR_BY)) ? ITEM_BG_COLOR_MESSAGE : ITEM_BG_COLOR_SYSTEM;
    }

    private MailManager() {
        this.transportedMailUidList = null;
        this.executorService = null;
        this.transportedMailUidList = new ArrayList();
        this.executorService = Executors.newFixedThreadPool(2, ThreadFactoryUtils.threadFactory(TAG));
    }

    public void setDelayShowActivityMailUid(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailUid", str);
        this.needDelayShowActivityMailUid = str;
    }

    public String getDelayShowActivityMailUid() {
        return this.needDelayShowActivityMailUid;
    }

    public void runOnExecutorService(Runnable runnable) {
        if (runnable != null) {
            this.executorService.execute(runnable);
        }
    }

    public String getShowingMailUid() {
        return this.showingMailUid;
    }

    public void setShowingMailUid(String str) {
        this.showingMailUid = str;
    }

    public static MailManager getInstance() {
        if (_instance == null) {
            synchronized (MailManager.class) {
                if (_instance == null) {
                    _instance = new MailManager();
                }
            }
        }
        return _instance;
    }

    public void clearMailInTransportList() {
        List<String> list = this.transportedMailUidList;
        if (list == null) {
            return;
        }
        list.clear();
    }

    public void addMailInTransportedList(String str) {
        if (this.transportedMailUidList == null || isInTransportedMailList(str)) {
            return;
        }
        this.transportedMailUidList.add(str);
    }

    public boolean isInTransportedMailList(String str) {
        List<String> list = this.transportedMailUidList;
        if (list == null) {
            return false;
        }
        boolean zContains = list.contains(str);
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "isInTranslatedMailList ret", Boolean.valueOf(zContains));
        return zContains;
    }

    public void transportMailInfo(String str, int i) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "jsonStr", str);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.transportMail(str, i);
        }
    }

    public void transportMailArray(String str) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "jsonArratStr", str);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.transportMailArray(str);
        }
    }

    public String getPublishChannelName() {
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            return iAnalyticTracker.getPublishChannelName();
        }
        return "";
    }

    public String getDeviceId() {
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            return iAnalyticTracker.getGameDeviceId();
        }
        return "";
    }

    public List<Integer> getChannelTypeArrayByChannel(String str) {
        ArrayList arrayList = new ArrayList();
        if (str.equals(CHANNELID_FIGHT)) {
            arrayList.add(4);
            arrayList.add(6);
            arrayList.add(8);
            arrayList.add(9);
            arrayList.add(14);
            arrayList.add(19);
            arrayList.add(2);
        } else if (str.equals("alliance")) {
            arrayList.add(2);
            arrayList.add(29);
            arrayList.add(17);
            arrayList.add(20);
            arrayList.add(25);
            arrayList.add(27);
            arrayList.add(26);
            arrayList.add(33);
            arrayList.add(21);
            arrayList.add(34);
            arrayList.add(35);
            arrayList.add(36);
        } else if (str.equals(CHANNELID_STUDIO)) {
            arrayList.add(13);
            arrayList.add(16);
        } else if (str.equals(CHANNELID_SYSTEM)) {
            arrayList.add(15);
            arrayList.add(2);
            arrayList.add(3);
            arrayList.add(10);
            arrayList.add(11);
            arrayList.add(28);
        } else if (str.equals(CHANNELID_RESOURCE)) {
            arrayList.add(5);
        } else if (str.equals(CHANNELID_KNIGHT)) {
            arrayList.add(4);
        } else if (str.equals(CHANNELID_MONSTER)) {
            arrayList.add(18);
        } else if (str.equals(CHANNELID_NEW_WORLD_BOSS)) {
            arrayList.add(42);
        } else if (str.equals("event")) {
            arrayList.add(48);
            arrayList.add(30);
            arrayList.add(4);
            arrayList.add(51);
        } else if (str.equals(CHANNELID_DRAGON_TOWER)) {
            arrayList.add(4);
        } else if (str.equals(CHANNELID_REPUTATION)) {
            arrayList.add(50);
        }
        return arrayList;
    }

    public MailData parseMailDataContent(MailData mailData) {
        MailData resourceMailData;
        if (mailData == null) {
            return null;
        }
        int type = mailData.getType();
        if (type == 4) {
            BattleMailData battleMailData = new BattleMailData();
            resourceMailData = battleMailData;
            if (mailData instanceof BattleMailData) {
                battleMailData.setShareExtra(((BattleMailData) mailData).getShareExtra());
                resourceMailData = battleMailData;
            }
        } else if (type == 5) {
            resourceMailData = new ResourceMailData();
        } else if (type == 8) {
            resourceMailData = new DetectReportMailData();
        } else if (type == 9) {
            resourceMailData = new OcupyMailData();
        } else if (type == 14) {
            resourceMailData = new WorldExploreMailData();
        } else if (type == 21) {
            resourceMailData = new ResourceHelpMailData();
        } else if (type != 30) {
            if (type == 33) {
                resourceMailData = new RefuseAllReplyMailData();
            } else if (type == 42) {
                resourceMailData = new NewWorldBossMailData();
            } else if (type != 48) {
                if (type == 17) {
                    resourceMailData = new AllianceInviteMailData();
                } else if (type != 18) {
                    switch (type) {
                        case 25:
                            resourceMailData = new AllianceApplyMailData();
                            break;
                        case 26:
                            resourceMailData = new InviteTeleportMailData();
                            break;
                        case 27:
                            resourceMailData = new AllianceKickOutMailData();
                            break;
                        default:
                            resourceMailData = new MailData();
                            break;
                    }
                } else {
                    resourceMailData = new MonsterMailData();
                }
            } else if (mailData.isAllianceBossKillRewardMail()) {
                resourceMailData = new MailData();
            } else {
                resourceMailData = new WorldBossMailData();
            }
        } else if (mailData.isWorldBossKillRewardMail()) {
            resourceMailData = new MailData();
        } else {
            resourceMailData = new WorldBossMailData();
        }
        resourceMailData.setMailData(mailData);
        resourceMailData.parseContents();
        resourceMailData.setNeedParseByForce(false);
        return resourceMailData;
    }

    public String getMailIconByName(String str) {
        if (ChatServiceController.isNewMailUIEnable) {
            return MailNewUI.getInstance().getIconByName(str);
        }
        return MailOldUI.getInstance().getIconByName(str);
    }

    public String transportNeiberMailData(MailData mailData, boolean z, boolean z2) {
        String uid;
        int i;
        MailData mailData2;
        int i2;
        MailData mailData3;
        ChatChannel channel = ChannelManager.getInstance().getChannel(4, mailData.getChannelId());
        if (channel != null && channel.mailDataList != null && channel.mailDataList.size() > 0 && (z || z2)) {
            int i3 = 0;
            while (true) {
                if (i3 >= channel.mailDataList.size()) {
                    break;
                }
                MailData mailData4 = channel.mailDataList.get(i3);
                if (mailData4 == null || !mailData4.getUid().equals(mailData.getUid())) {
                    i3++;
                } else {
                    if (!z || i3 - 1 < 0 || (mailData3 = channel.mailDataList.get(i2)) == null) {
                        uid = "";
                    } else {
                        transportMailData(mailData3);
                        uid = mailData3.getUid();
                    }
                    if (z2 && (i = i3 + 1) < channel.mailDataList.size() && (mailData2 = channel.mailDataList.get(i)) != null) {
                        transportMailData(mailData2);
                        uid = mailData2.getUid();
                    }
                    if (StringUtils.isNotEmpty(uid)) {
                        return uid;
                    }
                }
            }
        }
        return "";
    }

    public void transportMailDataForGame(MailData mailData) {
        if (mailData != null) {
            try {
                getInstance().transportMailInfo(JSON.toJSONString(mailData), 0);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    public void transportMailData(MailData mailData) {
        String jSONString;
        if (mailData == null || getInstance().isInTransportedMailList(mailData.getUid())) {
            return;
        }
        try {
            if (!mailData.isChannelMail() && ((mailData.isComplexMail() && !mailData.hasMailOpend) || (mailData.getType() == 4 && !mailData.getChannelId().equals(CHANNELID_KNIGHT)))) {
                mailData.setNeedParseByForce(true);
                MailData mailDataContent = getInstance().parseMailDataContent(mailData);
                if (mailData.getType() == 4) {
                    mailDataContent.setContents("");
                }
                jSONString = JSON.toJSONString(mailDataContent);
            } else {
                jSONString = JSON.toJSONString(mailData);
            }
            getInstance().transportMailInfo(jSONString, 0);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public MailData createDialogSystemMail(ChatChannel chatChannel, List<MailData> list, boolean z) {
        NewWorldBossMailContents newWorldBossMailContents;
        MonsterMailContents monsterMailContents;
        ResourceMailContents resourceMailContents;
        ChatChannel chatChannel2 = chatChannel;
        if (chatChannel2 == null || !StringUtils.isNotEmpty(chatChannel2.channelID) || list == null) {
            return null;
        }
        MailData mailData = list.get(0);
        if (mailData == null) {
            return null;
        }
        String str = chatChannel2.channelID;
        ArrayList arrayList = (str.equals(CHANNELID_RESOURCE) || str.equals(CHANNELID_MONSTER) || str.equals(CHANNELID_NEW_WORLD_BOSS) || str.equals(CHANNELID_KNIGHT) || str.equals(CHANNELID_REPUTATION)) ? new ArrayList() : null;
        int i = 0;
        int i2 = 0;
        int i3 = 0;
        while (i < list.size()) {
            MailData mailDataHandleMailData = list.get(i);
            if (mailDataHandleMailData != null) {
                chatChannel2.addInLoadMailUidList(mailDataHandleMailData.getUid());
                if (i3 == 0 && str.equals(CHANNELID_KNIGHT) && mailDataHandleMailData.isLock()) {
                    i3 = 1;
                }
                if (!mailDataHandleMailData.hasMailOpend) {
                    mailDataHandleMailData.setNeedParseByForce(true);
                    mailDataHandleMailData = getInstance().parseMailDataContent(mailDataHandleMailData);
                }
                if (!z && (!StringUtils.isNotEmpty(ChannelManager.currentOpenedChannel) || !ChannelManager.currentOpenedChannel.equals(mailDataHandleMailData.getChannelId()))) {
                    mailDataHandleMailData = ServiceInterface.handleMailData(4, mailDataHandleMailData, z, false);
                }
                if (mailDataHandleMailData instanceof ResourceMailData) {
                    ResourceMailData resourceMailData = (ResourceMailData) mailDataHandleMailData;
                    if (resourceMailData.isUnread()) {
                        i2++;
                    }
                    if (resourceMailData.getCollect() != null && resourceMailData.getCollect().size() > 0 && (resourceMailContents = resourceMailData.getCollect().get(0)) != null && !arrayList.contains(resourceMailContents)) {
                        arrayList.add(resourceMailContents);
                    }
                } else if (mailDataHandleMailData instanceof MonsterMailData) {
                    MonsterMailData monsterMailData = (MonsterMailData) mailDataHandleMailData;
                    if (monsterMailData.isUnread()) {
                        i2++;
                    }
                    if (monsterMailData.getMonster() != null && monsterMailData.getMonster().size() > 0 && (monsterMailContents = monsterMailData.getMonster().get(0)) != null && !arrayList.contains(monsterMailContents)) {
                        arrayList.add(monsterMailContents);
                    }
                } else if (mailDataHandleMailData instanceof NewWorldBossMailData) {
                    NewWorldBossMailData newWorldBossMailData = (NewWorldBossMailData) mailDataHandleMailData;
                    if (newWorldBossMailData.isUnread()) {
                        i2++;
                    }
                    if (newWorldBossMailData.getWorldbosslist() != null && newWorldBossMailData.getWorldbosslist().size() > 0 && (newWorldBossMailContents = newWorldBossMailData.getWorldbosslist().get(0)) != null && !arrayList.contains(newWorldBossMailContents)) {
                        arrayList.add(newWorldBossMailContents);
                    }
                } else if (mailDataHandleMailData instanceof BattleMailData) {
                    BattleMailData battleMailData = (BattleMailData) mailDataHandleMailData;
                    if (battleMailData.isUnread()) {
                        i2++;
                    }
                    if (battleMailData.getKnight() != null && battleMailData.getKnight().size() > 0) {
                        BattleMailContents battleMailContents = battleMailData.getKnight().get(0);
                        if (battleMailContents != null && !arrayList.contains(battleMailContents)) {
                            arrayList.add(battleMailContents);
                        }
                    }
                } else if (mailDataHandleMailData.getType() == 50) {
                    if (mailDataHandleMailData.isUnread()) {
                        i2++;
                    }
                    if (mailDataHandleMailData != null && !arrayList.contains(mailDataHandleMailData)) {
                        arrayList.add(mailDataHandleMailData);
                    }
                }
            }
            i++;
            chatChannel2 = chatChannel;
        }
        if (str.equals(CHANNELID_RESOURCE)) {
            ResourceMailData resourceMailData2 = new ResourceMailData();
            resourceMailData2.setMailData(mailData);
            resourceMailData2.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
            resourceMailData2.setUnread(i2);
            resourceMailData2.setCollect(arrayList);
            return resourceMailData2;
        }
        if (str.equals(CHANNELID_REPUTATION)) {
            ReputationMailData reputationMailData = new ReputationMailData();
            reputationMailData.setMailData(mailData);
            reputationMailData.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
            reputationMailData.setUnread(i2);
            reputationMailData.setMailArr(arrayList);
            return reputationMailData;
        }
        if (str.equals(CHANNELID_MONSTER)) {
            MonsterMailData monsterMailData2 = new MonsterMailData();
            monsterMailData2.setMailData(mailData);
            monsterMailData2.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
            monsterMailData2.setUnread(i2);
            monsterMailData2.setMonster(arrayList);
            return monsterMailData2;
        }
        if (str.equals(CHANNELID_NEW_WORLD_BOSS)) {
            NewWorldBossMailData newWorldBossMailData2 = new NewWorldBossMailData();
            newWorldBossMailData2.setMailData(mailData);
            newWorldBossMailData2.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
            newWorldBossMailData2.setUnread(i2);
            newWorldBossMailData2.setWorldbosslist(arrayList);
            return newWorldBossMailData2;
        }
        if (!str.equals(CHANNELID_KNIGHT)) {
            return null;
        }
        BattleMailData battleMailData2 = new BattleMailData();
        battleMailData2.setMailData(mailData);
        battleMailData2.setIsKnightMail(true);
        battleMailData2.setHasParseForKnight(true);
        battleMailData2.setSave(i3);
        battleMailData2.setTotalNum(DBManager.getInstance().getSysMailCountByTypeInDB(mailData.getChannelId()));
        battleMailData2.setUnread(i2);
        battleMailData2.setKnight(arrayList);
        battleMailData2.setContents("");
        battleMailData2.setDetail(null);
        battleMailData2.getChannelListItemType();
        return battleMailData2;
    }

    public void saveNewMailDataFromServerForAndroidUI(List<MailData> list) {
        ChatChannel channel;
        MailData mailData;
        DBManager.getInstance().insertGetNewMailData(list);
        if (list != null) {
            for (int i = 0; i < list.size(); i++) {
                MailData mailData2 = list.get(i);
                if (mailData2 != null && (channel = ChannelManager.getInstance().getChannel(4, mailData2.getChannelId())) != null && channel.hasSysMailInList() && (mailData = ServiceInterface.parseMailData(mailData2, false)) != null) {
                    channel.addNewMailData(mailData);
                }
            }
        }
        prepareSystemMailDataInGetNew();
        if (ChatServiceController.getChannelListFragment() == null) {
            ChannelListFragment.onMailAdded();
        }
    }

    private void prepareSystemMailDataInGetNew() {
        if (hasMoreNewMailToGet) {
            if (StringUtils.isNotEmpty(latestMailUidFromGetNew)) {
                if (!latestMailUidFromGetNew.equals("0")) {
                    MailData sysMailByID = DBManager.getInstance().getSysMailByID(latestMailUidFromGetNew);
                    if (sysMailByID != null) {
                        JniController.getInstance().excuteJNIVoidMethod("getNewMailFromServer", new Object[]{latestMailUidFromGetNew, String.valueOf(TimeManager.getTimeInS(sysMailByID.getCreateTime())), 80});
                        return;
                    }
                    return;
                }
                hasMoreNewMailToGet = false;
                handleGetNewNoMore();
                return;
            }
            return;
        }
        handleGetNewNoMore();
    }

    private void handleGetNewNoMore() {
        if (cocosMailListEnable) {
            ChannelManager.getInstance().preLoadSystemMailForGame();
        } else {
            ChannelManager.getInstance().prepareSystemMailChannel();
            if (ChatServiceController.getChannelListFragment() != null) {
                ChatServiceController.getChannelListFragment().refreshTitle();
            }
        }
        ServiceInterface.getNewMailExistStatus();
    }

    public void saveNewMailDataFromServer(List<MailData> list) {
        if (cocosMailListEnable) {
            saveNewMailDataFromServerForCocosUI(list);
        } else {
            saveNewMailDataFromServerForAndroidUI(list);
        }
    }

    public void saveNewMailDataFromServerForCocosUI(List<MailData> list) {
        DBManager.getInstance().insertGetNewMailData(list);
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "insertDB end");
        prepareSystemMailDataInGetNew();
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "transport initMail to Games end");
    }

    public void receiveNewMailDataFromServer(List<MailData> list) throws Throwable {
        String channelId;
        int earlistDeleteableMailCreateTime;
        if (list == null || list.size() <= 0) {
            return;
        }
        ArrayList arrayList = new ArrayList();
        MailData mailData = list.get(0);
        if (mailData == null) {
            channelId = "";
        } else {
            channelId = getInstance().parseMailDataContent(mailData).getChannelId();
        }
        ChatChannel channel = ChannelManager.getInstance().getChannel(4, channelId);
        if (channel == null) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channel.channelID", channel.channelID);
        boolean z = false;
        boolean z2 = false;
        boolean z3 = false;
        for (int i = 0; i < list.size(); i++) {
            MailData mailDataHandleMailData = list.get(i);
            if (mailDataHandleMailData != null) {
                if (!z && mailDataHandleMailData.getType() == 8) {
                    z = true;
                }
                if (mailDataHandleMailData.isUnread()) {
                    if (!z2 && ChannelManager.getInstance().hasNewestReport(mailDataHandleMailData.getUid()) == 1) {
                        z2 = true;
                    } else if (!z3 && ChannelManager.getInstance().hasNewestReport(mailDataHandleMailData.getUid()) == 2) {
                        z3 = true;
                    }
                }
                if (cocosMailListEnable) {
                    if (!channel.isDialogChannel()) {
                        mailDataHandleMailData = ServiceInterface.handleMailData(4, getInstance().parseMailDataContent(mailDataHandleMailData), false, false);
                    }
                    channel.addInLoadMailUidList(mailDataHandleMailData.getUid());
                    arrayList.add(mailDataHandleMailData);
                } else {
                    MailData mailData2 = ServiceInterface.parseMailData(mailDataHandleMailData, false);
                    if (mailData2 != null) {
                        channel.addNewMailData(mailData2);
                    }
                }
            }
        }
        if (cocosMailListEnable) {
            if (arrayList.size() > 0) {
                if (channel.isDialogChannel()) {
                    getInstance().transportMailDataForGame(getInstance().createDialogSystemMail(channel, arrayList, false));
                } else {
                    try {
                        getInstance().transportMailArray(JSON.toJSONString(arrayList));
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
                ArrayList arrayList2 = new ArrayList();
                if (!arrayList2.contains(channel)) {
                    arrayList2.add(channel);
                }
                ChannelManager.getInstance().parseChannelList(arrayList2);
            }
        } else if (StringUtils.isNotEmpty(ChannelManager.currentOpenedChannel) && ChannelManager.currentOpenedChannel.equals(channelId)) {
            ChannelManager.getInstance().postNotifyPopup(channelId);
        }
        if ((channelId.equals(CHANNELID_RESOURCE) || channelId.equals(CHANNELID_MONSTER)) && (earlistDeleteableMailCreateTime = DBManager.getInstance().getEarlistDeleteableMailCreateTime(channel.getSysMailCountInDB(), channel.unreadCount, channelId)) != -1) {
            ChannelManager.getInstance().deleteSysMailFromCreateTime(channel, earlistDeleteableMailCreateTime);
        }
        ChannelManager.getInstance().calulateAllChannelUnreadNum();
        if (z2) {
            DBManager.getInstance().getLatestUnReadReportByType(1);
        }
        if (z3) {
            DBManager.getInstance().getLatestUnReadReportByType(2);
        }
        if (z) {
            DBManager.getInstance().getDetectMailInfo();
        }
        if (ChatServiceController.getChannelListFragment() == null) {
            ChannelListFragment.onMailAdded();
        }
    }

    public void onGetMutiMailData(boolean z, String str, final List<MailData> list) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "hasMore", Boolean.valueOf(z), "latestMailUid", str);
        ServiceInterface.postMoreMailInfo(z, str);
        if (list == null) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "size", Integer.valueOf(list.size()));
        runOnExecutorService(new Runnable() { // from class: com.elex.chatservice.model.MailManager.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (MailManager.cocosMailListEnable) {
                        MailManager.this.saveNewMailDataFromServerForCocosUI(list);
                    } else {
                        MailManager.this.saveNewMailDataFromServerForAndroidUI(list);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void openMail(MailData mailData) {
        if (mailData != null) {
            LogUtil.trackPageView("ShowSysMail-" + mailData.channelId);
            transportAndShowMailData(mailData);
        }
    }

    private void transportAndShowMailData(MailData mailData) {
        if (ChatServiceController.getInstance().isUsingDummyHost() || mailData == null) {
            return;
        }
        if (isInTransportedMailList(mailData.getUid())) {
            setShowingMailUid("");
            if (mailData.hasReward()) {
                LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                JniController.getInstance().excuteJNIVoidMethod("postFirstRewardAnimationShowed", new Object[]{Boolean.valueOf(localConfig != null && localConfig.isFirstRewardTipShowed())});
            }
            ChatServiceController.doHostAction("showMailPopup", mailData.getUid(), "", "", true, true);
        } else {
            SDKLog.d(TAG, "transportAndShowMailData not isInTransportedMailList:" + mailData.getUid());
            getInstance().setShowingMailUid(mailData.getUid());
            getInstance().transportMailData(mailData);
        }
        if (mailData.getChannelId().equals(CHANNELID_RESOURCE) || mailData.getChannelId().equals(CHANNELID_KNIGHT) || mailData.getChannelId().equals(CHANNELID_MONSTER) || mailData.getChannelId().equals(CHANNELID_NEW_WORLD_BOSS)) {
            return;
        }
        getInstance().transportNeiberMailData(mailData, true, true);
    }
}
