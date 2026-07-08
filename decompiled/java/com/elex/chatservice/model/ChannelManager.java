package com.elex.chatservice.model;

import android.text.TextUtils;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.amazonaws.services.s3.internal.Constants;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.db.ChatTable;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.model.mail.updatedata.MailUpdateData;
import com.elex.chatservice.model.mail.updatedata.UpdateParam;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.SharePreferenceUtil;
import com.elex.chatservice.util.SortUtil;
import com.elex.chatservice.view.ChannelListFragment;
import com.elex.chatservice.view.banner.BannerInfo;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.apache.commons.lang3.StringUtils;
import org.jboss.netty.channel.ChannelPipelineCoverage;

/* JADX INFO: loaded from: classes3.dex */
public class ChannelManager implements Serializable {
    public static int DialogUnreadCount = 0;
    public static final int LOAD_ALL_MORE_MAX_COUNT = 200;
    public static final int LOAD_ALL_MORE_MIN_COUNT = 20;
    public static final int LOAD_MORE_COUNT = 20;
    public static final int OPERATION_DELETE_MUTI = 1;
    public static final int OPERATION_REWARD_MUTI = 2;
    private static final String TAG = "ChannelManager";
    public static boolean bannerEnable = false;
    public static String currentOpenedChannel = "";
    private static ChannelManager instance = null;
    public static boolean isHandlingChannelInfo = false;
    public static String mailUpdateData = "";
    private static final long serialVersionUID = 3664013024183969534L;
    public static int totalUnreadCount;
    public ChatChannel allianceChannel;
    public ChatChannel allianceSysChannel;
    private List<BannerInfo> bannerInfoList;
    public ChatChannel battleCampChannel;
    public ChatChannel battleChannel;
    int calulateAllChannelCount;
    private ConcurrentHashMap<String, ChatChannel> channelMap;
    public ChatChannel countryChannel;
    public ChatChannel countrySysChannel;
    private ExecutorService executorService;
    public boolean isFetching;
    private ArrayList<ChatChannel> loadedDriftingBottleChannelList;
    private ArrayList<ChatChannel> loadedMessageChannelList;
    private ArrayList<ChatChannel> loadedModChannelList;
    private ArrayList<ChatChannel> loadedNearbyChannelList;
    private volatile boolean mInited;
    private ArrayList<ChatChannel> newServerChannels;
    public ChatChannel saCampChannel;
    public ChatChannel sectForceChannel;
    public boolean isGetingNewMsg = false;
    public Map<String, Integer> parseFrom2dxMap = new HashMap();
    public Map<String, Boolean> parseLocalFinishMap = new HashMap();
    private CopyOnWriteArrayList<ChatChannel> modChannelList = null;
    private CopyOnWriteArrayList<ChatChannel> messageChannelList = null;
    private CopyOnWriteArrayList<ChatChannel> driftingBottleChannelList = null;
    private CopyOnWriteArrayList<ChatChannel> nearbyChannelList = null;
    public String latestModChannelMsg = "";
    public String latestMessageChannelMsg = "";
    public String latestDrfitingBottleChannelMsg = "";
    public String latestNearbyChannelMsg = "";
    private ChatChannel modChannel = null;
    private ChatChannel messageChannel = null;
    private ChatChannel driftingBottleChannel = null;
    private ChatChannel nearbyChannel = null;
    public boolean isInRootChannelList = false;
    public List<String> mailDeleteArray = null;
    public Map<String, UpdateParam> mailUpdateMap = null;
    private String latestId_official = "";
    private long latestSysMailModifyTime = 0;
    private Map<String, MsgItem> redPackageUnHandleMap = null;
    private String firstChannelID = null;
    public List<String> userChatChannelInDB = null;
    public MailData newestDetectMail = null;
    public MailData newestBattleMail = null;
    public int newestUserChatChannelType = -1;
    public String newestUserChatChannelId = "";
    public boolean hasPreLoadSystemMailForGame = false;
    public ErrorUpdateMailInfo errorUpdateMail = null;
    private String simulateReturnChannelInfo = "";

    public static int channelType2tab(int i) {
        if (i <= 1) {
            return i;
        }
        if (i == 3 || i == 2 || i == 11) {
            return 2;
        }
        return (i == 8 || i == 10) ? 4 : 0;
    }

    public static boolean isNotMailChannel(int i) {
        return i == 0 || i == 1 || i == 7 || i == 8 || i == 10;
    }

    public int hasNewestReport(String str) {
        if (StringUtils.isEmpty(str)) {
            return 0;
        }
        MailData mailData = this.newestBattleMail;
        if (mailData != null && StringUtils.isNotEmpty(mailData.getUid()) && this.newestBattleMail.getUid().equals(str)) {
            return 1;
        }
        MailData mailData2 = this.newestDetectMail;
        return (mailData2 != null && StringUtils.isNotEmpty(mailData2.getUid()) && this.newestDetectMail.getUid().equals(str)) ? 2 : 0;
    }

    public boolean hasNewestUserChat(String str) {
        if (StringUtils.isEmpty(str)) {
            return false;
        }
        return this.newestUserChatChannelId.equals(str);
    }

    public static ChannelManager getInstance() {
        if (instance == null) {
            synchronized (ChannelManager.class) {
                if (instance == null) {
                    ChannelManager channelManager = new ChannelManager();
                    instance = channelManager;
                    channelManager.init();
                }
            }
        }
        return instance;
    }

    public static boolean isInited() {
        return instance != null;
    }

    private ChannelManager() {
        this.executorService = null;
        this.bannerInfoList = null;
        this.executorService = Executors.newFixedThreadPool(4, ThreadFactoryUtils.threadFactory(TAG));
        this.bannerInfoList = new ArrayList();
    }

    public void reset() {
        if (!SwitchManager.isEnable(Constant.CHAT_ACCOUNT_CHANGE_INITDB_OPT)) {
            this.mInited = false;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, new Object[0]);
        init();
        getLoadedModChannel().clear();
        getLoadedMessageChannel().clear();
        getLoadedDriftringBottleChannel().clear();
        getLoadedNearbyChannel().clear();
    }

    public void prepareInitMsgChannel() {
        prepareLoadMsgChannel("message");
        prepareLoadMsgChannel(MailManager.CHANNELID_MOD);
    }

    public void prepareLoadMsgChannel(String str) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "channelId", str);
        List<ChatChannel> allMsgChannelById = getAllMsgChannelById(str);
        Collections.sort(allMsgChannelById);
        List<ChatChannel> loadedChannelListById = getLoadedChannelListById(str);
        int size = allMsgChannelById.size() < 10 ? allMsgChannelById.size() : 10;
        if (loadedChannelListById == null || loadedChannelListById.size() >= size) {
            return;
        }
        List<ChatChannel> listSubList = allMsgChannelById.subList(0, size);
        for (int i = 0; i < listSubList.size(); i++) {
            ChatChannel chatChannel = listSubList.get(i);
            if (chatChannel != null && !isChannelInList(chatChannel, loadedChannelListById)) {
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "prepareLoadMsgChannel content", chatChannel.contentText, "channelId", chatChannel.channelID, "tableName", chatChannel.getChatTable().getTableName());
                if (!chatChannel.hasInitLoaded()) {
                    chatChannel.loadMoreMsg();
                }
                if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
                    chatChannel.initChatRoomImage();
                }
                if (MaskWordManager.isShowGroupEnable(chatChannel)) {
                    loadedChannelListById.add(chatChannel);
                }
            }
        }
    }

    private void init() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, new Object[0]);
        this.channelMap = new ConcurrentHashMap<>();
        this.modChannelList = new CopyOnWriteArrayList<>();
        this.userChatChannelInDB = new ArrayList();
        this.messageChannelList = new CopyOnWriteArrayList<>();
        this.driftingBottleChannelList = new CopyOnWriteArrayList<>();
        this.nearbyChannelList = new CopyOnWriteArrayList<>();
        initDatabase();
    }

    public void initDatabase() {
        if (!DBManager.getInstance().isDBAvailable() || this.mInited) {
            return;
        }
        this.mInited = true;
        ArrayList<ChatChannel> allChannel = DBManager.getInstance().getAllChannel();
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "dbChannels.size()", Integer.valueOf(allChannel.size()));
        for (int i = 0; i < allChannel.size(); i++) {
            ChatChannel chatChannel = allChannel.get(i);
            if ((!ChatServiceController.isNewMailUIEnable || (ChatServiceController.isNewMailUIEnable && chatChannel.channelType != 4 && !ChannelUtils.isRandomChat(chatChannel.channelType) && chatChannel.isNotMainMsgChannel())) && (chatChannel.channelType != 2 || !StringUtils.isEmpty(chatChannel.latestId))) {
                addChatChannelInMap(chatChannel);
            }
        }
        calulateAllChannelUnreadNum();
        getCountryChannel();
        getAllianceChannel();
        getAllianceSysChannel();
        if (ChatServiceController.isNewMailUIEnable) {
            getNewSystemMailChannel();
        }
        this.latestSysMailModifyTime = DBManager.getInstance().getSystemMailLatestModifyTime();
        this.errorUpdateMail = DBManager.getInstance().getEarliestErrorUpdateMail();
        this.redPackageUnHandleMap = new ConcurrentHashMap();
        getUnHandleRedPackage(this.countryChannel);
        getUnHandleRedPackage(this.allianceChannel);
        prepareInitMsgChannel();
    }

    public Map<String, MsgItem> getUnHandleRedPackageMap() {
        return this.redPackageUnHandleMap;
    }

    public void removeRedPackage(String str) {
        try {
            Map<String, MsgItem> map = this.redPackageUnHandleMap;
            if (map != null) {
                map.remove(str);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "removeRedPackage err:", e);
        }
    }

    private void getUnHandleRedPackage(ChatChannel chatChannel) {
        List<MsgItem> unHandleRedPackage;
        if (chatChannel == null || (unHandleRedPackage = DBManager.getInstance().getUnHandleRedPackage(chatChannel.getChatTable())) == null) {
            return;
        }
        for (int i = 0; i < unHandleRedPackage.size(); i++) {
            MsgItem msgItem = unHandleRedPackage.get(i);
            if (msgItem != null) {
                if (msgItem.messageState < 0) {
                    msgItem.messageState = 1;
                }
                if (msgItem != null && StringUtils.isNotEmpty(msgItem.attachmentId) && !this.redPackageUnHandleMap.containsKey(msgItem.attachmentId)) {
                    this.redPackageUnHandleMap.put(msgItem.attachmentId, msgItem);
                }
            }
        }
    }

    public long getLatestSysMailModifyTime() {
        return this.latestSysMailModifyTime;
    }

    private void getNewSystemMailChannel() {
        String[] strArr = {MailManager.CHANNELID_FIGHT, "alliance", MailManager.CHANNELID_STUDIO, MailManager.CHANNELID_RESOURCE, MailManager.CHANNELID_MONSTER, MailManager.CHANNELID_REPUTATION, MailManager.CHANNELID_NEW_WORLD_BOSS, MailManager.CHANNELID_KNIGHT, MailManager.CHANNELID_SYSTEM, "event", MailManager.CHANNELID_DRAGON_TOWER, MailManager.CHANNELID_RECYCLE_BIN};
        for (int i = 0; i < 12; i++) {
            if (StringUtils.isNotEmpty(strArr[i])) {
                getChannel(ChatTable.createChatTable(4, strArr[i]));
            }
        }
    }

    public void removeChannelFromMap(String str) {
        CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList;
        ConcurrentHashMap<String, ChatChannel> concurrentHashMap = this.channelMap;
        if (concurrentHashMap == null || !concurrentHashMap.containsKey(str)) {
            return;
        }
        ChatChannel chatChannel = this.channelMap.get(str);
        if (chatChannel != null) {
            if (chatChannel.isModChannel()) {
                CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList2 = this.modChannelList;
                if (copyOnWriteArrayList2 != null && copyOnWriteArrayList2.contains(chatChannel)) {
                    this.modChannelList.remove(chatChannel);
                }
            } else if (chatChannel.isMessageChannel()) {
                CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList3 = this.messageChannelList;
                if (copyOnWriteArrayList3 != null && copyOnWriteArrayList3.contains(chatChannel)) {
                    this.messageChannelList.remove(chatChannel);
                }
            } else if (MailManager.isDriftingBottleEnable && chatChannel.isDriftingBottleChannel()) {
                CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList4 = this.driftingBottleChannelList;
                if (copyOnWriteArrayList4 != null && copyOnWriteArrayList4.contains(chatChannel)) {
                    this.driftingBottleChannelList.remove(chatChannel);
                }
            } else if (MailManager.nearbyEnable && chatChannel.isNearbyChannel() && (copyOnWriteArrayList = this.nearbyChannelList) != null && copyOnWriteArrayList.contains(chatChannel)) {
                this.nearbyChannelList.remove(chatChannel);
            }
            chatChannel.resetHasMsgItemInDB();
        }
        if (this.channelMap.containsKey(str)) {
            this.channelMap.remove(str);
        }
    }

    private void initMsgChannel(CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList, String str) {
        ChatChannel chatChannel;
        String str2;
        MsgItem msgItem;
        String str3;
        String str4;
        if (copyOnWriteArrayList != null) {
            try {
                SortUtil.getInstance().refreshListOrder(copyOnWriteArrayList, ChatChannel.class);
            } catch (Exception unused) {
                return;
            }
        }
        boolean zEquals = str.equals(MailManager.CHANNELID_MOD);
        ChatChannel chatChannel2 = null;
        String str5 = MailManager.CHANNELID_NEAR_BY;
        String str6 = MailManager.CHANNELID_DRIFTING_BOTTLE;
        if (zEquals) {
            chatChannel = this.modChannel;
        } else if (str.equals("message")) {
            chatChannel = this.messageChannel;
        } else if (str.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
            chatChannel = this.driftingBottleChannel;
        } else {
            chatChannel = str.equals(MailManager.CHANNELID_NEAR_BY) ? this.nearbyChannel : null;
        }
        int i = 0;
        if (copyOnWriteArrayList != null && copyOnWriteArrayList.size() > 0) {
            if (chatChannel == null) {
                chatChannel = new ChatChannel();
                chatChannel.channelType = 2;
                chatChannel.channelID = str;
            }
            String str7 = "";
            long j = 0;
            int i2 = 0;
            while (i < copyOnWriteArrayList.size()) {
                ChatChannel chatChannel3 = copyOnWriteArrayList.get(i);
                if (chatChannel3 != null) {
                    if (chatChannel3.unreadCount > 0) {
                        i2++;
                    }
                    str3 = str5;
                    str4 = str6;
                    if (chatChannel3.latestTime >= j) {
                        j = chatChannel3.latestTime;
                        str7 = chatChannel3.latestId;
                        chatChannel2 = chatChannel3;
                    }
                } else {
                    str3 = str5;
                    str4 = str6;
                }
                i++;
                str5 = str3;
                str6 = str4;
            }
            String str8 = str5;
            String str9 = str6;
            chatChannel.latestId = str7;
            chatChannel.latestTime = j;
            chatChannel.unreadCount = i2;
            if (chatChannel2 == null || chatChannel2.msgList == null || chatChannel2.msgList.size() <= 0 || (msgItem = chatChannel2.msgList.get(chatChannel2.msgList.size() - 1)) == null) {
                str5 = str8;
                str2 = str9;
            } else {
                if (str.equals(MailManager.CHANNELID_MOD)) {
                    this.latestModChannelMsg = msgItem.msg;
                } else if (str.equals("message")) {
                    this.latestMessageChannelMsg = msgItem.msg;
                } else {
                    str2 = str9;
                    if (str.equals(str2)) {
                        this.latestDrfitingBottleChannelMsg = msgItem.msg;
                        str5 = str8;
                    } else {
                        str5 = str8;
                        if (str.equals(str5)) {
                            this.latestNearbyChannelMsg = msgItem.msg;
                        }
                    }
                }
                str5 = str8;
                str2 = str9;
            }
        } else {
            str2 = MailManager.CHANNELID_DRIFTING_BOTTLE;
            if (ChatServiceController.isNewMailUIEnable) {
                if (chatChannel == null) {
                    chatChannel = new ChatChannel();
                }
                chatChannel.channelType = 2;
                chatChannel.channelID = str;
                chatChannel.unreadCount = 0;
            }
        }
        if (str.equals(MailManager.CHANNELID_MOD)) {
            this.modChannel = chatChannel;
            return;
        }
        if (str.equals("message")) {
            this.messageChannel = chatChannel;
        } else if (str.equals(str2)) {
            this.driftingBottleChannel = chatChannel;
        } else if (str.equals(str5)) {
            this.nearbyChannel = chatChannel;
        }
    }

    public synchronized ArrayList<ChannelListItem> getAllMailChannel() {
        ArrayList<ChannelListItem> arrayList;
        Set<String> setKeySet;
        String str;
        String str2;
        arrayList = new ArrayList<>();
        ConcurrentHashMap<String, ChatChannel> concurrentHashMap = this.channelMap;
        if (concurrentHashMap != null && (setKeySet = concurrentHashMap.keySet()) != null) {
            Iterator<String> it = setKeySet.iterator();
            while (it.hasNext()) {
                ChatChannel chatChannel = this.channelMap.get(it.next());
                if (chatChannel != null && !chatChannel.isInChatChannel() && !chatChannel.hasNoItemInChannel() && chatChannel.isNotMainMsgChannel() && !chatChannel.isModChannel() && !chatChannel.isMessageChannel() && !chatChannel.isDriftingBottleChannel() && !chatChannel.isNearbyChannel()) {
                    SDKLog.d(TAG, "channelId:" + chatChannel.channelID + "  chatChannel.channelType:" + chatChannel.channelType);
                    if (chatChannel.channelID.equals(MailManager.CHANNELID_DRAGON_TOWER)) {
                        if (MailManager.dragonTowerMailEnable) {
                            arrayList.add(chatChannel);
                        }
                    } else {
                        arrayList.add(chatChannel);
                    }
                }
            }
            initMsgChannel(this.modChannelList, MailManager.CHANNELID_MOD);
            if (this.modChannel != null && needModChannel()) {
                arrayList.add(this.modChannel);
                if (!MailManager.cocosMailListEnable && (((str2 = this.firstChannelID) != null && !str2.equals(MailManager.CHANNELID_MOD)) || this.firstChannelID == null)) {
                    getInstance().parseFirstChannelID();
                }
            } else if (!MailManager.cocosMailListEnable && (str = this.firstChannelID) != null && str.equals(MailManager.CHANNELID_MOD)) {
                getInstance().parseFirstChannelID();
            }
            if (ChatServiceController.isNewMailUIEnable) {
                initMsgChannel(this.messageChannelList, "message");
                ChatChannel chatChannel2 = this.messageChannel;
                if (chatChannel2 != null) {
                    arrayList.add(chatChannel2);
                }
            }
            if (MailManager.isDriftingBottleEnable) {
                initMsgChannel(this.driftingBottleChannelList, MailManager.CHANNELID_DRIFTING_BOTTLE);
                if (this.driftingBottleChannel != null && this.driftingBottleChannelList.size() > 0) {
                    arrayList.add(this.driftingBottleChannel);
                }
            }
            if (MailManager.nearbyEnable) {
                initMsgChannel(this.nearbyChannelList, MailManager.CHANNELID_NEAR_BY);
            }
        }
        return arrayList;
    }

    public String getFirstChannelID() {
        if (this.firstChannelID == null) {
            parseFirstChannelID();
        }
        return this.firstChannelID;
    }

    public boolean needParseFirstChannel(String str) {
        if (StringUtils.isEmpty(str)) {
            return false;
        }
        if (StringUtils.isEmpty(this.firstChannelID)) {
            return true;
        }
        return (this.firstChannelID.equals(MailManager.CHANNELID_KNIGHT) && (str.equals(MailManager.CHANNELID_NEW_WORLD_BOSS) || str.equals(MailManager.CHANNELID_MONSTER) || str.equals(MailManager.CHANNELID_RESOURCE) || str.equals(MailManager.CHANNELID_MOD))) || (this.firstChannelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS) && (str.equals(MailManager.CHANNELID_MONSTER) || str.equals(MailManager.CHANNELID_RESOURCE) || str.equals(MailManager.CHANNELID_MOD))) || ((this.firstChannelID.equals(MailManager.CHANNELID_MONSTER) && (str.equals(MailManager.CHANNELID_RESOURCE) || str.equals(MailManager.CHANNELID_MOD))) || (this.firstChannelID.equals(MailManager.CHANNELID_RESOURCE) && str.equals(MailManager.CHANNELID_MOD)));
    }

    public void parseFirstChannelID() {
        if (MailManager.cocosMailListEnable) {
            return;
        }
        SDKLog.d(TAG, "parseFirstChannelID");
        this.firstChannelID = "";
        if (needModChannel()) {
            this.firstChannelID = MailManager.CHANNELID_MOD;
            return;
        }
        ChatChannel channel = getChannel(4, MailManager.CHANNELID_RESOURCE);
        if (channel != null && !channel.hasNoItemInChannel()) {
            this.firstChannelID = MailManager.CHANNELID_RESOURCE;
            return;
        }
        ChatChannel channel2 = getChannel(4, MailManager.CHANNELID_MONSTER);
        if (channel2 != null && !channel2.hasNoItemInChannel()) {
            this.firstChannelID = MailManager.CHANNELID_MONSTER;
            return;
        }
        ChatChannel channel3 = getChannel(4, MailManager.CHANNELID_NEW_WORLD_BOSS);
        if (channel3 != null && !channel3.hasNoItemInChannel()) {
            this.firstChannelID = MailManager.CHANNELID_NEW_WORLD_BOSS;
            return;
        }
        ChatChannel channel4 = getChannel(4, MailManager.CHANNELID_KNIGHT);
        if (channel4 == null || channel4.hasNoItemInChannel()) {
            return;
        }
        this.firstChannelID = MailManager.CHANNELID_KNIGHT;
    }

    public List<ChatChannel> getAllMsgChannelById(String str) {
        if (StringUtils.isEmpty(str)) {
            return new ArrayList();
        }
        if (str.equals(MailManager.CHANNELID_MOD)) {
            return getAllModChannel();
        }
        if (str.equals("message")) {
            return getAllMessageChannel();
        }
        if (str.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
            return getAllDriftingBottleChannel();
        }
        if (str.equals(MailManager.CHANNELID_NEAR_BY)) {
            return getAllNearbyChannel();
        }
        return new ArrayList();
    }

    public List<ChatChannel> getAllModChannel() {
        ArrayList arrayList = new ArrayList();
        CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList = this.modChannelList;
        if (copyOnWriteArrayList != null && copyOnWriteArrayList.size() > 0) {
            for (ChatChannel chatChannel : this.modChannelList) {
                if (chatChannel != null && chatChannel.hasMsgItemInDB()) {
                    arrayList.add(chatChannel);
                }
            }
        }
        return arrayList;
    }

    public List<ChatChannel> getAllMessageChannel() {
        ArrayList arrayList = new ArrayList();
        CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList = this.messageChannelList;
        if (copyOnWriteArrayList != null && copyOnWriteArrayList.size() > 0) {
            for (ChatChannel chatChannel : this.messageChannelList) {
                if (chatChannel != null && MaskWordManager.isShowGroupEnable(chatChannel) && chatChannel.hasMsgItemInDB()) {
                    arrayList.add(chatChannel);
                }
            }
        }
        return arrayList;
    }

    public List<ChatChannel> getAllDriftingBottleChannel() {
        ArrayList arrayList = new ArrayList();
        CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList = this.driftingBottleChannelList;
        if (copyOnWriteArrayList != null && copyOnWriteArrayList.size() > 0) {
            for (ChatChannel chatChannel : this.driftingBottleChannelList) {
                if (chatChannel != null && chatChannel.hasMsgItemInDB()) {
                    arrayList.add(chatChannel);
                }
            }
        }
        return arrayList;
    }

    public List<ChatChannel> getAllNearbyChannel() {
        ArrayList arrayList = new ArrayList();
        CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList = this.nearbyChannelList;
        if (copyOnWriteArrayList != null && copyOnWriteArrayList.size() > 0) {
            for (ChatChannel chatChannel : this.nearbyChannelList) {
                if (chatChannel != null && chatChannel.hasMsgItemInDB()) {
                    arrayList.add(chatChannel);
                }
            }
        }
        return arrayList;
    }

    public List<ChatChannel> getLoadedModChannel() {
        if (this.loadedModChannelList == null) {
            this.loadedModChannelList = new ArrayList<>();
        }
        return this.loadedModChannelList;
    }

    public List<ChatChannel> getLoadedDriftringBottleChannel() {
        if (this.loadedDriftingBottleChannelList == null) {
            this.loadedDriftingBottleChannelList = new ArrayList<>();
        }
        return this.loadedDriftingBottleChannelList;
    }

    public List<ChatChannel> getLoadedNearbyChannel() {
        if (this.loadedNearbyChannelList == null) {
            this.loadedNearbyChannelList = new ArrayList<>();
        }
        return this.loadedNearbyChannelList;
    }

    public List<ChatChannel> getLoadedChannelListById(String str) {
        if (StringUtils.isEmpty(str)) {
            return new ArrayList();
        }
        if (str.equals(MailManager.CHANNELID_MOD)) {
            return getLoadedModChannel();
        }
        if (str.equals("message")) {
            return getLoadedMessageChannel();
        }
        if (str.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
            return getLoadedDriftringBottleChannel();
        }
        if (str.equals(MailManager.CHANNELID_NEAR_BY)) {
            return getLoadedNearbyChannel();
        }
        return new ArrayList();
    }

    public List<ChatChannel> getLoadedMessageChannel() {
        if (this.loadedMessageChannelList == null) {
            this.loadedMessageChannelList = new ArrayList<>();
        }
        return this.loadedMessageChannelList;
    }

    private void removeFromLoadedChannel(ChatChannel chatChannel) {
        if (getLoadedModChannel().indexOf(chatChannel) >= 0) {
            getLoadedModChannel().remove(chatChannel);
        }
        if (getLoadedMessageChannel().indexOf(chatChannel) >= 0) {
            getLoadedMessageChannel().remove(chatChannel);
        }
        if (getLoadedDriftringBottleChannel().indexOf(chatChannel) >= 0) {
            getLoadedDriftringBottleChannel().remove(chatChannel);
        }
        if (getLoadedNearbyChannel().indexOf(chatChannel) >= 0) {
            getLoadedNearbyChannel().remove(chatChannel);
        }
    }

    public void addToLoadedChannel(ChatChannel chatChannel) {
        List<ChatChannel> loadedMsgChannels = getLoadedMsgChannels(chatChannel);
        if (loadedMsgChannels == null || isChannelInList(chatChannel, loadedMsgChannels)) {
            return;
        }
        if (MaskWordManager.isShowGroupEnable(chatChannel)) {
            loadedMsgChannels.add(chatChannel);
        }
        if (chatChannel.isModChannel() && getModChannel() != null) {
            getModChannel().refreshRenderData();
            return;
        }
        if (chatChannel.isMessageChannel() && getMessageChannel() != null) {
            getMessageChannel().refreshRenderData();
            return;
        }
        if (chatChannel.isDriftingBottleChannel() && getDriftingBottleChannel() != null) {
            getDriftingBottleChannel().refreshRenderData();
        } else {
            if (!chatChannel.isNearbyChannel() || getNearbyChannel() == null) {
                return;
            }
            getNearbyChannel().refreshRenderData();
        }
    }

    public static <T> boolean isChannelInList(ChatChannel chatChannel, List<T> list) {
        if (chatChannel != null && list != null) {
            if (list.contains(chatChannel)) {
                return true;
            }
            for (int i = 0; i < list.size(); i++) {
                if (list.get(i) != null && (list.get(i) instanceof ChatChannel) && ((ChatChannel) list.get(i)).channelID.equals(chatChannel.channelID)) {
                    return true;
                }
            }
        }
        return false;
    }

    private List<ChatChannel> getLoadedMsgChannels(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return null;
        }
        if (chatChannel.isModChannel()) {
            return getInstance().getLoadedModChannel();
        }
        if (chatChannel.isMessageChannel()) {
            return getInstance().getLoadedMessageChannel();
        }
        if (chatChannel.isDriftingBottleChannel()) {
            return getInstance().getLoadedDriftringBottleChannel();
        }
        if (chatChannel.isNearbyChannel()) {
            return getInstance().getLoadedNearbyChannel();
        }
        return null;
    }

    public ChatChannel getMainMsgChannelById(String str) {
        if (StringUtils.isEmpty(str)) {
            return null;
        }
        if (str.equals(MailManager.CHANNELID_MOD)) {
            return getModChannel();
        }
        if (str.equals("message")) {
            return getMessageChannel();
        }
        if (str.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
            return getDriftingBottleChannel();
        }
        if (str.equals(MailManager.CHANNELID_NEAR_BY)) {
            return getNearbyChannel();
        }
        return null;
    }

    public ChatChannel getMainChannel(ChatChannel chatChannel) {
        if (chatChannel.isMessageChannel()) {
            return getMessageChannel();
        }
        if (chatChannel.isModChannel()) {
            return getModChannel();
        }
        if (chatChannel.isDriftingBottleChannel()) {
            return getDriftingBottleChannel();
        }
        if (chatChannel.isNearbyChannel()) {
            return getNearbyChannel();
        }
        return null;
    }

    public ChatChannel getModChannel() {
        return this.modChannel;
    }

    public ChatChannel getMessageChannel() {
        return this.messageChannel;
    }

    public ChatChannel getDriftingBottleChannel() {
        return this.driftingBottleChannel;
    }

    public ChatChannel getNearbyChannel() {
        return this.nearbyChannel;
    }

    public Map<String, ChatChannel> getAllSysMailChannelMap() {
        Set<String> setKeySet;
        HashMap map = new HashMap();
        ConcurrentHashMap<String, ChatChannel> concurrentHashMap = this.channelMap;
        if (concurrentHashMap != null && (setKeySet = concurrentHashMap.keySet()) != null) {
            Iterator<String> it = setKeySet.iterator();
            while (it.hasNext()) {
                ChatChannel chatChannel = this.channelMap.get(it.next());
                if (chatChannel != null && chatChannel.channelType == 4 && chatChannel.mailDataList != null && chatChannel.mailDataList.size() > 0) {
                    for (int i = 0; i < chatChannel.mailDataList.size(); i++) {
                        MailData mailData = chatChannel.mailDataList.get(i);
                        if (mailData != null) {
                            map.put(mailData.getUid(), chatChannel);
                        }
                    }
                }
            }
        }
        return map;
    }

    public List<ChatChannel> getAllSysMailChannel() {
        Set<String> setKeySet;
        ArrayList arrayList = new ArrayList();
        ConcurrentHashMap<String, ChatChannel> concurrentHashMap = this.channelMap;
        if (concurrentHashMap != null && (setKeySet = concurrentHashMap.keySet()) != null) {
            Iterator<String> it = setKeySet.iterator();
            while (it.hasNext()) {
                ChatChannel chatChannel = this.channelMap.get(it.next());
                if (chatChannel != null && chatChannel.channelType == 4) {
                    arrayList.add(chatChannel);
                }
            }
        }
        return arrayList;
    }

    public ChatChannel getCountryChannel() {
        if (UserManager.getInstance().getCurrentUser() == null) {
            return null;
        }
        if (ChatServiceController.isBattleChatEnable && UserManager.getInstance().isInBattleField()) {
            this.countryChannel = getChannel(ChatTable.createChatTable(0, Integer.toString(UserManager.getInstance().getCurrentUser().crossFightSrcServerId)));
        } else {
            this.countryChannel = getChannel(ChatTable.createChatTable(0, Integer.toString(UserManager.getInstance().getCurrentUser().serverId)));
        }
        return this.countryChannel;
    }

    public ChatChannel getCountrySysChannel() {
        if (UserManager.getInstance().getCurrentUser() == null) {
            return null;
        }
        if (ChatServiceController.isBattleChatEnable && UserManager.getInstance().isInBattleField()) {
            this.countrySysChannel = getChannel(ChatTable.createChatTable(10, Integer.toString(UserManager.getInstance().getCurrentUser().crossFightSrcServerId)));
        } else {
            this.countrySysChannel = getChannel(ChatTable.createChatTable(10, Integer.toString(UserManager.getInstance().getCurrentUser().serverId)));
        }
        return this.countrySysChannel;
    }

    public ChatChannel getBattleFieldChannel() {
        if (UserManager.getInstance().getCurrentUser() == null) {
            return null;
        }
        ChatTable chatTableCreateChatTable = ChatTable.createChatTable(7, Integer.toString(UserManager.getInstance().getCurrentUser().serverId));
        boolean zIsInDragonObserverRoom = WebSocketManager.isInDragonObserverRoom();
        if (ChatServiceController.canJoinDragonRoom()) {
            chatTableCreateChatTable = ChatTable.createChatTable(7, ChatServiceController.dragonRoomId);
        } else if (zIsInDragonObserverRoom) {
            chatTableCreateChatTable = ChatTable.createChatTable(7, ChatServiceController.dragonObserverRoomId);
        } else if (ChatServiceController.isEatChickenBattle()) {
            chatTableCreateChatTable = ChatTable.createChatTable(7, UserManager.getInstance().getCurrentUser().serverId + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + UserManager.getInstance().getCurrentUser().worldId);
        } else if (ChatServiceController.canEnterDragonObserverRoom() && !zIsInDragonObserverRoom) {
            return null;
        }
        return getChannel(chatTableCreateChatTable);
    }

    public ChatChannel getAllianceChannel() {
        if (UserManager.getInstance().isCurrentUserInAlliance()) {
            this.allianceChannel = getChannel(ChatTable.createChatTable(1, UserManager.getInstance().getCurrentUser().allianceId));
        } else {
            this.allianceChannel = null;
        }
        return this.allianceChannel;
    }

    public ChatChannel getAllianceSysChannel() {
        if (UserManager.getInstance().isCurrentUserInAlliance()) {
            this.allianceSysChannel = getChannel(ChatTable.createChatTable(8, UserManager.getInstance().getCurrentUser().allianceId));
        } else {
            this.allianceSysChannel = null;
        }
        return this.allianceSysChannel;
    }

    public ChatChannel getSaCampChannel() {
        if (SwitchManager.isDisable(Constant.CHAT_SA_CAMP_CHANNEL_DONT_SHOW_TOGGLE) && !TextUtils.isEmpty(WebSocketManager.getSaCampId())) {
            ChatTable chatTableCreateChatTable = ChatTable.createChatTable(1000, WebSocketManager.getSaCampId());
            SDKLog.e(TAG, "getSaCampChannel:tableTablename:" + chatTableCreateChatTable.getTableNameAndCreate());
            this.saCampChannel = getChannel(chatTableCreateChatTable);
        } else {
            this.saCampChannel = null;
        }
        return this.saCampChannel;
    }

    public ChatChannel getSectForceChannel() {
        if (ChatServiceController.isSectForceEnable() && !TextUtils.isEmpty(WebSocketManager.getSectForceId())) {
            ChatTable chatTableCreateChatTable = ChatTable.createChatTable(1001, WebSocketManager.getSectForceId());
            SDKLog.e(TAG, "getSectForceChannel:tableTablename:" + chatTableCreateChatTable.getTableNameAndCreate());
            this.sectForceChannel = getChannel(chatTableCreateChatTable);
        } else {
            this.sectForceChannel = null;
        }
        return this.sectForceChannel;
    }

    public ChatChannel getBattleChannel() {
        if (ChatServiceController.isBattleChatEnable() && !TextUtils.isEmpty(WebSocketManager.getBattleRoomId())) {
            ChatTable chatTableCreateChatTable = ChatTable.createChatTable(1002, WebSocketManager.getBattleChannelId());
            SDKLog.e(TAG, "getBattleChannel:tableTablename:" + chatTableCreateChatTable.getTableNameAndCreate());
            this.battleChannel = getChannel(chatTableCreateChatTable);
        } else {
            this.battleChannel = null;
        }
        return this.battleChannel;
    }

    public ChatChannel getBattleCampChannel() {
        if (ChatServiceController.isBattleChatEnable() && !TextUtils.isEmpty(WebSocketManager.getBattleRoomId())) {
            ChatTable chatTableCreateChatTable = ChatTable.createChatTable(1003, WebSocketManager.getBattleCampChannelId());
            SDKLog.e(TAG, "getBattleCampChannel:tableTablename:" + chatTableCreateChatTable.getTableNameAndCreate());
            this.battleCampChannel = getChannel(chatTableCreateChatTable);
        } else {
            this.battleCampChannel = null;
        }
        return this.battleCampChannel;
    }

    public ChatChannel getGameTeamChannel() {
        if (UserManager.getInstance().getCurrentUser() != null && ChatServiceController.hasInGameTeam()) {
            return getChannel(ChatTable.createChatTable(15, WebSocketManager.getGameTeamRoomId()));
        }
        return null;
    }

    private ChatChannel initChannel(int i, String str) {
        if (i == 2 && StringUtils.isNotEmpty(str)) {
            if (str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE) && !MailManager.isDriftingBottleEnable) {
                return null;
            }
            if (str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY) && !MailManager.nearbyEnable) {
                return null;
            }
        }
        ChatChannel chatChannel = new ChatChannel();
        chatChannel.channelType = i;
        if (str != null) {
            chatChannel.channelID = str;
        }
        if (ChatServiceController.isNewMailUIEnable && (chatChannel.isMainMsgChannel() || chatChannel.channelID.equals(MailManager.CHANNELID_NOTICE) || chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP))) {
            return chatChannel;
        }
        addChatChannelInMap(chatChannel);
        return chatChannel;
    }

    private void addChatChannelInMap(ChatChannel chatChannel) {
        if (chatChannel.canUserChannelShow()) {
            this.channelMap.put(chatChannel.getChatTable().getChannelName(), chatChannel);
            if (chatChannel.isModChannel()) {
                this.modChannelList.add(chatChannel);
                return;
            }
            if (chatChannel.isMessageChannel()) {
                if (this.messageChannelList.contains(chatChannel)) {
                    return;
                }
                this.messageChannelList.add(chatChannel);
            } else if (MailManager.isDriftingBottleEnable && chatChannel.isDriftingBottleChannel()) {
                this.driftingBottleChannelList.add(chatChannel);
            } else if (MailManager.nearbyEnable && chatChannel.isNearbyChannel()) {
                this.nearbyChannelList.add(chatChannel);
            }
        }
    }

    public ChatChannel addDummyChannel(int i, String str) {
        return initChannel(i, str);
    }

    private void removeChannel(String str) {
        CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList;
        if (StringUtils.isNotEmpty(str) && this.channelMap.containsKey(str)) {
            try {
                ChatChannel chatChannel = this.channelMap.get(str);
                if (chatChannel != null) {
                    if (chatChannel.isModChannel()) {
                        CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList2 = this.modChannelList;
                        if (copyOnWriteArrayList2 != null && copyOnWriteArrayList2.contains(chatChannel)) {
                            this.modChannelList.remove(chatChannel);
                        }
                    } else if (chatChannel.isMessageChannel()) {
                        CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList3 = this.messageChannelList;
                        if (copyOnWriteArrayList3 != null && copyOnWriteArrayList3.contains(chatChannel)) {
                            this.messageChannelList.remove(chatChannel);
                        }
                    } else if (MailManager.isDriftingBottleEnable && chatChannel.isDriftingBottleChannel()) {
                        CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList4 = this.driftingBottleChannelList;
                        if (copyOnWriteArrayList4 != null && copyOnWriteArrayList4.contains(chatChannel)) {
                            this.driftingBottleChannelList.remove(chatChannel);
                        }
                    } else if (MailManager.nearbyEnable && chatChannel.isNearbyChannel() && (copyOnWriteArrayList = this.nearbyChannelList) != null && copyOnWriteArrayList.contains(chatChannel)) {
                        this.nearbyChannelList.remove(chatChannel);
                    }
                }
                if (this.channelMap.containsKey(str)) {
                    this.channelMap.remove(str);
                }
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
    }

    public long getLatestUserChatTime() {
        ChatChannel chatChannel;
        ConcurrentHashMap<String, ChatChannel> concurrentHashMap = this.channelMap;
        long j = 0;
        if (concurrentHashMap != null) {
            for (String str : concurrentHashMap.keySet()) {
                if (StringUtils.isNotEmpty(str) && (chatChannel = this.channelMap.get(str)) != null && chatChannel.isUserChatChannel() && chatChannel.channelID.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG) && chatChannel.latestTime > j) {
                    j = chatChannel.latestTime;
                }
            }
        }
        return j;
    }

    public String getChannelInfo() {
        String strAddCommaToParam = "";
        this.simulateReturnChannelInfo = "";
        this.newServerChannels = new ArrayList<>();
        Iterator<String> it = this.channelMap.keySet().iterator();
        String str = "";
        String actualUidFromChannelId = str;
        long j = 0;
        while (it.hasNext()) {
            ChatChannel chatChannel = this.channelMap.get(it.next());
            if (chatChannel.containCurrentUser() && !ChannelUtils.isRandomChat(chatChannel.channelType)) {
                if (chatChannel.channelType != 2 && chatChannel.channelType != 4) {
                    if (!WebSocketManager.isRecieveFromWebSocket(chatChannel.channelType)) {
                        String strAddCommaToParam2 = addCommaToParam(strAddCommaToParam);
                        this.simulateReturnChannelInfo = addCommaToParam(this.simulateReturnChannelInfo);
                        strAddCommaToParam = strAddCommaToParam2 + chatChannel.channelID + AESEncryptionHelper.SEPARATOR + chatChannel.dbMaxSeqId + AESEncryptionHelper.SEPARATOR + chatChannel.channelType;
                        this.simulateReturnChannelInfo += chatChannel.channelType + AESEncryptionHelper.SEPARATOR + chatChannel.channelID + AESEncryptionHelper.SEPARATOR + (chatChannel.dbMaxSeqId - 1) + AESEncryptionHelper.SEPARATOR + chatChannel.dbMaxSeqId;
                        chatChannel.prevDBMaxSeqId = chatChannel.dbMaxSeqId;
                    } else {
                        this.newServerChannels.add(chatChannel);
                    }
                } else if (chatChannel.channelType == 2 && chatChannel.isNotMainMsgChannel() && !chatChannel.isNearbyChannel() && (!ConfigManager.useWebSocketServer || !ConfigManager.pm_standalone_read)) {
                    if (StringUtils.isNotEmpty(chatChannel.latestId) && chatChannel.latestTime > j) {
                        long j2 = chatChannel.latestTime;
                        str = chatChannel.latestId;
                        actualUidFromChannelId = getActualUidFromChannelId(chatChannel.channelID);
                        j = j2;
                    }
                }
            }
        }
        if (ChatServiceController.isNewMailListEnable) {
            strAddCommaToParam = addCommaToParam(strAddCommaToParam);
            if (!ConfigManager.useWebSocketServer || !ConfigManager.pm_standalone_read) {
                if (j != 0 && StringUtils.isNotEmpty(str)) {
                    strAddCommaToParam = strAddCommaToParam + actualUidFromChannelId + AESEncryptionHelper.SEPARATOR + str + "|2";
                } else {
                    strAddCommaToParam = strAddCommaToParam + "0|0|2";
                }
            }
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "result", strAddCommaToParam);
        return strAddCommaToParam;
    }

    public String getLatestSystemMailInfo() {
        String currentUserId = UserManager.getInstance().getCurrentUserId();
        if (currentUserId != null && !currentUserId.equals("")) {
            String sharePreferenceString = SharePreferenceUtil.getSharePreferenceString(ChatServiceController.hostActivity, currentUserId + SharePreferenceUtil.MAIL_UPODATE_DATA, "");
            if (!sharePreferenceString.equals("")) {
                return sharePreferenceString;
            }
        }
        return "0|0|80";
    }

    private String addCommaToParam(String str) {
        if (!StringUtils.isNotEmpty(str)) {
            return str;
        }
        return str + ",";
    }

    public String getSimulateReturnChannelInfo() {
        ServiceInterface.getChannelInfo();
        ConfigManager.setMailPullState(false);
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "simulateReturnChannelInfo", this.simulateReturnChannelInfo);
        return this.simulateReturnChannelInfo;
    }

    public ArrayList<ChatChannel> getNewServerChannels() {
        return this.newServerChannels;
    }

    public void handleChannelInfo(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "channelInfo", str, "channelMap.size", Integer.valueOf(this.channelMap.size()));
        if (StringUtils.isEmpty(str)) {
            return;
        }
        isHandlingChannelInfo = true;
        for (String str2 : str.split(",")) {
            String[] strArrSplit = str2.split("\\|");
            if (strArrSplit.length > 1) {
                String str3 = strArrSplit[1];
                int i = Integer.parseInt(strArrSplit[0]);
                if (str3.equals(Constants.NULL_VERSION_ID)) {
                    if (i == 0 || i == 10) {
                        str3 = UserManager.getInstance().getCurrentUser().serverId + "";
                    } else if (i == 1 || i == 8) {
                        str3 = UserManager.getInstance().getCurrentUser().allianceId;
                    }
                }
                ChatTable chatTable = new ChatTable(str3, i);
                ChatChannel channel = getInstance().getChannel(chatTable);
                LogUtil.printVariables(4, LogUtil.TAG_CORE, "channelName", chatTable.getChannelName(), "channel", channel);
                if (channel != null) {
                    channel.hasLoadingAllNew = false;
                    if (i != 2 && i != 4 && !WebSocketManager.isRecieveFromWebSocket(i) && !channel.isNearbyChannel()) {
                        channel.serverMaxSeqId = Integer.parseInt(strArrSplit[3]);
                        channel.serverMinSeqId = Integer.parseInt(strArrSplit[2]);
                        LogUtil.printVariables(4, LogUtil.TAG_CORE, "serverMaxSeqId", Integer.valueOf(channel.serverMaxSeqId), "serverMinSeqId", Integer.valueOf(channel.serverMinSeqId), "prevDBMaxSeqId", Integer.valueOf(channel.prevDBMaxSeqId), "hasInitLoaded", Boolean.valueOf(channel.hasInitLoaded()));
                        if (channel.prevDBMaxSeqId > 0 && !channel.hasInitLoaded()) {
                            LogUtil.printVariables(4, LogUtil.TAG_CORE, "loadMoreMsg");
                            channel.loadMoreMsg();
                            DBManager.getInstance().updateChannel(channel);
                        }
                    }
                }
            }
        }
        if (ChatServiceController.getChatFragment() != null) {
            ChatServiceController.getChatFragment().refreshHasMoreData(ChatServiceController.getChatFragment().getCurrentChannel());
        }
    }

    private void preProcessSysMailChannel(ChatChannel chatChannel) {
        if (chatChannel.channelID.equals(MailManager.CHANNELID_MONSTER) || chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE) || chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP) || chatChannel.channelID.equals(MailManager.CHANNELID_REPUTATION) || chatChannel.channelID.equals(MailManager.CHANNELID_KNIGHT) || chatChannel.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS)) {
            loadMoreSysMailFromDB(chatChannel, -1L);
        }
        calcUnreadCount(chatChannel);
    }

    public void loadMoreMsgFromDB(final ChatChannel chatChannel, final int i, final int i2, final int i3, final boolean z) {
        if (chatChannel == null || ChannelUtils.isRandomChat(chatChannel.channelType)) {
            return;
        }
        this.executorService.execute(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (z || chatChannel.channelType == 2) {
                        SDKLog.d(ChannelManager.TAG, "loadMoreMsgFromDB getMsgsByTime");
                        List<MsgItem> msgsByTime = DBManager.getInstance().getMsgsByTime(chatChannel.getChatTable(), i3, chatChannel.channelType == 14 ? 200 : 20);
                        if (msgsByTime != null) {
                            MsgItem[] msgItemArr = (MsgItem[]) msgsByTime.toArray(new MsgItem[0]);
                            if (msgItemArr.length <= 0) {
                                return;
                            }
                            SDKLog.d(ChannelManager.TAG, "loadMoreMsgFromDB 1 channel.channelID:" + chatChannel.channelID + ", dbItemsArray.length:" + msgItemArr.length);
                            ServiceInterface.handleMessage(msgItemArr, chatChannel.channelID, chatChannel.customName, false, false);
                            SDKLog.d(ChannelManager.TAG, "loadMoreMsgFromDB 1 finish");
                        }
                    } else if (chatChannel.channelType == 0 || chatChannel.channelType == 1 || chatChannel.channelType == 8 || chatChannel.channelType == 3 || chatChannel.channelType == 7 || chatChannel.channelType == 10 || chatChannel.channelType == 11 || chatChannel.channelType == 15) {
                        SDKLog.d(ChannelManager.TAG, "loadMoreMsgFromDB getChatMsgBySection");
                        MsgItem[] msgItemArr2 = (MsgItem[]) DBManager.getInstance().getChatMsgBySection(chatChannel.getChatTable(), i2, i).toArray(new MsgItem[0]);
                        if (msgItemArr2.length <= 0) {
                            return;
                        }
                        SDKLog.d(ChannelManager.TAG, "loadMoreMsgFromDB 2 channel.channelID:" + chatChannel.channelID + ", dbItemsArray.length:" + msgItemArr2.length);
                        ServiceInterface.handleMessage(msgItemArr2, chatChannel.channelID, chatChannel.customName, false, false);
                        SDKLog.d(ChannelManager.TAG, "loadMoreMsgFromDB 2 finish");
                    }
                } catch (Exception e) {
                    SDKLog.e(ChannelManager.TAG, "loadMoreMsgFromDB err:", e);
                }
            }
        });
    }

    public void loadMoreMsgToCreateTimeFromDB(final ChatChannel chatChannel, final int i, final int i2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "minCreateTime", Integer.valueOf(i2), "maxCreateTime", Integer.valueOf(i));
        if (chatChannel == null || ChannelUtils.isRandomChat(chatChannel.channelType)) {
            return;
        }
        this.executorService.execute(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.2
            @Override // java.lang.Runnable
            public void run() {
                try {
                    List<MsgItem> msgsByTimeRange = DBManager.getInstance().getMsgsByTimeRange(chatChannel.getChatTable(), i, i2);
                    if (msgsByTimeRange != null) {
                        MsgItem[] msgItemArr = (MsgItem[]) msgsByTimeRange.toArray(new MsgItem[0]);
                        if (msgItemArr.length <= 0) {
                            return;
                        }
                        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channel.channelID", chatChannel.channelID, "dbItemsArray.length", Integer.valueOf(msgItemArr.length));
                        ServiceInterface.handleMessage(msgItemArr, chatChannel.channelID, chatChannel.customName, false, false);
                        chatChannel.setAtMeMsgReaded(i2);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void setAtMeMsgReaded(final ChatChannel chatChannel, final int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "minCreateTime", Integer.valueOf(i));
        if (chatChannel == null || !chatChannel.isCountryOrAllianceChannel()) {
            return;
        }
        this.executorService.execute(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.3
            @Override // java.lang.Runnable
            public void run() {
                try {
                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "start setAtMeMsgReaded");
                    chatChannel.setAtMeMsgReaded(i);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public int getSysMailDBCount(ChatChannel chatChannel) {
        return DBManager.getInstance().getSysMailDBCountByTime(chatChannel.getChatTable(), -1);
    }

    public int getUnreadSysMailDBCount(ChatChannel chatChannel) {
        return DBManager.getInstance().getUnreadSysMailDBCountByTime(chatChannel.getChatTable(), -1);
    }

    private void calcUnreadCount(ChatChannel chatChannel) {
        if (chatChannel != null && chatChannel.channelType == 4 && isNeedCalculateUnreadCount(chatChannel.channelID)) {
            chatChannel.setUnreadCount(DBManager.getInstance().getUnreadCountOfSysMail(chatChannel.getChatTable()));
        }
    }

    public void loadMoreRecycleBinMailFromDBForGame(final ChatChannel chatChannel) {
        if (chatChannel == null || chatChannel.channelType != 4) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channel.channelId", chatChannel.channelID);
        this.executorService.execute(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.4
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ArrayList<MailData> recycleMailByTime = DBManager.getInstance().getRecycleMailByTime(chatChannel.getChatTable(), chatChannel.latestLoadedMailRecycleTime, 20);
                    int size = recycleMailByTime.size();
                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "loadNum", Integer.valueOf(size));
                    if (size <= 0) {
                        JniController.getInstance().excuteJNIVoidMethod("postSysMailLoadComplete", new Object[]{0});
                    } else {
                        ChannelManager.this.transportMailListToGame(chatChannel, recycleMailByTime);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                } catch (OutOfMemoryError e2) {
                    e2.printStackTrace();
                }
            }
        });
    }

    public void loadMoreSysMailFromDBForGame(final ChatChannel chatChannel, final long j) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "lastMailTime", Long.valueOf(j));
        if (chatChannel == null || chatChannel.channelType != 4 || chatChannel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channel.channelId", chatChannel.channelID);
        this.executorService.execute(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.5
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ArrayList<MailData> sysMailByTime = DBManager.getInstance().getSysMailByTime(chatChannel.getChatTable(), j, 20);
                    int size = sysMailByTime.size();
                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "loadNum", Integer.valueOf(size), "channel.channelId", chatChannel.channelID);
                    if (size <= 0) {
                        JniController.getInstance().excuteJNIVoidMethod("postSysMailLoadComplete", new Object[]{0});
                    } else {
                        ChannelManager.this.transportMailListToGame(chatChannel, sysMailByTime);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                } catch (OutOfMemoryError e2) {
                    e2.printStackTrace();
                }
            }
        });
    }

    public void transportMailListToGame(ChatChannel chatChannel, List<MailData> list) {
        if (chatChannel.isDialogChannel()) {
            MailData mailDataCreateDialogSystemMail = MailManager.getInstance().createDialogSystemMail(chatChannel, list, true);
            if (mailDataCreateDialogSystemMail != null) {
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelId", chatChannel.channelID);
                MailManager.getInstance().transportMailDataForGame(mailDataCreateDialogSystemMail);
                return;
            }
            return;
        }
        ArrayList arrayList = new ArrayList();
        for (int i = 0; i < list.size(); i++) {
            MailData mailData = list.get(i);
            if (mailData != null) {
                mailData.setNeedParseByForce(false);
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailData.contents", mailData.getContents(), "CreateTime", Long.valueOf(mailData.getCreateTime()));
                MailData mailDataHandleMailData = ServiceInterface.handleMailData(4, MailManager.getInstance().parseMailDataContent(mailData), true, false);
                if (mailDataHandleMailData.getType() == 4) {
                    mailDataHandleMailData.setContents("");
                }
                chatChannel.addInLoadMailUidList(mailDataHandleMailData.getUid());
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailData.getUid", mailDataHandleMailData.getUid(), "channel.channelID", chatChannel.channelID);
                arrayList.add(mailDataHandleMailData);
            }
        }
        try {
            MailManager.getInstance().transportMailArray(JSON.toJSONString(arrayList));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void loadMoreSysMailFromDB(final ChatChannel chatChannel, final long j) {
        if (chatChannel == null || chatChannel.channelType != 4) {
            return;
        }
        this.executorService.execute(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.6
            @Override // java.lang.Runnable
            public void run() {
                MailData mailData;
                ArrayList<MailData> sysMailByTime = DBManager.getInstance().getSysMailByTime(chatChannel.getChatTable(), j, 20);
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "size", Integer.valueOf(sysMailByTime.size()));
                if (sysMailByTime.size() <= 0) {
                    if (ChatServiceController.getSysMailListFragment() != null) {
                        ChatServiceController.getSysMailListFragment().onLoadMoreComplete();
                    }
                    if (ChatServiceController.getRecyclerSysMailActivity() != null) {
                        ChatServiceController.getRecyclerSysMailActivity().notifyLoadMoreCompleted();
                        return;
                    }
                    return;
                }
                if (sysMailByTime.size() > 0) {
                    ArrayList arrayList = new ArrayList();
                    for (int i = 0; i < sysMailByTime.size(); i++) {
                        MailData mailData2 = sysMailByTime.get(i);
                        if (mailData2 != null && (mailData = ServiceInterface.parseMailData(mailData2, true)) != null) {
                            arrayList.add(mailData);
                        }
                    }
                    if (arrayList.size() > 0) {
                        String channelId = "";
                        ChatChannel channel = null;
                        for (int i2 = 0; i2 < arrayList.size(); i2++) {
                            try {
                                MailData mailData3 = (MailData) arrayList.get(i2);
                                if (mailData3 != null) {
                                    if (StringUtils.isEmpty(channelId)) {
                                        channelId = mailData3.getChannelId();
                                    }
                                    channel = ChannelManager.getInstance().getChannel(4, mailData3.getChannelId());
                                    if (channel != null) {
                                        channel.addNewMailData(mailData3);
                                        channel.latestLoadedMailCreateTime = mailData3.getCreateTime();
                                    }
                                }
                            } catch (Exception e) {
                                LogUtil.printException(e);
                                return;
                            }
                        }
                        if (channel != null && channel.mailDataList != null) {
                            SortUtil.getInstance().refreshListOrder(channel.mailDataList, MailData.class);
                        }
                        if (StringUtils.isNotEmpty(ChannelManager.currentOpenedChannel) && ChannelManager.currentOpenedChannel.equals(channelId)) {
                            ChannelManager.this.postNotifyPopup(channelId);
                        }
                        if (ChatServiceController.getSysMailListFragment() != null) {
                            ChatServiceController.getSysMailListFragment().onLoadMoreComplete();
                        }
                        if (ChatServiceController.getRecyclerSysMailActivity() != null) {
                            ChatServiceController.getRecyclerSysMailActivity().notifyLoadMoreCompleted();
                        }
                    }
                }
            }
        });
    }

    public void loadMoreRecycleBinMailFromDB(final ChatChannel chatChannel, final long j) {
        if (chatChannel == null || chatChannel.channelType != 4) {
            return;
        }
        this.executorService.execute(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.7
            @Override // java.lang.Runnable
            public void run() {
                MailData mailData;
                ArrayList<MailData> recycleMailByTime = DBManager.getInstance().getRecycleMailByTime(chatChannel.getChatTable(), j, 20);
                if (recycleMailByTime.size() <= 0) {
                    if (ChatServiceController.getSysMailListFragment() != null) {
                        ChatServiceController.getSysMailListFragment().onLoadMoreComplete();
                    }
                    if (ChatServiceController.getRecyclerSysMailActivity() != null) {
                        ChatServiceController.getRecyclerSysMailActivity().notifyLoadMoreCompleted();
                        return;
                    }
                    return;
                }
                if (recycleMailByTime.size() > 0) {
                    ArrayList arrayList = new ArrayList();
                    for (int i = 0; i < recycleMailByTime.size(); i++) {
                        MailData mailData2 = recycleMailByTime.get(i);
                        if (mailData2 != null && (mailData = ServiceInterface.parseMailData(mailData2, true)) != null) {
                            arrayList.add(mailData);
                        }
                    }
                    if (arrayList.size() > 0) {
                        String channelId = "";
                        ChatChannel channel = null;
                        for (int i2 = 0; i2 < arrayList.size(); i2++) {
                            try {
                                MailData mailData3 = (MailData) arrayList.get(i2);
                                if (mailData3 != null) {
                                    if (StringUtils.isEmpty(channelId)) {
                                        channelId = mailData3.getChannelId();
                                    }
                                    channel = ChannelManager.getInstance().getChannel(4, mailData3.getChannelId());
                                    if (channel != null) {
                                        channel.addNewMailData(mailData3);
                                        if (channel.latestLoadedMailRecycleTime == -1 || channel.latestLoadedMailRecycleTime > mailData3.getRecycleTime()) {
                                            channel.latestLoadedMailRecycleTime = mailData3.getRecycleTime();
                                        }
                                    }
                                }
                            } catch (Exception e) {
                                LogUtil.printException(e);
                                return;
                            }
                        }
                        if (channel != null && channel.mailDataList != null) {
                            SortUtil.getInstance().refreshListOrder(channel.mailDataList, MailData.class);
                        }
                        if (StringUtils.isNotEmpty(ChannelManager.currentOpenedChannel) && ChannelManager.currentOpenedChannel.equals(channelId)) {
                            ChannelManager.this.postNotifyPopup(channelId);
                        }
                        if (ChatServiceController.getSysMailListFragment() != null) {
                            ChatServiceController.getSysMailListFragment().onLoadMoreComplete();
                        }
                        if (ChatServiceController.getRecyclerSysMailActivity() != null) {
                            ChatServiceController.getRecyclerSysMailActivity().notifyLoadMoreCompleted();
                        }
                    }
                }
            }
        });
    }

    public void loadMoreUnreadSysMailFromDB(ChatChannel chatChannel, long j) {
        if (chatChannel == null || chatChannel.channelType != 4) {
            return;
        }
        final ArrayList<MailData> unreadSysMailByTime = DBManager.getInstance().getUnreadSysMailByTime(chatChannel.getChatTable(), j, 20);
        if (unreadSysMailByTime.size() <= 0) {
            if (ChatServiceController.getSysMailListFragment() != null) {
                ChatServiceController.getSysMailListFragment().onLoadMoreComplete();
            }
        } else {
            this.executorService.execute(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.8
                @Override // java.lang.Runnable
                public void run() {
                    MailData mailData;
                    if (unreadSysMailByTime.size() > 0) {
                        final ArrayList arrayList = new ArrayList();
                        for (int i = 0; i < unreadSysMailByTime.size(); i++) {
                            MailData mailData2 = (MailData) unreadSysMailByTime.get(i);
                            if (mailData2 != null && (mailData = ServiceInterface.parseMailData(mailData2, true)) != null) {
                                arrayList.add(mailData);
                            }
                        }
                        if (arrayList.size() > 0) {
                            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.8.1
                                @Override // java.lang.Runnable
                                public void run() {
                                    String channelId = "";
                                    ChatChannel channel = null;
                                    for (int i2 = 0; i2 < arrayList.size(); i2++) {
                                        try {
                                            MailData mailData3 = (MailData) arrayList.get(i2);
                                            if (mailData3 != null) {
                                                if (StringUtils.isEmpty(channelId)) {
                                                    channelId = mailData3.getChannelId();
                                                }
                                                channel = ChannelManager.getInstance().getChannel(4, mailData3.getChannelId());
                                                if (channel != null) {
                                                    channel.addNewMailData(mailData3);
                                                }
                                            }
                                        } catch (Exception e) {
                                            LogUtil.printException(e);
                                            return;
                                        }
                                    }
                                    if (channel != null && channel.mailDataList != null) {
                                        SortUtil.getInstance().refreshListOrder(channel.mailDataList, MailData.class);
                                    }
                                    if (StringUtils.isNotEmpty(ChannelManager.currentOpenedChannel) && ChannelManager.currentOpenedChannel.equals(channelId)) {
                                        ChannelManager.this.postNotifyPopup(channelId);
                                    }
                                    if (ChatServiceController.getSysMailListFragment() != null) {
                                        ChatServiceController.getSysMailListFragment().onLoadMoreComplete();
                                    }
                                }
                            });
                        }
                    }
                }
            });
        }
    }

    public void postNotifyPopup(String str) {
        MailData rePutationMailData;
        if (str.equals(MailManager.CHANNELID_MONSTER) || str.equals(MailManager.CHANNELID_RESOURCE) || str.equals(MailManager.CHANNELID_KNIGHT) || str.equals(MailManager.CHANNELID_REPUTATION) || str.equals(MailManager.CHANNELID_NEW_WORLD_BOSS)) {
            ChatChannel channel = getInstance().getChannel(4, str);
            if (channel.channelID.equals(MailManager.CHANNELID_MONSTER)) {
                rePutationMailData = channel.getMonsterMailData();
            } else if (channel.channelID.equals(MailManager.CHANNELID_RESOURCE)) {
                rePutationMailData = channel.getResourceMailData();
            } else if (channel.channelID.equals(MailManager.CHANNELID_KNIGHT)) {
                rePutationMailData = channel.getKnightMailData();
            } else if (channel.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS)) {
                rePutationMailData = channel.getNewWorldBossMailData();
            } else {
                rePutationMailData = channel.channelID.equals(MailManager.CHANNELID_REPUTATION) ? channel.getRePutationMailData() : null;
            }
            if (rePutationMailData != null) {
                try {
                    MailManager.getInstance().transportMailInfo(JSON.toJSONString(rePutationMailData), 0);
                    if (channel.channelID.equals(MailManager.CHANNELID_KNIGHT)) {
                        String mailUidsByConfigType = channel.getMailUidsByConfigType(1);
                        if (StringUtils.isNotEmpty(mailUidsByConfigType)) {
                            JniController.getInstance().excuteJNIVoidMethod("readMutiMail", new Object[]{mailUidsByConfigType});
                        }
                    } else {
                        JniController.getInstance().excuteJNIVoidMethod("readDialogMail", new Object[]{Integer.valueOf(rePutationMailData.getType()), false, ""});
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        }
    }

    public void loadAllNew(ChatChannel chatChannel) {
        int newMsgMinSeqId = chatChannel.getNewMsgCount() < 200 ? chatChannel.getNewMsgMinSeqId() : chatChannel.getNewMsgMaxSeqId() - 199;
        chatChannel.firstNewMsgSeqId = newMsgMinSeqId;
        JniController.getInstance().excuteJNIVoidMethod("getMsgBySeqId", new Object[]{Integer.valueOf(newMsgMinSeqId), Integer.valueOf(chatChannel.getNewMsgMaxSeqId()), Integer.valueOf(chatChannel.channelType), chatChannel.channelID});
    }

    public int loadLatestAtMsg(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return -1;
        }
        int maxCreateTime = chatChannel.getMaxCreateTime();
        int earliestAtMeMsgCreateTime = chatChannel.getEarliestAtMeMsgCreateTime(maxCreateTime);
        int minCreateTime = chatChannel.getMinCreateTime();
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "maxCreateTime", Integer.valueOf(maxCreateTime), "minCreateTime", Integer.valueOf(minCreateTime), "earliestAtMeMsgTime", Integer.valueOf(earliestAtMeMsgCreateTime));
        if (earliestAtMeMsgCreateTime < minCreateTime) {
            LogUtil.printVariables(2, LogUtil.TAG_DEBUG, "加载历史消息");
            loadMoreMsgToCreateTimeFromDB(chatChannel, minCreateTime, earliestAtMeMsgCreateTime);
            return -1;
        }
        LogUtil.printVariables(2, LogUtil.TAG_DEBUG, "跳转定位:", Integer.valueOf(chatChannel.getIndexByCreateTime(earliestAtMeMsgCreateTime)));
        setAtMeMsgReaded(chatChannel, earliestAtMeMsgCreateTime);
        return chatChannel.getIndexByCreateTime(earliestAtMeMsgCreateTime);
    }

    public ChatChannel getChannelByViewIndex(int i) {
        if (ChatServiceController.getChatFragment() == null || ChatServiceController.getChatFragment().getChannelView(i) == null) {
            return null;
        }
        return ChatServiceController.getChatFragment().getChannelView(i).chatChannel;
    }

    public ChatChannel getChannelFromMemory(ChatTable chatTable) {
        ChatChannel chatChannel = this.channelMap.get(chatTable.getChannelName());
        return chatChannel == null ? initChannel(chatTable.channelType, chatTable.channelID) : chatChannel;
    }

    public ChatChannel getChannel(ChatTable chatTable) {
        ChatChannel chatChannelInitChannel = this.channelMap.get(chatTable.getChannelName());
        if (chatChannelInitChannel == null) {
            if (chatTable.needNotSaveDB()) {
                chatChannelInitChannel = DBManager.getInstance().getChannel(chatTable);
            }
            if (chatChannelInitChannel == null) {
                chatChannelInitChannel = initChannel(chatTable.channelType, chatTable.channelID);
                if (chatChannelInitChannel != null) {
                    chatChannelInitChannel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                    DBManager.getInstance().insertChannel(chatChannelInitChannel);
                }
            } else {
                if (ChatServiceController.isNewMailUIEnable && (chatChannelInitChannel.channelID.equals(MailManager.CHANNELID_NOTICE) || chatChannelInitChannel.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP))) {
                    return chatChannelInitChannel;
                }
                addChatChannelInMap(chatChannelInitChannel);
            }
        }
        return chatChannelInitChannel;
    }

    public ChatChannel getChannel(int i) {
        if (i == 0) {
            return getCountryChannel();
        }
        if (i == 1) {
            return getAllianceChannel();
        }
        if (i == 7) {
            return getBattleFieldChannel();
        }
        if (i == 8) {
            return getAllianceSysChannel();
        }
        if (i == 10) {
            return getCountrySysChannel();
        }
        if (i == 1002) {
            return getBattleChannel();
        }
        if (i == 1003) {
            return getBattleCampChannel();
        }
        String customChannelId = "";
        if (i == 6) {
            LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
            if (localConfig != null) {
                if (StringUtils.isNotEmpty(localConfig.randomChannelId)) {
                    if (localConfig.randomChatMode == 1) {
                        customChannelId = localConfig.randomChannelId;
                        i = 13;
                    } else if (localConfig.randomChatMode == 2) {
                        customChannelId = localConfig.randomChannelId;
                        i = 12;
                    }
                } else {
                    i = localConfig.getCustomChannelType();
                    customChannelId = localConfig.getCustomChannelId();
                }
            }
        } else {
            if (UserManager.getInstance().getCurrentMail() != null) {
                customChannelId = UserManager.getInstance().getCurrentMail().opponentUid;
            }
            if (ChatServiceController.isModContactMode() && !UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
                customChannelId = customChannelId + DBDefinition.CHANNEL_ID_POSTFIX_MOD;
            } else if (ChatServiceController.isDriftingBottleContactMode() && !UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
                customChannelId = customChannelId + DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE;
            } else if (ChatServiceController.isNearbyContactMode() && !UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY)) {
                customChannelId = customChannelId + DBDefinition.CHANNEL_ID_POSTFIX_NEARBY;
            }
        }
        return getInstance().getChannel(i, customChannelId);
    }

    public ChatChannel getChannel(int i, String str) {
        List<String> list;
        if (i == 0) {
            return getCountryChannel();
        }
        if (i == 7) {
            return getBattleFieldChannel();
        }
        if (i == 1) {
            return getAllianceChannel();
        }
        if (i == 8) {
            return getAllianceSysChannel();
        }
        if (i == 10) {
            return getCountrySysChannel();
        }
        if (i == 3 || i == 11) {
            return getChannel(ChatTable.createChatTable(i, str));
        }
        if (i == 14) {
            return getChannel(ChatTable.createChatTable(i, str));
        }
        if (i == 15) {
            return getChannel(ChatTable.createChatTable(i, WebSocketManager.getGameTeamRoomId()));
        }
        if (i == 1002) {
            return getChannel(ChatTable.createChatTable(i, WebSocketManager.getBattleChannelId()));
        }
        if (i == 1003) {
            return getChannel(ChatTable.createChatTable(i, WebSocketManager.getBattleCampChannelId()));
        }
        if (!StringUtils.isEmpty(str)) {
            if (i == 2 && ConfigManager.useWebSocketServer && ((ConfigManager.pm_standalone_read || (!ConfigManager.pm_standalone_read && str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY))) && isNotMsgChannel(str) && !str.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG) && ((list = this.userChatChannelInDB) == null || (list != null && !list.contains(str))))) {
                str = DBDefinition.CHANNEL_ID_PREFIX_STANDALONG + str;
            }
            return getChannel(ChatTable.createChatTable(i, str));
        }
        LogUtil.trackMessage("ChatChannel.getChannel return null, channelType=" + i + " fromUid=" + str);
        return null;
    }

    public void setIsMemberFlag(String str, boolean z) {
        ChatChannel channel = getChannel(ChatTable.createChatTable(3, str));
        if (channel != null) {
            channel.setMember(z);
            DBManager.getInstance().updateChannel(channel);
        }
    }

    public boolean getIsMemberFlag(String str) {
        ChatChannel channel = getChannel(ChatTable.createChatTable(3, str));
        if (channel != null) {
            return channel.isMember();
        }
        return false;
    }

    public String getChatRoomMemberStr(String str) {
        ChatChannel channel = getChannel(ChatTable.createChatTable(3, str));
        if (channel != null) {
            return ChatChannel.getMembersString(channel.memberUidArray);
        }
        return "";
    }

    public void setChannelMemberArray(String str, String str2, String str3) {
        ChatChannel channel = getChannel(ChatTable.createChatTable(3, str));
        if (!str2.equals("")) {
            channel.memberUidArray.clear();
            String[] strArrSplit = str2.split(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
            for (int i = 0; i < strArrSplit.length; i++) {
                if (!strArrSplit[i].equals("")) {
                    channel.memberUidArray.add(strArrSplit[i]);
                }
            }
            channel.isMemberUidChanged = true;
            channel.refreshChatRoomChannelImage();
        }
        if (!str3.equals("")) {
            channel.customName = str3;
        }
        DBManager.getInstance().updateChannel(channel);
    }

    public void updateChannelMemberArray(String str, String str2, boolean z) {
        if (str2.equals("")) {
            return;
        }
        ChatChannel channel = getChannel(ChatTable.createChatTable(3, str));
        if (channel.memberUidArray == null) {
            if (!z) {
                return;
            } else {
                channel.memberUidArray = new ArrayList<>();
            }
        }
        String[] strArrSplit = str2.split(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
        for (int i = 0; i < strArrSplit.length; i++) {
            if (!strArrSplit[i].equals("")) {
                if (z && !channel.memberUidArray.contains(strArrSplit[i])) {
                    channel.memberUidArray.add(strArrSplit[i]);
                    channel.isMemberUidChanged = true;
                } else if (!z && channel.memberUidArray.contains(strArrSplit[i])) {
                    channel.memberUidArray.remove(strArrSplit[i]);
                    channel.isMemberUidChanged = true;
                }
            }
        }
        if (channel.isMemberUidChanged) {
            channel.refreshChatRoomChannelImage();
        }
        DBManager.getInstance().updateChannel(channel);
    }

    public void setChatRoomFounder(String str, String str2) {
        if (str2.equals("")) {
            return;
        }
        ChatChannel channel = getChannel(ChatTable.createChatTable(3, str));
        if (channel != null) {
            channel.roomOwner = str2;
        }
        DBManager.getInstance().updateChannel(channel);
    }

    public ArrayList<String> getChatRoomMemberArrayByKey(String str) {
        ArrayList<String> arrayList = getChannel(ChatTable.createChatTable(3, str)).memberUidArray;
        if (arrayList != null && !UserManager.getInstance().getCurrentUser().uid.equals("") && !arrayList.contains(UserManager.getInstance().getCurrentUser().uid)) {
            arrayList.add(UserManager.getInstance().getCurrentUser().uid);
        }
        return arrayList;
    }

    public String getChatRoomFounderByKey(String str) {
        return getChannel(ChatTable.createChatTable(3, str)).roomOwner;
    }

    public void setNoMoreDataFlag(int i, boolean z) {
        if (getChannelByViewIndex(i) != null) {
            getChannelByViewIndex(i).noMoreDataFlag = z;
        }
    }

    public boolean getNoMoreDataFlag(int i) {
        if (getChannelByViewIndex(i) == null) {
            return false;
        }
        return getChannelByViewIndex(i).noMoreDataFlag;
    }

    public void removeAllMailMsgByUid(String str) {
        final ChatChannel channel = getChannel(2, str);
        if (channel != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.9
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        channel.msgList.clear();
                        channel.getChannelView().getMessagesAdapter().notifyDataSetChanged();
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public void deleteChatroomChannel(ChatTable chatTable) {
        removeChannel(chatTable.getChannelName());
        DBManager.getInstance().deleteChannel(chatTable);
    }

    public void deleteChannel(ChatChannel chatChannel) {
        if (chatChannel == null || chatChannel.channelType == 0 || chatChannel.channelType == 7 || chatChannel.channelType == 1 || chatChannel.channelType == 8 || chatChannel.channelType == 10) {
            return;
        }
        if (!ChatServiceController.isNewMailUIEnable || ((ChatServiceController.isNewMailUIEnable && chatChannel.channelType == 2 && StringUtils.isNotEmpty(chatChannel.channelID) && !chatChannel.channelID.equals(MailManager.CHANNELID_MOD) && !chatChannel.channelID.equals("message")) || chatChannel.channelType == 3 || chatChannel.channelType == 11 || ChannelUtils.isRandomChat(chatChannel.channelType) || (chatChannel.channelType == 4 && chatChannel.isDialogChannel()))) {
            removeChannelFromMap(chatChannel.getChatTable().getChannelName());
        }
        if (!MailManager.cocosMailListEnable && (chatChannel.isDialogChannel() || chatChannel.channelID.equals(MailManager.CHANNELID_MOD))) {
            parseFirstChannelID();
        }
        if (chatChannel.channelType == 2 || chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            if (chatChannel.isMainMsgChannel()) {
                List<ChatChannel> allMsgChannelById = getAllMsgChannelById(chatChannel.channelID);
                if (allMsgChannelById != null && allMsgChannelById.size() > 0) {
                    for (int i = 0; i < allMsgChannelById.size(); i++) {
                        ChatChannel chatChannel2 = allMsgChannelById.get(i);
                        if (chatChannel2 != null) {
                            DBManager.getInstance().deleteChannel(chatChannel2.getChatTable());
                        }
                    }
                }
            } else {
                DBManager.getInstance().deleteChannel(chatChannel.getChatTable());
            }
        } else if (chatChannel.channelType == 4) {
            chatChannel.unreadCount = 0;
            if (chatChannel.isDialogChannel()) {
                DBManager.getInstance().deleteDialogMailChannel(chatChannel.getChatTable());
                parseFirstChannelID();
            } else {
                DBManager.getInstance().deleteSysMailChannel(chatChannel.getChatTable());
            }
        }
        SDKLog.d(TAG, "removeFromLoadedChannel:" + chatChannel.channelID);
        removeFromLoadedChannel(chatChannel);
        calulateAllChannelUnreadNum();
    }

    public void deleteSysMailFromChannel(ChatChannel chatChannel, MailData mailData, boolean z) {
        if (chatChannel == null || mailData == null) {
            return;
        }
        if (chatChannel.mailDataList != null && chatChannel.mailDataList.size() > 0) {
            int i = 0;
            while (true) {
                if (i >= chatChannel.mailDataList.size()) {
                    break;
                }
                MailData mailData2 = chatChannel.mailDataList.get(i);
                if (mailData2 == null || !mailData2.getUid().equals(mailData.getUid())) {
                    i++;
                } else {
                    chatChannel.mailDataList.remove(mailData2);
                    chatChannel.mailUidList.remove(mailData2.getUid());
                    if (chatChannel.mailDataList.size() == 0 && chatChannel.isDialogChannel()) {
                        deleteChannel(chatChannel);
                    }
                }
            }
        }
        if (mailData.isUnread()) {
            chatChannel.unreadCount--;
            ChannelListFragment.onChannelRefresh();
        }
        DBManager.getInstance().deleteSysMail(chatChannel, mailData.getUid());
        chatChannel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
        DBManager.getInstance().updateChannel(chatChannel);
        if (!z) {
            calulateAllChannelUnreadNum();
            chatChannel.querySysMailCountFromDB();
            chatChannel.queryUnreadSysMailCountFromDB();
        }
        if (MailManager.cocosMailListEnable || chatChannel.mailDataList == null || chatChannel.mailDataList.size() != 0 || !DBManager.getInstance().hasMailDataInDB(chatChannel.channelID)) {
            return;
        }
        if (chatChannel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            loadMoreRecycleBinMailFromDB(chatChannel, -1L);
        } else {
            loadMoreSysMailFromDB(chatChannel, -1L);
        }
    }

    public void deleteSysMailFromCreateTime(ChatChannel chatChannel, long j) {
        if (chatChannel == null || j == -1) {
            return;
        }
        if (chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE) || chatChannel.channelID.equals(MailManager.CHANNELID_MONSTER) || chatChannel.channelID.equals(MailManager.CHANNELID_REPUTATION)) {
            if (chatChannel.mailDataList != null && chatChannel.mailDataList.size() > 0) {
                ArrayList arrayList = new ArrayList();
                for (int i = 0; i < chatChannel.mailDataList.size(); i++) {
                    MailData mailData = chatChannel.mailDataList.get(i);
                    if (mailData != null && mailData.getCreateTime() <= j && mailData.isUnread()) {
                        arrayList.add(mailData);
                    }
                }
                chatChannel.mailDataList.removeAll(arrayList);
            }
            DBManager.getInstance().deleteSysMailByCreateTimeFromDB(chatChannel.channelID, j);
        }
    }

    public void updateSysMailFromChannel(ChatChannel chatChannel, String str, UpdateParam updateParam) {
        if (chatChannel == null || chatChannel.mailDataList == null || chatChannel.mailDataList.size() <= 0) {
            return;
        }
        for (int i = 0; i < chatChannel.mailDataList.size(); i++) {
            MailData mailData = chatChannel.mailDataList.get(i);
            if (mailData != null && mailData.getUid().equals(str)) {
                if (mailData.getStatus() == updateParam.getStatus() && mailData.getSave() == updateParam.getSaveFlag() && mailData.getRewardStatus() == updateParam.getRewardStatus()) {
                    return;
                }
                if (mailData.getSave() != updateParam.getSaveFlag()) {
                    mailData.setSave(updateParam.getSaveFlag());
                }
                if (mailData.isUnread() && updateParam.getStatus() == 1) {
                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailData.isUnread()", Boolean.valueOf(mailData.isUnread()));
                    mailData.setStatus(updateParam.getStatus());
                    chatChannel.unreadCount--;
                }
                if (mailData.getRewardStatus() == 0 && updateParam.getRewardStatus() == 1) {
                    mailData.setRewardStatus(1);
                }
                DBManager.getInstance().updateMail(mailData);
                chatChannel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                DBManager.getInstance().updateChannel(chatChannel);
                return;
            }
        }
    }

    public void dealMailFrom2dx(String str) {
        Map<String, ChatChannel> allSysMailChannelMap;
        ChatChannel chatChannel;
        if (!StringUtils.isNotEmpty(str) || (allSysMailChannelMap = getAllSysMailChannelMap()) == null || !allSysMailChannelMap.containsKey(str) || (chatChannel = allSysMailChannelMap.get(str)) == null || chatChannel.mailDataList == null) {
            return;
        }
        for (int i = 0; i < chatChannel.mailDataList.size(); i++) {
            MailData mailData = chatChannel.mailDataList.get(i);
            if (mailData != null && str.equals(mailData.getUid())) {
                if (mailData.getType() == 25 || mailData.getType() == 17 || mailData.getType() == 26 || mailData.getType() == 34 || mailData.getType() == 36) {
                    mailData.setMailDealStatus();
                    DBManager.getInstance().updateMail(mailData);
                    return;
                }
                return;
            }
        }
    }

    public void updateMailData(MailUpdateData mailUpdateData2) {
        MailData sysMailByID;
        MailData sysMailByID2;
        this.mailDeleteArray = mailUpdateData2.getDelete();
        List<UpdateParam> update = mailUpdateData2.getUpdate();
        List<String> list = this.mailDeleteArray;
        if (list != null && list.size() > 0) {
            for (int i = 0; i < this.mailDeleteArray.size(); i++) {
                String str = this.mailDeleteArray.get(i);
                if (!StringUtils.isEmpty(str) && (sysMailByID2 = DBManager.getInstance().getSysMailByID(str)) != null) {
                    DBManager.getInstance().deleteSysMailFromDB(str);
                    ChatChannel channel = getChannel(4, sysMailByID2.getChannelId());
                    if (channel != null && (StringUtils.isEmpty(channel.latestId) || channel.latestId.equals(str))) {
                        channel.latestId = channel.getLatestId();
                        channel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                        DBManager.getInstance().updateChannel(channel);
                    }
                }
            }
        }
        if (update == null || update.size() <= 0) {
            return;
        }
        for (int i2 = 0; i2 < update.size(); i2++) {
            UpdateParam updateParam = update.get(i2);
            String uid = updateParam.getUid();
            if (!StringUtils.isEmpty(uid) && (sysMailByID = DBManager.getInstance().getSysMailByID(uid)) != null && (sysMailByID.getStatus() != updateParam.getStatus() || sysMailByID.getSave() != updateParam.getSaveFlag() || sysMailByID.getRewardStatus() != updateParam.getRewardStatus())) {
                if (sysMailByID.getSave() != updateParam.getSaveFlag()) {
                    sysMailByID.setSave(updateParam.getSaveFlag());
                }
                if (sysMailByID.isUnread() && updateParam.getStatus() == 1) {
                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailItem.isUnread()", Boolean.valueOf(sysMailByID.isUnread()));
                    sysMailByID.setStatus(updateParam.getStatus());
                }
                if (sysMailByID.getRewardStatus() == 0 && updateParam.getRewardStatus() == 1) {
                    sysMailByID.setRewardStatus(1);
                }
                DBManager.getInstance().updateMail(sysMailByID);
                ChatChannel channel2 = getChannel(4, sysMailByID.getChannelId());
                if (channel2 != null) {
                    channel2.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                    DBManager.getInstance().updateChannel(channel2);
                }
            }
        }
        calulateAllChannelUnreadNum();
    }

    public void calulateAllChannelUnreadNumforTrue() {
        ArrayList<ChannelListItem> allMailChannel;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "MailManager.hasMoreNewMailToGet", Boolean.valueOf(MailManager.hasMoreNewMailToGet));
        if (MailManager.hasMoreNewMailToGet) {
            return;
        }
        this.calulateAllChannelCount++;
        if (ChatServiceController.getMainListFragment() != null && ChatServiceController.getMainListFragment().getMainChannelAdapter() != null && ChatServiceController.getMainListFragment().getMainChannelAdapter().list != null) {
            allMailChannel = ChatServiceController.getMainListFragment().getMainChannelAdapter().list;
        } else {
            allMailChannel = getAllMailChannel();
        }
        int i = totalUnreadCount;
        totalUnreadCount = 0;
        DialogUnreadCount = 0;
        for (int i2 = 0; i2 < allMailChannel.size(); i2++) {
            try {
                if (allMailChannel.get(i2) != null && (allMailChannel.get(i2) instanceof ChatChannel)) {
                    ChatChannel chatChannel = (ChatChannel) allMailChannel.get(i2);
                    if (chatChannel.isDialogChannel()) {
                        DialogUnreadCount += chatChannel.unreadCount;
                    } else if (!ECGUtils.chatWhiteEnable() || !"message".equals(chatChannel.channelID) || !ChannelUtils.isStrangerChannel(chatChannel)) {
                        totalUnreadCount += chatChannel.unreadCount;
                    }
                }
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "totalUnreadCount", Integer.valueOf(totalUnreadCount), "oldTotalUnreadCount", Integer.valueOf(i));
        if (SwitchManager.isDisable(Constant.CHAT_ENABLE)) {
            return;
        }
        if (totalUnreadCount > 0) {
            JniController.getInstance().excuteJNIVoidMethod("postUnreadMailNum", new Object[]{Integer.valueOf(totalUnreadCount)});
        } else if (DialogUnreadCount > 0) {
            JniController.getInstance().excuteJNIVoidMethod("postUnreadMailNum", new Object[]{-1});
        } else {
            JniController.getInstance().excuteJNIVoidMethod("postUnreadMailNum", new Object[]{0});
        }
    }

    public void calulateAllChannelUnreadNum() {
        ArrayList<ChannelListItem> allMailChannel;
        if (SwitchUtils.mailCountAndDotEnable) {
            calulateAllChannelUnreadNumforTrue();
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "MailManager.hasMoreNewMailToGet", Boolean.valueOf(MailManager.hasMoreNewMailToGet));
        if (MailManager.hasMoreNewMailToGet) {
            return;
        }
        this.calulateAllChannelCount++;
        if (ChatServiceController.getMainListFragment() != null && ChatServiceController.getMainListFragment().getMainChannelAdapter() != null && ChatServiceController.getMainListFragment().getMainChannelAdapter().list != null) {
            allMailChannel = ChatServiceController.getMainListFragment().getMainChannelAdapter().list;
        } else {
            allMailChannel = getAllMailChannel();
        }
        int i = totalUnreadCount;
        totalUnreadCount = 0;
        for (int i2 = 0; i2 < allMailChannel.size(); i2++) {
            try {
                if (allMailChannel.get(i2) != null && (allMailChannel.get(i2) instanceof ChatChannel)) {
                    ChatChannel chatChannel = (ChatChannel) allMailChannel.get(i2);
                    if (!ECGUtils.chatWhiteEnable() || !"message".equals(chatChannel.channelID) || !ChannelUtils.isStrangerChannel(chatChannel)) {
                        totalUnreadCount += chatChannel.unreadCount;
                    }
                }
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "totalUnreadCount", Integer.valueOf(totalUnreadCount), "oldTotalUnreadCount", Integer.valueOf(i));
        if (SwitchManager.isDisable(Constant.CHAT_ENABLE) || i == totalUnreadCount) {
            return;
        }
        JniController.getInstance().excuteJNIVoidMethod("postUnreadMailNum", new Object[]{Integer.valueOf(totalUnreadCount)});
    }

    public boolean isNeedCalculateUnreadCount(String str) {
        if (StringUtils.isNotEmpty(str)) {
            return ChatServiceController.isNewMailUIEnable ? str.equals(MailManager.CHANNELID_FIGHT) || str.equals("alliance") || str.equals(MailManager.CHANNELID_STUDIO) || str.equals(MailManager.CHANNELID_RESOURCE) || str.equals(MailManager.CHANNELID_MONSTER) || str.equals(MailManager.CHANNELID_KNIGHT) || str.equals(MailManager.CHANNELID_SYSTEM) || str.equals("event") || str.equals(MailManager.CHANNELID_RECYCLE_BIN) || str.equals(MailManager.CHANNELID_NEW_WORLD_BOSS) || str.equals(MailManager.CHANNELID_DRAGON_TOWER) || str.equals(MailManager.CHANNELID_REPUTATION) : str.equals(MailManager.CHANNELID_RESOURCE) || str.equals(MailManager.CHANNELID_STUDIO) || str.equals(MailManager.CHANNELID_RESOURCE_HELP) || str.equals(MailManager.CHANNELID_FIGHT) || str.equals(MailManager.CHANNELID_MONSTER) || str.equals(MailManager.CHANNELID_KNIGHT) || str.equals(MailManager.CHANNELID_SYSTEM) || str.equals("event") || str.equals(MailManager.CHANNELID_REPUTATION);
        }
        return false;
    }

    public String getActualUidFromChannelId(String str) {
        if (!StringUtils.isNotEmpty(str)) {
            return str;
        }
        if (str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
            str = str.substring(0, str.indexOf(DBDefinition.CHANNEL_ID_POSTFIX_MOD));
        } else if (str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
            str = str.substring(0, str.indexOf(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE));
        } else if (str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY)) {
            str = str.substring(0, str.indexOf(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY));
        }
        return str.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG) ? str.substring(11) : str;
    }

    public void serialize() {
        try {
            ObjectOutputStream objectOutputStream = new ObjectOutputStream(new FileOutputStream(getSerializeDataPath()));
            objectOutputStream.writeObject(this);
            objectOutputStream.flush();
            objectOutputStream.close();
        } catch (FileNotFoundException e) {
            e.printStackTrace();
        } catch (IOException e2) {
            e2.printStackTrace();
        }
    }

    private static String getSerializeDataPath() {
        return DBHelper.getDBDirectoryPath(ChatServiceController.hostActivity, true) + "channelManager.dat";
    }

    public static void deserialize() {
        ObjectInputStream objectInputStream;
        try {
            objectInputStream = new ObjectInputStream(new FileInputStream(getSerializeDataPath()));
        } catch (FileNotFoundException e) {
            e.printStackTrace();
            objectInputStream = null;
        } catch (IOException e2) {
            e2.printStackTrace();
            objectInputStream = null;
        }
        try {
            instance = (ChannelManager) objectInputStream.readObject();
        } catch (IOException e3) {
            e3.printStackTrace();
        } catch (ClassNotFoundException e4) {
            e4.printStackTrace();
        }
    }

    public boolean needModChannel() {
        CopyOnWriteArrayList<ChatChannel> copyOnWriteArrayList;
        return (UserManager.getInstance().getCurrentUser() != null && (UserManager.getInstance().getCurrentUser().mGmod == 2 || UserManager.getInstance().getCurrentUser().mGmod == 5)) || ((copyOnWriteArrayList = this.modChannelList) != null && copyOnWriteArrayList.size() > 0);
    }

    public void prepareSystemMailChannel() {
        for (String str : this.channelMap.keySet()) {
            if (StringUtils.isNotEmpty(str) && this.channelMap.get(str) != null) {
                preProcessSysMailChannel(this.channelMap.get(str));
            }
        }
        calulateAllChannelUnreadNum();
    }

    public void preLoadSystemMailForGame() {
        ChatChannel chatChannel;
        SDKLog.d(TAG, "preLoadSystemMailForGame");
        for (String str : this.channelMap.keySet()) {
            if (StringUtils.isNotEmpty(str) && (chatChannel = this.channelMap.get(str)) != null && chatChannel.channelType == 4 && StringUtils.isNotEmpty(chatChannel.channelID)) {
                if (chatChannel.isDialogChannel()) {
                    if (chatChannel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
                        loadMoreRecycleBinMailFromDBForGame(chatChannel);
                    } else {
                        loadMoreSysMailFromDBForGame(chatChannel, -1L);
                    }
                }
                calcUnreadCount(chatChannel);
            }
        }
        calulateAllChannelUnreadNum();
        ServiceInterface.getChannelListData();
        this.hasPreLoadSystemMailForGame = true;
    }

    public static String appendStr(String str, String str2) {
        if (!StringUtils.isNotEmpty(str2) || str.contains(str2)) {
            return str;
        }
        if (str.equals("")) {
            return str2;
        }
        return str + "," + str2;
    }

    public static boolean isMainMsgChannel(String str) {
        return StringUtils.isNotEmpty(str) && (str.equals(MailManager.CHANNELID_MOD) || str.equals("message") || str.equals(MailManager.CHANNELID_DRIFTING_BOTTLE) || str.equals(MailManager.CHANNELID_NEAR_BY));
    }

    public static boolean isNotMsgChannel(String str) {
        return (!StringUtils.isNotEmpty(str) || str.equals(MailManager.CHANNELID_MOD) || str.equals("message") || str.equals(MailManager.CHANNELID_DRIFTING_BOTTLE) || str.equals(MailManager.CHANNELID_NEAR_BY)) ? false : true;
    }

    public void postNewMailExist(int i, boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "type", Integer.valueOf(i), "isExist", Boolean.valueOf(z));
        JniController.getInstance().excuteJNIVoidMethod("postNewMailExist", new Object[]{Integer.valueOf(i), Boolean.valueOf(z)});
    }

    public void getNewUserChatChannelId() {
        Set<String> setKeySet;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        this.newestUserChatChannelType = -1;
        this.newestUserChatChannelId = "";
        ConcurrentHashMap<String, ChatChannel> concurrentHashMap = this.channelMap;
        if (concurrentHashMap != null && (setKeySet = concurrentHashMap.keySet()) != null) {
            Iterator<String> it = setKeySet.iterator();
            long j = 0;
            while (it.hasNext()) {
                ChatChannel chatChannel = this.channelMap.get(it.next());
                if (chatChannel != null && (chatChannel.isModChannel() || chatChannel.isMessageChannel())) {
                    if (chatChannel.isUnread() && !chatChannel.hasNoItemInChannel() && j < chatChannel.latestTime) {
                        j = chatChannel.latestTime;
                        this.newestUserChatChannelType = chatChannel.channelType;
                        this.newestUserChatChannelId = chatChannel.channelID;
                    }
                }
            }
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "newestUserChatChannelType", Integer.valueOf(this.newestUserChatChannelType), "newestUserChatChannelId", this.newestUserChatChannelId);
        postNewMailExist(0, StringUtils.isNotEmpty(this.newestUserChatChannelId));
    }

    public void showNewMailFrom2dx(final int i) {
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.model.ChannelManager.10
                @Override // java.lang.Runnable
                public void run() throws Throwable {
                    MailData mailData;
                    int i2;
                    try {
                        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "type", Integer.valueOf(i));
                        if (i == 0 && StringUtils.isNotEmpty(ChannelManager.this.newestUserChatChannelId) && (ChannelManager.this.newestUserChatChannelType == 2 || ChannelManager.this.newestUserChatChannelType == 3 || ChannelManager.this.newestUserChatChannelType == 11)) {
                            ChannelManager channelManager = ChannelManager.this;
                            ChatChannel channel = channelManager.getChannel(channelManager.newestUserChatChannelType, ChannelManager.this.newestUserChatChannelId);
                            if (channel != null) {
                                if (!channel.hasInitLoaded()) {
                                    channel.loadMoreMsg();
                                }
                                if (channel.isModChannel()) {
                                    i2 = 23;
                                } else {
                                    i2 = channel.isDriftingBottleChannel() ? 44 : 1;
                                }
                                if (channel.isNearbyChannel()) {
                                    ServiceInterface.setMailInfo(3, channel.channelID, channel.getCustomName());
                                } else {
                                    ServiceInterface.setMailInfo(channel.channelID, channel.latestId, channel.getCustomName(), i2);
                                }
                                ServiceInterface.showChatActivity(ChatServiceController.hostActivity, channel.channelType, false);
                                if (channel.isNotMainMsgChannel()) {
                                    if (SwitchUtils.websocketDeleteEnable) {
                                        WebSocketManager.getInstance().readUserChat(ChatServiceController.contactMode, ChannelManager.getInstance().getActualUidFromChannelId(channel.channelID));
                                        return;
                                    }
                                    if (ChatServiceController.isModContactMode()) {
                                        JniController.getInstance().excuteJNIVoidMethod("readChatMail", new Object[]{ChannelManager.getInstance().getActualUidFromChannelId(channel.channelID), 1});
                                        ChatDot.modMessageDot(channel);
                                    } else if (ChatServiceController.isDriftingBottleContactMode()) {
                                        JniController.getInstance().excuteJNIVoidMethod("readChatMail", new Object[]{ChannelManager.getInstance().getActualUidFromChannelId(channel.channelID), 2});
                                    } else if (ChatServiceController.isNearbyContactMode()) {
                                        WebSocketManager.getInstance().readUserChat(ChatServiceController.contactMode, ChannelManager.getInstance().getActualUidFromChannelId(channel.channelID));
                                    } else {
                                        JniController.getInstance().excuteJNIVoidMethod("readChatMail", new Object[]{channel.channelID, 0});
                                    }
                                    channel.markAsRead();
                                    ChannelManager.this.getNewUserChatChannelId();
                                    if (ChatServiceController.getChannelListFragment() != null) {
                                        ChatServiceController.getChannelListFragment().notifyDataSetChanged();
                                        return;
                                    }
                                    return;
                                }
                                return;
                            }
                            return;
                        }
                        if ((i != 1 || ChannelManager.this.newestBattleMail == null) && (i != 2 || ChannelManager.this.newestDetectMail == null)) {
                            return;
                        }
                        int i3 = i;
                        if (i3 == 1) {
                            mailData = ChannelManager.this.newestBattleMail;
                        } else {
                            mailData = i3 == 2 ? ChannelManager.this.newestDetectMail : null;
                        }
                        if (mailData != null) {
                            mailData.setNeedParseByForce(false);
                            MailData mailDataContent = MailManager.getInstance().parseMailDataContent(mailData);
                            try {
                                String jSONString = JSON.toJSONString(mailDataContent);
                                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "jsonStr", jSONString);
                                MailManager.getInstance().transportMailInfo(jSONString, 1);
                                if (mailDataContent.isUnread()) {
                                    mailDataContent.setStatus(1);
                                    DBManager.getInstance().updateMail(mailDataContent);
                                    DBManager.getInstance().getLatestUnReadReportByType(i);
                                    ChatChannel channel2 = ChannelManager.getInstance().getChannel(4, mailDataContent.getChannelId());
                                    if (channel2 != null) {
                                        if (channel2.unreadCount > 0) {
                                            channel2.unreadCount--;
                                            ChannelManager.getInstance().calulateAllChannelUnreadNum();
                                        }
                                        channel2.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                                        DBManager.getInstance().updateChannel(channel2);
                                        if (channel2.mailDataList != null && channel2.mailDataList.size() > 0) {
                                            int i4 = 0;
                                            while (true) {
                                                if (i4 >= channel2.mailDataList.size()) {
                                                    break;
                                                }
                                                MailData mailData2 = channel2.mailDataList.get(i4);
                                                if (mailData2 == null || !mailDataContent.getUid().equals(mailData2.getUid())) {
                                                    i4++;
                                                } else if (mailData2.isUnread()) {
                                                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailItem.isUnread()", Boolean.valueOf(mailData2.isUnread()));
                                                    mailData2.setStatus(1);
                                                    if (ChatServiceController.getChannelListFragment() != null) {
                                                        ChatServiceController.getChannelListFragment().notifyDataSetChanged();
                                                    }
                                                }
                                            }
                                        }
                                    }
                                    JniController.getInstance().excuteJNIVoidMethod("readMail", new Object[]{mailDataContent.getUid(), Integer.valueOf(mailDataContent.getType())});
                                }
                            } catch (JSONException e) {
                                e.printStackTrace();
                            } catch (Exception e2) {
                                e2.printStackTrace();
                            }
                        }
                    } catch (Exception e3) {
                        LogUtil.printException(e3);
                    }
                }
            });
        }
    }

    public void setNewMailReport(int i, MailData mailData) {
        if (i == 1) {
            this.newestBattleMail = mailData;
        } else if (i == 2) {
            this.newestDetectMail = mailData;
        }
        if (mailData != null) {
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "type", Integer.valueOf(i), "newestDetectMail.uid", mailData.getUid());
        }
        postNewMailExist(i, mailData != null);
    }

    public List<BannerInfo> getBannerInfoList() {
        return this.bannerInfoList;
    }

    public void setBannerInfoList(List<BannerInfo> list) {
        this.bannerInfoList = list;
    }

    public int getDriftingBottleNum() {
        Set<String> setKeySet;
        int i = 0;
        if (this.channelMap != null && MailManager.isDriftingBottleEnable && (setKeySet = this.channelMap.keySet()) != null) {
            Iterator<String> it = setKeySet.iterator();
            while (it.hasNext()) {
                ChatChannel chatChannel = this.channelMap.get(it.next());
                if (chatChannel != null && chatChannel.isDriftingBottleChannel() && !chatChannel.isTempDriftBottleChannel() && !chatChannel.hasNoItemInChannel()) {
                    i++;
                }
            }
        }
        return i;
    }

    public static boolean isUserChannelType(int i) {
        return i == 2 || i == 3 || i == 11 || ChannelUtils.isRandomChat(i);
    }

    public void readAllMainMsgChannel(ChatChannel chatChannel) {
        if (chatChannel == null || !StringUtils.isNotEmpty(chatChannel.channelID)) {
            return;
        }
        LogUtil.trackAction(chatChannel.channelID + "_all_read");
        if (chatChannel.isMainMsgChannel()) {
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelID", chatChannel.channelID);
            List<ChatChannel> allMsgChannelById = getInstance().getAllMsgChannelById(chatChannel.channelID);
            if (allMsgChannelById != null && allMsgChannelById.size() > 0) {
                for (int i = 0; i < allMsgChannelById.size(); i++) {
                    ChatChannel chatChannel2 = allMsgChannelById.get(i);
                    if (chatChannel2 != null) {
                        chatChannel2.markAsRead();
                    }
                }
            }
            ChatChannel mainMsgChannelById = getInstance().getMainMsgChannelById(chatChannel.channelID);
            if (mainMsgChannelById != null) {
                mainMsgChannelById.unreadCount = 0;
                mainMsgChannelById.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                DBManager.getInstance().updateChannel(mainMsgChannelById);
                getInstance().calulateAllChannelUnreadNum();
            }
            if (chatChannel.channelID.equals("message")) {
                JniController.getInstance().excuteJNIVoidMethod("readDialogMail", new Object[]{1, false, "0,1,20,37,38,45,46"});
                return;
            }
            if (chatChannel.channelID.equals(MailManager.CHANNELID_MOD)) {
                JniController.getInstance().excuteJNIVoidMethod("readDialogMail", new Object[]{1, false, "23,24,39,40"});
                return;
            } else if (chatChannel.channelID.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
                JniController.getInstance().excuteJNIVoidMethod("readDialogMail", new Object[]{1, false, "43,44"});
                return;
            } else {
                if (chatChannel.channelID.equals(MailManager.CHANNELID_NEAR_BY)) {
                    WebSocketManager.getInstance().readUserChat(ChatServiceController.contactMode, ChannelPipelineCoverage.ALL);
                    return;
                }
                return;
            }
        }
        String mailUidsByConfigType = chatChannel.getMailUidsByConfigType(1);
        if (StringUtils.isNotEmpty(mailUidsByConfigType)) {
            JniController.getInstance().excuteJNIVoidMethod("readMutiMail", new Object[]{mailUidsByConfigType});
        }
    }

    public void postMainChannelChangedToGame(ChatChannel chatChannel) {
        if (!MailManager.cocosMailListEnable || chatChannel == null) {
            return;
        }
        if (chatChannel.channelType == 2 || chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            if (!SwitchManager.isDisable(Constant.ECG_MAIL_MOD_UNREAD_COUNT_FIX_DISABLE) || TextUtils.isEmpty(chatChannel.channelID) || !chatChannel.channelID.contains(MailManager.CHANNELID_MOD) || chatChannel.channelShowUserInfo == null || chatChannel.channelShowUserInfo.isGmod()) {
                ArrayList arrayList = new ArrayList();
                if (!chatChannel.isMainMsgChannel()) {
                    chatChannel = getInstance().getMainChannel(chatChannel);
                }
                if (chatChannel != null && !arrayList.contains(chatChannel)) {
                    arrayList.add(chatChannel);
                }
                parseChannelList(arrayList);
            }
        }
    }

    public void parseChannelList(List<ChatChannel> list) {
        if (MailManager.cocosMailListEnable) {
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
            if (list == null || list.size() <= 0) {
                return;
            }
            ChatChannel channel = getInstance().getChannel(4, MailManager.CHANNELID_RECYCLE_BIN);
            if (channel != null && !list.contains(channel)) {
                list.add(channel);
            }
            ArrayList arrayList = new ArrayList();
            for (ChatChannel chatChannel : list) {
                if (chatChannel != null) {
                    ChannelMainListInfo channelMainListInfo = new ChannelMainListInfo();
                    channelMainListInfo.setItemInfo(chatChannel);
                    if (channelMainListInfo.getChannelItemType() >= 0) {
                        arrayList.add(channelMainListInfo);
                    }
                }
            }
            try {
                Collections.sort(arrayList);
                String jSONString = JSON.toJSONString(arrayList);
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "ret", jSONString);
                if (SwitchManager.isDisable(Constant.CHAT_ENABLE)) {
                    return;
                }
                JniController.getInstance().excuteJNIVoidMethod("postMailRootDataJson", new Object[]{jSONString});
            } catch (JSONException e) {
                e.printStackTrace();
            }
        }
    }
}
