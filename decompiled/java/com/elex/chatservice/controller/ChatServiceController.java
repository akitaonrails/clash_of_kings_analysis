package com.elex.chatservice.controller;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.text.TextUtils;
import android.text.style.ClickableSpan;
import android.util.Log;
import android.view.View;
import android.widget.Toast;
import androidx.core.internal.view.SupportMenu;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.host.DummyHost;
import com.elex.chatservice.host.GameHost;
import com.elex.chatservice.host.IHost;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.DriftingBottleContent;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LatestChannelChatInfo;
import com.elex.chatservice.model.LatestChatInfo;
import com.elex.chatservice.model.MailAudioContent;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TeamInfo;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.TranslateManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.view.AbstractBaseActivity;
import com.elex.chatservice.view.ChannelListActivity;
import com.elex.chatservice.view.ChannelListFragment;
import com.elex.chatservice.view.ChatActivity;
import com.elex.chatservice.view.ChatFragmentNew;
import com.elex.chatservice.view.ChatRoomSettingActivity;
import com.elex.chatservice.view.MainListFragment;
import com.elex.chatservice.view.MemberSelectorFragment;
import com.elex.chatservice.view.MsgMailListFragment;
import com.elex.chatservice.view.SysMailListFragment;
import com.elex.chatservice.view.actionbar.ActionBarFragment;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import com.elex.chatservice.view.actionbar.RecyclerActionBarActivity;
import com.elex.chatservice.view.allianceshare.AllianceShareCommentListActivity;
import com.elex.chatservice.view.allianceshare.AllianceShareDetailActivity;
import com.elex.chatservice.view.allianceshare.AllianceShareListActivity;
import com.elex.chatservice.view.allianceshare.ImageDetailFragment;
import com.elex.chatservice.view.allianceshare.ImagePagerActivity;
import com.elex.chatservice.view.emoj.EmojSubscribActivity;
import com.elex.chatservice.view.lbs.NearByActivity;
import com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity;
import com.elex.chatservice.view.recyclerrefreshview.RecyclerMainListActivity;
import com.elex.chatservice.view.recyclerrefreshview.RecyclerSysMailActivity;
import com.elex.ecg.chatui.helper.GameAction;
import com.facebook.internal.security.CertificateUtil;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Timer;
import java.util.TimerTask;

/* JADX INFO: loaded from: classes.dex */
public class ChatServiceController {
    public static final int ANCIENT_BATTLE_FIELD = 2;
    public static final int ANCIENT_BATTLE_FIELD_TEST = 4;
    public static final int DRAGON_BATTLE = 3;
    public static final int DRAGON_BATTLE_TEST = 5;
    public static final int DRAGON_PLAYOFF = 7;
    public static final int DRAGON_PLAYOFF_TEST = 8;
    public static final int INNER_TEST = 6;
    public static final int NORMAL = 0;
    public static long REPORT_CONTENT_TIME_INTERVAL = 30000;
    public static final int SERVER_DESPOT = 15;
    public static final int SERVER_DRAGON_BATTLE_GLOBAL = 13;
    public static final int SERVER_EAT_CHICKEN = 19;
    public static final int SERVER_EAT_CHICKEN_TEST = 20;
    public static final int SERVER_EMPIRE = 17;
    public static final int SERVER_MYSTERIOUS_SEA = 21;
    public static final int SERVER_MYSTERIOUS_SEA_NEW = 27;
    public static final int SERVER_MYSTERIOUS_SEA_NEW_KING = 31;
    public static final int SERVER_MYSTERIOUS_SEA_TEST = 22;
    public static final int SERVER_NEUTRAL = 9;
    public static final int SERVER_WORLD_CHAMPIONSHIP = 25;
    private static final String TAG = "ChatServiceController";
    public static final int TEST = 1;
    public static boolean allianceSysChannelEnable = false;
    public static String banTime = "1|2|3|4";
    public static volatile int battleCampId = -1;
    public static volatile String battleId = "";
    public static volatile int battleType = -1;
    public static int contactMode = 0;
    public static boolean countrySysChannelEnable = false;
    public static int crossFightSrcServerId = 0;
    public static Activity currentActivity = null;
    private static int currentChatType = -1;
    public static int currentLevel = 1;
    public static int currentMainCityLevel = 1;
    public static boolean dragonObserverDanmuEnable = false;
    public static String dragonObserverDanmuRoomId = "";
    public static boolean dragonObserverEnable = false;
    public static String dragonObserverRoomId = "";
    public static String dragonRoomId = "";
    public static boolean expressionPanelEnable = false;
    public static boolean expressionSubEnable = false;
    private static boolean gameMusicEnable = true;
    public static Activity hostActivity = null;
    public static Class<?> hostClass = null;
    private static ChatServiceController instance = null;
    public static boolean isAllianceTreasureHide = false;
    public static boolean isAnicientBattleStart = false;
    public static boolean isBattleChatEnable = false;
    public static volatile boolean isBattleChatRoomJoined = false;
    public static boolean isCreateChatRoom = false;
    public static boolean isDefaultTranslateEnable = true;
    public static boolean isDespotBattleEnable = false;
    public static boolean isDetectInfoEnable = false;
    public static boolean isDragonBattleStart = false;
    public static boolean isDragonPlayOffStart = false;
    public static boolean isEatChickenBattleEnable = false;
    public static boolean isEmpireBattleEnable = false;
    public static boolean isEmulator = false;
    public static boolean isFriendEnable = true;
    public static boolean isHornItemUsed = false;
    public static boolean isInDragonObserverRoom = false;
    public static boolean isInWorldChpTeam = false;
    public static boolean isKingdomBattleStart = false;
    public static boolean isListViewFling = false;
    public static boolean isNativeOpenning = false;
    public static boolean isNativeShowing = false;
    public static boolean isNeutralBattleEnable = false;
    public static boolean isNewMailListEnable = false;
    public static boolean isNewMailUIEnable = true;
    public static boolean isNewYearStyleMsg = false;
    public static boolean isReturningToGame = false;
    public static boolean isValidateChat = false;
    public static String kingUid = "";
    public static int kingdomBattleEnemyServerId = -1;
    public static boolean nameNicked = false;
    public static boolean name_check_enable = false;
    public static boolean needShowAllianceDialog = false;
    public static int newLastUpdateTime = 0;
    public static volatile int official = -1;
    public static long oldReportContentTime = 0;
    private static long oldSendTime = 0;
    public static String originalServerName = "";
    public static boolean randomChatEnable = false;
    public static int redEnvelopesCastleLevel = 0;
    public static boolean redPakcageOpenEnable = true;
    public static int red_package_during_time = 24;
    private static TeamInfo sTeamInfo = null;
    public static String saCampId = "";
    public static String sect_tip_notice_message = null;
    public static int sendTimeTextHeight = 0;
    public static int serverId = 0;
    public static int serverType = -1;
    public static boolean shouldShowTipWhenEnterAllianceChannel = false;
    public static boolean shouldShowTipWhenEnterCountryChannel = false;
    public static int sortType = -1;
    public static String switch_chat_k10 = "cn_uc,cn1,cn_mihy,cn_wdj,cn_ewan,cn_anzhi";
    public static String switch_chat_k11 = "5|6";
    public static boolean translateDevelopEnable = false;
    public IHost host;
    public Map<String, MsgItem> battleAlreadyJoined = new HashMap();
    private Timer audioTimer = null;
    private TimerTask audioTimerTask = null;
    private int currentAoduiSendLocalTime = 0;

    private int getColorByIndex(int i) {
        switch (i) {
            case 0:
            default:
                return -3686733;
            case 1:
                return -11082376;
            case 2:
                return -12215816;
            case 3:
                return -5289494;
            case 4:
                return -1542369;
            case 5:
                return -1190600;
            case 6:
                return SupportMenu.CATEGORY_MASK;
        }
    }

    public static boolean isDriftingBottleContactMod(int i) {
        return i == 2;
    }

    public static boolean isModContactMod(int i) {
        return i == 1;
    }

    public static boolean isNearbyContactMod(int i) {
        return i == 3;
    }

    public boolean isInDummyHost() {
        return false;
    }

    public static boolean isAllianceTreasureHiden() {
        return isAllianceTreasureHide && !allianceSysChannelEnable;
    }

    public static boolean canUserEmojPanel() {
        return (!expressionPanelEnable || isModContactMode() || isDriftingBottleContactMode()) ? false : true;
    }

    public static ChatServiceController getInstance() {
        if (instance == null) {
            synchronized (ChatServiceController.class) {
                if (instance == null) {
                    instance = new ChatServiceController();
                }
            }
        }
        return instance;
    }

    private ChatServiceController() {
    }

    public static boolean isModContactMode() {
        Log.d(TAG, "onCreate: 判断CHANNEL_ID_POSTFIX_MOD" + contactMode);
        return isModContactMod(contactMode);
    }

    public static boolean isDriftingBottleContactMode() {
        return isDriftingBottleContactMod(contactMode);
    }

    public static boolean isNearbyContactMode() {
        return isNearbyContactMod(contactMode);
    }

    public static boolean isNotTestServer() {
        return !ECGNativeJniAdapter.isTestServer();
    }

    public boolean needShowBattleFieldChannel() {
        return (isBattleChatEnable && (isKingdomBattleStart || ((isAnicientBattleStart && canEnterAnicient()) || isDragonBattleStart || ((UserManager.getInstance().isInBattleField() && !isInAncientSencen() && serverType <= 8) || ((isInAncientSencen() && canEnterAnicient()) || canJoinDragonRoom()))))) || canEnterDragonObserverRoom() || isEmpireServer() || isEatChickenBattle() || isMysteriousSea() || isMysteriousSeaNew() || isWorldChampionship();
    }

    public boolean canEnterAnicient() {
        return currentMainCityLevel >= 15;
    }

    public boolean isInKingdomBattleField() {
        return isBattleChatEnable && !((!isKingdomBattleStart && !UserManager.getInstance().isInBattleField()) || isInAncientSencen() || canJoinDragonRoom() || canEnterDragonObserverRoom() || isEmpireServer() || isEatChickenBattle() || isMysteriousSea() || isMysteriousSeaNew() || isWorldChampionship());
    }

    public boolean needCrossServerBattleChat() {
        return (isBattleChatEnable && (isKingdomBattleStart || ((UserManager.getInstance().isInBattleField() && !isInAncientSencen()) || ((isInAncientSencen() && canEnterAnicient()) || canJoinDragonRoom() || canEnterDragonObserverRoom() || isEmpireServer())))) || isEatChickenBattle() || isMysteriousSea() || isMysteriousSeaNew() || isWorldChampionship();
    }

    public boolean needShowBattleTipLayout() {
        return (!isBattleChatEnable || isKingdomBattleStart || UserManager.getInstance().isInBattleField() || (!isAnicientBattleStart && !isDragonBattleStart && !isDragonPlayOffStart) || isInAncientSencen() || canJoinDragonRoom() || canEnterDragonObserverRoom()) ? false : true;
    }

    public boolean needShowDragonObserverTipLayout() {
        return dragonObserverEnable && canEnterDragonObserverRoom() && !WebSocketManager.isInDragonObserverRoom();
    }

    public static boolean isInDragonSencen() {
        int i = serverType;
        return (i == 3 || i == 13) && UserManager.getInstance().isInBattleField() && !isInDragonObserverRoom;
    }

    public static boolean isEatChickenBattle() {
        int i;
        return isEatChickenBattleEnable && ((i = serverType) == 19 || i == 20) && UserManager.getInstance().isInBattleField();
    }

    public static boolean isMysteriousSea() {
        int i;
        return SwitchManager.isEnable(Constant.CHAT_MYSTERIOUS_SEA) && ((i = serverType) == 21 || i == 22) && UserManager.getInstance().isInBattleField();
    }

    public static boolean isMysteriousSeaNew() {
        int i;
        return SwitchManager.isEnable(Constant.CHAT_MYSTERIOUS_SEA_NEW) && ((i = serverType) == 27 || i == 31) && UserManager.getInstance().isInBattleField();
    }

    public static boolean isWorldChampionship() {
        return serverType == 25 && UserManager.getInstance().isInBattleField();
    }

    public static boolean canJoinDragonRoom() {
        return (!isInDragonSencen() || TextUtils.isEmpty(dragonRoomId) || dragonRoomId.equals("dragon_") || isInDragonObserverRoom) ? false : true;
    }

    public static boolean canEnterDragonObserverRoom() {
        return dragonObserverEnable && isInDragonObserverRoom && !TextUtils.isEmpty(dragonObserverRoomId);
    }

    public static boolean canEnterDragonObserverDanmuRoom() {
        return dragonObserverEnable && isInDragonObserverRoom && !TextUtils.isEmpty(dragonObserverDanmuRoomId);
    }

    public static boolean isInAncientSencen() {
        return serverType == 2 && UserManager.getInstance().isInBattleField();
    }

    public boolean isInSkyOrHolyLandBattleRoom() {
        if (isBattleChatEnable()) {
            return isBattleChatRoomJoined;
        }
        return true;
    }

    public boolean isInHolyLandBattleRoom() {
        if (isBattleChatEnable()) {
            return battleType == 44 || battleType == 45;
        }
        return false;
    }

    public static void init(Activity activity, boolean z) {
        hostActivity = activity;
        hostClass = activity.getClass();
        try {
            if (hostActivity != null) {
                isEmulator = ((Boolean) Class.forName("org.hcg.util.DeviceUtil").getMethod("isEmulator", Context.class).invoke(null, hostActivity)).booleanValue();
            }
        } catch (Exception unused) {
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "hostClass", hostClass.getName());
        if (!z) {
            getInstance().host = new GameHost();
        } else {
            getInstance().host = new DummyHost();
        }
        HttpController.initHttp();
    }

    public IHost getHost() {
        if (this.host == null) {
            this.host = new GameHost();
        }
        return this.host;
    }

    public void reset() {
        UserManager.getInstance().reset();
        TranslateManager.getInstance().reset();
        ChannelManager.getInstance().reset();
    }

    public static void setCurrentActivity(Activity activity) {
        currentActivity = activity;
    }

    public static Activity getCurrentActivity() {
        return currentActivity;
    }

    public void hideProgressBar() {
        Activity activity = currentActivity;
        if (activity != null) {
            if (activity instanceof MyActionBarActivity) {
                ((MyActionBarActivity) activity).hideProgressBar();
            } else if (activity instanceof RecyclerActionBarActivity) {
                ((RecyclerActionBarActivity) activity).hideProgressBar();
            }
        }
    }

    public int getToastPosY() {
        Activity activity = currentActivity;
        if (activity == null) {
            return 0;
        }
        if (activity instanceof MyActionBarActivity) {
            return ((MyActionBarActivity) activity).getToastPosY();
        }
        if (activity instanceof RecyclerActionBarActivity) {
            return ((RecyclerActionBarActivity) activity).getToastPosY();
        }
        return 0;
    }

    public void refreshNetWorkState() {
        Activity activity = currentActivity;
        if (activity != null) {
            if (activity instanceof MyActionBarActivity) {
                ((MyActionBarActivity) activity).refreshNetWorkState();
            } else if (activity instanceof RecyclerActionBarActivity) {
                ((RecyclerActionBarActivity) activity).refreshNetWorkState();
            }
        }
    }

    public boolean isSoftKeyBoardVisibile() {
        Activity activity = currentActivity;
        if (activity == null) {
            return false;
        }
        if (activity instanceof MyActionBarActivity) {
            return ((MyActionBarActivity) activity).isSoftKeyBoardVisibile;
        }
        if (activity instanceof RecyclerActionBarActivity) {
            return ((RecyclerActionBarActivity) activity).isSoftKeyBoardVisibile;
        }
        return false;
    }

    public static ActionBarFragment getCurrentFragment() {
        Activity activity = currentActivity;
        if (activity == null || !(activity instanceof MyActionBarActivity)) {
            return null;
        }
        return ((MyActionBarActivity) activity).fragment;
    }

    public boolean isUsingDummyHost() {
        IHost iHost = this.host;
        return (iHost instanceof DummyHost) && ((DummyHost) iHost).treatAsDummyHost;
    }

    public boolean isActuallyUsingDummyHost() {
        return this.host instanceof DummyHost;
    }

    public static void setCurrentChannelType(int i) {
        currentChatType = i;
    }

    public static int getCurrentChannelType() {
        return currentChatType;
    }

    public static boolean isInNormalOrSysCountryChannel() {
        int i = currentChatType;
        return i == 0 || i == 10;
    }

    public static boolean isInCountryOrSysCountryChannel() {
        int i = currentChatType;
        return i == 0 || i == 10;
    }

    public static boolean isInAllianceOrSysAllianceChannel() {
        int i = currentChatType;
        return i == 1 || i == 8;
    }

    public static boolean isInCountryOrAllianceChannel() {
        return isInCountryOrSysCountryChannel() || isInAllianceOrSysAllianceChannel();
    }

    public static boolean canShowSysIconInAdapter() {
        return !(allianceSysChannelEnable || countrySysChannelEnable || (!isInCountryOrAllianceChannel() && currentChatType != 7)) || (allianceSysChannelEnable && !countrySysChannelEnable && isInCountryChannel()) || (!allianceSysChannelEnable && countrySysChannelEnable && isInAllianceChannel());
    }

    public static boolean isInCountryChannel() {
        int i = currentChatType;
        return i == 0 || i == 7;
    }

    public static boolean isInAllianceChannel() {
        return currentChatType == 1;
    }

    private static boolean isSendIntervalValid() {
        if (System.currentTimeMillis() - oldSendTime >= ConfigManager.sendInterval) {
            return true;
        }
        Toast.makeText(currentActivity, LanguageManager.getLangByKey(LanguageKeys.TIP_SENDMSG_WARN), 0).show();
        return false;
    }

    public static boolean isChatRestrict() {
        if (!name_check_enable) {
            return false;
        }
        int i = currentChatType;
        if (i == 0 || i == 7) {
            return !nameNicked;
        }
        return false;
    }

    public static void sendDummyAudioMsg(long j, int i) {
        MsgItem msgItem;
        if (currentChatType < 0 || !isSendIntervalValid() || getChatFragment() == null) {
            return;
        }
        if (isChatRestrict()) {
            MenuController.showChatRestrictConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_RESTRICT));
            return;
        }
        getChatFragment().clearInput();
        ChatChannel channel = ChannelManager.getInstance().getChannel(currentChatType);
        if (channel == null) {
            return;
        }
        MsgItem msgItem2 = new MsgItem(UserManager.getInstance().getCurrentUserId(), true, true, channel.channelType, 15, "" + j, i);
        msgItem2.sendState = 0;
        msgItem2.createTime = i;
        msgItem2.initUserForSendedMsg();
        if (channel.msgList != null && channel.msgList.size() > 0 && currentChatType != 2 && (msgItem = channel.msgList.get(channel.msgList.size() - 1)) != null) {
            msgItem2.sequenceId = msgItem.sequenceId + 1;
        }
        if (channel.isNearbyChannel() || contactMode == 3) {
            LogUtil.trackNearby("nearby_send");
            if (channel.msgList == null || channel.msgList.size() == 0) {
                LogUtil.trackNearby("nearby_group");
            }
        }
        channel.sendingMsgList.add(msgItem2);
        channel.addDummyMsg(msgItem2);
        channel.getTimeNeedShowMsgIndex();
        getChatFragment().afterSendMsgShowed();
        oldSendTime = System.currentTimeMillis();
    }

    public static void sendAudioMsgToServer(String str, String str2) {
        MsgItem next;
        ChatChannel channel = ChannelManager.getInstance().getChannel(currentChatType);
        if (channel == null) {
            return;
        }
        int i = TextUtils.isDigitsOnly(str2) ? Integer.parseInt(str2) : 0;
        if (channel.sendingMsgList != null && channel.sendingMsgList.size() > 0) {
            if (i > 0) {
                Iterator<MsgItem> it = channel.sendingMsgList.iterator();
                while (true) {
                    if (!it.hasNext()) {
                        next = null;
                        break;
                    }
                    next = it.next();
                    if (next != null && next.sendLocalTime == i) {
                        break;
                    }
                }
            } else {
                next = channel.sendingMsgList.get(channel.sendingMsgList.size() - 1);
            }
            if (next != null) {
                next.media = str;
                if (channel.isUserChannelType()) {
                    if (channel.isDriftingBottleChannel()) {
                        try {
                            DriftingBottleContent driftingBottleContent = new DriftingBottleContent();
                            driftingBottleContent.setMedia_time(next.msg);
                            driftingBottleContent.setText(next.msg);
                            driftingBottleContent.setMedia(str);
                            driftingBottleContent.setType(1);
                            next.msg = JSON.toJSONString(driftingBottleContent);
                        } catch (JSONException e) {
                            e.printStackTrace();
                        }
                    } else {
                        try {
                            MailAudioContent mailAudioContent = new MailAudioContent();
                            mailAudioContent.setAudio_time(next.msg);
                            mailAudioContent.setMedia(str);
                            next.msg = JSON.toJSONString(mailAudioContent);
                        } catch (JSONException e2) {
                            e2.printStackTrace();
                        }
                    }
                }
                SDKLog.d(TAG, "sendAudioMsgToServer sendingItem.media:" + next.media + "  sendingItem.msg:" + next.msg);
                if (ChannelUtils.isRandomChat(channel.channelType)) {
                    if (randomChatEnable) {
                        sendMsgToStandaloneServer(channel, next.msg, false, false, next.sendLocalTime, 15, str);
                    }
                } else if (!WebSocketManager.isSendFromWebSocket(channel.channelType)) {
                    sendMsg2Server(channel, next.msg, false, false, next.sendLocalTime, 15, str);
                } else {
                    sendMsgToStandaloneServer(channel, next.msg, false, false, next.sendLocalTime, 15, str);
                }
            }
        }
        if (channel.channelType == 2) {
            LogUtil.trackAction("send_user_mail_audio");
            return;
        }
        if (channel.channelType == 3 || channel.channelType == 11) {
            LogUtil.trackAction("send_chatroom_audio");
        } else if (ChannelUtils.isRandomChat(channel.channelType)) {
            LogUtil.trackAction("send_random_audio");
        }
    }

    public static void sendMsg(String str, int i) {
        MsgItem msgItem;
        if (currentChatType < 0 || !isSendIntervalValid() || getChatFragment() == null) {
            return;
        }
        if (isChatRestrict()) {
            MenuController.showChatRestrictConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_RESTRICT));
            return;
        }
        getChatFragment().clearInput();
        ChatChannel channel = ChannelManager.getInstance().getChannel(currentChatType);
        if (channel == null) {
            LogUtil.trackMessage("sendMsg() channel is null: currentChatType=" + currentChatType + " fromUid=" + UserManager.getInstance().getCurrentMail().opponentUid);
            return;
        }
        int currentTime = TimeManager.getInstance().getCurrentTime();
        MsgItem msgItem2 = new MsgItem(UserManager.getInstance().getCurrentUserId(), true, true, channel.channelType, i, str, currentTime);
        msgItem2.sendState = 0;
        msgItem2.createTime = currentTime;
        msgItem2.initUserForSendedMsg();
        if (channel.msgList != null && channel.msgList.size() > 0 && currentChatType != 2 && (msgItem = channel.msgList.get(channel.msgList.size() - 1)) != null) {
            msgItem2.sequenceId = msgItem.sequenceId + 1;
        }
        channel.sendingMsgList.add(msgItem2);
        try {
            if (channel.isNearbyChannel() || contactMode == 3) {
                LogUtil.trackNearby("nearby_send");
                if (channel.msgList == null || channel.msgList.size() == 0) {
                    LogUtil.trackNearby("nearby_group");
                }
            }
            channel.addDummyMsg(msgItem2);
            channel.getTimeNeedShowMsgIndex();
            getChatFragment().afterSendMsgShowed();
            trackSendAction(channel.channelType, false, false, msgItem2);
            if (channel.channelType == 2 && channel.isDriftingBottleChannel()) {
                try {
                    DriftingBottleContent driftingBottleContent = new DriftingBottleContent();
                    driftingBottleContent.setText(str);
                    driftingBottleContent.setType(0);
                    str = JSON.toJSONString(driftingBottleContent);
                } catch (JSONException e) {
                    e.printStackTrace();
                }
            }
            String str2 = str;
            if (ChannelUtils.isRandomChat(channel.channelType)) {
                if (randomChatEnable) {
                    sendMsgToStandaloneServer(channel, str2, false, false, currentTime, msgItem2.post, msgItem2.media);
                }
            } else if ((!isBattleChatEnable || channel.channelType != 0) && !WebSocketManager.isSendFromWebSocket(channel.channelType) && !channel.isNearbyChannel()) {
                sendMsg2Server(channel, str2, false, false, currentTime, msgItem2.post, msgItem2.media);
            } else {
                sendMsgToStandaloneServer(channel, str2, false, false, currentTime, msgItem2.post, msgItem2.media);
            }
            if (channel.channelType == 2) {
                LogUtil.trackAction("send_user_mail_text");
            } else if (channel.channelType == 3 || channel.channelType == 11) {
                LogUtil.trackAction("send_chatroom_text");
            } else if (ChannelUtils.isRandomChat(channel.channelType)) {
                LogUtil.trackAction("send_random_text");
            }
            oldSendTime = System.currentTimeMillis();
        } catch (Exception e2) {
            LogUtil.printException(e2);
        }
    }

    public static void sendMsg(String str, boolean z, boolean z2, String str2) {
        String jSONString;
        MsgItem msgItem;
        if (currentChatType < 0 || !isSendIntervalValid() || getChatFragment() == null) {
            return;
        }
        if (isChatRestrict()) {
            MenuController.showChatRestrictConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_RESTRICT));
            return;
        }
        String strReplaceAll = str.replaceAll("(\\n){2,}", "\\\n");
        getChatFragment().clearInput();
        ChatChannel channel = ChannelManager.getInstance().getChannel(currentChatType);
        if (channel == null) {
            LogUtil.trackMessage("sendMsg() channel is null: currentChatType=" + currentChatType + " fromUid=" + UserManager.getInstance().getCurrentMail().opponentUid);
            return;
        }
        int currentTime = TimeManager.getInstance().getCurrentTime();
        MsgItem msgItem2 = new MsgItem(UserManager.getInstance().getCurrentUserId(), true, true, channel.channelType, !TextUtils.isEmpty(str2) ? 15 : z ? 6 : 0, strReplaceAll, currentTime);
        msgItem2.sendState = 0;
        msgItem2.createTime = currentTime;
        if (!TextUtils.isEmpty(str2)) {
            msgItem2.media = str2;
        }
        msgItem2.initUserForSendedMsg();
        if (channel.msgList != null && channel.msgList.size() > 0 && currentChatType != 2 && (msgItem = channel.msgList.get(channel.msgList.size() - 1)) != null) {
            msgItem2.sequenceId = msgItem.sequenceId + 1;
        }
        channel.sendingMsgList.add(msgItem2);
        try {
            if (channel.isNearbyChannel() || contactMode == 3) {
                LogUtil.trackNearby("nearby_send");
                if (channel.msgList == null || channel.msgList.size() == 0) {
                    LogUtil.trackNearby("nearby_group");
                }
            }
            channel.addDummyMsg(msgItem2);
            channel.getTimeNeedShowMsgIndex();
            getChatFragment().afterSendMsgShowed();
            trackSendAction(channel.channelType, z, false, msgItem2);
            if (channel.channelType == 2 && channel.isDriftingBottleChannel()) {
                try {
                    DriftingBottleContent driftingBottleContent = new DriftingBottleContent();
                    driftingBottleContent.setText(strReplaceAll);
                    driftingBottleContent.setType(0);
                    jSONString = JSON.toJSONString(driftingBottleContent);
                } catch (JSONException e) {
                    e.printStackTrace();
                    jSONString = strReplaceAll;
                }
            } else {
                jSONString = strReplaceAll;
            }
            if (ChannelUtils.isRandomChat(channel.channelType)) {
                if (randomChatEnable) {
                    sendMsgToStandaloneServer(channel, jSONString, z, z2, currentTime, msgItem2.post, msgItem2.media);
                }
            } else if (isBattleChatEnable && channel.channelType == 0) {
                if (z) {
                    sendMsg2Server(channel, jSONString, z, z2, currentTime, msgItem2.post, msgItem2.media);
                } else {
                    sendMsgToStandaloneServer(channel, jSONString, z, z2, currentTime, msgItem2.post, msgItem2.media);
                }
            } else if (!WebSocketManager.isSendFromWebSocket(channel.channelType) && !channel.isNearbyChannel()) {
                sendMsg2Server(channel, jSONString, z, z2, currentTime, msgItem2.post, msgItem2.media);
            } else if (z) {
                sendMsg2Server(channel, jSONString, z, z2, currentTime, msgItem2.post, msgItem2.media);
            } else {
                sendMsgToStandaloneServer(channel, jSONString, z, z2, currentTime, msgItem2.post, msgItem2.media);
            }
            if (channel.channelType == 2) {
                LogUtil.trackAction("send_user_mail_text");
            } else if (channel.channelType == 3 || channel.channelType == 11) {
                LogUtil.trackAction("send_chatroom_text");
            } else if (ChannelUtils.isRandomChat(channel.channelType)) {
                LogUtil.trackAction("send_random_text");
            }
            oldSendTime = System.currentTimeMillis();
        } catch (Exception e2) {
            LogUtil.printException(e2);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:106:0x0221 A[Catch: Exception -> 0x024c, TryCatch #0 {Exception -> 0x024c, blocks: (B:64:0x013a, B:66:0x0141, B:73:0x015b, B:75:0x0171, B:77:0x0177, B:82:0x018d, B:84:0x0195, B:86:0x0199, B:104:0x021d, B:106:0x0221, B:116:0x0245, B:107:0x0227, B:109:0x022b, B:112:0x0232, B:114:0x023a, B:115:0x0240, B:88:0x01a9, B:90:0x01ad, B:93:0x01b3, B:94:0x01c1, B:95:0x01d3, B:97:0x01dc, B:99:0x01ec, B:100:0x01fa, B:102:0x0200, B:103:0x0210, B:80:0x0189, B:68:0x0145, B:70:0x014e, B:72:0x0156), top: B:121:0x013a, inners: #1 }] */
    /* JADX WARN: Removed duplicated region for block: B:107:0x0227 A[Catch: Exception -> 0x024c, TryCatch #0 {Exception -> 0x024c, blocks: (B:64:0x013a, B:66:0x0141, B:73:0x015b, B:75:0x0171, B:77:0x0177, B:82:0x018d, B:84:0x0195, B:86:0x0199, B:104:0x021d, B:106:0x0221, B:116:0x0245, B:107:0x0227, B:109:0x022b, B:112:0x0232, B:114:0x023a, B:115:0x0240, B:88:0x01a9, B:90:0x01ad, B:93:0x01b3, B:94:0x01c1, B:95:0x01d3, B:97:0x01dc, B:99:0x01ec, B:100:0x01fa, B:102:0x0200, B:103:0x0210, B:80:0x0189, B:68:0x0145, B:70:0x014e, B:72:0x0156), top: B:121:0x013a, inners: #1 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static void sendMsgWithAt(java.lang.String r16, boolean r17, boolean r18, java.lang.String r19, java.util.concurrent.CopyOnWriteArrayList<com.elex.chatservice.model.InputAtContent> r20) {
        /*
            Method dump skipped, instruction units count: 593
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.ChatServiceController.sendMsgWithAt(java.lang.String, boolean, boolean, java.lang.String, java.util.concurrent.CopyOnWriteArrayList):void");
    }

    private static void trackSendAction(int i, boolean z, boolean z2, MsgItem msgItem) {
        if (msgItem.inputAtList != null && msgItem.inputAtList.size() > 0) {
            LogUtil.trackATplayers("at_send");
            return;
        }
        boolean z3 = msgItem.post == 0 || msgItem.post == 15 || msgItem.post == 6;
        boolean zIsSendFromWebSocket = WebSocketManager.isSendFromWebSocket(i);
        StringBuilder sb = new StringBuilder("SendMessage-");
        sb.append(i);
        sb.append(z3 ? "-by_user" : "");
        sb.append(z ? "-horn" : "");
        sb.append(zIsSendFromWebSocket ? "-ws" : "");
        sb.append(z2 ? "-resend" : "");
        sb.append(msgItem.isAudioMessage() ? "-audio" : "");
        LogUtil.trackPageView(sb.toString());
    }

    /* JADX WARN: Removed duplicated region for block: B:36:0x00b0  */
    /* JADX WARN: Removed duplicated region for block: B:37:0x00b2  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static void sendMsgToStandaloneServerWithAt(com.elex.chatservice.model.ChatChannel r7, java.lang.String r8, boolean r9, boolean r10, int r11, int r12, java.lang.String r13, java.util.List<com.elex.chatservice.model.InputAtContent> r14) {
        /*
            Method dump skipped, instruction units count: 307
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.ChatServiceController.sendMsgToStandaloneServerWithAt(com.elex.chatservice.model.ChatChannel, java.lang.String, boolean, boolean, int, int, java.lang.String, java.util.List):void");
    }

    /* JADX WARN: Removed duplicated region for block: B:43:0x0111  */
    /* JADX WARN: Removed duplicated region for block: B:44:0x0113  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static void sendMsgToStandaloneServer(com.elex.chatservice.model.ChatChannel r10, java.lang.String r11, boolean r12, boolean r13, int r14, int r15, java.lang.String r16) {
        /*
            Method dump skipped, instruction units count: 316
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.ChatServiceController.sendMsgToStandaloneServer(com.elex.chatservice.model.ChatChannel, java.lang.String, boolean, boolean, int, int, java.lang.String):void");
    }

    private static void sendMsg2Server(ChatChannel chatChannel, String str, boolean z, boolean z2, int i, int i2, String str2) {
        String langByKey;
        String str3;
        boolean z3;
        boolean z4;
        String str4;
        String langByKey2;
        boolean z5;
        boolean z6;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "channelType", Integer.valueOf(currentChatType), "messageText", str, "isHornMessage", Boolean.valueOf(z), "usePoint", Boolean.valueOf(z2), "sendLocalTime", Integer.valueOf(i), "post", Integer.valueOf(i2), "media", str2);
        int i3 = currentChatType;
        int i4 = 39;
        if (i3 == 6) {
            if (chatChannel == null || TextUtils.isEmpty(chatChannel.channelID)) {
                return;
            }
            if (chatChannel.channelType == 2) {
                String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
                if (actualUidFromChannelId.equals(UserManager.getInstance().getCurrentUserId())) {
                    langByKey2 = LanguageManager.getLangByKey(LanguageKeys.TIP_ALLIANCE);
                    str4 = UserManager.getInstance().getCurrentUser().allianceId;
                } else {
                    UserInfo user = UserManager.getInstance().getUser(actualUidFromChannelId);
                    if (user != null) {
                        langByKey2 = user.userName;
                        str4 = "";
                    } else {
                        str4 = "";
                        langByKey2 = str4;
                    }
                }
                if (UserManager.getInstance().getCurrentMail() == null || TextUtils.isEmpty(UserManager.getInstance().getCurrentMail().opponentUid)) {
                    z5 = false;
                    z6 = false;
                } else if (UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
                    z5 = true;
                    z6 = false;
                } else {
                    if (UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
                        z5 = false;
                        z6 = true;
                    }
                    z5 = false;
                    z6 = false;
                }
                if (!isModContactMode() && !z5) {
                    i4 = (isDriftingBottleContactMode() || z6) ? 43 : i2 == 15 ? 37 : i2 == 303 ? 45 : 0;
                } else if (i2 != 15) {
                    i4 = 23;
                }
                JniController.getInstance().excuteJNIVoidMethod("sendMailMsg", new Object[]{langByKey2, "", str, str4, chatChannel.latestId, false, Integer.valueOf(i4), Integer.toString(i), actualUidFromChannelId});
                return;
            }
            if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
                boolean z7 = i2 == 15;
                boolean z8 = i2 == 303;
                if (ECGUtils.customWebSocketEnable()) {
                    WebSocketManager.getInstance().roomGroupSendMsg(chatChannel.channelID, str, i2, str2, i);
                    return;
                } else {
                    JniController.getInstance().excuteJNIVoidMethod("sendChatRoomMsg", new Object[]{chatChannel.channelID, str, Integer.toString(i), Boolean.valueOf(z7), Boolean.valueOf(z8)});
                    return;
                }
            }
            return;
        }
        if (i3 == 3 || i3 == 11) {
            boolean z9 = i2 == 15;
            boolean z10 = i2 == 303;
            if (ECGUtils.customWebSocketEnable()) {
                WebSocketManager.getInstance().roomGroupSendMsg(UserManager.getInstance().getCurrentMail().opponentUid, str, i2, str2, i);
                return;
            } else {
                JniController.getInstance().excuteJNIVoidMethod("sendChatRoomMsg", new Object[]{UserManager.getInstance().getCurrentMail().opponentUid, str, Integer.toString(i), Boolean.valueOf(z9), Boolean.valueOf(z10)});
                return;
            }
        }
        if (i3 != 2) {
            if (i3 != 0 && i3 != 7) {
                if (i3 == 1) {
                    JniController.getInstance().excuteJNIVoidMethod("sendChatMessage", new Object[]{str, 1, Integer.toString(i), Integer.valueOf(i2), str2, getRoomId(), getExtraRoomId()});
                    return;
                }
                return;
            } else {
                if (!z) {
                    JniController.getInstance().excuteJNIVoidMethod("sendChatMessage", new Object[]{str, 0, Integer.toString(i), Integer.valueOf(i2), str2, getRoomId(), getExtraRoomId()});
                    return;
                }
                if (isBattleChatEnable) {
                    JniController.getInstance().excuteJNIVoidMethod("sendOriginalServerHornMessage", new Object[]{str, Boolean.valueOf(z2), getRoomId(), getExtraRoomId(), Integer.toString(i)});
                } else {
                    JniController.getInstance().excuteJNIVoidMethod("sendHornMessage", new Object[]{str, Boolean.valueOf(z2), Integer.toString(i)});
                }
                if (!z2) {
                    ConfigManager.isFirstUserHorn = false;
                    return;
                } else {
                    ConfigManager.isFirstUserCornForHorn = false;
                    return;
                }
            }
        }
        String actualUidFromChannelId2 = ChannelManager.getInstance().getActualUidFromChannelId(UserManager.getInstance().getCurrentMail().opponentUid);
        if (actualUidFromChannelId2.equals(UserManager.getInstance().getCurrentUserId())) {
            langByKey = LanguageManager.getLangByKey(LanguageKeys.TIP_ALLIANCE);
            str3 = UserManager.getInstance().getCurrentUser().allianceId;
        } else {
            langByKey = UserManager.getInstance().getCurrentMail().opponentName;
            str3 = "";
        }
        if (UserManager.getInstance().getCurrentMail() == null || TextUtils.isEmpty(UserManager.getInstance().getCurrentMail().opponentUid)) {
            z3 = false;
            z4 = false;
        } else if (UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
            z3 = true;
            z4 = false;
        } else {
            if (UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
                z3 = false;
                z4 = true;
            }
            z3 = false;
            z4 = false;
        }
        if (!isModContactMode() && !z3) {
            i4 = (isDriftingBottleContactMode() || z4) ? 43 : i2 == 15 ? 37 : i2 == 303 ? 45 : 0;
        } else if (i2 != 15) {
            i4 = 23;
        }
        JniController.getInstance().excuteJNIVoidMethod("sendMailMsg", new Object[]{langByKey, "", str, str3, UserManager.getInstance().getCurrentMail().mailUid, Boolean.valueOf(UserManager.getInstance().getCurrentMail().isCurChannelFirstVisit), Integer.valueOf(i4), Integer.toString(i), actualUidFromChannelId2});
    }

    private static String getRoomId() {
        return WebSocketManager.getInstance().getRoomId(currentChatType);
    }

    private static String getExtraRoomId() {
        return WebSocketManager.getInstance().getExtraRoomId(currentChatType);
    }

    public static void resendAudioMsg(MsgItem msgItem) {
        if (isSendIntervalValid()) {
            if (isChatRestrict()) {
                MenuController.showChatRestrictConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_RESTRICT));
                return;
            }
            msgItem.sendState = 0;
            ChatChannel channel = ChannelManager.getInstance().getChannel(currentChatType);
            if (channel != null) {
                if (getChatFragment() != null) {
                    getChatFragment().notifyDataSetChanged(currentChatType, channel.channelID, false);
                }
                if (!WebSocketManager.isSendFromWebSocket(channel.channelType)) {
                    sendMsg2Server(channel, msgItem.msg, false, false, msgItem.sendLocalTime, 15, msgItem.media);
                } else {
                    sendMsgToStandaloneServer(channel, msgItem.msg, false, false, msgItem.sendLocalTime, 15, msgItem.media);
                }
                if (channel.channelType == 2) {
                    LogUtil.trackAction("resend_user_mail_audio");
                    return;
                }
                if (channel.channelType == 3 || channel.channelType == 11) {
                    LogUtil.trackAction("resend_chatroom_audio");
                } else if (ChannelUtils.isRandomChat(channel.channelType)) {
                    LogUtil.trackAction("resend_random_audio");
                }
            }
        }
    }

    public static void resendMsg(MsgItem msgItem, boolean z, boolean z2) {
        if (isSendIntervalValid()) {
            if (isChatRestrict()) {
                MenuController.showChatRestrictConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_RESTRICT));
                return;
            }
            msgItem.sendState = 0;
            ChatChannel channel = ChannelManager.getInstance().getChannel(currentChatType);
            if (channel != null) {
                if (getChatFragment() != null) {
                    getChatFragment().notifyDataSetChanged(msgItem.channelType, channel.channelID, false);
                }
                trackSendAction(channel.channelType, z, true, msgItem);
                if (ChannelUtils.isRandomChat(channel.channelType)) {
                    if (randomChatEnable) {
                        sendMsgToStandaloneServer(channel, msgItem.msg, z, z2, msgItem.sendLocalTime, msgItem.post, msgItem.media);
                    }
                } else if (isBattleChatEnable && channel.channelType == 0) {
                    if (z) {
                        sendMsg2Server(channel, msgItem.msg, z, z2, msgItem.sendLocalTime, msgItem.post, msgItem.media);
                    } else {
                        sendMsgToStandaloneServerWithAt(channel, msgItem.msg, z, z2, msgItem.sendLocalTime, msgItem.post, msgItem.media, msgItem.inputAtList);
                    }
                } else if (!WebSocketManager.isSendFromWebSocket(channel.channelType) || z) {
                    sendMsg2Server(channel, msgItem.msg, z, z2, msgItem.sendLocalTime, msgItem.post, msgItem.media);
                } else if (channel.isCountryOrAllianceChannel()) {
                    sendMsgToStandaloneServerWithAt(channel, msgItem.msg, z, z2, msgItem.sendLocalTime, msgItem.post, msgItem.media, msgItem.inputAtList);
                } else {
                    sendMsgToStandaloneServer(channel, msgItem.msg, z, z2, msgItem.sendLocalTime, msgItem.post, msgItem.media);
                }
                if (channel.channelType == 2) {
                    LogUtil.trackAction("resend_user_mail_text");
                    return;
                }
                if (channel.channelType == 3 || channel.channelType == 11) {
                    LogUtil.trackAction("resend_chatroom_text");
                } else if (ChannelUtils.isRandomChat(channel.channelType)) {
                    LogUtil.trackAction("resend_random_text");
                }
            }
        }
    }

    public static void doHostAction(String str, String str2, String str3, String str4, boolean z) {
        doHostAction(str, str2, str3, str4, z, false);
    }

    public static void doHostAction(String str, String str2, String str3, String str4, boolean z, boolean z2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, "action", str, "attachmentId", str4, "returnToChat", Boolean.valueOf(z));
        JniController.getInstance().excuteJNIVoidMethod("setActionAfterResume", new Object[]{str, str2, str3, str4, Boolean.valueOf(z)});
        try {
            showGameActivity(getCurrentActivity(), z2);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public static void toggleFullScreen(final boolean z, final boolean z2, final Activity activity) {
        activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ChatServiceController.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (z2) {
                        activity.requestWindowFeature(1);
                    }
                    if (z) {
                        activity.getWindow().addFlags(1024);
                    } else {
                        activity.getWindow().clearFlags(1024);
                    }
                } catch (Exception unused) {
                }
            }
        });
    }

    public void notifyUserDataChanged() {
        if (getChatFragment() != null && getChatFragment().getCurrentChannelView() != null && getChatFragment().getCurrentChannelView().chatChannel != null) {
            getChatFragment().notifyDataSetChanged(getChatFragment().getCurrentChannelView().channelType, getChatFragment().getCurrentChannelView().chatChannel.channelID, false);
            getChatFragment().notifyAllianceMemberChanged();
            return;
        }
        if (getMemberSelectorFragment() != null) {
            if (getCurrentActivity() != null) {
                getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ChatServiceController.2
                    @Override // java.lang.Runnable
                    public void run() {
                        try {
                            if (ChatServiceController.getMemberSelectorFragment() != null) {
                                ChatServiceController.getMemberSelectorFragment().notifyDataSetChanged();
                            }
                        } catch (Exception e) {
                            LogUtil.printException(e);
                        }
                    }
                });
            }
        } else if (getChannelListFragment() != null) {
            getChannelListFragment().notifyDataSetChanged();
        } else if (getBaseListActivity() != null) {
            getBaseListActivity().notifyDataSetChanged();
        } else if (getNearByListActivity() != null) {
            getNearByListActivity().notifyDataSetChanged();
        }
    }

    public static void showGameActivity(Activity activity) {
        showGameActivity(activity, false);
    }

    public static void showGameActivity(Activity activity, boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, new Object[0]);
        isReturningToGame = true;
        ServiceInterface.clearActivityStack();
        Intent intent = new Intent(activity, hostClass);
        intent.setFlags(603979776);
        activity.startActivity(intent);
        if (!z) {
            activity.overridePendingTransition(R.anim.in_from_left, R.anim.out_to_right);
        } else {
            activity.overridePendingTransition(R.anim.in_from_right, R.anim.out_to_left_fast);
        }
    }

    public static boolean isInChatRoom() {
        int i = currentChatType;
        return i == 3 || i == 11;
    }

    public static boolean isInUserMail() {
        return currentChatType == 2;
    }

    public static boolean isInChat() {
        int i = currentChatType;
        return i == 0 || i == 7 || i == 1 || i == 8 || i == 10 || i == 6;
    }

    public static boolean isInMailDialog() {
        int i = currentChatType;
        return i == 2 || i == 3 || i == 11;
    }

    public static MemberSelectorFragment getMemberSelectorFragment() {
        if (getCurrentActivity() == null || getCurrentFragment() == null || !(getCurrentFragment() instanceof MemberSelectorFragment)) {
            return null;
        }
        return (MemberSelectorFragment) getCurrentFragment();
    }

    public static ChatActivity getChatActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof ChatActivity)) {
            return null;
        }
        return (ChatActivity) getCurrentActivity();
    }

    public static ChatFragmentNew getChatFragment() {
        if (getCurrentActivity() == null || getCurrentFragment() == null || !(getCurrentFragment() instanceof ChatFragmentNew)) {
            return null;
        }
        return (ChatFragmentNew) getCurrentFragment();
    }

    public static ImageDetailFragment getImageDetailFragment() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof ImagePagerActivity) || ((ImagePagerActivity) getCurrentActivity()) == null) {
            return null;
        }
        return ((ImagePagerActivity) getCurrentActivity()).detailFragment;
    }

    public static AllianceShareDetailActivity getAllianceShareDetailActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof AllianceShareDetailActivity)) {
            return null;
        }
        return (AllianceShareDetailActivity) getCurrentActivity();
    }

    public static ChatRoomSettingActivity getChatRoomSettingActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof ChatRoomSettingActivity)) {
            return null;
        }
        return (ChatRoomSettingActivity) getCurrentActivity();
    }

    public static AllianceShareListActivity getAllianceShareListActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof AllianceShareListActivity)) {
            return null;
        }
        return (AllianceShareListActivity) getCurrentActivity();
    }

    public static NearByActivity getNearByListActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof NearByActivity)) {
            return null;
        }
        return (NearByActivity) getCurrentActivity();
    }

    public static EmojSubscribActivity getEmojSubscribActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof EmojSubscribActivity)) {
            return null;
        }
        return (EmojSubscribActivity) getCurrentActivity();
    }

    public static AllianceShareCommentListActivity getAllianceShareCommentListActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof AllianceShareCommentListActivity)) {
            return null;
        }
        return (AllianceShareCommentListActivity) getCurrentActivity();
    }

    public static AbstractRecyclerActivity getRecyclerListActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof AbstractRecyclerActivity)) {
            return null;
        }
        return (AbstractRecyclerActivity) getCurrentActivity();
    }

    public static AbstractBaseActivity getBaseListActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof AbstractBaseActivity)) {
            return null;
        }
        return (AbstractBaseActivity) getCurrentActivity();
    }

    public static RecyclerMainListActivity getRecyclerMainListActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof RecyclerMainListActivity)) {
            return null;
        }
        return (RecyclerMainListActivity) getCurrentActivity();
    }

    public static RecyclerSysMailActivity getRecyclerSysMailActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof RecyclerSysMailActivity)) {
            return null;
        }
        return (RecyclerSysMailActivity) getCurrentActivity();
    }

    public static ChannelListActivity getChannelListActivity() {
        if (getCurrentActivity() == null || !(getCurrentActivity() instanceof ChannelListActivity)) {
            return null;
        }
        return (ChannelListActivity) getCurrentActivity();
    }

    public static ChannelListFragment getChannelListFragment() {
        if (getCurrentActivity() == null || getCurrentFragment() == null || !(getCurrentFragment() instanceof ChannelListFragment)) {
            return null;
        }
        return (ChannelListFragment) getCurrentFragment();
    }

    public static SysMailListFragment getSysMailListFragment() {
        if (getCurrentActivity() == null || getCurrentFragment() == null || !(getCurrentFragment() instanceof SysMailListFragment)) {
            return null;
        }
        return (SysMailListFragment) getCurrentFragment();
    }

    public static MainListFragment getMainListFragment() {
        if (getCurrentActivity() == null || getCurrentFragment() == null || !(getCurrentFragment() instanceof MainListFragment)) {
            return null;
        }
        return (MainListFragment) getCurrentFragment();
    }

    public static MsgMailListFragment getMsgListFragment() {
        if (getCurrentActivity() == null || getCurrentFragment() == null || !(getCurrentFragment() instanceof MsgMailListFragment)) {
            return null;
        }
        return (MsgMailListFragment) getCurrentFragment();
    }

    public static boolean isInTheSameChannel(String str) {
        if (getChatFragment() != null && getChatFragment().getCurrentChannel() != null && getChatFragment().getCurrentChannel().chatChannel != null && !TextUtils.isEmpty(getChatFragment().getCurrentChannel().chatChannel.channelID)) {
            return getChatFragment().getCurrentChannel().chatChannel.channelID.equals(str);
        }
        if (getChatRoomSettingActivity() == null || UserManager.getInstance().getCurrentMail() == null || !UserManager.getInstance().getCurrentMail().opponentUid.equals(str)) {
            return false;
        }
        int i = currentChatType;
        return i == 3 || i == 11;
    }

    public static boolean isSectForceEnable() {
        return (!SwitchManager.isEnable(Constant.CHAT_SECT_FORCES_TOGGLE) || UserManager.getInstance().getCurrentUser() == null || TextUtils.isEmpty(UserManager.getInstance().getCurrentUser().sectForceId)) ? false : true;
    }

    public static boolean isBattleChatEnable() {
        if (battleType == -1 || TextUtils.isEmpty(battleId)) {
            return false;
        }
        StringBuilder sb = new StringBuilder();
        sb.append(battleType);
        sb.append("");
        return SwitchManager.isEnable(String.format(Constant.CHAT_BATTLE_TOGGLE, sb.toString()));
    }

    public static boolean isOBEnable() {
        return SwitchManager.isEnable(Constant.CHAT_OB_TOGGLE) && UserManager.getInstance().getCurrentUser() != null;
    }

    public static boolean isInCrossFightServer() {
        return crossFightSrcServerId > 0;
    }

    public static boolean isParseEnable() {
        return (getChannelListFragment() == null && getChatFragment() == null && getMemberSelectorFragment() == null) ? false : true;
    }

    public static boolean isInnerVersion() {
        return hostActivity.getPackageName().equals("com.clash.of.kings.inner");
    }

    public static boolean isBetaVersion() {
        return hostActivity.getPackageName().equals("com.hcg.cok.beta");
    }

    /* JADX WARN: Removed duplicated region for block: B:18:0x005a  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static int getChatRestrictLevel() {
        /*
            com.elex.chatservice.model.MailManager r0 = com.elex.chatservice.model.MailManager.getInstance()
            java.lang.String r0 = r0.getPublishChannelName()
            r1 = 2
            java.lang.Object[] r2 = new java.lang.Object[r1]
            r3 = 0
            java.lang.String r4 = "channelName"
            r2[r3] = r4
            r4 = 1
            r2[r4] = r0
            r5 = 4
            java.lang.String r6 = "chatservice.debug"
            com.elex.chatservice.util.LogUtil.printVariablesWithFuctionName(r5, r6, r2)
            boolean r2 = android.text.TextUtils.isEmpty(r0)
            if (r2 != 0) goto L6b
            java.lang.String r2 = com.elex.chatservice.controller.ChatServiceController.switch_chat_k11
            boolean r2 = android.text.TextUtils.isEmpty(r2)
            if (r2 == 0) goto L28
            goto L6b
        L28:
            java.lang.String r2 = com.elex.chatservice.controller.ChatServiceController.switch_chat_k11
            java.lang.String r7 = "\\|"
            java.lang.String[] r2 = r2.split(r7)
            int r7 = r2.length
            if (r7 == r1) goto L34
            return r4
        L34:
            java.lang.String r7 = com.elex.chatservice.controller.ChatServiceController.switch_chat_k10
            boolean r0 = r7.contains(r0)
            if (r0 == 0) goto L4b
            r0 = r2[r4]
            boolean r0 = android.text.TextUtils.isDigitsOnly(r0)
            if (r0 == 0) goto L5a
            r0 = r2[r4]
            int r0 = java.lang.Integer.parseInt(r0)
            goto L5b
        L4b:
            r0 = r2[r3]
            boolean r0 = android.text.TextUtils.isDigitsOnly(r0)
            if (r0 == 0) goto L5a
            r0 = r2[r3]
            int r0 = java.lang.Integer.parseInt(r0)
            goto L5b
        L5a:
            r0 = 1
        L5b:
            java.lang.Integer r2 = java.lang.Integer.valueOf(r0)
            java.lang.Object[] r1 = new java.lang.Object[r1]
            java.lang.String r7 = "level"
            r1[r3] = r7
            r1[r4] = r2
            com.elex.chatservice.util.LogUtil.printVariablesWithFuctionName(r5, r6, r1)
            return r0
        L6b:
            return r4
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.ChatServiceController.getChatRestrictLevel():int");
    }

    public static boolean isChatRestrictForLevel() {
        return currentChatType == 0 && currentLevel < getChatRestrictLevel();
    }

    public boolean isMsgItemCanPostToGame(MsgItem msgItem) {
        ChatChannel chatChannel = msgItem.getChatChannel();
        if (isBattleChatEnable() && chatChannel != null) {
            if (chatChannel.channelType == 0 || msgItem.channelType == 1) {
                SDKLog.d(TAG, "忽略发送此消息，原因：在战场中不允许发送国家联盟频道的消息");
                return false;
            }
            if (chatChannel.channelType == 1002) {
                if (this.battleAlreadyJoined.containsKey(WebSocketManager.getBattleChannelId())) {
                    this.battleAlreadyJoined.put(WebSocketManager.getBattleChannelId(), msgItem);
                }
                if (!chatChannel.channelID.equals(WebSocketManager.getBattleChannelId())) {
                    SDKLog.d(TAG, "忽略发送此消息，原因：战场消息频道不匹配;当前消息的频道ID：" + chatChannel.channelID + " 当前状态的战场频道ID：" + WebSocketManager.getBattleChannelId());
                    return false;
                }
            }
            if (chatChannel.channelType == 1003) {
                if (this.battleAlreadyJoined.containsKey(WebSocketManager.getBattleCampChannelId())) {
                    this.battleAlreadyJoined.put(WebSocketManager.getBattleCampChannelId(), msgItem);
                }
                if (!chatChannel.channelID.equals(WebSocketManager.getBattleCampChannelId())) {
                    SDKLog.d(TAG, "忽略发送此消息，原因：战场阵营消息频道不匹配;当前消息的频道ID：" + chatChannel.channelID + " 当前状态的战场频道ID：" + WebSocketManager.getBattleChannelId());
                    return false;
                }
            }
        }
        return true;
    }

    public void postLatestChatMessage(MsgItem msgItem) {
        if (SwitchManager.isDisable(Constant.CHAT_ENABLE) || msgItem == null) {
            return;
        }
        if ((!WebSocketManager.isInDragonObserverRoom() || msgItem.channelType == 7) && isMsgItemCanPostToGame(msgItem)) {
            LatestChannelChatInfo latestChannelChatInfo = new LatestChannelChatInfo();
            LatestChatInfo latestChatInfo = new LatestChatInfo();
            latestChatInfo.setMsgInfo(msgItem);
            if (msgItem.channelType == 0 && !isBattleChatEnable()) {
                latestChannelChatInfo.setLatestCountryChatInfo(latestChatInfo);
            } else if (SwitchManager.isEnable(Constant.CHAT_SEND_LATEST_MSG_BY_SUB_FRAGMENT) && msgItem.channelType == 1 && !isBattleChatEnable()) {
                latestChannelChatInfo.setLatestAllianceChatInfo(latestChatInfo);
            } else if (!SwitchManager.isEnable(Constant.CHAT_SEND_LATEST_MSG_BY_SUB_FRAGMENT) && ((msgItem.channelType == 1 && !isInWorldChpTeam && !isBattleChatEnable()) || (msgItem.channelType == 15 && isInWorldChpTeam))) {
                latestChannelChatInfo.setLatestAllianceChatInfo(latestChatInfo);
            } else if (msgItem.channelType == 7) {
                latestChannelChatInfo.setLatestBattleChatInfo(latestChatInfo);
            } else if (msgItem.channelType == 1000) {
                latestChannelChatInfo.setLatestSaCampChatInfo(latestChatInfo);
            } else if (msgItem.channelType == 1002 && isBattleChatEnable()) {
                latestChannelChatInfo.setLatestCommonBattleInfo(latestChatInfo);
            } else if (msgItem.channelType == 1003 && isBattleChatEnable()) {
                latestChannelChatInfo.setLatestBattleCampInfo(latestChatInfo);
            } else if (msgItem.isUserChatChannelMsg()) {
                latestChannelChatInfo.setLatestCustomChatInfo(latestChatInfo);
            }
            try {
                String jSONString = JSON.toJSONString(latestChannelChatInfo);
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "lateChatMessage", jSONString);
                JniController.getInstance().excuteJNIVoidMethod("postChatLatestInfo", new Object[]{jSONString});
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    public void postLatestCustomChatMessage(MsgItem msgItem) {
        if (SwitchManager.isDisable(Constant.CHAT_ENABLE)) {
            return;
        }
        if (msgItem == null || MaskWordManager.isMaskWord(msgItem) || MaskWordManager.isCountryFilter(msgItem)) {
            LatestChannelChatInfo latestChannelChatInfo = new LatestChannelChatInfo();
            LatestChatInfo latestChatInfo = new LatestChatInfo();
            if (msgItem != null) {
                latestChatInfo.setMsgInfo(msgItem);
            }
            latestChannelChatInfo.setLatestCustomChatInfo(latestChatInfo);
            try {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "chatInfo", latestChannelChatInfo);
                String jSONString = JSON.toJSONString(latestChannelChatInfo);
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "lateChatMessage", jSONString);
                JniController.getInstance().excuteJNIVoidMethod("postChatLatestInfo", new Object[]{jSONString});
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    public boolean isDifferentDate(MsgItem msgItem, List<MsgItem> list) {
        if (msgItem == null || list == null) {
            return true;
        }
        int iIndexOf = list.indexOf(msgItem);
        ChatChannel channel = ChannelManager.getInstance().getChannel(currentChatType);
        if (channel != null && channel.getMsgIndexArrayForTimeShow() != null && channel.getMsgIndexArrayForTimeShow().size() > 0) {
            return channel.getMsgIndexArrayForTimeShow().contains(Integer.valueOf(iIndexOf));
        }
        if (iIndexOf == 0) {
            return true;
        }
        if (iIndexOf <= 0) {
            return false;
        }
        if (list.get(iIndexOf - 1) != null) {
            return !msgItem.getSendTimeYMD().equals(list.get(r1).getSendTimeYMD());
        }
        return false;
    }

    public synchronized void setGameMusiceEnable(boolean z) {
        if (!z) {
            gameMusicEnable = false;
            JniController.getInstance().excuteJNIVoidMethod("setGameMusicEnable", new Object[]{false});
            SDKLog.d(TAG, "setGameMusiceEnable false");
        } else {
            gameMusicEnable = true;
            if (this.audioTimer != null) {
                return;
            }
            this.audioTimer = new Timer(ThreadFactoryUtils.timerName(TAG));
            TimerTask timerTask = new TimerTask() { // from class: com.elex.chatservice.controller.ChatServiceController.3
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    SDKLog.d(ChatServiceController.TAG, "setGameMusiceEnable gameMusicEnable:" + ChatServiceController.gameMusicEnable);
                    if (ChatServiceController.gameMusicEnable) {
                        JniController.getInstance().excuteJNIVoidMethod("setGameMusicEnable", new Object[]{true});
                        ChatServiceController.this.stopAudioTimer();
                    }
                }
            };
            this.audioTimerTask = timerTask;
            this.audioTimer.schedule(timerTask, 1000L);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public synchronized void stopAudioTimer() {
        Timer timer;
        try {
            timer = this.audioTimer;
        } catch (Exception e) {
            e.printStackTrace();
        }
        if (timer != null) {
            timer.cancel();
            this.audioTimer.purge();
            this.audioTimer = null;
        }
    }

    public static String getPackageName() {
        return hostActivity.getPackageName();
    }

    public static String getApplicationName() {
        PackageManager packageManager;
        Activity activity = hostActivity;
        if (activity == null) {
            return "";
        }
        ApplicationInfo applicationInfo = null;
        try {
            packageManager = activity.getApplicationContext().getPackageManager();
            try {
                applicationInfo = packageManager.getApplicationInfo(getPackageName(), 0);
            } catch (PackageManager.NameNotFoundException unused) {
            }
        } catch (PackageManager.NameNotFoundException unused2) {
            packageManager = null;
        }
        return (String) packageManager.getApplicationLabel(applicationInfo);
    }

    public static String getApplicationVersionName() {
        Activity activity = hostActivity;
        if (activity == null) {
            return "";
        }
        try {
            return activity.getPackageManager().getPackageInfo(getPackageName(), 0).versionName;
        } catch (PackageManager.NameNotFoundException unused) {
            return null;
        }
    }

    public static int getApplicationVersionCode() {
        Activity activity = hostActivity;
        if (activity == null) {
            return -1;
        }
        try {
            return activity.getPackageManager().getPackageInfo(getPackageName(), 0).versionCode;
        } catch (PackageManager.NameNotFoundException unused) {
            return 0;
        }
    }

    public static String getApplicationVersionInfo() {
        return getApplicationVersionName() + " (" + getApplicationVersionCode() + ")";
    }

    public boolean isCoordinateValid(String str) {
        return Integer.parseInt(str) >= 0 && Integer.parseInt(str) <= 1200;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onURLClick(View view, String str) {
        String[] strArrSplit = str.split(",");
        if (strArrSplit[0].equals(GameAction.SHOW_EQUIP_URL)) {
            try {
                if (strArrSplit.length != 2 || TextUtils.isEmpty(strArrSplit[1])) {
                    return;
                }
                doHostAction("showEquipment", "", "", strArrSplit[1], true);
                return;
            } catch (Exception e) {
                LogUtil.printException(e);
                return;
            }
        }
        if (!isCoordinateValid(strArrSplit[0]) || !isCoordinateValid(strArrSplit[1])) {
            Toast.makeText(getCurrentActivity(), "coordinate (" + strArrSplit[0] + "," + strArrSplit[1] + ") is invalid!", 1).show();
            return;
        }
        doHostAction("gotoCoordinate", strArrSplit[0], strArrSplit[1], "", false);
    }

    private class MyURLSpan extends ClickableSpan {
        private String mUrl;

        MyURLSpan(String str) {
            this.mUrl = str;
        }

        @Override // android.text.style.ClickableSpan
        public void onClick(View view) {
            ChatServiceController.this.onURLClick(view, this.mUrl);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:43:0x00dc A[PHI: r12
      0x00dc: PHI (r12v36 java.lang.String) = 
      (r12v20 java.lang.String)
      (r12v22 java.lang.String)
      (r12v27 java.lang.String)
      (r12v28 java.lang.String)
      (r12v46 java.lang.String)
     binds: [B:124:0x027b, B:123:0x0271, B:86:0x01a8, B:81:0x0196, B:146:0x00dc] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void setText(com.elex.chatservice.view.actionbar.MyActionBarActivity r12, android.widget.TextView r13, java.lang.String r14, com.elex.chatservice.model.MsgItem r15) {
        /*
            Method dump skipped, instruction units count: 751
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.ChatServiceController.setText(com.elex.chatservice.view.actionbar.MyActionBarActivity, android.widget.TextView, java.lang.String, com.elex.chatservice.model.MsgItem):void");
    }

    public String getUserMailTitle() {
        String langByKey = UserManager.getInstance().getCurrentMail().opponentName;
        if (getCurrentChannelType() == 2) {
            String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(UserManager.getInstance().getCurrentMail().opponentUid);
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "fromUid", actualUidFromChannelId);
            if (!TextUtils.isEmpty(actualUidFromChannelId)) {
                langByKey = actualUidFromChannelId.equals(UserManager.getInstance().getCurrentUserId()) ? LanguageManager.getLangByKey(LanguageKeys.TIP_ALLIANCE) : UserManager.getInstance().getNameStr(actualUidFromChannelId);
            }
        }
        if (!TextUtils.isEmpty(langByKey) && langByKey.length() > 30) {
            langByKey = langByKey.substring(0, 30) + "...";
        }
        if (UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
            return langByKey + "(MOD)";
        }
        if (UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
            return langByKey + "(" + LanguageManager.getLangByKey(LanguageKeys.MAIL_NAME_DRIFTING_BOTTLE) + ")";
        }
        if (!UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY)) {
            return langByKey;
        }
        return langByKey + "(" + LanguageManager.getLangByKey(LanguageKeys.TITLE_NEARBY) + ")";
    }

    public static int parseColor(String str) {
        String[] strArrSplit = str.split(CertificateUtil.DELIMITER);
        if (strArrSplit.length == 3 && TextUtils.isDigitsOnly(strArrSplit[0]) && TextUtils.isDigitsOnly(strArrSplit[1]) && TextUtils.isDigitsOnly(strArrSplit[2])) {
            int i = Integer.parseInt(strArrSplit[0]);
            int i2 = Integer.parseInt(strArrSplit[1]);
            int i3 = Integer.parseInt(strArrSplit[2]);
            if (i >= 0 && i <= 255 && i2 >= 0 && i2 <= 255 && i3 >= 0 && i3 <= 255) {
                return Color.rgb(i, i2, i3);
            }
        }
        return 0;
    }

    public static boolean isEmpireServer() {
        return (isDespotBattleEnable && serverType == 15) || (isEmpireBattleEnable && serverType == 17) || (isNeutralBattleEnable && serverType == 9);
    }

    public static void setTeamInfo(TeamInfo teamInfo) {
        sTeamInfo = teamInfo;
    }

    public static TeamInfo getTeamInfo() {
        return sTeamInfo;
    }

    public static boolean hasInGameTeam() {
        TeamInfo teamInfo = sTeamInfo;
        return teamInfo != null && teamInfo.isTeamMode();
    }
}
