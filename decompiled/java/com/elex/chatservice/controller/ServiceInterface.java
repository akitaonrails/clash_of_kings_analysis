package com.elex.chatservice.controller;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.content.ServiceConnection;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.IBinder;
import android.provider.Settings;
import android.text.TextUtils;
import android.util.Log;
import android.widget.Toast;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.chatui.handler.HandlerManager;
import com.elex.chatservice.chatui.helper.LastMessageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.ChatUserManager;
import com.elex.chatservice.chatui.mamager.RedPackageManager;
import com.elex.chatservice.chatui.voice.VoiceDownload;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChannelMainListInfo;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.DriftingBottleContent;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.model.FlyMutiRewardInfo;
import com.elex.chatservice.model.FriendLatestMail;
import com.elex.chatservice.model.LanguageItem;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LatestChannelChatInfo;
import com.elex.chatservice.model.LatestChatInfo;
import com.elex.chatservice.model.LiveDataBus;
import com.elex.chatservice.model.LocalConfig;
import com.elex.chatservice.model.MailAudioContent;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.NearByManager;
import com.elex.chatservice.model.StickManager;
import com.elex.chatservice.model.TeamInfo;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.ChatTable;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.model.mail.battle.BattleMailData;
import com.elex.chatservice.model.mail.updatedata.MailUpdateData;
import com.elex.chatservice.model.shareExtra.MediaContent;
import com.elex.chatservice.model.shareExtra.ShareMsgExtra;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.net.WebSocketStatusHandler;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.translate.TranslateManager;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.chatservice.util.FileVideoUtils;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.LoginShareDataUtil;
import com.elex.chatservice.util.MathUtil;
import com.elex.chatservice.util.PermissionManager;
import com.elex.chatservice.util.SharePreferenceUtil;
import com.elex.chatservice.util.TranslatedByLuaResult;
import com.elex.chatservice.view.AllianceShareActivity;
import com.elex.chatservice.view.ChannelListActivity;
import com.elex.chatservice.view.ChannelListFragment;
import com.elex.chatservice.view.ChatActivity;
import com.elex.chatservice.view.ChatFragmentNew;
import com.elex.chatservice.view.ChatRoomNameModifyActivity;
import com.elex.chatservice.view.ChatRoomSettingActivity;
import com.elex.chatservice.view.ForumActivity;
import com.elex.chatservice.view.ForumFragment;
import com.elex.chatservice.view.ICocos2dxScreenLockListener;
import com.elex.chatservice.view.MemberSelectorActivity;
import com.elex.chatservice.view.MsgActivity;
import com.elex.chatservice.view.MsgListActivity;
import com.elex.chatservice.view.WriteMailActivity;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import com.elex.chatservice.view.allianceshare.AllianceShareCommentListActivity;
import com.elex.chatservice.view.allianceshare.AllianceShareDetailActivity;
import com.elex.chatservice.view.allianceshare.AllianceShareListActivity;
import com.elex.chatservice.view.allianceshare.ImageBucketChooseActivity;
import com.elex.chatservice.view.allianceshare.ImageChooseActivity;
import com.elex.chatservice.view.allianceshare.ImagePagerActivity;
import com.elex.chatservice.view.allianceshare.util.AllianceShareManager;
import com.elex.chatservice.view.autoscroll.ScrollTextManager;
import com.elex.chatservice.view.banner.BannerInfo;
import com.elex.chatservice.view.danmu.DanmuService;
import com.elex.chatservice.view.emoj.EmojSubscribActivity;
import com.elex.chatservice.view.lbs.NearByActivity;
import com.elex.chatservice.view.recyclerrefreshview.RecyclerMainListActivity;
import com.elex.chatservice.view.recyclerrefreshview.RecyclerMsgListActivity;
import com.elex.chatservice.view.recyclerrefreshview.RecyclerSysMailActivity;
import com.elex.optc.log.OPTCLogInstance;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.utils.TimeUtil;
import com.elex.timeline.view.fragment.TimelineFragment;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import com.vk.api.sdk.exceptions.VKApiCodes;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.Timer;
import java.util.TimerTask;
import org.apache.commons.lang3.StringUtils;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ServiceInterface {
    private static final String TAG = "ServiceInterface";
    public static final int TYPE_CHAT = 0;
    public static final int TYPE_FORUM = 1;
    public static final int TYPE_MEMBER_SELECTOR = 2;
    public static String allianceIdJoining = null;
    private static UserInfo currentUserClone = null;
    private static DanmuService danmuService = null;
    private static int flyHintCount = 0;
    private static Timer flyHintTimer = null;
    private static boolean oldBattleHornMsgPushed = false;
    private static boolean oldHornMsgPushed = false;
    private static ArrayList<Integer> mailDataIndexArray = new ArrayList<>();
    public static boolean isHandlingGetNewMailMsg = false;
    private static boolean resetAllianceFromGame = false;
    private static ArrayList<Activity> activityStack = new ArrayList<>();
    private static boolean danmuServiceConnected = false;
    private static final ServiceConnection danmuConnection = new ServiceConnection() { // from class: com.elex.chatservice.controller.ServiceInterface.36
        @Override // android.content.ServiceConnection
        public void onServiceDisconnected(ComponentName componentName) {
        }

        @Override // android.content.ServiceConnection
        public void onServiceConnected(ComponentName componentName, IBinder iBinder) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "connected");
            DanmuService.DanmuBinder danmuBinder = (DanmuService.DanmuBinder) iBinder;
            if (danmuBinder != null) {
                DanmuService unused = ServiceInterface.danmuService = danmuBinder.getService();
                if (ServiceInterface.danmuService != null) {
                    boolean unused2 = ServiceInterface.danmuServiceConnected = true;
                    if (ChatServiceController.getCurrentActivity() != null) {
                        ServiceInterface.danmuService.showDanmu(ChatServiceController.getCurrentActivity());
                    } else {
                        ServiceInterface.danmuService.showDanmu(ChatServiceController.hostActivity);
                    }
                }
            }
        }
    };

    public static void clearCountryMsg() {
    }

    public static void clearMailMsg() {
    }

    public static void onReturn2dxGame() {
    }

    public static void playVideoActivity(Activity activity, boolean z, String str, String str2) {
    }

    public static void setContactModState() {
    }

    public static void showRecordVideoActivity(Activity activity, boolean z) {
    }

    static /* synthetic */ int access$710() {
        int i = flyHintCount;
        flyHintCount = i - 1;
        return i;
    }

    public static void onJoinAnnounceInvitationSuccess() {
        UserManager.getInstance().getCurrentUser().allianceId = allianceIdJoining;
        ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatServiceController.getChatFragment() != null) {
                        ChatServiceController.getChatFragment().onJoinAnnounceInvitationSuccess();
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public static void setamazionpushDisable(boolean z) {
        SwitchUtils.amazionpushDisable = z;
    }

    public static void setModDataToServiceEnable(boolean z) {
        SwitchUtils.modDataToServiceEnable = z;
    }

    public static void setEmpireBattleEnable(boolean z, boolean z2, boolean z3) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "despotEnable", Boolean.valueOf(z), "empireEnable", Boolean.valueOf(z2), "neutralEnable", Boolean.valueOf(z3));
        ChatServiceController.isDespotBattleEnable = z;
        ChatServiceController.isEmpireBattleEnable = z2;
        ChatServiceController.isNeutralBattleEnable = z3;
    }

    public static void setPushChatUserSenderinfoDisable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.pushchatrusersenderinfoDisable = z;
    }

    public static void postCrossFrightActivityIsStart(boolean z, boolean z2, int i) {
        SDKLog.d(TAG, "postCrossFrightActivityIsStart:" + z + "   isAnicientBattleStart:" + z2 + "   kingdomBattleEnemyServerId:" + i);
        ChatServiceController.isKingdomBattleStart = z;
        ChatServiceController.isAnicientBattleStart = z2;
        ChatServiceController.kingdomBattleEnemyServerId = i;
    }

    public static void postDragonActivityStart(boolean z, String str) {
        SDKLog.d(TAG, "postDragonActivityStart:" + z + "   dragonRoomId:" + str);
        ChatServiceController.isDragonBattleStart = z;
        if (!StringUtils.isNotEmpty(str) || str.equals("dragon_")) {
            return;
        }
        ChatServiceController.dragonRoomId = str;
    }

    public static void postDragonPlayOffStart(boolean z, String str) {
        SDKLog.d(TAG, "postDragonPlayOffStart:" + z + "   dragonRoomId:" + str);
        ChatServiceController.isDragonPlayOffStart = z;
        if (!StringUtils.isNotEmpty(str) || str.equals("dragon_")) {
            return;
        }
        ChatServiceController.dragonRoomId = str;
    }

    public static void setMessageReserveCount(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "messageReserveCount", Integer.valueOf(i));
        SharePreferenceUtil.setPreferenceInt(ChatServiceController.hostActivity, SharePreferenceUtil.MESSAGE_MAIL_COUNT, i);
    }

    public static void joinDragonObserverRoom(String str) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "dragonRoomId", str);
        if (StringUtils.isNotEmpty(str)) {
            ChatServiceController.dragonObserverRoomId = str;
            WebSocketManager.getInstance().joinDragonObserverRoomWrap();
        }
    }

    public static void setDragonObserverStatus(boolean z, String str) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "isInDragonObserver", Boolean.valueOf(z), "dragonObserverRoomId", str);
        if (StringUtils.isNotEmpty(str)) {
            ChatServiceController.dragonObserverRoomId = "observer_" + str;
            ChatServiceController.dragonObserverDanmuRoomId = "danmu_" + str;
            ChatServiceController.isInDragonObserverRoom = z;
            return;
        }
        ChatServiceController.dragonObserverRoomId = "";
        ChatServiceController.dragonObserverDanmuRoomId = "";
        ChatServiceController.isInDragonObserverRoom = false;
        DanmuManager.getInstance().clear();
    }

    public static void leaveDragonObserverRoom() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        WebSocketManager.getInstance().leaveDragonObserverRoom();
    }

    public static void setGameLanguage(String str, String str2, boolean z) {
        SDKLog.d(TAG, "setGameLanguage:" + str + "   isRTLEnable:" + z);
        ConfigManager.getInstance().gameLang = str;
        ConfigManager.getInstance().xmlVersion = str2;
        ConfigManager.getInstance().isRTLEnable = z;
    }

    public static void toggleFullScreen(boolean z) {
        ChatServiceController.toggleFullScreen(z, true, ChatServiceController.hostActivity);
    }

    public static void setMailInfo(String str, String str2, String str3, int i) {
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "mailType", Integer.valueOf(i));
        UserManager.getInstance().getCurrentMail().opponentUid = str;
        UserManager.getInstance().getCurrentMail().mailUid = str2;
        UserManager.getInstance().getCurrentMail().opponentName = str3;
        UserManager.getInstance().getCurrentMail().type = i;
        ChatUserManager.addChatUser(str, str3);
        if (str2 != null && (str2.equals("000000000000000") || str.equals("000000000000000"))) {
            HashMap map = new HashMap();
            map.put("fromuid", str);
            map.put("touid", str2);
            LogController.getInstance().event("pushchatuserdata", map);
        }
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "opponentUid", str);
        if (i != 23 && i != 24) {
            if (i == 43 || i == 44) {
                ChatServiceController.contactMode = 2;
                return;
            } else {
                ChatServiceController.contactMode = 0;
                LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "ChatServiceController.contactMode", Integer.valueOf(ChatServiceController.contactMode));
                return;
            }
        }
        ChatServiceController.contactMode = 1;
        if (str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
            return;
        }
        UserManager.getInstance().getCurrentMail().opponentUid = str + DBDefinition.CHANNEL_ID_POSTFIX_MOD;
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "opponentUid", UserManager.getInstance().getCurrentMail().opponentUid);
    }

    public static void setMailInfo(int i, String str, String str2) {
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "contaceMode", Integer.valueOf(i));
        UserManager.getInstance().getCurrentMail().opponentUid = str;
        UserManager.getInstance().getCurrentMail().opponentName = str2;
        ChatServiceController.contactMode = i;
    }

    public static void setmailCountAndDotEnable(boolean z) {
        SwitchUtils.mailCountAndDotEnable = z;
    }

    public static void setContactMode(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, RtspHeaders.Values.MODE, Integer.valueOf(i));
        ChatServiceController.contactMode = i;
    }

    public static void resetPlayerFirstJoinAlliance() {
        ConfigManager.getInstance().isFirstJoinAlliance = false;
    }

    public static void postNoMoreMessage(int i) {
        if (ChatServiceController.getChatFragment() != null) {
            ChatServiceController.getChatFragment().resetMoreDataStart(i, "");
        }
    }

    public static void deleteChatRoom(String str) {
        ChannelManager.getInstance().deleteChatroomChannel(ChatTable.createChatTable(CrossServiceChatHelper.isCrossServiceGroup(str) ? 11 : 3, str));
    }

    public static void deleteMail(String str, int i, int i2) {
        List<ChatChannel> arrayList = new ArrayList<>();
        if (i == 2 || i == 3 || i == 11) {
            ChatChannel channel = ChannelManager.getInstance().getChannel(i, str);
            if (channel == null) {
                return;
            }
            ChannelManager.getInstance().deleteChannel(channel);
            ChannelManager.getInstance().postMainChannelChangedToGame(channel);
            return;
        }
        if (i == 4 && ChatServiceController.isNewMailListEnable) {
            String str2 = MailManager.CHANNELID_KNIGHT;
            if (i2 == 5 || i2 == 50 || ((i2 == 21 && ChatServiceController.isNewMailUIEnable) || i2 == 18 || str.equals(MailManager.CHANNELID_KNIGHT) || i2 == 42)) {
                if (i2 == 5) {
                    str2 = MailManager.CHANNELID_RESOURCE;
                } else if (i2 == 21) {
                    str2 = MailManager.CHANNELID_RESOURCE_HELP;
                } else if (i2 == 18) {
                    str2 = MailManager.CHANNELID_MONSTER;
                } else if (i2 == 50) {
                    str2 = MailManager.CHANNELID_REPUTATION;
                } else if (!str.equals(MailManager.CHANNELID_KNIGHT)) {
                    if (i2 != 42) {
                        str2 = "";
                    } else {
                        str2 = MailManager.CHANNELID_NEW_WORLD_BOSS;
                    }
                }
                ChatChannel channel2 = ChannelManager.getInstance().getChannel(i, str2);
                if (channel2 != null) {
                    channel2.clearAllSysMail();
                    if (!arrayList.contains(channel2)) {
                        arrayList.add(channel2);
                    }
                    ChannelManager.getInstance().parseChannelList(arrayList);
                }
            } else {
                MailData sysMailByID = DBManager.getInstance().getSysMailByID(str);
                if (sysMailByID != null) {
                    ChatChannel channel3 = ChannelManager.getInstance().getChannel(4, sysMailByID.getChannelId());
                    if (channel3 == null) {
                        return;
                    }
                    channel3.updateSysMailCountFromDB(-1);
                    ChannelManager.getInstance().deleteSysMailFromChannel(channel3, sysMailByID, false);
                    if (!arrayList.contains(channel3)) {
                        arrayList.add(channel3);
                    }
                    ChannelManager.getInstance().parseChannelList(arrayList);
                }
            }
            if (ChatServiceController.getChannelListFragment() != null) {
                ChatServiceController.getChannelListFragment().notifyDataSetChanged();
            }
        }
    }

    public static void setChannelMemberArray(int i, String str, String str2, String str3) {
        ChannelManager.getInstance().setChannelMemberArray(str, str2, str3);
        if (ChatServiceController.getChatRoomSettingActivity() != null) {
            ChatServiceController.getChatRoomSettingActivity().refreshData();
        }
        if (ChatServiceController.hostActivity != null) {
            if (i == 3 || i == 11) {
                ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.2
                    @Override // java.lang.Runnable
                    public void run() {
                        try {
                            if (ChatServiceController.getChatFragment() == null || ChatServiceController.getChatFragment().isSelectMemberBtnEnable()) {
                                return;
                            }
                            ChatServiceController.getChatFragment().refreshMemberSelectBtn();
                            ChatServiceController.getChatFragment().setSelectMemberBtnState();
                        } catch (Exception e) {
                            LogUtil.printException(e);
                        }
                    }
                });
            }
        }
    }

    public static void updateChannelMemberArray(int i, String str, String str2, boolean z, boolean z2) {
        ChatChannel channel;
        ChannelManager.getInstance().updateChannelMemberArray(str, str2, z);
        if (ChatServiceController.getChatRoomSettingActivity() != null) {
            ChatServiceController.getChatRoomSettingActivity().refreshData();
        }
        if (z2 && (channel = ChannelManager.getInstance().getChannel(ChatTable.createChatTable(3, str))) != null) {
            String strCreateNameStr = UserManager.getInstance().createNameStr(channel.memberUidArray);
            notifyChatRoomNameChanged(strCreateNameStr);
            channel.customName = strCreateNameStr;
            DBManager.getInstance().updateChannel(channel);
        }
        if (ChatServiceController.hostActivity != null) {
            if ((i == 3 || i == 11) && z) {
                ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.3
                    @Override // java.lang.Runnable
                    public void run() {
                        try {
                            if (ChatServiceController.getChatFragment() == null || ChatServiceController.getChatFragment().isSelectMemberBtnEnable()) {
                                return;
                            }
                            ChatServiceController.getChatFragment().refreshMemberSelectBtn();
                            ChatServiceController.getChatFragment().setSelectMemberBtnState();
                        } catch (Exception e) {
                            LogUtil.printException(e);
                        }
                    }
                });
            }
        }
    }

    public static void setChatRoomFounder(String str, String str2) {
        ChannelManager.getInstance().setChatRoomFounder(str, str2);
    }

    public static void setChatHorn(boolean z) {
        ConfigManager.enableChatHorn = z;
    }

    public static void setReputationCountShow(boolean z) {
        SharePreferenceUtil.setPreferenceBoolean(ChatServiceController.hostActivity, SharePreferenceUtil.REPUTATION_COUNT_ISSHOW, z);
    }

    private static void save2DB(MsgItem[] msgItemArr, int i, String str, String str2) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "channelType", Integer.valueOf(i), "channelId", str, "size", Integer.valueOf(msgItemArr.length));
        ChatChannel channel = ChannelManager.getInstance().getChannel(i, str);
        if (msgItemArr.length == 0 || channel == null) {
            return;
        }
        if (StringUtils.isNotEmpty(str2) && ChannelManager.isUserChannelType(i)) {
            channel.customName = str2;
        }
        DBManager.getInstance().insertMessages(msgItemArr, channel.getChatTable());
    }

    public static void notifyMessageIndex(int i, String str, String str2, int i2) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "channelId", str, "customName", str2, "contactMode", Integer.valueOf(i2));
        if (i < 0 || StringUtils.isEmpty(str)) {
            return;
        }
        Object[] chatInfoArray = ChatServiceController.getInstance().host.getChatInfoArray(i, str);
        if (i2 == 1 && !str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
            str = str + DBDefinition.CHANNEL_ID_POSTFIX_MOD;
        } else if (i2 == 2 && !str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
            str = str + DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE;
        }
        if (chatInfoArray == null || chatInfoArray.length <= 0) {
            return;
        }
        MsgItem[] msgItemArr = new MsgItem[chatInfoArray.length];
        for (int i3 = 0; i3 < chatInfoArray.length; i3++) {
            Object obj = chatInfoArray[i3];
            if (obj != null) {
                msgItemArr[i3] = (MsgItem) obj;
            }
        }
        if ((msgItemArr[0].channelType == 2 || !WebSocketManager.isRecieveFromWebSocket(msgItemArr[0].channelType)) && i2 != 3) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "_itemArray[0].channelType", Integer.valueOf(msgItemArr[0].channelType), "_itemArray[0].msg", msgItemArr[0].msg);
            handleMessage(msgItemArr, str, str2, true, true);
        }
    }

    public static synchronized MailData parseMailData(MailData mailData, boolean z) {
        MailData mailDataContent;
        boolean z2;
        try {
            mailDataContent = MailManager.getInstance().parseMailDataContent(mailData);
            z2 = false;
            if (z) {
                boolean zNeedParseContent = mailData.needParseContent();
                boolean zNeedParseContent2 = mailDataContent.needParseContent();
                if (zNeedParseContent && !zNeedParseContent2) {
                    z2 = true;
                }
            }
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
        return handleMailData(4, mailDataContent, z, z2);
    }

    public static void notifyMailDataIndex(final int i, boolean z) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "mailDataIndex", Integer.valueOf(i), "isGetNew", Boolean.valueOf(z));
        if (z) {
            MailManager.getInstance().runOnExecutorService(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.4
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        if (!MailManager.cocosMailListEnable) {
                            ServiceInterface.handleMailDataIndexForGetNew(i);
                        } else {
                            ServiceInterface.handleMailDataIndexForGetNewData(i);
                        }
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        } else {
            MailManager.getInstance().runOnExecutorService(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.5
                @Override // java.lang.Runnable
                public void run() throws Throwable {
                    try {
                        if (!MailManager.cocosMailListEnable) {
                            ServiceInterface.handleMailDataIndex(i, false);
                        } else {
                            ServiceInterface.handleMailDataFromGame(i);
                        }
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void handleGetNewMailMsg(final String str) {
        new Thread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.6
            @Override // java.lang.Runnable
            public void run() {
                synchronized (ServiceInterface.class) {
                    ServiceInterface.isHandlingGetNewMailMsg = true;
                    for (int i = 0; i < ServiceInterface.mailDataIndexArray.size(); i++) {
                        ServiceInterface.handleMailDataIndex(((Integer) ServiceInterface.mailDataIndexArray.get(i)).intValue(), true);
                    }
                    ServiceInterface.mailDataIndexArray.clear();
                    ServiceInterface.postChannelInfo(str);
                    ServiceInterface.isHandlingGetNewMailMsg = false;
                    if (ChatServiceController.getChannelListFragment() != null) {
                        ChatServiceController.getChannelListFragment().refreshTitle();
                    }
                }
            }
        }).start();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static synchronized void handleMailDataIndex(int i, boolean z) {
        int earlistDeleteableMailCreateTime;
        if (i < 0) {
            return;
        }
        Object[] mailDataArray = ChatServiceController.getInstance().host.getMailDataArray(i);
        if (mailDataArray == null) {
            return;
        }
        String channelId = "";
        boolean z2 = false;
        boolean z3 = false;
        boolean z4 = false;
        for (Object obj : mailDataArray) {
            MailData mailData = (MailData) obj;
            if (mailData != null) {
                if (!z2 && mailData.getType() == 8) {
                    z2 = true;
                }
                if (mailData.isUnread()) {
                    if (!z3 && ChannelManager.getInstance().hasNewestReport(mailData.getUid()) == 1) {
                        z3 = true;
                    } else if (!z4 && ChannelManager.getInstance().hasNewestReport(mailData.getUid()) == 2) {
                        z4 = true;
                    }
                }
                if (!z) {
                    final MailData mailData2 = parseMailData(mailData, false);
                    if (mailData2 != null) {
                        if (StringUtils.isEmpty(channelId)) {
                            channelId = mailData2.getChannelId();
                        }
                        final ChatChannel channel = ChannelManager.getInstance().getChannel(4, channelId);
                        if (channel != null && ((channelId.equals(MailManager.CHANNELID_RESOURCE) || channelId.equals(MailManager.CHANNELID_MONSTER)) && (earlistDeleteableMailCreateTime = DBManager.getInstance().getEarlistDeleteableMailCreateTime(channel.getSysMailCountInDB(), channel.unreadCount, channelId)) != -1)) {
                            ChannelManager.getInstance().deleteSysMailFromCreateTime(channel, earlistDeleteableMailCreateTime);
                        }
                        ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.7
                            @Override // java.lang.Runnable
                            public void run() {
                                try {
                                    ChatChannel chatChannel = channel;
                                    if (chatChannel != null) {
                                        chatChannel.addNewMailData(mailData2);
                                    }
                                    ChannelManager.getInstance().calulateAllChannelUnreadNum();
                                } catch (Exception e) {
                                    LogUtil.printException(e);
                                }
                            }
                        });
                    }
                } else {
                    mailData.parseMailTypeTab();
                    ChatChannel channel2 = ChannelManager.getInstance().getChannel(4, mailData.getChannelId());
                    if (channel2 != null) {
                        DBManager.getInstance().insertMailData(mailData, channel2);
                        channel2.refreshRenderData();
                        channel2.updateSysMailCountFromDB(1);
                        if (mailData.isUnread()) {
                            channel2.updateUnreadSysMailCountFromDB(1);
                        }
                        if (ChannelManager.getInstance().needParseFirstChannel(channel2.channelID)) {
                            ChannelManager.getInstance().parseFirstChannelID();
                        }
                    }
                }
            }
        }
        if (StringUtils.isNotEmpty(ChannelManager.currentOpenedChannel) && ChannelManager.currentOpenedChannel.equals(channelId)) {
            ChannelManager.getInstance().postNotifyPopup(channelId);
        }
        if (z3) {
            DBManager.getInstance().getLatestUnReadReportByType(1);
        }
        if (z4) {
            DBManager.getInstance().getLatestUnReadReportByType(2);
        }
        if (z2) {
            DBManager.getInstance().getDetectMailInfo();
        }
        ChannelListFragment.onMailAdded();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void handleMailDataFromGame(int i) throws Throwable {
        Object[] mailDataArray;
        String channelId;
        int earlistDeleteableMailCreateTime;
        if (i >= 0 && (mailDataArray = ChatServiceController.getInstance().host.getMailDataArray(i)) != null) {
            if (mailDataArray[0] == null) {
                channelId = "";
            } else {
                channelId = MailManager.getInstance().parseMailDataContent((MailData) mailDataArray[0]).getChannelId();
            }
            int i2 = 4;
            ChatChannel channel = ChannelManager.getInstance().getChannel(4, channelId);
            if (channel == null) {
                return;
            }
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channel.channelID", channel.channelID);
            ArrayList arrayList = new ArrayList();
            int i3 = 0;
            boolean z = false;
            boolean z2 = false;
            boolean z3 = false;
            while (i3 < mailDataArray.length) {
                MailData mailDataHandleMailData = (MailData) mailDataArray[i3];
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
                    if (!channel.isDialogChannel()) {
                        mailDataHandleMailData = handleMailData(i2, MailManager.getInstance().parseMailDataContent(mailDataHandleMailData), false, false);
                    }
                    channel.addInLoadMailUidList(mailDataHandleMailData.getUid());
                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailData.getUid", mailDataHandleMailData.getUid(), "channel.channelID", channel.channelID, TimelineFragment.SORT_TYPE_LATEST, Long.valueOf(mailDataHandleMailData.getCreateTime()));
                    arrayList.add(mailDataHandleMailData);
                }
                i3++;
                i2 = 4;
            }
            if (channel.isDialogChannel()) {
                MailManager.getInstance().transportMailDataForGame(MailManager.getInstance().createDialogSystemMail(channel, arrayList, false));
            } else {
                try {
                    MailManager.getInstance().transportMailArray(JSON.toJSONString(arrayList));
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
            if ((channelId.equals(MailManager.CHANNELID_RESOURCE) || channelId.equals(MailManager.CHANNELID_MONSTER)) && (earlistDeleteableMailCreateTime = DBManager.getInstance().getEarlistDeleteableMailCreateTime(channel.getSysMailCountInDB(), channel.unreadCount, channelId)) != -1) {
                ChannelManager.getInstance().deleteSysMailFromCreateTime(channel, earlistDeleteableMailCreateTime);
            }
            ArrayList arrayList2 = new ArrayList();
            if (!arrayList2.contains(channel)) {
                arrayList2.add(channel);
            }
            ChannelManager.getInstance().calulateAllChannelUnreadNum();
            ChannelManager.getInstance().parseChannelList(arrayList2);
            if (z2) {
                DBManager.getInstance().getLatestUnReadReportByType(1);
            }
            if (z3) {
                DBManager.getInstance().getLatestUnReadReportByType(2);
            }
            if (z) {
                DBManager.getInstance().getDetectMailInfo();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static synchronized void handleMailDataIndexForGetNew(int i) {
        boolean z;
        MailData sysMailByID;
        final MailData mailData;
        if (i < 0) {
            return;
        }
        Object[] mailDataArray = ChatServiceController.getInstance().host.getMailDataArray(i);
        if (mailDataArray != null) {
            z = false;
            for (Object obj : mailDataArray) {
                MailData mailData2 = (MailData) obj;
                if (mailData2 != null) {
                    if (!z && mailData2.getType() == 8) {
                        z = true;
                    }
                    ChatChannel channel = ChannelManager.getInstance().getChannel(4, mailData2.getChannelId());
                    if (channel != null) {
                        DBManager.getInstance().insertMailData(mailData2, channel);
                        channel.refreshRenderData();
                        channel.updateSysMailCountFromDB(1);
                        if (mailData2.isUnread()) {
                            channel.updateUnreadSysMailCountFromDB(1);
                        }
                        if (ChannelManager.getInstance().needParseFirstChannel(channel.channelID)) {
                            ChannelManager.getInstance().parseFirstChannelID();
                        }
                        handleActivityMail(mailData2);
                        if (channel.hasSysMailInList() && (mailData = parseMailData(mailData2, false)) != null) {
                            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.8
                                @Override // java.lang.Runnable
                                public void run() {
                                    try {
                                        ChatChannel channel2 = ChannelManager.getInstance().getChannel(4, mailData.getChannelId());
                                        if (channel2 != null) {
                                            channel2.addNewMailData(mailData);
                                        }
                                    } catch (Exception e) {
                                        LogUtil.printException(e);
                                    }
                                }
                            });
                        }
                    }
                }
            }
        } else {
            z = false;
        }
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "hasMoreNewMailToGet", Boolean.valueOf(MailManager.hasMoreNewMailToGet), "latestMailUidFromGetNew", MailManager.latestMailUidFromGetNew, "hasDetectMail", Boolean.valueOf(z));
        if (MailManager.hasMoreNewMailToGet) {
            if (StringUtils.isNotEmpty(MailManager.latestMailUidFromGetNew) && !MailManager.latestMailUidFromGetNew.equals("0") && (sysMailByID = DBManager.getInstance().getSysMailByID(MailManager.latestMailUidFromGetNew)) != null) {
                JniController.getInstance().excuteJNIVoidMethod("getNewMailFromServer", new Object[]{MailManager.latestMailUidFromGetNew, String.valueOf(TimeManager.getTimeInS(sysMailByID.getCreateTime())), 20});
            }
        } else {
            ChannelManager.getInstance().prepareSystemMailChannel();
            getNewMailExistStatus();
            if (ChatServiceController.getChannelListFragment() != null) {
                ChatServiceController.getChannelListFragment().refreshTitle();
            }
        }
        if (StringUtils.isNotEmpty(ChannelManager.currentOpenedChannel) && ChannelManager.currentOpenedChannel.equals("")) {
            ChannelManager.getInstance().postNotifyPopup("");
        }
        if (z) {
            DBManager.getInstance().getDetectMailInfo();
        }
        ChannelListFragment.onMailAdded();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static synchronized void handleMailDataIndexForGetNewData(int i) {
        boolean z;
        MailData sysMailByID;
        if (i < 0) {
            return;
        }
        Object[] mailDataArray = ChatServiceController.getInstance().host.getMailDataArray(i);
        if (mailDataArray != null) {
            z = false;
            for (Object obj : mailDataArray) {
                MailData mailData = (MailData) obj;
                if (mailData != null) {
                    if (!z && mailData.getType() == 8) {
                        z = true;
                    }
                    ChatChannel channel = ChannelManager.getInstance().getChannel(4, mailData.getChannelId());
                    if (channel != null) {
                        DBManager.getInstance().insertMailData(mailData, channel);
                        channel.updateSysMailCountFromDB(1);
                        if (mailData.isUnread()) {
                            channel.updateUnreadSysMailCountFromDB(1);
                        }
                        handleActivityMail(mailData);
                    }
                }
            }
        } else {
            z = false;
        }
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "hasMoreNewMailToGet", Boolean.valueOf(MailManager.hasMoreNewMailToGet), "latestMailUidFromGetNew", MailManager.latestMailUidFromGetNew, "hasDetectMail", Boolean.valueOf(z));
        if (MailManager.hasMoreNewMailToGet) {
            if (StringUtils.isNotEmpty(MailManager.latestMailUidFromGetNew) && !MailManager.latestMailUidFromGetNew.equals("0") && (sysMailByID = DBManager.getInstance().getSysMailByID(MailManager.latestMailUidFromGetNew)) != null) {
                JniController.getInstance().excuteJNIVoidMethod("getNewMailFromServer", new Object[]{MailManager.latestMailUidFromGetNew, String.valueOf(TimeManager.getTimeInS(sysMailByID.getCreateTime())), 20});
            }
        } else {
            ChannelManager.getInstance().preLoadSystemMailForGame();
            getNewMailExistStatus();
        }
        if (z) {
            DBManager.getInstance().getDetectMailInfo();
        }
    }

    public static void postGetNewMailCompleted() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        MailManager.hasMoreNewMailToGet = false;
        ChannelManager.getInstance().preLoadSystemMailForGame();
        getNewMailExistStatus();
    }

    public static MailData handleMailData(int i, MailData mailData, boolean z, boolean z2) {
        boolean z3;
        if (mailData == null) {
            return null;
        }
        if (mailData.isWorldBossKillRewardMail()) {
            mailData.setType(30);
            z3 = true;
        } else {
            z3 = false;
        }
        if (mailData.isAllianceBossKillRewardMail()) {
            mailData.setType(48);
            z3 = true;
        }
        ChatChannel channel = ChannelManager.getInstance().getChannel(i, mailData.getChannelId());
        if (channel == null) {
            return mailData;
        }
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "channelType", Integer.valueOf(i), "mailUid", mailData.getUid());
        if (mailData.getChannelId().equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            if (mailData.getRecycleTime() == -1) {
                mailData.setRecycleTime(TimeManager.getInstance().getCurrentTimeMS());
                z2 = true;
            } else if (TimeManager.getInstance().getCurrentTimeMS() - mailData.getRecycleTime() >= TimeUtil.MONTH) {
                JniController.getInstance().excuteJNIVoidMethod("deleteSingleMail", new Object[]{Integer.valueOf(mailData.tabType), Integer.valueOf(mailData.getType()), mailData.getUid(), ""});
                DBManager.getInstance().deleteSysMail(channel, mailData.getUid());
            }
        }
        if (!z) {
            DBManager.getInstance().insertMailData(mailData, channel);
            channel.updateSysMailCountFromDB(1);
            if (mailData.isUnread()) {
                channel.updateUnreadSysMailCountFromDB(1);
            }
            handleActivityMail(mailData);
        } else if (z2 || z3) {
            mailData.channelId = mailData.getChannelId();
            DBManager.getInstance().updateMail(mailData);
        }
        if (ChannelManager.getInstance().needParseFirstChannel(channel.channelID)) {
            ChannelManager.getInstance().parseFirstChannelID();
        }
        return mailData;
    }

    public static void handleActivityMail(MailData mailData) throws Throwable {
        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
        if (mailData.hasReward()) {
            if (mailData.isSpecialActivityMail() || (StringUtils.isNotEmpty(MailManager.getInstance().getDelayShowActivityMailUid()) && MailManager.getInstance().getDelayShowActivityMailUid().equals(mailData.getUid()))) {
                if (localConfig == null || !(localConfig == null || localConfig.isActivityMailShowed())) {
                    JniController.getInstance().excuteJNIVoidMethod("showRewardActivityTip", new Object[]{mailData.getUid()});
                    MailManager.getInstance().setDelayShowActivityMailUid("");
                    if (localConfig == null) {
                        localConfig = new LocalConfig();
                    }
                    localConfig.setActivityMailShowed(true);
                    ConfigManager.getInstance().setLocalConfig(localConfig);
                    ConfigManager.getInstance().saveLocalConfig();
                }
            }
        }
    }

    public static void handleMessage(MsgItem[] msgItemArr, final String str, final String str2, final boolean z, final boolean z2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_SEND, "msg入库，刷新界面");
        ArrayList arrayList = new ArrayList();
        for (int i = 0; i < msgItemArr.length; i++) {
            MsgItem msgItem = msgItemArr[i];
            if (msgItem != null) {
                if (z2 && msgItem.hasTranslation()) {
                    msgItemArr[i].translatedLang = ConfigManager.getInstance().gameLang;
                }
                if (!msgItemArr[i].isRedPackageMessage() && (msgItemArr[i].isSelfMsg() || !msgItemArr[i].isAudioMessage())) {
                    msgItemArr[i].sendState = 2;
                }
                if (z2 && msgItemArr[i].readStatus != 1) {
                    msgItemArr[i].readStatus = 0;
                }
                msgItemArr[i].initUserForReceivedMsg(str, str2);
                if (msgItemArr[i].hasTranslated()) {
                    msgItemArr[i].hasTranslated = true;
                } else {
                    msgItemArr[i].hasTranslated = false;
                }
                if (msgItemArr[i].isAudioMessage() && msgItemArr[i].isUserChatChannelMsg() && StringUtils.isNotEmpty(msgItemArr[i].msg) && msgItemArr[i].msg.contains("audio_time") && msgItemArr[i].msg.contains("media")) {
                    try {
                        MailAudioContent mailAudioContent = (MailAudioContent) JSON.parseObject(msgItemArr[i].msg, MailAudioContent.class);
                        if (mailAudioContent != null) {
                            msgItemArr[i].msg = mailAudioContent.getAudio_time();
                            msgItemArr[i].media = mailAudioContent.getMedia();
                        }
                    } catch (JSONException e) {
                        e.printStackTrace();
                    }
                } else if (msgItemArr[i].isDriftingBottleMsg() && msgItemArr[i].channelType == 2 && StringUtils.isNotEmpty(msgItemArr[i].msg) && msgItemArr[i].msg.contains("type") && msgItemArr[i].msg.contains("media_time") && msgItemArr[i].msg.contains("media") && msgItemArr[i].msg.contains("text")) {
                    try {
                        DriftingBottleContent driftingBottleContent = (DriftingBottleContent) JSON.parseObject(msgItemArr[i].msg, DriftingBottleContent.class);
                        if (driftingBottleContent != null) {
                            if (driftingBottleContent.getType() == 0) {
                                msgItemArr[i].msg = driftingBottleContent.getText();
                            } else if (driftingBottleContent.getType() == 1) {
                                msgItemArr[i].msg = driftingBottleContent.getMedia_time();
                                msgItemArr[i].media = driftingBottleContent.getMedia();
                                msgItemArr[i].post = 301;
                            }
                            if (msgItemArr[i].isSelfMsg() || !msgItemArr[i].isAudioMessage()) {
                                msgItemArr[i].sendState = 2;
                            }
                        }
                    } catch (JSONException e2) {
                        e2.printStackTrace();
                    }
                }
                arrayList.add(msgItemArr[i]);
            }
        }
        if (arrayList.isEmpty()) {
            return;
        }
        final int i2 = ((MsgItem) arrayList.get(0)).channelType;
        final boolean z3 = ((MsgItem) arrayList.get(0)).isNewMsg;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MSG, "channelType", Integer.valueOf(i2), "channelId", str, "calulateUnread", Boolean.valueOf(z), "isFromServer", Boolean.valueOf(z2));
        final MsgItem[] msgItemArr2 = (MsgItem[]) arrayList.toArray(new MsgItem[arrayList.size()]);
        if (z2) {
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_SEND, "msg入库");
            save2DB(msgItemArr2, i2, str, str2);
            doPostChatEvent(msgItemArr2);
        }
        if (ChatServiceController.getChatFragment() != null) {
            if (z3) {
                ChatServiceController.getChatFragment().refreshIsInLastScreen(i2, str);
            }
            if (ChatServiceController.getCurrentActivity() != null) {
                ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.9
                    @Override // java.lang.Runnable
                    public void run() throws Throwable {
                        ServiceInterface.actualHandleMessage(i2, z3, msgItemArr2, str, str2, z2, z);
                    }
                });
            }
        } else {
            actualHandleMessage(i2, z3, msgItemArr2, str, str2, z2, z);
        }
        for (MsgItem msgItem2 : msgItemArr2) {
            VoiceDownload.downloadVoice(msgItem2, str, i2);
        }
    }

    private static void doPostChatEvent(MsgItem[] msgItemArr) {
        if (SwitchManager.isEnable(Constant.CHAT_OPT_LOG_EVENT_TOGGLE)) {
            for (MsgItem msgItem : msgItemArr) {
                if (msgItem.isTrackAble) {
                    HashMap map = new HashMap();
                    long currentTimeMS = TimeManager.getInstance().getCurrentTimeMS();
                    long jCurrentTimeMillis = System.currentTimeMillis();
                    try {
                        map.put("t1", Long.valueOf(msgItem.chatEvent_serverTime - msgItem.chatEvent_sendLocalTime));
                        map.put("t2", Long.valueOf(currentTimeMS - msgItem.chatEvent_serverTime));
                        map.put("t3", Long.valueOf(currentTimeMS - msgItem.chatEvent_sendLocalTime));
                        map.put("sendlocalTime", Long.valueOf(msgItem.chatEvent_sendLocalTime));
                        map.put("serverTime", Long.valueOf(msgItem.chatEvent_serverTime));
                        map.put("pushTime", Long.valueOf(msgItem.chatEvent_pushTime));
                        map.put("nowGameServer", Long.valueOf(currentTimeMS));
                        map.put("nowSys", Long.valueOf(jCurrentTimeMillis));
                        map.put("channelType", Integer.valueOf(msgItem.channelType));
                        map.put("isSelfMsg", Boolean.valueOf(msgItem.isSelfMsg));
                        map.put("messageId", Integer.valueOf(msgItem.sequenceId));
                        map.put("roomId", ChannelManager.getInstance().getChannel(msgItem.channelType).channelID);
                    } catch (Exception unused) {
                    } catch (Throwable th) {
                        ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_RECEIVE_MESSAGE_COST, map);
                        throw th;
                    }
                    ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_RECEIVE_MESSAGE_COST, map);
                }
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void actualHandleMessage(int i, boolean z, MsgItem[] msgItemArr, String str, String str2, boolean z2, boolean z3) throws Throwable {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_SEND, "msg刷新ui操作");
        handleMessage2(i, z, msgItemArr, str, str2, z2);
        if (z3 && !ChannelManager.isNotMailChannel(i)) {
            ChannelManager.getInstance().calulateAllChannelUnreadNum();
        }
        ChannelManager.getInstance().postMainChannelChangedToGame(ChannelManager.getInstance().getChannel(i, str));
    }

    /* JADX WARN: Removed duplicated region for block: B:119:0x0306  */
    /* JADX WARN: Removed duplicated region for block: B:121:0x0310  */
    /* JADX WARN: Removed duplicated region for block: B:147:0x03a0  */
    /* JADX WARN: Removed duplicated region for block: B:156:0x03b3  */
    /* JADX WARN: Removed duplicated region for block: B:161:0x03c0  */
    /* JADX WARN: Removed duplicated region for block: B:164:0x03c8  */
    /* JADX WARN: Removed duplicated region for block: B:177:0x0408  */
    /* JADX WARN: Removed duplicated region for block: B:202:0x045b  */
    /* JADX WARN: Removed duplicated region for block: B:70:0x01d3  */
    /* JADX WARN: Removed duplicated region for block: B:87:0x0235  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static void handleMessage2(int r29, boolean r30, com.elex.chatservice.model.MsgItem[] r31, java.lang.String r32, java.lang.String r33, boolean r34) throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 2010
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.ServiceInterface.handleMessage2(int, boolean, com.elex.chatservice.model.MsgItem[], java.lang.String, java.lang.String, boolean):void");
    }

    public static void notifyChatRoomNameChanged(final String str) {
        UserManager.getInstance().getCurrentMail().opponentName = str;
        if (ChatServiceController.getChatRoomSettingActivity() != null) {
            ChatServiceController.getChatRoomSettingActivity().refreshChatRoomName();
            ChatServiceController.getChatRoomSettingActivity().refreshTitle();
        }
        ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.12
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatServiceController.getChatFragment() != null) {
                        ChatServiceController.getChatFragment().changeChatRoomName(str);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public static void postChannelNoMoreData(int i, boolean z) {
        try {
            if (StringUtils.isEmpty(UserManager.getInstance().getCurrentUserId())) {
                return;
            }
            ChannelManager.getInstance().setNoMoreDataFlag(ChannelManager.channelType2tab(i), z);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public static void removeAllMailByUid(String str) {
        if (StringUtils.isEmpty(UserManager.getInstance().getCurrentUserId())) {
            return;
        }
        ChannelManager.getInstance().removeAllMailMsgByUid(str);
    }

    public static void setIsNewMailListEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "isNewMailListEnable", Boolean.valueOf(z));
        ChatServiceController.isNewMailListEnable = z;
    }

    public static void setCurrentUserId(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "uid", str);
        UserManager.getInstance().setCurrentUserId(str);
        if (SwitchManager.isEnable(Constant.CHAT_ACCOUNT_CHANGE_INITDB_OPT)) {
            return;
        }
        DBManager.getInstance().clearDatabase(true, true);
    }

    public static void setPlayerInfo(Map<String, Object> map) {
        String str;
        boolean z;
        String string;
        String string2;
        String string3;
        int i;
        int i2;
        int i3;
        String str2;
        int i4;
        String string4;
        UserInfo userInfo;
        int i5;
        String string5;
        int i6;
        int i7;
        Object obj;
        String string6;
        Object obj2;
        int i8;
        Object obj3;
        String string7;
        Object obj4;
        int i9;
        Object obj5;
        Object obj6;
        int i10;
        UserInfo currentUser = UserManager.getInstance().getCurrentUser();
        if (currentUser == null) {
            return;
        }
        currentUserClone = (UserInfo) currentUser.clone();
        if (map == null) {
            str = "";
            z = false;
        } else {
            int i11 = map.containsKey("serverId") ? Integer.parseInt(map.get("serverId").toString()) : 0;
            int i12 = map.containsKey("worldTime") ? Integer.parseInt(map.get("worldTime").toString()) : 0;
            int i13 = map.containsKey("timeZone") ? Integer.parseInt(map.get("timeZone").toString()) : 0;
            int i14 = map.containsKey("gmFlag") ? Integer.parseInt(map.get("gmFlag").toString()) : 0;
            int i15 = map.containsKey("picVer") ? Integer.parseInt(map.get("picVer").toString()) : 0;
            if (!map.containsKey("name")) {
                string = "";
            } else {
                string = map.get("name").toString();
            }
            if (!map.containsKey("uid")) {
                string2 = "";
            } else {
                string2 = map.get("uid").toString();
            }
            if (!map.containsKey("pic")) {
                string3 = "";
            } else {
                string3 = map.get("pic").toString();
            }
            if (!map.containsKey("vipLevel")) {
                str = "";
                i = 0;
            } else {
                i = Integer.parseInt(map.get("vipLevel").toString());
                str = "";
            }
            int i16 = map.containsKey("svipLevel") ? Integer.parseInt(map.get("svipLevel").toString()) : 0;
            int i17 = map.containsKey("vipEndTime") ? Integer.parseInt(map.get("vipEndTime").toString()) : 0;
            int i18 = map.containsKey(TimelineFragment.SORT_TYPE_HOT) ? Integer.parseInt(map.get(TimelineFragment.SORT_TYPE_HOT).toString()) : 0;
            if (map.containsKey("crossFightSrcServerId")) {
                i3 = Integer.parseInt(map.get("crossFightSrcServerId").toString());
                i2 = i;
            } else {
                i2 = i;
                i3 = 0;
            }
            int i19 = map.containsKey("chatBgId") ? Integer.parseInt(map.get("chatBgId").toString()) : 0;
            int i20 = map.containsKey("chatBgEndTime") ? Integer.parseInt(map.get("chatBgEndTime").toString()) : 0;
            if (map.containsKey("chatBgTextColor")) {
                i4 = i14;
                str2 = string3;
                string4 = map.get("chatBgTextColor").toString();
            } else {
                str2 = string3;
                i4 = i14;
                string4 = str;
            }
            if (map.containsKey("officer")) {
                userInfo = currentUser;
                i5 = i15;
                string5 = map.get("officer").toString();
            } else {
                userInfo = currentUser;
                i5 = i15;
                string5 = str;
            }
            if (map.containsKey("worldId")) {
                i7 = MathUtil.parseInt(map.get("worldId").toString());
                i6 = i12;
            } else {
                i6 = i12;
                i7 = -1;
            }
            if (!map.containsKey("regCountry")) {
                obj = "worldId";
                string6 = str;
            } else {
                string6 = map.get("regCountry").toString();
                obj = "worldId";
            }
            if (!map.containsKey("showBanner")) {
                obj2 = "showBanner";
                i8 = 0;
            } else {
                i8 = Integer.parseInt(map.get("showBanner").toString());
                obj2 = "showBanner";
            }
            if (!map.containsKey("framePicName")) {
                obj3 = "framePicName";
                string7 = str;
            } else {
                string7 = map.get("framePicName").toString();
                obj3 = "framePicName";
            }
            if (!map.containsKey("frameCount")) {
                obj4 = "frameCount";
                i9 = 0;
            } else {
                i9 = MathUtil.parseInt(map.get("frameCount").toString());
                obj4 = "frameCount";
            }
            String string8 = map.containsKey(VKApiCodes.PARAM_LANG) ? map.get(VKApiCodes.PARAM_LANG).toString() : str;
            if (TextUtils.isEmpty(string8)) {
                obj5 = VKApiCodes.PARAM_LANG;
                string8 = ConfigManager.getInstance().gameLang;
            } else {
                obj5 = VKApiCodes.PARAM_LANG;
            }
            if (!map.containsKey("knightLevel")) {
                obj6 = "knightLevel";
                i10 = -1;
            } else {
                i10 = Integer.parseInt(map.get("knightLevel").toString());
                obj6 = "knightLevel";
            }
            int i21 = map.containsKey("knightSubLevel") ? Integer.parseInt(map.get("knightSubLevel").toString()) : -1;
            String string9 = map.containsKey("newFaction") ? map.get("newFaction").toString() : str;
            int i22 = map.containsKey("battlefieldCampId") ? Integer.parseInt(map.get("battlefieldCampId").toString()) : -1;
            int i23 = map.containsKey("battlefieldOfficial") ? Integer.parseInt(map.get("battlefieldOfficial").toString()) : -1;
            String string10 = map.containsKey("battlefieldIdentificationId") ? map.get("battlefieldIdentificationId").toString() : str;
            long j = map.containsKey("changeTime") ? Long.parseLong(map.get("changeTime").toString()) : 0L;
            String str3 = string6;
            boolean z2 = map.containsKey("isPVE") && Integer.parseInt(Objects.requireNonNull(map.get("isPVE")).toString()) == 1;
            String str4 = string7;
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "uid", string2, "name", string, "serverId", Integer.valueOf(i11), "timeZone", Integer.valueOf(i13), "crossFightSrcServerId", Integer.valueOf(i3), "chatBgTextColor", string4, "officer", string5, "flagCountry", str3, obj2, Integer.valueOf(i8), obj, Integer.valueOf(i7), obj3, str4, obj4, Integer.valueOf(i9), obj5, string8, obj6, Integer.valueOf(i10), "sectForceId", string9, "isPVE", Boolean.valueOf(z2));
            TimeManager.getInstance().setServerBaseTime(i6, i13);
            if (ConfigManager.useWebSocketServer) {
                currentUser = userInfo;
                if (currentUser.serverId > 0 && i11 > 0 && i11 != currentUser.serverId) {
                    z = true;
                }
                currentUser.serverId = i11;
                ChatServiceController.serverId = i11;
                currentUser.headPicVer = i5;
                currentUser.mGmod = i4;
                currentUser.userName = string;
                currentUser.headPic = str2;
                currentUser.vipLevel = i2;
                currentUser.svipLevel = i16;
                currentUser.vipEndTime = i17;
                currentUser.lastUpdateTime = i18;
                currentUser.chatBgId = i19;
                currentUser.chatBgEndTime = i20;
                currentUser.setChatBgTextColor(string4);
                currentUser.officer = string5;
                int i24 = i3;
                currentUser.crossFightSrcServerId = i24;
                currentUser.flagCountry = str3;
                currentUser.showBanner = i8;
                currentUser.worldId = i7;
                currentUser.framePicName = str4;
                currentUser.frameCount = i9;
                currentUser.lang = string8;
                currentUser.knightLevel = i10;
                currentUser.knightSubLevel = i21;
                currentUser.last_sect_force_change_time_stamp = j;
                currentUser.sectForceId = string9;
                currentUser.isPVE = z2;
                currentUser.battlefieldOfficial = i23;
                currentUser.battlefieldCampId = i22;
                currentUser.battlefieldIdentificationId = string10;
                ChatServiceController.crossFightSrcServerId = i24;
                ChatServiceController.setTeamInfo(TeamInfo.parse(map));
            } else {
                currentUser = userInfo;
            }
            z = false;
            currentUser.serverId = i11;
            ChatServiceController.serverId = i11;
            currentUser.headPicVer = i5;
            currentUser.mGmod = i4;
            currentUser.userName = string;
            currentUser.headPic = str2;
            currentUser.vipLevel = i2;
            currentUser.svipLevel = i16;
            currentUser.vipEndTime = i17;
            currentUser.lastUpdateTime = i18;
            currentUser.chatBgId = i19;
            currentUser.chatBgEndTime = i20;
            currentUser.setChatBgTextColor(string4);
            currentUser.officer = string5;
            int i242 = i3;
            currentUser.crossFightSrcServerId = i242;
            currentUser.flagCountry = str3;
            currentUser.showBanner = i8;
            currentUser.worldId = i7;
            currentUser.framePicName = str4;
            currentUser.frameCount = i9;
            currentUser.lang = string8;
            currentUser.knightLevel = i10;
            currentUser.knightSubLevel = i21;
            currentUser.last_sect_force_change_time_stamp = j;
            currentUser.sectForceId = string9;
            currentUser.isPVE = z2;
            currentUser.battlefieldOfficial = i23;
            currentUser.battlefieldCampId = i22;
            currentUser.battlefieldIdentificationId = string10;
            ChatServiceController.crossFightSrcServerId = i242;
            ChatServiceController.setTeamInfo(TeamInfo.parse(map));
        }
        UserManager.getInstance().updateUser(currentUser);
        ChannelManager.getInstance().getCountryChannel();
        ScrollTextManager.getInstance().clear(0);
        ScrollTextManager.getInstance().clear(7);
        WebSocketManager.getInstance().sendDevice();
        if (z && (!SwitchUtils.chatSessionEnable || SharePreferenceUtil.checkSession())) {
            WebSocketManager.getInstance().joinRoom();
        }
        if (!SwitchManager.isEnable(Constant.CHAT_EMOJI_SUBSCRIBE_OPT)) {
            EmojSubscribeManager.getInstance().getEmojSubData();
        }
        LogController.getInstance().init(ChatServiceController.hostActivity, FirebaseManager.APP_ID, UserManager.getInstance().getCurrentUserId(), UserManager.getInstance().getCurrentUser().serverId + str);
    }

    public static void setPlayerAllianceInfo(String str, String str2, int i, boolean z) {
        if (str2 != null) {
            try {
                if (UserManager.getInstance().getCurrentUser() != null && UserManager.getInstance().getCurrentUser().allianceId != null) {
                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "allianceIdStr", str2, "current allianceId", UserManager.getInstance().getCurrentUser().allianceId);
                }
            } catch (Exception e) {
                e.printStackTrace();
                return;
            }
        }
        String str3 = UserManager.getInstance().getCurrentUser().allianceId;
        resetPlayerIsInAlliance(false);
        if (currentUserClone == null) {
            currentUserClone = (UserInfo) UserManager.getInstance().getCurrentUser().clone();
        }
        UserManager.getInstance().getCurrentUser().asn = str;
        UserManager.getInstance().getCurrentUser().allianceId = str2;
        UserManager.getInstance().getCurrentUser().allianceRank = i;
        ConfigManager.getInstance().isFirstJoinAlliance = z;
        ChannelManager.getInstance().getAllianceChannel();
        if (ConfigManager.useWebSocketServer && !str3.equals(str2) && (!SwitchUtils.chatSessionEnable || SharePreferenceUtil.checkSession())) {
            WebSocketManager.getInstance().joinRoom();
        }
        if (!currentUserClone.equalsLogically(UserManager.getInstance().getCurrentUser())) {
            UserManager.getInstance().updateCurrentUser();
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, new Object[0]);
        if (!SwitchUtils.chatSessionEnable || !SharePreferenceUtil.isCreatingSession) {
            connect2WS();
        }
        if (SharePreferenceUtil.checkSession()) {
            LoginShareDataUtil.saveLoginData();
        }
        AllianceShareManager.getInstance().initFireBase();
    }

    public static void resetPlayerIsInAlliance(boolean z) {
        if (StringUtils.isEmpty(UserManager.getInstance().getCurrentUserId())) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "fromGame", Boolean.valueOf(z));
        UserManager.getInstance().clearAllianceMember();
        if (UserManager.getInstance().getCurrentUser().allianceId.equals("")) {
            return;
        }
        if (ChannelManager.isInited()) {
            if (UserManager.getInstance().isCurrentUserInAlliance()) {
                if (ChannelManager.getInstance().getAllianceChannel() != null && ChannelManager.getInstance().getAllianceChannel().hasInitLoaded()) {
                    ChannelManager.getInstance().getAllianceChannel().resetMsgChannel();
                    if (ChatServiceController.getChatFragment() != null) {
                        ChatServiceController.getChatFragment().notifyDataSetChanged(1, "", true);
                    }
                }
                if (ChannelManager.getInstance().getAllianceSysChannel() != null && ChannelManager.getInstance().getAllianceChannel().hasInitLoaded()) {
                    ChannelManager.getInstance().getAllianceSysChannel().resetMsgChannel();
                    if (ChatServiceController.getChatFragment() != null) {
                        ChatServiceController.getChatFragment().notifyDataSetChanged(8, "", true);
                    }
                }
            }
            ChannelManager.getInstance().setNoMoreDataFlag(1, false);
        }
        String str = UserManager.getInstance().getCurrentUser().allianceId;
        String allianceRoomId = WebSocketManager.getAllianceRoomId();
        if (z) {
            UserManager.getInstance().getCurrentUser().asn = "";
            UserManager.getInstance().getCurrentUser().allianceId = "";
            UserManager.getInstance().getCurrentUser().allianceRank = -1;
            UserManager.getInstance().updateCurrentUser();
        }
        if (z && ConfigManager.useWebSocketServer && StringUtils.isNotEmpty(str) && (!SwitchUtils.chatSessionEnable || SharePreferenceUtil.checkSession())) {
            WebSocketManager.getInstance().leaveAllianceRoom(allianceRoomId);
        }
        AllianceShareManager.getInstance().clearFireBaseData();
    }

    public static void onPlayerChanged() {
        ForumFragment.isFirstLogin = true;
    }

    public static void notifyChangeLanguage() {
        Object[] chatLangArray = ChatServiceController.getInstance().host.getChatLangArray();
        if (chatLangArray == null) {
            return;
        }
        LanguageItem[] languageItemArr = new LanguageItem[chatLangArray.length];
        for (int i = 0; i < chatLangArray.length; i++) {
            Object obj = chatLangArray[i];
            if (obj != null) {
                languageItemArr[i] = (LanguageItem) obj;
            }
        }
        LanguageManager.initChatLanguage(languageItemArr);
    }

    public static void onCreateChatroomSuccess() {
        ChatServiceController.isCreateChatRoom = false;
        showChatActivity(ChatServiceController.getCurrentActivity(), 3, false);
    }

    public static boolean isDontKeepActivitiesEnabled() {
        return Settings.System.getInt(ChatServiceController.hostActivity.getContentResolver(), "always_finish_activities", 0) == 1;
    }

    public static void gotoDevelopmentSetting() {
        ChatServiceController.hostActivity.startActivityForResult(new Intent("android.settings.APPLICATION_DEVELOPMENT_SETTINGS"), 0);
    }

    public static void showAllianceShareFrom2dx() {
        LogUtil.trackPageView("click_alliance_share");
        AllianceShareManager.getInstance().goOnline();
        showAllianceShareListActivity(ChatServiceController.hostActivity);
    }

    public static void showWriteMailActivityFrom2dx() {
        if (SwitchManager.isDisable(Constant.CHAT_ENABLE) || ChatServiceController.hostActivity == null) {
            return;
        }
        ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.13
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ServiceInterface.showActivity(ChatServiceController.hostActivity, WriteMailActivity.class, true, true, null, false, false);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public static void showChatActivityFrom2dx(int i, final int i2, int i3, final boolean z, boolean z2, boolean z3) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, "chatType", Integer.valueOf(i2), "sendInterval", Integer.valueOf(i3), "rememberPosition", Boolean.valueOf(z), "enableCustomHeadImg", Boolean.valueOf(z2), "isNoticeItemUsed", Boolean.valueOf(z3));
        if (SwitchManager.isDisable(Constant.CHAT_ENABLE)) {
            return;
        }
        ConfigManager.maxHornInputLength = i;
        ConfigManager.enableCustomHeadImg = z2;
        ChatServiceController.isHornItemUsed = z3;
        ConfigManager.sendInterval = i3 * 1000;
        ChatServiceController.isCreateChatRoom = false;
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.14
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ServiceInterface.showChatActivity(ChatServiceController.hostActivity, i2, z);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void showForumFrom2dx(final String str) {
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.15
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ServiceInterface.showForumActivity(0, ChatServiceController.hostActivity, str);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void showTranslationOptimizationFrom2dx(final String str) {
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.16
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ServiceInterface.showForumActivity(1, ChatServiceController.hostActivity, str);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void showMemberSelectorFrom2dx() {
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.17
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ChatServiceController.isCreateChatRoom = true;
                        ServiceInterface.showMemberSelectorActivity(ChatServiceController.hostActivity, false);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void showNearByListActivity(Activity activity) {
        LogUtil.trackPageView("showNearByListActivity");
        showActivity(activity, NearByActivity.class, true, false, null, false, false);
        LogUtil.trackNearby("nearby_click");
    }

    public static void showEmojSubscribActivity(Activity activity) {
        LogUtil.trackPageView("showEmojSubscribActivity");
        showActivity(activity, EmojSubscribActivity.class, true, false, null, false, false);
    }

    public static void showNearByActivityFrom2dx() {
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.18
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ServiceInterface.showNearByListActivity(ChatServiceController.hostActivity);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void showChannelListFrom2dx(final boolean z) {
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.19
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ServiceInterface.showChannelListActivity(ChatServiceController.hostActivity, false, 4, null, z);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void notifyUserInfo(int i) {
        if (i != -1) {
            UserManager.getInstance().onReceiveUserInfo(ChatServiceController.getInstance().host.getUserInfoArray(i));
        } else {
            UserManager.getInstance().onReceiveUserInfo(new Object[0]);
        }
    }

    public static void notifySearchedUserInfo(int i) {
        UserManager.getInstance().onReceiveSearchUserInfo(ChatServiceController.getInstance().host.getUserInfoArray(i));
    }

    public static void notifyUserUids(String str, String str2, int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, "uidStr", str, "type", Integer.valueOf(i));
        if (str.equals("") || str2.equals("")) {
            return;
        }
        String[] strArrSplit = str.split(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
        String[] strArrSplit2 = str2.split(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
        if (i == 0) {
            UserManager.getInstance().clearAllianceMember();
        } else if (i == 1) {
            UserManager.getInstance().clearFriendMember();
        }
        for (int i2 = 0; i2 < strArrSplit.length; i2++) {
            if (!strArrSplit[i2].equals("")) {
                UserManager.checkUser(strArrSplit[i2], "", 0);
                UserInfo user = UserManager.getInstance().getUser(strArrSplit[i2]);
                if (user != null) {
                    if (i == 0) {
                        if (ChatUIManager.enableChatUI()) {
                            UserManager.getInstance().putAllianceInMap(user);
                        } else {
                            UserManager.getInstance().putChatRoomMemberInMap(user);
                        }
                    } else if (i == 1) {
                        UserManager.getInstance().putFriendMemberInMap(user);
                    }
                }
                UserManager.checkUser(strArrSplit[i2], "", strArrSplit2[i2].equals("") ? 0 : Integer.parseInt(strArrSplit2[i2]));
            }
        }
        if (ChatServiceController.getChatFragment() != null) {
            ChatServiceController.getChatFragment().notifyAllianceMemberChanged();
        }
    }

    public static void exitChatActivityFrom2dx(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, "needRemeberActivityStack", Boolean.valueOf(z));
        if (!z) {
            ChannelListFragment.preventSecondChannelId = true;
        }
        if (ChatServiceController.getCurrentActivity() != null) {
            ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.20
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ChatServiceController.showGameActivity(ChatServiceController.getCurrentActivity());
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void flyHint(String str, String str2, final String str3, float f, float f2, boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, "contentText", str3, "titleText", str2);
        if (!ChatServiceController.isNativeShowing || ChatServiceController.getCurrentActivity() == null) {
            return;
        }
        final int i = f > 0.0f ? 1 : 0;
        ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.21
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatServiceController.getCurrentActivity().getApplicationContext() == null || str3 == null) {
                        return;
                    }
                    Toast toastMakeText = Toast.makeText(ChatServiceController.getCurrentActivity().getApplicationContext(), str3, i);
                    toastMakeText.setGravity(48, 0, ChatServiceController.getInstance().getToastPosY());
                    toastMakeText.show();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public static void stopFlyHintTimer() {
        Timer timer = flyHintTimer;
        if (timer != null) {
            timer.cancel();
            flyHintTimer.purge();
        }
    }

    public static void flySystemUpdateHint(double d, final boolean z, boolean z2, final String str, String str2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, "tip", str, "isFlyHintLogin", Boolean.valueOf(z), "countDown", Double.valueOf(d));
        if (!ChatServiceController.isNativeShowing || ChatServiceController.getCurrentActivity() == null) {
            return;
        }
        stopFlyHintTimer();
        flyHintTimer = new Timer(ThreadFactoryUtils.timerName(TAG));
        flyHintCount = ((int) d) / 10;
        flyHintTimer.schedule(new TimerTask() { // from class: com.elex.chatservice.controller.ServiceInterface.22
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.22.1
                    @Override // java.lang.Runnable
                    public void run() {
                        try {
                            String str3 = "";
                            if (z) {
                                if (ServiceInterface.flyHintCount / 60 > 0) {
                                    str3 = str + "\n" + LanguageManager.getLangByKey(LanguageKeys.FLYHINT_DOWN_MIN, String.valueOf(ServiceInterface.flyHintCount / 60));
                                } else {
                                    str3 = str + "\n" + LanguageManager.getLangByKey(LanguageKeys.FLYHINT_DOWN_SECOND, String.valueOf(ServiceInterface.flyHintCount));
                                }
                            }
                            if (ChatServiceController.getCurrentActivity().getApplicationContext() != null) {
                                Toast toastMakeText = Toast.makeText(ChatServiceController.getCurrentActivity().getApplicationContext(), str3, 0);
                                toastMakeText.setGravity(48, 0, ChatServiceController.getInstance().getToastPosY());
                                toastMakeText.show();
                            }
                        } catch (Exception e) {
                            LogUtil.printException(e);
                        }
                    }
                });
                ServiceInterface.access$710();
                if (ServiceInterface.flyHintCount <= 0) {
                    ServiceInterface.stopFlyHintTimer();
                }
            }
        }, 0L, 10000L);
    }

    public static void showChatActivity(Activity activity, int i, boolean z) {
        Intent intent;
        if (activity == null) {
            return;
        }
        MaskWordManager.enterChatForGame();
        if (ChatUIManager.enableChatUI()) {
            ChatUIManager.getInstance().showChatActivity(activity, i);
            return;
        }
        ChatFragmentNew.rememberPosition = z;
        if (i >= 0) {
            try {
                intent = new Intent(activity, (Class<?>) ChatActivity.class);
                intent.putExtra("channelType", i);
            } catch (Exception e) {
                LogUtil.printException(e);
                return;
            }
        } else {
            intent = null;
        }
        Intent intent2 = intent;
        if (i == 0) {
            LogUtil.trackPageView(!z ? "ShowCountry" : "ShowCountryReturn");
        } else if (i == 1) {
            LogUtil.trackPageView(!z ? "ShowAlliance" : "ShowAllianceReturn");
        } else if (i == 2) {
            LogUtil.trackPageView(!z ? "ShowMail" : "ShowMailReturn");
        } else if (i == 3 || i == 11) {
            LogUtil.trackPageView(!z ? "ShowChatroom" : "ShowChatroomReturn");
        }
        showActivity(activity, ChatActivity.class, true, true, intent2, false, false);
    }

    public static void showForumActivity(int i, Activity activity, String str) {
        Intent intent = new Intent(activity, (Class<?>) ForumActivity.class);
        if (StringUtils.isNotEmpty(str)) {
            intent.putExtra("forumUrl", str);
        }
        if (i == 0) {
            LogUtil.trackPageView("ShowForum");
        } else if (i == 1) {
            LogUtil.trackPageView("ShowTranslationOptimization");
        } else if (i == 2) {
            LogUtil.trackPageView("ShowShareLink");
        }
        intent.putExtra("webViewType", i);
        showActivity(activity, ForumActivity.class, true, true, intent, false, false);
    }

    public static void showMemberSelectorActivity(Activity activity, boolean z) {
        LogUtil.trackPageView("ShowMemberSelector");
        showActivity(activity, MemberSelectorActivity.class, true, false, null, z, false);
    }

    public static void showImageBucketActivity(Activity activity) {
        showActivity(activity, ImageBucketChooseActivity.class, true, false, null, false, false);
    }

    public static void showImageChooseActivity(Activity activity, Intent intent) {
        showActivity(activity, ImageChooseActivity.class, true, false, intent, false, false);
    }

    public static void showChannelListActivity(Activity activity, boolean z, int i, String str, boolean z2) {
        Intent intent = new Intent(activity, (Class<?>) ChannelListActivity.class);
        intent.putExtra("isSecondLvList", z);
        intent.putExtra("isGoBack", z2);
        if (i >= 0) {
            intent.putExtra("channelType", i);
        }
        if (StringUtils.isNotEmpty(str)) {
            intent.putExtra("channelId", str);
        }
        showActivity(activity, ChannelListActivity.class, true, false, intent, false, z2);
    }

    public static void showRecyclerMaillListActivity(Activity activity, boolean z, int i, String str, boolean z2) {
        Class cls;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "isSecondLvList", Boolean.valueOf(z), "channelType", Integer.valueOf(i), "channelId", str, "isGoBack", Boolean.valueOf(z2));
        if (!z) {
            if (ChannelManager.isMainMsgChannel(str)) {
                cls = RecyclerMsgListActivity.class;
            } else {
                cls = RecyclerMainListActivity.class;
            }
        } else {
            cls = RecyclerSysMailActivity.class;
        }
        Class cls2 = cls;
        Intent intent = new Intent(activity, (Class<?>) cls2);
        intent.putExtra("isSecondLvList", z);
        intent.putExtra("isGoBack", z2);
        if (i >= 0) {
            intent.putExtra("channelType", i);
        }
        if (StringUtils.isNotEmpty(str)) {
            intent.putExtra("channelId", str);
        }
        showActivity(activity, cls2, true, false, intent, false, z2);
    }

    public static void showMaillListActivity(Activity activity, int i, String str) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "channelType", Integer.valueOf(i), "channelId", str);
        Intent intent = new Intent(activity, (Class<?>) MsgListActivity.class);
        intent.putExtra("isSecondLvList", false);
        intent.putExtra("isGoBack", false);
        if (i >= 0) {
            intent.putExtra("channelType", i);
        }
        if (StringUtils.isNotEmpty(str)) {
            intent.putExtra("channelId", str);
        }
        showActivity(activity, MsgListActivity.class, true, true, intent, false, false);
    }

    public static void showBlackListActivity(Activity activity, int i, String str) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "channelType", Integer.valueOf(i), "channelId", str);
        Intent intent = new Intent(activity, (Class<?>) MsgListActivity.class);
        intent.putExtra("isSecondLvList", false);
        intent.putExtra("isGoBack", false);
        intent.putExtra("isBlackList", true);
        if (i >= 0) {
            intent.putExtra("channelType", i);
        }
        if (StringUtils.isNotEmpty(str)) {
            intent.putExtra("channelId", str);
        }
        showActivity(activity, MsgListActivity.class, false, false, intent, false, false);
    }

    public static void showMaillListActivity(Activity activity, boolean z, int i, String str, boolean z2) {
        Class cls;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "isSecondLvList", Boolean.valueOf(z), "channelType", Integer.valueOf(i), "channelId", str, "isGoBack", Boolean.valueOf(z2));
        if (!z) {
            if (ChannelManager.isMainMsgChannel(str)) {
                cls = MsgListActivity.class;
            } else {
                cls = RecyclerMainListActivity.class;
            }
        } else {
            cls = RecyclerSysMailActivity.class;
        }
        Class cls2 = cls;
        Intent intent = new Intent(activity, (Class<?>) cls2);
        intent.putExtra("isSecondLvList", z);
        intent.putExtra("isGoBack", z2);
        if (i >= 0) {
            intent.putExtra("channelType", i);
        }
        if (StringUtils.isNotEmpty(str)) {
            intent.putExtra("channelId", str);
        }
        showActivity(activity, cls2, true, false, intent, false, z2);
    }

    public static void showSecondChannelList(final int i, final String str, final boolean z) {
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.23
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        if (ChannelManager.isMainMsgChannel(str)) {
                            ChatChannel mainMsgChannelById = ChannelManager.getInstance().getMainMsgChannelById(str);
                            if (mainMsgChannelById != null) {
                                if (str.equals(MailManager.CHANNELID_MOD)) {
                                    mainMsgChannelById.nameText = LanguageManager.getLangByKey("132000");
                                } else if (str.equals("message")) {
                                    mainMsgChannelById.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_NAME_MESSAGE);
                                } else if (str.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
                                    mainMsgChannelById.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_NAME_DRIFTING_BOTTLE);
                                } else if (str.equals(MailManager.CHANNELID_NEAR_BY)) {
                                    mainMsgChannelById.nameText = LanguageManager.getLangByKey("132452");
                                }
                            }
                            ServiceInterface.showMaillListActivity(ChatServiceController.hostActivity, false, i, str, z);
                            return;
                        }
                        ServiceInterface.showChannelListActivity(ChatServiceController.hostActivity, true, i, str, z);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void showSecondChannelListFrom2dx(int i, String str, boolean z) {
        if (SwitchManager.isDisable(Constant.CHAT_ENABLE)) {
            return;
        }
        if (StringUtils.isNotEmpty(str) && str.equals(MailManager.CHANNELID_NEAR_BY)) {
            LogUtil.trackNearby("nearby_click_new_tip");
            NearByManager.getInstance().setEnter_list_type(2);
        }
        showSecondChannelList(i, str, z);
    }

    public static void showPublishAllianceShareActivity(Activity activity, boolean z) {
        showActivity(activity, AllianceShareActivity.class, true, z, null, false, false);
    }

    public static void showAllianceShareListActivity(Activity activity) {
        showActivity(activity, AllianceShareListActivity.class, true, true, null, false, false);
    }

    public static void showChatRoomSettingActivity(Activity activity) {
        showActivity(activity, ChatRoomSettingActivity.class, true, false, null, false, false);
    }

    public static void showChatRoomNameModifyActivity(Activity activity) {
        showActivity(activity, ChatRoomNameModifyActivity.class, true, false, null, false, false);
    }

    public static void showImagePagerActivity(Activity activity, Intent intent) {
        showActivity(activity, ImagePagerActivity.class, true, false, intent, false, false);
    }

    public static void showAllianceShareDetailActivity(Activity activity, Intent intent) {
        showActivity(activity, AllianceShareDetailActivity.class, true, false, intent, false, false);
    }

    public static void showAllianceShareCommentListActivity(Activity activity) {
        showActivity(activity, AllianceShareCommentListActivity.class, true, false, null, false, false);
    }

    public static void showAudioActivity(Activity activity, boolean z) {
        Intent intent = new Intent(activity, (Class<?>) MsgActivity.class);
        intent.putExtra("isGoBack", z);
        showActivity(activity, MsgActivity.class, true, false, intent, false, z);
    }

    public static void showWriteMailActivity(Activity activity, boolean z, String str, String str2, String str3) {
        Intent intent;
        LogUtil.trackPageView("ShowWriteMail");
        if (StringUtils.isNotEmpty(str) || StringUtils.isNotEmpty(str2) || StringUtils.isNotEmpty(str3)) {
            Intent intent2 = new Intent(activity, (Class<?>) WriteMailActivity.class);
            intent2.putExtra("roomName", str);
            intent2.putExtra("memberUids", str2);
            intent2.putExtra("memberNames", str3);
            intent = intent2;
        } else {
            intent = null;
        }
        showActivity(activity, WriteMailActivity.class, true, z, intent, false, z);
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Multi-variable type inference failed */
    public static void showActivity(Activity activity, Class<?> cls, boolean z, boolean z2, Intent intent, boolean z3, boolean z4) {
        ArrayList arrayList = new ArrayList();
        arrayList.add("class");
        arrayList.add(cls.getSimpleName());
        if (intent != null) {
            for (String str : intent.getExtras().keySet()) {
                arrayList.add(str);
                arrayList.add(intent.getExtras().get(str));
            }
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, arrayList.toArray(new Object[0]));
        ChatServiceController.isNativeOpenning = true;
        ChatServiceController.isNativeShowing = true;
        ChatServiceController.isReturningToGame = false;
        ChannelListFragment.preventSecondChannelId = false;
        if (activity instanceof ICocos2dxScreenLockListener) {
            MyActionBarActivity.previousActivity = (ICocos2dxScreenLockListener) activity;
        }
        if (intent == null) {
            intent = new Intent(activity, cls);
        }
        if (z2) {
            intent.setFlags(335544320);
        }
        if (!z3) {
            activity.startActivity(intent);
        } else {
            activity.startActivityForResult(intent, 0);
        }
        if (!z4) {
            activity.overridePendingTransition(R.anim.in_from_right, R.anim.out_to_left);
        } else {
            activity.overridePendingTransition(R.anim.in_from_left, R.anim.out_to_right);
        }
    }

    public static void pushActivity(Activity activity) {
        if (!activityStack.contains(activity)) {
            activityStack.add(activity);
        } else {
            LogUtil.printVariablesWithFuctionName(5, LogUtil.TAG_VIEW, "pushActivity already have", Integer.valueOf(activityStack.size()));
        }
        LogUtil.printVariables(4, LogUtil.TAG_VIEW, "activityStack.size()", Integer.valueOf(activityStack.size()));
    }

    public static void popActivity(Activity activity) {
        if (activityStack.contains(activity)) {
            activityStack.remove(activity);
        }
        LogUtil.printVariables(4, LogUtil.TAG_VIEW, "activityStack.size()", Integer.valueOf(activityStack.size()));
    }

    public static int getNativeActivityCount() {
        return activityStack.size();
    }

    public static void clearActivityStack() {
        activityStack.clear();
    }

    public static void postIsChatRoomMemberFlag(String str, boolean z) {
        ChannelManager.getInstance().setIsMemberFlag(str, z);
        if (ChatServiceController.hostActivity == null) {
            return;
        }
        ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.24
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatServiceController.getChatFragment() == null || !ChatServiceController.getChatFragment().isSelectMemberBtnEnable()) {
                        return;
                    }
                    ChatServiceController.getChatFragment().refreshMemberSelectBtn();
                    ChatServiceController.getChatFragment().setSelectMemberBtnState();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public static void connect2WS() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, new Object[0]);
        try {
            if (WebSocketManager.isWebSocketEnabled()) {
                if (!ChatServiceController.getInstance().isActuallyUsingDummyHost()) {
                    WebSocketManager.getInstance().setStatusListener(WebSocketStatusHandler.getInstance());
                }
                try {
                    HashMap map = new HashMap();
                    map.put(RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getInstance().getCurrentTimeMS()));
                    map.put("action", "setPlayerAllianceInfo");
                    ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_SOCKET_CONNECT_BEGIN_INVOKER, map);
                } catch (Exception unused) {
                }
                WebSocketManager.getInstance().connect();
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public static void postChannelInfo(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "channelInfo", str);
        ChannelManager.getInstance().isGetingNewMsg = false;
        long jCurrentTimeMillis = System.currentTimeMillis();
        ChannelManager.getInstance().handleChannelInfo(str);
        if (ChatServiceController.hostActivity == null) {
            return;
        }
        ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.25
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatServiceController.getChatFragment() != null) {
                        ChatServiceController.getChatFragment().refreshToolTip();
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "handleChannelInfo耗时", Long.valueOf(System.currentTimeMillis() - jCurrentTimeMillis));
    }

    public static String getChannelInfo() {
        ConfigManager.setMailPullState(true);
        String channelInfo = "";
        try {
            channelInfo = ChannelManager.getInstance().getChannelInfo();
            if (StringUtils.isNotEmpty(channelInfo)) {
                ChannelManager.getInstance().isGetingNewMsg = true;
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
        return channelInfo;
    }

    public static void setAutoTranlateMode(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, RtspHeaders.Values.MODE, Integer.valueOf(i));
        ConfigManager.autoTranlateMode = i;
    }

    public static void setLangSettingAutoTranslateEnable(boolean z) {
        SDKLog.d(TAG, "setLangSettingAutoTranslateEnable:" + z);
        ConfigManager.autoTranlateEnableBySetting = z;
    }

    public static void postAutoTranlateMode(boolean z, boolean z2, boolean z3) {
        SDKLog.d(TAG, "postAutoTranlateMode auto_client_translate:" + z + ", client_translate_google:" + z2 + ", auto_translate_by_user:" + z3);
        ConfigManager.autoTranlateEnable = z;
        ConfigManager.autoTranlateByGoogle = z2;
        ConfigManager.autoTranlateEnableBySetting = z3;
    }

    public static void setDisableLang(String str) {
        SDKLog.d(TAG, "setDisableLang:" + str);
        TranslateManager.getInstance().setDisableLang(str);
        com.elex.chatservice.model.TranslateManager.getInstance().disableLang = str;
    }

    public static void setMailSave(String str, int i) {
        MailData mailData;
        MailData sysMailByID = DBManager.getInstance().getSysMailByID(str);
        if (sysMailByID != null) {
            if (SwitchUtils.mailStatusEnable) {
                sysMailByID.setSave(i);
                DBManager.getInstance().updateMail(sysMailByID);
            }
            ChatChannel channel = ChannelManager.getInstance().getChannel(4, sysMailByID.getChannelId());
            if (channel == null || channel.mailDataList == null) {
                return;
            }
            channel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
            DBManager.getInstance().updateChannel(channel);
            boolean z = false;
            int i2 = 0;
            while (true) {
                if (i2 >= channel.mailDataList.size()) {
                    break;
                }
                mailData = channel.mailDataList.get(i2);
                if (mailData == null || !str.equals(mailData.getUid())) {
                    i2++;
                } else if (mailData.getSave() != i) {
                    mailData.setSave(i);
                    DBManager.getInstance().updateMail(mailData);
                    if (i == 0 && StringUtils.isNotEmpty(sysMailByID.getRewardId()) && sysMailByID.getRewardStatus() == 1 && !sysMailByID.isUnread()) {
                        z = true;
                    }
                }
            }
            mailData = null;
            if (mailData != null) {
                if (z) {
                    ChatChannel channel2 = ChannelManager.getInstance().getChannel(4, mailData.getChannelId());
                    if (channel2 != null) {
                        if (channel2.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
                            mailData.setRecycleTime(TimeManager.getInstance().getCurrentTimeMS());
                        } else {
                            mailData.setRecycleTime(-1L);
                        }
                        channel2.addNewMailData(mailData);
                    }
                    channel.mailDataList.remove(mailData);
                    channel.mailUidList.remove(mailData.getUid());
                }
                ChannelListFragment.onMailAdded();
            }
        }
    }

    private static boolean moveMailToTrash(ChatChannel chatChannel, String str) {
        MailData sysMailByID;
        boolean z = false;
        if (StringUtils.isEmpty(str)) {
            return false;
        }
        if (chatChannel == null || chatChannel.mailDataList == null || chatChannel.mailDataList.size() <= 0) {
            sysMailByID = null;
        } else {
            for (int i = 0; i < chatChannel.mailDataList.size(); i++) {
                sysMailByID = chatChannel.mailDataList.get(i);
                if (sysMailByID != null && str.equals(sysMailByID.getUid())) {
                    if (sysMailByID.isUnread()) {
                        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailItem.isUnread()", Boolean.valueOf(sysMailByID.isUnread()));
                        sysMailByID.setStatus(1);
                        chatChannel.unreadCount--;
                        z = true;
                    }
                    if (sysMailByID.hasReward()) {
                        sysMailByID.setRewardStatus(1);
                    }
                }
            }
            sysMailByID = null;
        }
        if (sysMailByID == null && (sysMailByID = DBManager.getInstance().getSysMailByID(str)) != null) {
            sysMailByID.setNeedParseByForce(true);
            sysMailByID = MailManager.getInstance().parseMailDataContent(sysMailByID);
            if (sysMailByID.isUnread()) {
                sysMailByID.setStatus(1);
                ChannelManager.getInstance().calulateAllChannelUnreadNum();
                z = true;
            }
            if (sysMailByID.hasReward()) {
                sysMailByID.setRewardStatus(1);
            }
        }
        if (sysMailByID != null) {
            ChatChannel channel = ChannelManager.getInstance().getChannel(4, MailManager.CHANNELID_RECYCLE_BIN);
            if (channel != null) {
                sysMailByID.setRecycleTime(TimeManager.getInstance().getCurrentTimeMS());
                channel.addNewMailData(sysMailByID);
            }
            DBManager.getInstance().updateMail(sysMailByID);
            if (chatChannel != null) {
                if (chatChannel.mailDataList != null && chatChannel.mailDataList.size() > 0) {
                    chatChannel.mailDataList.remove(sysMailByID);
                }
                if (chatChannel.mailUidList != null && chatChannel.mailUidList.size() > 0) {
                    chatChannel.mailUidList.remove(sysMailByID.getUid());
                }
            }
            ChannelListFragment.onMailAdded();
        }
        return z;
    }

    public static void setMailRewardStatus(String str) throws Throwable {
        MailData sysMailByID = DBManager.getInstance().getSysMailByID(str);
        if (sysMailByID != null) {
            ChatChannel channel = ChannelManager.getInstance().getChannel(4, sysMailByID.getChannelId());
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "mailId", str, "channelId", sysMailByID.getChannelId());
            if (moveMailToTrash(channel, str)) {
                channel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                DBManager.getInstance().updateChannel(channel);
                JniController.getInstance().excuteJNIVoidMethod("deleteMutiMailFromServer", new Object[]{str});
            }
            if (sysMailByID.isUnread()) {
                if (ChannelManager.getInstance().hasNewestReport(sysMailByID.getUid()) == 1) {
                    DBManager.getInstance().getLatestUnReadReportByType(1);
                } else if (ChannelManager.getInstance().hasNewestReport(sysMailByID.getUid()) == 2) {
                    DBManager.getInstance().getLatestUnReadReportByType(2);
                }
            }
        }
    }

    public static void setMutiMailRewardStatusInDB(final String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "mailUids", str);
        if (StringUtils.isEmpty(str)) {
            return;
        }
        MailManager.getInstance().runOnExecutorService(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.26
            @Override // java.lang.Runnable
            public void run() throws Throwable {
                ChatChannel channel;
                try {
                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "start setMutiMailRewardStatusInDB", str);
                    String[] strArrSplit = str.split(",");
                    ArrayList<ChatChannel> arrayList = new ArrayList();
                    List<String> updateChannelIds = DBManager.getInstance().getUpdateChannelIds(str);
                    if (updateChannelIds != null) {
                        for (String str2 : updateChannelIds) {
                            if (StringUtils.isNotEmpty(str2) && (channel = ChannelManager.getInstance().getChannel(4, str2)) != null && !arrayList.contains(channel)) {
                                arrayList.add(channel);
                            }
                        }
                    }
                    boolean z = false;
                    boolean z2 = false;
                    for (int i = 0; i < strArrSplit.length; i++) {
                        if (StringUtils.isNotEmpty(strArrSplit[i])) {
                            if (!z && ChannelManager.getInstance().hasNewestReport(strArrSplit[i]) == 1) {
                                z = true;
                            } else if (!z2 && ChannelManager.getInstance().hasNewestReport(strArrSplit[i]) == 2) {
                                z2 = true;
                            }
                        }
                    }
                    DBManager.getInstance().updateSystemMailInDB(str, 4, false);
                    for (ChatChannel chatChannel : arrayList) {
                        if (chatChannel != null) {
                            chatChannel.queryUnreadSysMailCountFromDB();
                            chatChannel.unreadCount = chatChannel.getUnreadSysMailCountInDB();
                            chatChannel.querySysMailCountFromDB();
                            chatChannel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                            DBManager.getInstance().updateChannel(chatChannel);
                        }
                    }
                    ChannelManager.getInstance().parseChannelList(arrayList);
                    ChannelManager.getInstance().calulateAllChannelUnreadNum();
                    if (z) {
                        DBManager.getInstance().getLatestUnReadReportByType(1);
                    }
                    if (z2) {
                        DBManager.getInstance().getLatestUnReadReportByType(2);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                } catch (OutOfMemoryError e2) {
                    e2.printStackTrace();
                }
            }
        });
    }

    public static void setMutiMailRewardStatus(String str) throws Throwable {
        MailData sysMailByID;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "mailUids", str);
        if (StringUtils.isEmpty(str)) {
            return;
        }
        if (MailManager.cocosMailListEnable) {
            setMutiMailRewardStatusInDB(str);
            return;
        }
        try {
            String[] strArrSplit = str.split(",");
            String strAppendStr = "";
            boolean z = false;
            boolean z2 = false;
            for (int i = 0; i < strArrSplit.length; i++) {
                if (StringUtils.isNotEmpty(strArrSplit[i]) && (sysMailByID = DBManager.getInstance().getSysMailByID(strArrSplit[i])) != null) {
                    if (sysMailByID.isUnread()) {
                        if (!z && ChannelManager.getInstance().hasNewestReport(sysMailByID.getUid()) == 1) {
                            z = true;
                        } else if (!z2 && ChannelManager.getInstance().hasNewestReport(sysMailByID.getUid()) == 2) {
                            z2 = true;
                        }
                    }
                    ChatChannel channel = ChannelManager.getInstance().getChannel(4, sysMailByID.getChannelId());
                    if (channel != null && channel.mailDataList != null) {
                        if (moveMailToTrash(channel, strArrSplit[i])) {
                            channel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                            DBManager.getInstance().updateChannel(channel);
                            strAppendStr = ChannelManager.appendStr(strAppendStr, strArrSplit[i]);
                        }
                    }
                    return;
                }
            }
            if (z) {
                DBManager.getInstance().getLatestUnReadReportByType(1);
            }
            if (z2) {
                DBManager.getInstance().getLatestUnReadReportByType(2);
            }
            if (StringUtils.isNotEmpty(strAppendStr)) {
                JniController.getInstance().excuteJNIVoidMethod("deleteMutiMailFromServer", new Object[]{strAppendStr});
            }
        } catch (OutOfMemoryError e) {
            e.printStackTrace();
        }
        ChannelManager.getInstance().calulateAllChannelUnreadNum();
    }

    private static boolean isKnightMail(String[] strArr) {
        MailData sysMailByID;
        if (strArr.length > 0 && (sysMailByID = DBManager.getInstance().getSysMailByID(strArr[0])) != null) {
            sysMailByID.setNeedParseByForce(true);
            MailData mailDataContent = MailManager.getInstance().parseMailDataContent(sysMailByID);
            if (mailDataContent != null && mailDataContent.isKnightMail()) {
                return true;
            }
        }
        return false;
    }

    public static void setMutiChatMailStatusByConfigType(String str, int i, int i2) {
        ChatChannel modChannel;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "fromUids", str, "configType", Integer.valueOf(i), "contactMode", Integer.valueOf(i2));
        if (StringUtils.isEmpty(str)) {
            return;
        }
        if (i == 1 || i == 2 || i == 3) {
            String[] strArrSplit = str.split(",");
            boolean z = false;
            for (int i3 = 0; i3 < strArrSplit.length; i3++) {
                if (StringUtils.isNotEmpty(strArrSplit[i3])) {
                    String str2 = strArrSplit[i3];
                    if (ChatServiceController.isModContactMod(i2) && !str2.equals(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
                        str2 = str2 + DBDefinition.CHANNEL_ID_POSTFIX_MOD;
                    } else if (ChatServiceController.isDriftingBottleContactMod(i2) && !str2.equals(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
                        str2 = str2 + DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE;
                    } else if (ChatServiceController.isNearbyContactMod(i2) && !str2.equals(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY)) {
                        str2 = str2 + DBDefinition.CHANNEL_ID_POSTFIX_NEARBY;
                    }
                    ChatChannel channel = ChannelManager.getInstance().getChannel(ChatTable.createChatTable(2, str2.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG) ? str2.substring(11) : str2));
                    if ((i == 1 || i == 3) && !z && channel != null && channel.isUnread() && ChannelManager.getInstance().hasNewestUserChat(channel.channelID)) {
                        z = true;
                    }
                    if (channel != null && i == 3) {
                        ChannelManager.getInstance().deleteChannel(channel);
                    }
                    if (!str2.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG)) {
                        str2 = DBDefinition.CHANNEL_ID_PREFIX_STANDALONG + str2;
                    }
                    ChatChannel channel2 = ChannelManager.getInstance().getChannel(ChatTable.createChatTable(2, str2));
                    if (channel2 != null && i == 3) {
                        ChannelManager.getInstance().deleteChannel(channel2);
                    }
                    if ((i == 1 || i == 3) && !z && channel2 != null && channel2.isUnread() && ChannelManager.getInstance().hasNewestUserChat(channel2.channelID)) {
                        z = true;
                    }
                }
            }
            ArrayList arrayList = new ArrayList();
            if (i2 == 0) {
                modChannel = ChannelManager.getInstance().getMessageChannel();
            } else if (i2 == 2) {
                modChannel = ChannelManager.getInstance().getDriftingBottleChannel();
            } else if (i2 == 3) {
                modChannel = ChannelManager.getInstance().getNearbyChannel();
            } else {
                modChannel = i2 == 1 ? ChannelManager.getInstance().getModChannel() : null;
            }
            if (modChannel != null && !arrayList.contains(modChannel)) {
                arrayList.add(modChannel);
            }
            ChannelManager.getInstance().parseChannelList(arrayList);
            if (z) {
                ChannelManager.getInstance().getNewUserChatChannelId();
            }
            if (i == 3) {
                if (ChatServiceController.getBaseListActivity() != null) {
                    ChatServiceController.getBaseListActivity().afterDeleteMsgChannel();
                }
                if (ChatServiceController.getChannelListFragment() != null) {
                    ChatServiceController.getChannelListFragment().afterDeleteMsgChannel();
                }
            }
        }
    }

    public static void setMutiMailStatusByConfigTypeInDB(final String str, final int i, final boolean z, final boolean z2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "mailUids", str, "configType", Integer.valueOf(i), "isUnLock", Boolean.valueOf(z), "isKnightMail", Boolean.valueOf(z2));
        if (StringUtils.isEmpty(str)) {
            return;
        }
        if (i == 1 || i == 2 || i == 3) {
            MailManager.getInstance().runOnExecutorService(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.27
                @Override // java.lang.Runnable
                public void run() throws Throwable {
                    int i2;
                    ChatChannel channel;
                    ArrayList<ChatChannel> arrayList = new ArrayList();
                    if (i == 3 && z2) {
                        ChatChannel channel2 = ChannelManager.getInstance().getChannel(4, MailManager.CHANNELID_KNIGHT);
                        if (channel2 != null) {
                            channel2.unreadCount = 0;
                            channel2.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                            arrayList.add(channel2);
                            ChannelManager.getInstance().parseChannelList(arrayList);
                            ChannelManager.getInstance().calulateAllChannelUnreadNum();
                            ChannelManager.getInstance().removeChannelFromMap(channel2.getChatTable().getChannelName());
                            DBManager.getInstance().deleteDialogMailChannel(channel2.getChatTable());
                            return;
                        }
                        return;
                    }
                    String[] strArrSplit = str.split(",");
                    List<String> updateChannelIds = DBManager.getInstance().getUpdateChannelIds(str);
                    if (updateChannelIds != null) {
                        for (String str2 : updateChannelIds) {
                            if (StringUtils.isNotEmpty(str2) && (channel = ChannelManager.getInstance().getChannel(4, str2)) != null && !arrayList.contains(channel)) {
                                arrayList.add(channel);
                            }
                        }
                    }
                    boolean z3 = false;
                    boolean z4 = false;
                    for (int i3 = 0; i3 < strArrSplit.length; i3++) {
                        try {
                            if (StringUtils.isNotEmpty(strArrSplit[i3]) && ((i2 = i) == 1 || i2 == 3)) {
                                if (!z3 && ChannelManager.getInstance().hasNewestReport(strArrSplit[i3]) == 1) {
                                    z3 = true;
                                } else if (!z4 && ChannelManager.getInstance().hasNewestReport(strArrSplit[i3]) == 2) {
                                    z4 = true;
                                }
                            }
                        } catch (Exception e) {
                            LogUtil.printException(e);
                            return;
                        } catch (OutOfMemoryError e2) {
                            e2.printStackTrace();
                            return;
                        }
                    }
                    DBManager.getInstance().updateSystemMailInDB(str, i, z);
                    for (ChatChannel chatChannel : arrayList) {
                        if (chatChannel != null) {
                            if (i != 2) {
                                chatChannel.queryUnreadSysMailCountFromDB();
                                chatChannel.unreadCount = chatChannel.getUnreadSysMailCountInDB();
                            }
                            int i4 = i;
                            if (i4 == 1) {
                                chatChannel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                                DBManager.getInstance().updateChannel(chatChannel);
                            } else if (i4 == 3) {
                                chatChannel.querySysMailCountFromDB();
                            }
                        }
                    }
                    if (z3) {
                        DBManager.getInstance().getLatestUnReadReportByType(1);
                    }
                    if (z4) {
                        DBManager.getInstance().getLatestUnReadReportByType(2);
                    }
                    ChannelManager.getInstance().parseChannelList(arrayList);
                    ChannelManager.getInstance().calulateAllChannelUnreadNum();
                }
            });
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:129:0x01ff A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:130:0x01ec A[EDGE_INSN: B:130:0x01ec->B:98:0x01ec BREAK  A[LOOP:1: B:71:0x015e->B:97:0x01e5], SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:73:0x0166 A[Catch: OutOfMemoryError -> 0x024e, TryCatch #0 {OutOfMemoryError -> 0x024e, blocks: (B:14:0x005c, B:15:0x0066, B:17:0x0069, B:19:0x0071, B:21:0x007d, B:23:0x009e, B:25:0x00a4, B:27:0x00a9, B:30:0x00b1, B:31:0x00b6, B:33:0x00c2, B:68:0x0159, B:71:0x015e, B:73:0x0166, B:75:0x0170, B:78:0x017e, B:80:0x0184, B:82:0x0191, B:84:0x0197, B:86:0x01a4, B:87:0x01b2, B:90:0x01cf, B:92:0x01d5, B:94:0x01db, B:96:0x01e1, B:97:0x01e5, B:99:0x01ee, B:37:0x00d7, B:42:0x00ee, B:44:0x00f4, B:46:0x0101, B:48:0x0107, B:50:0x0114, B:53:0x011c, B:57:0x012e, B:60:0x013d, B:62:0x0146, B:100:0x01ff, B:102:0x0209, B:104:0x0212, B:106:0x021b, B:108:0x0224, B:112:0x022c, B:113:0x0232, B:115:0x0246), top: B:120:0x005c }] */
    /* JADX WARN: Removed duplicated region for block: B:99:0x01ee A[Catch: OutOfMemoryError -> 0x024e, TryCatch #0 {OutOfMemoryError -> 0x024e, blocks: (B:14:0x005c, B:15:0x0066, B:17:0x0069, B:19:0x0071, B:21:0x007d, B:23:0x009e, B:25:0x00a4, B:27:0x00a9, B:30:0x00b1, B:31:0x00b6, B:33:0x00c2, B:68:0x0159, B:71:0x015e, B:73:0x0166, B:75:0x0170, B:78:0x017e, B:80:0x0184, B:82:0x0191, B:84:0x0197, B:86:0x01a4, B:87:0x01b2, B:90:0x01cf, B:92:0x01d5, B:94:0x01db, B:96:0x01e1, B:97:0x01e5, B:99:0x01ee, B:37:0x00d7, B:42:0x00ee, B:44:0x00f4, B:46:0x0101, B:48:0x0107, B:50:0x0114, B:53:0x011c, B:57:0x012e, B:60:0x013d, B:62:0x0146, B:100:0x01ff, B:102:0x0209, B:104:0x0212, B:106:0x021b, B:108:0x0224, B:112:0x022c, B:113:0x0232, B:115:0x0246), top: B:120:0x005c }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static void setMutiMailStatusByConfigType(java.lang.String r17, int r18, boolean r19, boolean r20) throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 595
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.ServiceInterface.setMutiMailStatusByConfigType(java.lang.String, int, boolean, boolean):void");
    }

    /* JADX WARN: Removed duplicated region for block: B:123:? A[RETURN, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:93:0x01ad  */
    /* JADX WARN: Removed duplicated region for block: B:95:0x01b6  */
    /* JADX WARN: Removed duplicated region for block: B:98:0x01c3  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static void setMutiMailStatusByChannelID(java.lang.String r12, int r13, boolean r14) throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 459
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.ServiceInterface.setMutiMailStatusByChannelID(java.lang.String, int, boolean):void");
    }

    public static void setMutiMailStatusByType(int i, int i2, boolean z) throws Throwable {
        String str;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "mailUids", Integer.valueOf(i), "configType", Integer.valueOf(i2), "isUnLock", Boolean.valueOf(z));
        if (i >= 0) {
            if (i2 == 1 || i2 == 2 || i2 == 3) {
                if (i == 5) {
                    str = MailManager.CHANNELID_RESOURCE;
                } else if (i == 21) {
                    str = MailManager.CHANNELID_RESOURCE_HELP;
                } else if (i == 18) {
                    str = MailManager.CHANNELID_MONSTER;
                } else if (i == 50) {
                    str = MailManager.CHANNELID_REPUTATION;
                } else if (i == 42) {
                    str = MailManager.CHANNELID_NEW_WORLD_BOSS;
                } else if (i == 23 || i == 39 || i == 24 || i == 40) {
                    str = MailManager.CHANNELID_MOD;
                } else if (i == 43 || i == 44) {
                    str = MailManager.CHANNELID_DRIFTING_BOTTLE;
                } else if (i != 0 && i != 1 && i != 20 && i != 37 && i != 38 && i != 45 && i != 46) {
                    str = "";
                } else {
                    str = "message";
                }
                setMutiMailStatusByChannelID(str, i2, z);
            }
        }
    }

    public static void postMailUpdate(final String str) {
        if (str.equals("")) {
            return;
        }
        MailManager.getInstance().runOnExecutorService(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.28
            @Override // java.lang.Runnable
            public void run() {
                ChannelManager.mailUpdateData = str;
                try {
                    SDKLog.d(ServiceInterface.TAG, "updateData:" + str);
                    ChannelManager.getInstance().updateMailData((MailUpdateData) JSON.parseObject(str, MailUpdateData.class));
                    SDKLog.d(ServiceInterface.TAG, "updateData end");
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public static String getLastMailUpdateTime() {
        long latestSysMailModifyTime = ChannelManager.getInstance().getLatestSysMailModifyTime();
        if (latestSysMailModifyTime <= 0) {
            return "";
        }
        return Long.toString(latestSysMailModifyTime);
    }

    public static void postMailDealStatus(String str) {
        if (str.equals("")) {
            return;
        }
        ChannelManager.getInstance().dealMailFrom2dx(str);
    }

    public static void postTranslatedResult(String str) {
        if (StringUtils.isNotEmpty(str)) {
            try {
                TranslatedByLuaResult translatedByLuaResult = (TranslatedByLuaResult) JSON.parseObject(str, TranslatedByLuaResult.class);
                if (translatedByLuaResult != null && StringUtils.isNotEmpty(translatedByLuaResult.getOriginalMsg()) && com.elex.chatservice.model.TranslateManager.getInstance().isInTranslateQueue(translatedByLuaResult.getOriginalMsg())) {
                    com.elex.chatservice.model.TranslateManager.getInstance().handleTranslateResult(translatedByLuaResult);
                }
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
    }

    public static void postTranslateByLuaStart() {
        com.elex.chatservice.model.TranslateManager.isTranslatedByLuaStart = true;
    }

    public static void postUIShow() {
        com.elex.chatservice.model.TranslateManager.isUIShow = true;
    }

    public static void setMailNewUIEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "newUIEnable", Boolean.valueOf(z));
        ChatServiceController.isNewMailUIEnable = z;
    }

    public static void setMailSortType(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "sortType", Integer.valueOf(i));
        ChatServiceController.sortType = i;
    }

    public static boolean isStickMsg(String str) {
        return StickManager.getPredefinedEmoj(str) != null;
    }

    public static boolean isInSaCamp() {
        return SwitchManager.isDisable(Constant.CHAT_SA_CAMP_CHANNEL_DONT_SHOW_TOGGLE) && !TextUtils.isEmpty(ChatServiceController.saCampId);
    }

    public static boolean isInBattle() {
        return ChatServiceController.isBattleChatEnable();
    }

    public static void setDefaultTranslateEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "isEnable", Boolean.valueOf(z));
        ChatServiceController.isDefaultTranslateEnable = z;
    }

    public static void setFriendEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "isEnable", Boolean.valueOf(z));
        ChatServiceController.isFriendEnable = z;
    }

    public static void setDetectInfoEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "isEnable", Boolean.valueOf(z));
        ChatServiceController.isDetectInfoEnable = z;
    }

    public static void setStandaloneServerEnable(int i, boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "keyIndex", Integer.valueOf(i), "isEnable", Boolean.valueOf(z));
        if (i == 1) {
            ConfigManager.useWebSocketServer = z;
        } else {
            if (i != 2) {
                return;
            }
            ConfigManager.isRecieveFromWebSocket = z;
        }
    }

    public static void setWebSocketSendEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "isEnable", Boolean.valueOf(z));
        ConfigManager.isSendFromWebSocket = z;
    }

    public static void setXMEnable(int i, boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "keyIndex", Integer.valueOf(i), "isEnable", Boolean.valueOf(z));
        if (i == 1) {
            ConfigManager.isXMEnabled = z;
        } else if (i == 2) {
            ConfigManager.isXMAudioEnabled = z;
        } else {
            if (i != 3) {
                return;
            }
            ConfigManager.isXMVedioEnabled = z;
        }
    }

    public static void rmDataBaseFile() {
        DBManager.getInstance().rmDatabaseFile();
        SharePreferenceUtil.setPreferenceString(ChatServiceController.hostActivity, UserManager.getInstance().getCurrentUserId() + SharePreferenceUtil.MAIL_UPODATE_DATA, "");
    }

    public static void getDetectMailByMailUid(String str) {
        MailData sysMailByID;
        MailData mailDataContent;
        if (!StringUtils.isNotEmpty(str) || (sysMailByID = DBManager.getInstance().getSysMailByID(str)) == null) {
            return;
        }
        if (MailManager.cocosMailListEnable) {
            sysMailByID.setNeedParseByForce(false);
            mailDataContent = handleMailData(4, MailManager.getInstance().parseMailDataContent(sysMailByID), true, false);
        } else {
            sysMailByID.setNeedParseByForce(true);
            mailDataContent = MailManager.getInstance().parseMailDataContent(sysMailByID);
        }
        try {
            MailManager.getInstance().transportMailInfo(JSON.toJSONString(mailDataContent), 1);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static void showActivitySysMail(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailUid", str);
        if (StringUtils.isNotEmpty(str)) {
            MailData sysMailByID = DBManager.getInstance().getSysMailByID(str);
            if (!MailManager.getInstance().isInTransportedMailList(str)) {
                if (sysMailByID != null) {
                    SDKLog.d(TAG, "showActivitySysMail isNotInTransportedMailList");
                    showActivityMail(sysMailByID);
                    return;
                } else {
                    MailManager.getInstance().setDelayShowActivityMailUid(str);
                    return;
                }
            }
            SDKLog.d(TAG, "showActivitySysMail isInTransportedMailList");
            MailManager.getInstance().setShowingMailUid("");
            if (sysMailByID != null && sysMailByID.hasReward()) {
                LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                JniController.getInstance().excuteJNIVoidMethod("postFirstRewardAnimationShowed", new Object[]{Boolean.valueOf(localConfig != null && localConfig.isFirstRewardTipShowed())});
            }
            JniController.getInstance().excuteJNIVoidMethod("setActionAfterResume", new Object[]{"showMailPopup", str, "", "", false});
        }
    }

    public static void showActivityMail(MailData mailData) {
        MailData mailDataContent;
        if (mailData != null) {
            if (MailManager.cocosMailListEnable) {
                mailData.setNeedParseByForce(false);
                mailDataContent = handleMailData(4, MailManager.getInstance().parseMailDataContent(mailData), true, false);
            } else {
                mailData.setNeedParseByForce(true);
                mailDataContent = MailManager.getInstance().parseMailDataContent(mailData);
            }
            if (mailDataContent != null) {
                try {
                    MailManager.getInstance().transportMailInfo(JSON.toJSONString(mailDataContent), 2);
                    MailManager.getInstance().setDelayShowActivityMailUid("");
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        }
    }

    public static void loadMoreMailFromAndroid(String str) {
        ChatChannel channel;
        MailData mailData;
        if (!StringUtils.isNotEmpty(str) || (channel = ChannelManager.getInstance().getChannel(4, str)) == null || channel.mailDataList == null || channel.mailDataList.size() <= 0 || (mailData = channel.mailDataList.get(channel.mailDataList.size() - 1)) == null) {
            return;
        }
        ChannelManager.getInstance().loadMoreSysMailFromDB(channel, mailData.getCreateTime());
    }

    public static void setChannelPopupOpen(String str) {
        ChannelManager.currentOpenedChannel = str;
    }

    public static void postMutiRewardItem(String str) {
        try {
            final FlyMutiRewardInfo flyMutiRewardInfo = (FlyMutiRewardInfo) JSON.parseObject(str, FlyMutiRewardInfo.class);
            if (flyMutiRewardInfo == null || ChatServiceController.hostActivity == null) {
                return;
            }
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.29
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        if (ChatServiceController.getChannelListFragment() != null) {
                            ChatServiceController.getChannelListFragment().showMutiRewardFlyAnimation(flyMutiRewardInfo);
                        }
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:19:0x005b  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static boolean handleRedPackageInfo(java.lang.String r11, int r12) {
        /*
            java.lang.StringBuilder r0 = new java.lang.StringBuilder
            java.lang.String r1 = "REDPACKAGE handleRedPackageInfo uidStr:"
            r0.<init>(r1)
            r0.append(r11)
            java.lang.String r1 = ", status:"
            r0.append(r1)
            r0.append(r12)
            java.lang.String r0 = r0.toString()
            java.lang.String r1 = "ServiceInterface"
            com.elex.chatservice.chatui.log.SDKLog.d(r1, r0)
            com.elex.chatservice.model.ChannelManager r0 = com.elex.chatservice.model.ChannelManager.getInstance()
            java.util.Map r0 = r0.getUnHandleRedPackageMap()
            r1 = 0
            if (r0 == 0) goto Lab
            boolean r2 = r0.containsKey(r11)
            if (r2 == 0) goto Lab
            java.lang.Object r2 = r0.get(r11)
            com.elex.chatservice.model.MsgItem r2 = (com.elex.chatservice.model.MsgItem) r2
            if (r2 == 0) goto Lab
            int r3 = r2.messageState
            r4 = 1
            if (r3 != r4) goto Lab
            int r3 = r2.channelType
            if (r3 != 0) goto L47
            com.elex.chatservice.model.ChannelManager r3 = com.elex.chatservice.model.ChannelManager.getInstance()
            com.elex.chatservice.model.ChatChannel r3 = r3.getCountryChannel()
            r5 = 1
            goto L58
        L47:
            int r3 = r2.channelType
            if (r3 != r4) goto L56
            com.elex.chatservice.model.ChannelManager r3 = com.elex.chatservice.model.ChannelManager.getInstance()
            com.elex.chatservice.model.ChatChannel r3 = r3.getAllianceChannel()
            r5 = 0
            r6 = 1
            goto L59
        L56:
            r3 = 0
            r5 = 0
        L58:
            r6 = 0
        L59:
            if (r3 == 0) goto La9
            int r7 = r2.messageState
            r8 = 4
            if (r7 == r12) goto L71
            int r7 = r2.messageState
            if (r7 == r8) goto L71
            r2.messageState = r12
            com.elex.chatservice.model.db.DBManager r7 = com.elex.chatservice.model.db.DBManager.getInstance()
            com.elex.chatservice.model.db.ChatTable r9 = r3.getChatTable()
            r7.updateMessage(r2, r9)
        L71:
            java.util.concurrent.CopyOnWriteArrayList<com.elex.chatservice.model.MsgItem> r7 = r3.msgList
            int r7 = r7.size()
            if (r1 >= r7) goto La0
            java.util.concurrent.CopyOnWriteArrayList<com.elex.chatservice.model.MsgItem> r7 = r3.msgList
            java.lang.Object r7 = r7.get(r1)
            com.elex.chatservice.model.MsgItem r7 = (com.elex.chatservice.model.MsgItem) r7
            if (r7 == 0) goto L9d
            java.lang.String r9 = r2.attachmentId
            java.lang.String r10 = r7.attachmentId
            boolean r9 = r9.equals(r10)
            if (r9 == 0) goto L9d
            int r9 = r7.messageState
            if (r9 == r12) goto La0
            int r9 = r2.messageState
            if (r9 == r8) goto La0
            r7.messageState = r12
            java.util.concurrent.CopyOnWriteArrayList<com.elex.chatservice.model.MsgItem> r3 = r3.msgList
            r3.set(r1, r7)
            goto La0
        L9d:
            int r1 = r1 + 1
            goto L71
        La0:
            int r1 = r2.messageState
            if (r1 != r4) goto La9
            if (r12 == r4) goto La9
            r0.remove(r11)
        La9:
            r1 = r5
            goto Lac
        Lab:
            r6 = 0
        Lac:
            com.elex.chatservice.chatui.listener.RedPackageWrapper r0 = com.elex.chatservice.chatui.listener.RedPackageWrapper.getInstance()
            r0.onReceiveRedPackageStatus(r11, r12)
            r11 = r1 | r6
            return r11
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.ServiceInterface.handleRedPackageInfo(java.lang.String, int):boolean");
    }

    public static void postRedPackageGotUids(String str) {
        SDKLog.d(TAG, "REDPACKAGE  postRedPackageGotUids redpackageInfo:" + str);
        String[] strArrSplit = str.split(",");
        for (int i = 0; i < strArrSplit.length; i++) {
            if (StringUtils.isNotEmpty(strArrSplit[i])) {
                String[] strArrSplit2 = strArrSplit[i].split("\\|");
                if (strArrSplit2.length == 2) {
                    handleRedPackageInfo(strArrSplit2[0], Integer.parseInt(strArrSplit2[1]));
                }
            }
        }
    }

    public static void notifyDataSetChangedChatFragment() {
        ChatChannel channel;
        if (ChatServiceController.getChatFragment() == null || (channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType())) == null) {
            return;
        }
        ChatServiceController.getChatFragment().notifyDataSetChanged(channel.channelType, channel.channelID, false);
    }

    public static void setRedPackageOpenEnable(boolean z, int i) {
        ChatServiceController.redPakcageOpenEnable = z;
        ChatServiceController.redEnvelopesCastleLevel = i;
    }

    public static void postRedPackageStatus(String str, int i) {
        SDKLog.d(TAG, "REDPACKAGE  postRedPackageStatus redPackageUid:" + str + ", status:" + i);
        if (ChatUIManager.enableChatUI()) {
            boolean zHandleStatus = HandlerManager.getInstance().getRedPackageHandler().handleStatus(str, i);
            if (!RedPackageManager.isNewUIEnable() && zHandleStatus) {
                return;
            }
        } else {
            MsgItem currentRedPackageItem = ChatServiceController.getChatFragment() != null ? ChatServiceController.getChatFragment().getCurrentRedPackageItem() : null;
            if (StringUtils.isEmpty(str) || i <= 0) {
                if (ChatServiceController.getChatFragment() != null) {
                    ChatServiceController.getChatFragment().hideRedPackageConfirm();
                }
                if (currentRedPackageItem != null) {
                    if (RedPackageManager.isNewUIEnable()) {
                        RedPackageManager.showRedPackageDetail(ChatServiceController.getCurrentActivity(), currentRedPackageItem, "pickRedPackage");
                        return;
                    } else {
                        ChatServiceController.doHostAction("pickRedPackage", "", "", currentRedPackageItem.attachmentId, true);
                        return;
                    }
                }
                return;
            }
            if (ChatServiceController.getChatFragment() != null && currentRedPackageItem != null) {
                if (currentRedPackageItem.attachmentId.equals(str) && currentRedPackageItem.messageState == 1 && i != 1) {
                    currentRedPackageItem.messageState = i;
                    ChatServiceController.getChatFragment().showRedPackageConfirm(currentRedPackageItem);
                } else {
                    ChatServiceController.getChatFragment().hideRedPackageConfirm();
                    if (RedPackageManager.isNewUIEnable()) {
                        RedPackageManager.showRedPackageDetail(ChatServiceController.getCurrentActivity(), currentRedPackageItem, "pickRedPackage");
                    } else {
                        ChatServiceController.doHostAction("pickRedPackage", "", "", currentRedPackageItem.attachmentId, true);
                    }
                }
            }
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "hasChange", Boolean.valueOf(handleRedPackageInfo(str, i)));
    }

    public static void postRedPackageDuringTime(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, RtspHeaders.Values.TIME, Integer.valueOf(i));
        ChatServiceController.red_package_during_time = i;
    }

    public static String getFriendLatestMails(String str) {
        MsgItem latestUserMail;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "uids", str);
        if (StringUtils.isEmpty(str)) {
            return "";
        }
        String[] strArrSplit = str.split(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
        ArrayList arrayList = new ArrayList();
        for (int i = 0; i < strArrSplit.length; i++) {
            ChatChannel channel = ChannelManager.getInstance().getChannel(2, strArrSplit[i]);
            if (channel != null && (latestUserMail = channel.getLatestUserMail()) != null) {
                String str2 = latestUserMail.msg;
                if (StringUtils.isNotEmpty(latestUserMail.translateMsg)) {
                    str2 = latestUserMail.translateMsg;
                }
                arrayList.add(new FriendLatestMail(strArrSplit[i], str2));
            }
        }
        try {
            String jSONString = JSON.toJSONString(arrayList);
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "friendMailJson", jSONString);
            return jSONString;
        } catch (Exception e) {
            e.printStackTrace();
            return "";
        }
    }

    public static String getChatLatestMessage() throws Throwable {
        MsgItem chatLatestMsg;
        MsgItem chatLatestMsg2;
        MsgItem chatLatestMsg3;
        MsgItem chatLatestMsg4;
        MsgItem chatLatestMsg5;
        MsgItem chatLatestMsg6;
        MsgItem chatLatestMsg7;
        SDKLog.d(TAG, "getChatLatestMessage");
        if (SwitchManager.isDisable(Constant.CHAT_ENABLE)) {
            return "";
        }
        ChatChannel countryChannel = ChannelManager.getInstance().getCountryChannel();
        ChatChannel allianceChannel = ChannelManager.getInstance().getAllianceChannel();
        ChatChannel channel = ChannelManager.getInstance().getChannel(7);
        ChatChannel gameTeamChannel = ChannelManager.getInstance().getGameTeamChannel();
        ChatChannel saCampChannel = ChannelManager.getInstance().getSaCampChannel();
        ChatChannel battleChannel = ChannelManager.getInstance().getBattleChannel();
        ChatChannel battleFieldChannel = ChannelManager.getInstance().getBattleFieldChannel();
        LatestChannelChatInfo latestChannelChatInfo = new LatestChannelChatInfo();
        if (countryChannel != null) {
            if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OPT)) {
                chatLatestMsg7 = LastMessageHelper.getLastMessage(countryChannel);
            } else {
                chatLatestMsg7 = DBManager.getInstance().getChatLatestMsg(countryChannel.getChatTable(), true);
            }
            if (chatLatestMsg7 != null) {
                LatestChatInfo latestChatInfo = new LatestChatInfo();
                latestChatInfo.setMsgInfo(chatLatestMsg7);
                if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OP)) {
                    latestChatInfo.setChatType(chatLatestMsg7.isNewCountrySystem() ? 10 : 0);
                }
                latestChannelChatInfo.setLatestCountryChatInfo(latestChatInfo);
            }
        }
        if (!SwitchManager.isEnable(Constant.CHAT_SEND_LATEST_MSG_BY_SUB_FRAGMENT) && ChatServiceController.isInWorldChpTeam) {
            allianceChannel = gameTeamChannel;
        }
        if (allianceChannel != null) {
            if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OPT)) {
                chatLatestMsg6 = LastMessageHelper.getLastMessage(allianceChannel);
            } else {
                chatLatestMsg6 = DBManager.getInstance().getChatLatestMsg(allianceChannel.getChatTable(), true);
            }
            if (chatLatestMsg6 != null) {
                LatestChatInfo latestChatInfo2 = new LatestChatInfo();
                latestChatInfo2.setMsgInfo(chatLatestMsg6);
                if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OP)) {
                    latestChatInfo2.setChatType(chatLatestMsg6.isNewAllianceSystem() ? 8 : 1);
                }
                latestChannelChatInfo.setLatestAllianceChatInfo(latestChatInfo2);
            }
        }
        if (saCampChannel != null && SwitchManager.isDisable(Constant.CHAT_SA_CAMP_CHANNEL_DONT_SHOW_TOGGLE)) {
            if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OPT)) {
                chatLatestMsg5 = LastMessageHelper.getLastMessage(saCampChannel);
            } else {
                chatLatestMsg5 = DBManager.getInstance().getChatLatestMsg(saCampChannel.getChatTable(), true);
            }
            if (chatLatestMsg5 != null) {
                LatestChatInfo latestChatInfo3 = new LatestChatInfo();
                latestChatInfo3.setMsgInfo(chatLatestMsg5);
                if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OP)) {
                    latestChatInfo3.setChatType(1000);
                }
                latestChannelChatInfo.setLatestSaCampChatInfo(latestChatInfo3);
            }
        }
        if (battleChannel != null) {
            if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OPT)) {
                chatLatestMsg4 = LastMessageHelper.getLastMessage(battleChannel);
            } else {
                chatLatestMsg4 = DBManager.getInstance().getChatLatestMsg(battleChannel.getChatTable(), true);
            }
            if (chatLatestMsg4 != null) {
                LatestChatInfo latestChatInfo4 = new LatestChatInfo();
                latestChatInfo4.setMsgInfo(chatLatestMsg4);
                if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OP)) {
                    latestChatInfo4.setChatType(1002);
                }
                latestChannelChatInfo.setLatestSaCampChatInfo(latestChatInfo4);
            }
        }
        if (battleFieldChannel != null) {
            if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OPT)) {
                chatLatestMsg3 = LastMessageHelper.getLastMessage(battleFieldChannel);
            } else {
                chatLatestMsg3 = DBManager.getInstance().getChatLatestMsg(battleFieldChannel.getChatTable(), true);
            }
            if (chatLatestMsg3 != null) {
                LatestChatInfo latestChatInfo5 = new LatestChatInfo();
                latestChatInfo5.setMsgInfo(chatLatestMsg3);
                if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OP)) {
                    latestChatInfo5.setChatType(1003);
                }
                latestChannelChatInfo.setLatestSaCampChatInfo(latestChatInfo5);
            }
        }
        if (SwitchManager.isEnable(Constant.CHAT_OTHER_TAB_LAST_MESSAGE)) {
            MsgItem customLastMessage = LastMessageHelper.getCustomLastMessage();
            if (customLastMessage != null) {
                LatestChatInfo latestChatInfo6 = new LatestChatInfo();
                latestChatInfo6.setMsgInfo(customLastMessage);
                latestChannelChatInfo.setLatestCustomChatInfo(latestChatInfo6);
            }
        } else {
            ChatChannel channel2 = ChannelManager.getInstance().getChannel(6);
            if (channel2 != null) {
                if (channel2.isRandomChatRoomChannel()) {
                    chatLatestMsg = (channel2.msgList == null || channel2.msgList.size() <= 0) ? null : channel2.msgList.get(channel2.msgList.size() - 1);
                } else if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OPT)) {
                    chatLatestMsg = LastMessageHelper.getLastMessage(channel2);
                } else {
                    chatLatestMsg = DBManager.getInstance().getChatLatestMsg(channel2.getChatTable(), true);
                }
                if (chatLatestMsg != null) {
                    LatestChatInfo latestChatInfo7 = new LatestChatInfo();
                    latestChatInfo7.setMsgInfo(chatLatestMsg);
                    latestChannelChatInfo.setLatestCustomChatInfo(latestChatInfo7);
                }
            }
        }
        if (channel != null && ChatServiceController.getInstance().needCrossServerBattleChat()) {
            if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OPT)) {
                chatLatestMsg2 = LastMessageHelper.getLastMessage(channel);
            } else {
                chatLatestMsg2 = DBManager.getInstance().getChatLatestMsg(channel.getChatTable(), true);
            }
            if (chatLatestMsg2 != null) {
                LatestChatInfo latestChatInfo8 = new LatestChatInfo();
                latestChatInfo8.setMsgInfo(chatLatestMsg2);
                latestChannelChatInfo.setLatestBattleChatInfo(latestChatInfo8);
            }
        }
        try {
            String jSONString = JSON.toJSONString(latestChannelChatInfo);
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_SEND, "getChatLatestMessage lateChatJson:" + jSONString);
            return jSONString;
        } catch (Exception e) {
            e.printStackTrace();
            return "";
        }
    }

    public static void sendChatLatestMessage(ChatChannel chatChannel) {
        MsgItem chatLatestMsg;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_SEND, "msg+sendChatLatestMessage，发到前端");
        if (chatChannel != null) {
            if (chatChannel.channelType != 7 || ChatServiceController.getInstance().needCrossServerBattleChat()) {
                if (chatChannel.isRandomChatRoomChannel()) {
                    chatLatestMsg = (chatChannel.msgList == null || chatChannel.msgList.size() <= 0) ? null : chatChannel.msgList.get(chatChannel.msgList.size() - 1);
                } else if (SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OPT)) {
                    chatLatestMsg = LastMessageHelper.getLastMessage(chatChannel);
                } else {
                    chatLatestMsg = DBManager.getInstance().getChatLatestMsg(chatChannel.getChatTable(), false);
                }
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "latestMsgItem", chatLatestMsg);
                if (chatLatestMsg == null || MaskWordManager.isMaskWord(chatLatestMsg) || MaskWordManager.isCountryFilter(chatLatestMsg)) {
                    return;
                }
                ChatServiceController.getInstance().postLatestChatMessage(chatLatestMsg);
            }
        }
    }

    public static void postKingUid(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "kingUid", str);
        ChatServiceController.kingUid = str;
    }

    public static void postBanTime(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "banTime", str);
        ChatServiceController.banTime = str;
    }

    public static void postShieldUids(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "shieldUids", str);
        String[] strArrSplit = str.split(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
        ArrayList<String> arrayList = new ArrayList<>();
        for (int i = 0; i < strArrSplit.length; i++) {
            if (StringUtils.isNotEmpty(strArrSplit[i])) {
                arrayList.add(strArrSplit[i]);
            }
        }
        UserManager.getInstance().setBlockList(arrayList);
    }

    public static void postServerType(int i, String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "serverType", Integer.valueOf(i), "originalServerName", str);
        ChatServiceController.serverType = i;
        ChatServiceController.originalServerName = str;
    }

    public static void showAllianceDialog() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, new Object[0]);
        ChatServiceController.needShowAllianceDialog = true;
    }

    public static void postAddedMailListMail(String str) {
        if (StringUtils.isEmpty(str)) {
            return;
        }
        String showingMailUid = MailManager.getInstance().getShowingMailUid();
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailUid", str, "showMailUid", showingMailUid);
        if (StringUtils.isNotEmpty(showingMailUid) && (showingMailUid.equals(str) || MailManager.getInstance().isInTransportedMailList(showingMailUid))) {
            MailData sysMailByID = DBManager.getInstance().getSysMailByID(showingMailUid);
            if (sysMailByID != null && sysMailByID.hasReward()) {
                LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                JniController.getInstance().excuteJNIVoidMethod("postFirstRewardAnimationShowed", new Object[]{Boolean.valueOf(localConfig != null && localConfig.isFirstRewardTipShowed())});
            }
            ChatServiceController.doHostAction("showMailPopup", showingMailUid, "", "", true, true);
            MailManager.getInstance().setShowingMailUid("");
        }
        MailManager.getInstance().addMailInTransportedList(str);
    }

    public static String getNeighborMail(String str, int i) {
        MailData sysMailByID;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailUid", str, "type", Integer.valueOf(i));
        if (!StringUtils.isEmpty(str) && ((i == 1 || i == 2) && (sysMailByID = DBManager.getInstance().getSysMailByID(str)) != null)) {
            if (i == 1) {
                return MailManager.getInstance().transportNeiberMailData(sysMailByID, true, false);
            }
            if (i == 2) {
                return MailManager.getInstance().transportNeiberMailData(sysMailByID, false, true);
            }
        }
        return "";
    }

    public static void postSwitch(String str, String str2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "switchKey", str, "switchValue", str2);
        if (StringUtils.isEmpty(str)) {
            return;
        }
        if (str.equals("chat_k10")) {
            ChatServiceController.switch_chat_k10 = str2;
            return;
        }
        if (str.equals("chat_k11")) {
            ChatServiceController.switch_chat_k11 = str2;
        } else if (str.equals("chat_bubble_k1") && StringUtils.isNotEmpty(str2)) {
            ChatServiceController.isNewYearStyleMsg = str2.equals("1");
        }
    }

    public static void postPlayerLevel(int i, int i2, boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "playerLevel", Integer.valueOf(i), "mainCityLevel", Integer.valueOf(i2), "nameNicked", Boolean.valueOf(z));
        ChatServiceController.currentLevel = i;
        ChatServiceController.currentMainCityLevel = i2;
        ChatServiceController.nameNicked = z;
    }

    public static void mergeConfig() {
        SDKLog.d(TAG, "mergeConfig");
    }

    public static void initXiaoMiSDK(String str, String str2, String str3, String str4, String str5, String str6) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_XM, "appId", str, "appKey", str2, "pid", str3, "pkey", str4, "guid", str5, "b2token", str6);
    }

    public static void recordVideo() {
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.30
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ServiceInterface.showRecordVideoActivity(ChatServiceController.hostActivity, false);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void playVideo(final String str, final String str2) {
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.31
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ServiceInterface.playVideoActivity(ChatServiceController.hostActivity, false, str, str2);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void postMoreMailInfo(boolean z, String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "hasMoreMail", Boolean.valueOf(z), "latestMailUid", str);
        MailManager.hasMoreNewMailToGet = z;
        MailManager.latestMailUidFromGetNew = str;
        if (z) {
            return;
        }
        ConfigManager.setMailPullState(false);
    }

    public static String getLatestSystemMailInfo() {
        return ChannelManager.getInstance().getLatestSystemMailInfo();
    }

    public static void onDownloadMediaFile(int i, String str) {
        Activity activity = ChatServiceController.hostActivity;
    }

    public static void serverSaveVideoSuccess() {
        Activity activity = ChatServiceController.hostActivity;
    }

    public static void setAllianceShareEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        AllianceShareManager.isAllianceShareEnable = z;
    }

    public static void setBattleChatEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "setBattleChatEnable enable", Boolean.valueOf(z));
        ChatServiceController.isBattleChatEnable = z;
    }

    public static void setTranslateWithAgentEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "setTranslateWithAgentEnable enable", Boolean.valueOf(z));
        com.elex.chatservice.model.TranslateManager.translateByAgentEnable = z;
    }

    public static void setUserChatStandaloneEnable(boolean z, boolean z2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "pm_standalone_read", Boolean.valueOf(z), "pm_standalone_write", Boolean.valueOf(z2));
        ConfigManager.pm_standalone_read = z;
        ConfigManager.pm_standalone_write = z2;
    }

    public static void onGetMultiUserInfoActualCalled() {
        UserManager.getInstance().onServerActualCalled();
    }

    public static void closeFireBaseService() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        AllianceShareManager.getInstance().goOffline();
    }

    public static void openFireBaseService() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        AllianceShareManager.getInstance().goOnline();
    }

    public static void clearAllOpendMailRecord() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        MailManager.getInstance().clearMailInTransportList();
    }

    public static void notifyGameEventType(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "type", Integer.valueOf(i));
    }

    public static void notifyWebSocketEventType(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "type", Integer.valueOf(i));
        if (ConfigManager.websocket_network_state != i) {
            ConfigManager.websocket_network_state = i;
            if (ChatServiceController.getCurrentActivity() != null) {
                if ((ChatServiceController.getCurrentActivity() instanceof ChatActivity) || (ChatServiceController.getCurrentActivity() instanceof NearByActivity)) {
                    if (ChatServiceController.getCurrentChannelType() == 0 || ChatServiceController.getCurrentChannelType() == 7 || ChatServiceController.getCurrentChannelType() == 1 || (ChatServiceController.getCurrentChannelType() == 2 && ConfigManager.pm_standalone_read)) {
                        ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.32
                            @Override // java.lang.Runnable
                            public void run() {
                                try {
                                    if (ChatServiceController.getCurrentActivity() != null) {
                                        ChatServiceController.getInstance().refreshNetWorkState();
                                    }
                                } catch (Exception e) {
                                    LogUtil.printException(e);
                                }
                            }
                        });
                    }
                }
            }
        }
    }

    public static int getAllianceShareNoticeNum() {
        return AllianceShareManager.getInstance().getAllianceShareNoticeNum();
    }

    public static void savePngToAlbum(final String str) {
        ChatServiceController.getInstance();
        if (ChatServiceController.hostActivity == null) {
            return;
        }
        ChatServiceController.getInstance();
        ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.33
            @Override // java.lang.Runnable
            public void run() {
                try {
                    Bitmap bitmapDecodeFile = BitmapFactory.decodeFile(str);
                    if (bitmapDecodeFile != null) {
                        ChatServiceController.getInstance();
                        FileVideoUtils.saveImageToAlbum(ChatServiceController.hostActivity, bitmapDecodeFile);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public static int getPhotoRight() {
        return PermissionManager.isExternalStoragePermissionsAvaiable() ? 0 : 4;
    }

    public static void setFirstRewardAnimationShowed() throws Throwable {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
        if (localConfig != null && !localConfig.isFirstRewardTipShowed()) {
            localConfig.setFirstRewardTipShowed(true);
        } else {
            if (localConfig != null) {
                return;
            }
            LocalConfig localConfig2 = new LocalConfig();
            localConfig2.setFirstRewardTipShowed(true);
            ConfigManager.getInstance().setLocalConfig(localConfig2);
        }
        ConfigManager.getInstance().saveLocalConfig();
    }

    public static String getCountryRoomId() {
        return WebSocketManager.getCountryRoomId();
    }

    public static void setNewestAllianceShareTime(long j) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "shareTime", Long.valueOf(j));
        AllianceShareManager.remoteNewestAllianceShareTime = j;
    }

    public static void setAllianceTreasureHideEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        ChatServiceController.isAllianceTreasureHide = z;
    }

    public static void setDriftingBottleEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        MailManager.isDriftingBottleEnable = z;
    }

    public static void setBannerEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        ChannelManager.bannerEnable = z;
    }

    public static void setNewClientTranslateCompanyEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        com.elex.chatservice.model.TranslateManager.client_translate_company_new = z;
    }

    public static void getNewMailExistStatus() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        MailManager.getInstance().runOnExecutorService(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.34
            @Override // java.lang.Runnable
            public void run() throws Throwable {
                try {
                    ChannelManager.getInstance().getNewUserChatChannelId();
                    DBManager.getInstance().getLatestUnReadReportByType(1);
                    DBManager.getInstance().getLatestUnReadReportByType(2);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public static void showNewestMail(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "type", Integer.valueOf(i));
        ChannelManager.getInstance().showNewMailFrom2dx(i);
    }

    public static void setNewLastUpdateTime(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, RtspHeaders.Values.TIME, Integer.valueOf(i));
        ChatServiceController.newLastUpdateTime = i;
        if (UserManager.getInstance().getCurrentUser() != null) {
            UserManager.getInstance().getCurrentUser().lastUpdateTime = i;
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, TimelineFragment.SORT_TYPE_HOT, Integer.valueOf(UserManager.getInstance().getCurrentUser().lastUpdateTime));
            WebSocketManager.getInstance().setUserInfo();
        }
    }

    public static void setBannerData(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "json", str);
        if (StringUtils.isNotEmpty(str)) {
            try {
                ChannelManager.getInstance().setBannerInfoList(JSON.parseArray(str, BannerInfo.class));
            } catch (JSONException e) {
                e.printStackTrace();
            } catch (Exception e2) {
                e2.printStackTrace();
            }
        }
    }

    public static int getDriftingBottleNum() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        return ChannelManager.getInstance().getDriftingBottleNum();
    }

    public static void setAllianceSystemEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        ChatServiceController.allianceSysChannelEnable = z;
    }

    public static void setCountrySystemEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        ChatServiceController.countrySysChannelEnable = z;
    }

    public static void setRandomChatEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
    }

    public static void setNameRestricEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        ChatServiceController.name_check_enable = z;
    }

    public static void shareBattleExport(String str, String str2, String str3, int i) {
        MailData sysMailByUid;
        BattleMailData battleMailData;
        ShareMsgExtra shareExtra;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "mailUid", str, "url", str2, "msg", str3);
        ChatChannel channel = ChannelManager.getInstance().getChannel(4, MailManager.CHANNELID_FIGHT);
        if (channel == null || (sysMailByUid = channel.getSysMailByUid(str)) == null || !(sysMailByUid instanceof BattleMailData) || (battleMailData = (BattleMailData) sysMailByUid) == null || (shareExtra = battleMailData.getShareExtra()) == null) {
            return;
        }
        MediaContent mediaContent = shareExtra.getMediaContent();
        if (mediaContent == null) {
            mediaContent = new MediaContent();
        }
        mediaContent.setType(1);
        mediaContent.setUrl(str2);
        shareExtra.setMediaContent(mediaContent);
        String jSONString = JSON.toJSONString(shareExtra);
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "shareExtraStr", jSONString);
        WebSocketManager.getInstance().sendRoomSysMsg(str3, TimeManager.getInstance().getCurrentTime(), channel, 22, jSONString);
    }

    public static void clearCurrentAccountData() {
        JniController.getInstance().excuteJNIVoidMethod("postUnreadMailNum", new Object[]{0});
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        DBManager.getInstance().clearDatabase(true, true);
        WebSocketManager.isChangeAccountReconnect = true;
        ChatServiceController.sect_tip_notice_message = "";
        EmojiManager.reset();
        EmojSubscribeManager.release();
    }

    @Deprecated
    public static void initDatabase(boolean z, boolean z2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "isAccountChanged", Boolean.valueOf(z), "isNewUser", Boolean.valueOf(z2));
        DBManager.initDatabase(z, z2);
    }

    public static void sendCountryOldChatFromStandalone(int i, int i2, String str, String str2, String str3, String str4) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelType", Integer.valueOf(i), "post", Integer.valueOf(i2), "msg", str, "attachmentId", str2, "dialog", str3, "dialogArr", str4);
        sendChatMsgFromGameToWS(i, i2, str, str2, str3, str4);
    }

    private static void sendChatMsgFromGameToWS(int i, int i2, String str, String str2, String str3, String str4) {
        JSONObject jSONObject;
        try {
            if (StringUtils.isNotEmpty(str2)) {
                jSONObject = new JSONObject(str2);
            } else {
                jSONObject = new JSONObject();
            }
            JSONObject jSONObject2 = jSONObject;
            jSONObject2.put("post", i2);
            if (StringUtils.isNotEmpty(str3)) {
                jSONObject2.put("dialog", str3);
            }
            if (StringUtils.isNotEmpty(str4)) {
                jSONObject2.put("msgarr", new JSONArray(str4));
            }
            if (ChatServiceController.newLastUpdateTime > 0) {
                jSONObject2.put(TimelineFragment.SORT_TYPE_HOT, ((long) ChatServiceController.newLastUpdateTime) * 1000);
            }
            WebSocketManager.getInstance().sendChatMsgFromGame(str, TimeManager.getInstance().getCurrentTime(), i, i2, jSONObject2);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static void sendCountryNewChatFromStandalone(int i, int i2, String str, String str2, String str3, String str4, String str5, String str6) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
    }

    public static void setChatSessionEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.chatSessionEnable = z;
    }

    public static void setDragonTowerMailEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        MailManager.dragonTowerMailEnable = z;
    }

    public static void onCreateChatSession(String str, String str2) {
        try {
            SharePreferenceUtil.isCreatingSession = false;
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_ALL, "session", str, "expire", str2);
            LogUtil.trackChatConnectTimeTime(TimeManager.getInstance().getCurrentTimeMS() - SharePreferenceUtil.startAuthTime, LogUtil.CHAT_CONNECT_GET_SESSION);
            if (str2 == null || str2.equals("")) {
                SharePreferenceUtil.setChatSession(str, 0);
            } else {
                SharePreferenceUtil.setChatSession(str, Integer.parseInt(str2));
            }
            LoginShareDataUtil.saveLoginData();
            try {
                HashMap map = new HashMap();
                map.put(RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getInstance().getCurrentTimeMS()));
                map.put("action", "CreateChatSession");
                ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_SOCKET_CONNECT_BEGIN_INVOKER, map);
            } catch (Exception unused) {
            }
            WebSocketManager.getInstance().connect();
        } catch (Exception unused2) {
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_ALL, "session", str, "expire", str2);
        }
    }

    public static void postChatSendError(int i, String str, String str2, String str3, long j, String str4) {
        postChatSendError(i, str, str2, str3, j, str4, TimeManager.getInstance().getCurrentTime(), null);
    }

    /* JADX WARN: Removed duplicated region for block: B:31:0x00de  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static void postChatSendError(int r16, java.lang.String r17, java.lang.String r18, java.lang.String r19, long r20, java.lang.String r22, int r23, org.json.JSONObject r24) {
        /*
            Method dump skipped, instruction units count: 228
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.ServiceInterface.postChatSendError(int, java.lang.String, java.lang.String, java.lang.String, long, java.lang.String, int, org.json.JSONObject):void");
    }

    public static void getChannelListData() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        try {
            ArrayList<ChannelListItem> allMailChannel = ChannelManager.getInstance().getAllMailChannel();
            if (allMailChannel == null) {
                return;
            }
            ArrayList arrayList = new ArrayList();
            Iterator<ChannelListItem> it = allMailChannel.iterator();
            while (it.hasNext()) {
                ChatChannel chatChannel = (ChatChannel) it.next();
                if (chatChannel != null) {
                    ChannelMainListInfo channelMainListInfo = new ChannelMainListInfo();
                    channelMainListInfo.setItemInfo(chatChannel);
                    if (channelMainListInfo.getChannelItemType() >= 0) {
                        arrayList.add(channelMainListInfo);
                    }
                }
            }
            String jSONString = JSON.toJSONString(arrayList);
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "ret", jSONString);
            JniController.getInstance().excuteJNIVoidMethod("postMailRootDataJson", new Object[]{jSONString});
        } catch (JSONException e) {
            e.printStackTrace();
        } catch (Exception e2) {
            e2.printStackTrace();
        }
    }

    private static String getChannelIdByChannelItemType(int i) {
        if (i < 0) {
            return "";
        }
        switch (i) {
        }
        return "";
    }

    public static void loadMoreSystemMail(int i, long j) {
        String channelIdByChannelItemType = getChannelIdByChannelItemType(i);
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelItemType", Integer.valueOf(i), "lastMailCreateTime", Long.valueOf(j), "channelId", channelIdByChannelItemType, "lastMailCreateTime", Long.valueOf(j));
        if (StringUtils.isEmpty(channelIdByChannelItemType)) {
            JniController.getInstance().excuteJNIVoidMethod("postSysMailLoadComplete", new Object[]{0});
            return;
        }
        ChatChannel channel = ChannelManager.getInstance().getChannel(4, channelIdByChannelItemType);
        if (channel != null) {
            ChannelManager.getInstance().loadMoreSysMailFromDBForGame(channel, j);
        } else {
            JniController.getInstance().excuteJNIVoidMethod("postSysMailLoadComplete", new Object[]{0});
        }
    }

    public static void loadMoreRecycleBinSystemMail() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        ChatChannel channel = ChannelManager.getInstance().getChannel(4, MailManager.CHANNELID_RECYCLE_BIN);
        if (channel != null) {
            ChannelManager.getInstance().loadMoreRecycleBinMailFromDBForGame(channel);
        } else {
            JniController.getInstance().excuteJNIVoidMethod("postSysMailLoadComplete", new Object[]{0});
        }
    }

    public static void setGameMailListEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        MailManager.cocosMailListEnable = z;
    }

    public static void setNearByEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        MailManager.nearbyEnable = z;
    }

    public static void setExpressionEnable(boolean z, boolean z2) {
        ChatServiceController.expressionPanelEnable = z;
        ChatServiceController.expressionSubEnable = z2;
    }

    public static void setDragonObserverEnable(boolean z, boolean z2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "chatEnable", Boolean.valueOf(z), "danmuEnable", Boolean.valueOf(z2));
        ChatServiceController.dragonObserverEnable = z;
        ChatServiceController.dragonObserverDanmuEnable = z2;
    }

    public static void setNearByLikeEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        MailManager.nearbyLikeEnable = z;
    }

    public static void setNearbyLikeCountLimit(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "count", Integer.valueOf(i));
        NearByManager.todayLikeNumLimit = i;
    }

    public static void setTranslateDevelopEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        ChatServiceController.translateDevelopEnable = z;
    }

    public static void setAllianceShareFirebaseKeepSynEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.allianceShareFirebaseKeepSynEnable = z;
    }

    public static void setMailSwitchEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.mailStatusEnable = z;
    }

    public static void setOPTLogSwitchEnable(boolean z, boolean z2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable1", Boolean.valueOf(z), "enable2", Boolean.valueOf(z2));
        SwitchUtils.optcLogEnable = z;
        SwitchUtils.fbTrackEnable = z2;
    }

    public static void setOPTLogSwitchHttpsEnable(boolean z, String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "httpsEnable", Boolean.valueOf(z), "httpsDomain", str);
        OPTCLogInstance.useHttps = z;
        if (TextUtils.isEmpty(str)) {
            return;
        }
        OPTCLogInstance.URL_BASE_HTTPS = str;
    }

    public static void setTranslateBtnDisable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.translateBtnDisable = z;
    }

    public static void setBlogEnable(boolean z, boolean z2, boolean z3, boolean z4) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable1", Boolean.valueOf(z), "enable2", Boolean.valueOf(z2), "enable3", Boolean.valueOf(z3), "enable4", Boolean.valueOf(z4));
        SwitchUtils.blogEnable = z;
        SwitchUtils.forumNeedReview = z2;
        SwitchUtils.forumLog = z3;
        SwitchUtils.forumRegulation = z4;
    }

    public static void setCropBugFixDisable(boolean z, boolean z2, boolean z3, boolean z4) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable1", Boolean.valueOf(z), "enable2", Boolean.valueOf(z2), "enable3", Boolean.valueOf(z3), "enable4", Boolean.valueOf(z4));
        SwitchUtils.cropBugFixDisable = z;
        SwitchUtils.userInitDisable = z2;
        SwitchUtils.lordFrameShow = z3;
        SwitchUtils.goldFountain = z4;
    }

    public static void setEatChickenEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        ChatServiceController.isEatChickenBattleEnable = z;
    }

    public static void setVKShareDisable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.vkShareDisEnable = z;
    }

    public static void setReportDisable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.reportDisable = z;
    }

    public static void setMessageLimitDisable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.messageLimitDisable = z;
    }

    public static void setChatWhiteEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.chatWhiteEnable = z;
    }

    public static void setCustomSocketEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.customWebsocketEnable = z;
    }

    public static void setWebsocketDeleteEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.websocketDeleteEnable = z;
    }

    public static void setModBlockAllEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.modBlockAllEnable = z;
    }

    public static void setAtBugFixDisable(boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        SwitchUtils.atBugFixDisable = z;
    }

    public static void readAllMainMsgChannel(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelId", str);
        ChannelManager.getInstance().readAllMainMsgChannel(ChannelManager.getInstance().getChannel(2, str));
    }

    public static void trackAction(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "action", str);
        LogUtil.trackAction(str);
    }

    public static String getOperateUidsByChannelItemType(int i, int i2) {
        ChatChannel channel;
        ArrayList<MailData> sysMailFromDB;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelListItemType", Integer.valueOf(i), "operateType", Integer.valueOf(i2));
        String channelIdByChannelItemType = getChannelIdByChannelItemType(i);
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelId", channelIdByChannelItemType);
        String strAppendStr = "";
        if (!StringUtils.isNotEmpty(channelIdByChannelItemType) || (channel = ChannelManager.getInstance().getChannel(4, channelIdByChannelItemType)) == null) {
            return "";
        }
        if (i2 == 1) {
            List<String> unreadMailUids = channel.getUnreadMailUids();
            return (unreadMailUids == null || unreadMailUids.size() <= 0) ? "" : ChannelListFragment.getUidsByArray(unreadMailUids);
        }
        if (i2 == 2) {
            List<String> rewardMailUids = channel.getRewardMailUids();
            return (rewardMailUids == null || rewardMailUids.size() <= 0) ? "" : ChannelListFragment.getUidsByArray(rewardMailUids);
        }
        if (i2 != 3 || (sysMailFromDB = DBManager.getInstance().getSysMailFromDB(channel.channelID, -1)) == null) {
            return "";
        }
        for (int i3 = 0; i3 < sysMailFromDB.size(); i3++) {
            MailData mailData = sysMailFromDB.get(i3);
            if (mailData != null && mailData.canDelete()) {
                strAppendStr = ChannelManager.appendStr(strAppendStr, mailData.getUid());
            }
        }
        return strAppendStr;
    }

    public static void postUserDicArrayFromGame(List<HashMap<String, Object>> list) {
        UserManager.getInstance().parseUserInfoArray(list);
    }

    public static void postMailDicArrayFromGame(final List<HashMap<String, Object>> list, final boolean z) {
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_MSG, new Object[0]);
        MailManager.getInstance().runOnExecutorService(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.35
            @Override // java.lang.Runnable
            public void run() throws Throwable {
                Set<String> setKeySet;
                try {
                    List list2 = list;
                    if (list2 != null) {
                        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_MSG, "size", Integer.valueOf(list2.size()));
                        ArrayList arrayList = new ArrayList();
                        for (int i = 0; i < list.size(); i++) {
                            HashMap map = (HashMap) list.get(i);
                            if (map != null && (setKeySet = map.keySet()) != null) {
                                LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_MSG, "keySet size", Integer.valueOf(setKeySet.size()));
                                MailData mailData = new MailData();
                                for (String str : setKeySet) {
                                    if (StringUtils.isNotEmpty(str)) {
                                        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_MSG, "key", str, "value", map.get(str));
                                        if (str.equals("uid")) {
                                            mailData.setUid(map.get(str).toString());
                                        } else if (str.equals("type")) {
                                            mailData.setType(Integer.parseInt(map.get(str).toString()));
                                            Log.e("receivepush_type", "" + map.get(str).toString());
                                        } else if (str.equals("title")) {
                                            mailData.setTitle(map.get(str).toString());
                                            Log.e("receivepush_title", "" + map.get(str).toString());
                                        } else if (str.equals("contents")) {
                                            mailData.setContents(map.get(str).toString());
                                        } else if (str.equals("status")) {
                                            mailData.setStatus(Integer.parseInt(map.get(str).toString()));
                                        } else if (str.equals("save")) {
                                            mailData.setSave(Integer.parseInt(map.get(str).toString()));
                                        } else if (str.equals("itemIdFlag")) {
                                            mailData.setItemIdFlag(Integer.parseInt(map.get(str).toString()));
                                        } else if (str.equals("rewardStatus")) {
                                            mailData.setRewardStatus(Integer.parseInt(map.get(str).toString()));
                                        } else if (str.equals(TimelineFragment.SORT_TYPE_LATEST)) {
                                            mailData.setCreateTime(Long.parseLong(map.get(str).toString()));
                                        } else if (str.equals("rewardId")) {
                                            mailData.setRewardId(map.get(str).toString());
                                        } else if (str.equals("fromUser")) {
                                            mailData.setFromUser(map.get(str).toString());
                                        } else if (str.equals("fromName")) {
                                            mailData.setFromName(map.get(str).toString());
                                        } else if (str.equals("reply")) {
                                            mailData.setReply(Integer.parseInt(map.get(str).toString()));
                                        }
                                    }
                                }
                                if (StringUtils.isNotEmpty(mailData.getUid())) {
                                    arrayList.add(mailData);
                                }
                            }
                        }
                        if (z) {
                            MailManager.getInstance().saveNewMailDataFromServer(arrayList);
                        } else {
                            MailManager.getInstance().receiveNewMailDataFromServer(arrayList);
                        }
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public static void showChatDanmu(Activity activity) {
        if (!danmuServiceConnected) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
            activity.bindService(new Intent(activity, (Class<?>) DanmuService.class), danmuConnection, 1);
        } else {
            DanmuManager.getInstance().showDanmu();
        }
    }

    public static void showDanmu() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.37
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ServiceInterface.showChatDanmu(ChatServiceController.hostActivity);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void showDanmuInput() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.38
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        DanmuManager.getInstance().showDanmuInput();
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void hideDanmu() {
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.39
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        DanmuManager.getInstance().hideDanmu();
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void showChatActivity(String str, String str2) {
        UserManager.getInstance().getCurrentMail().opponentUid = str;
        UserManager.getInstance().getCurrentMail().opponentName = str2;
        ChatServiceController.contactMode = 0;
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.40
                @Override // java.lang.Runnable
                public void run() {
                    ServiceInterface.showChatActivity(ChatServiceController.hostActivity, 2, false);
                }
            });
        }
    }

    public static void showChatActivity(final Activity activity, String str, String str2) {
        UserManager.getInstance().getCurrentMail().opponentUid = str;
        UserManager.getInstance().getCurrentMail().opponentName = str2;
        ChatServiceController.contactMode = 0;
        if (activity == null || activity.isFinishing()) {
            return;
        }
        activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.ServiceInterface.41
            @Override // java.lang.Runnable
            public void run() {
                ServiceInterface.showChatActivity(activity, 2, false);
            }
        });
    }

    public static void joinSaCamp(String str) {
        ChatServiceController.saCampId = str;
        WebSocketManager.getInstance().getNewMsgs();
    }

    public static void joinSectForce(String str, long j) {
        if (j == 0) {
            SDKLog.d(TAG, "Sorry,sect force join time must not be empty");
        }
        if (TextUtils.isEmpty(str)) {
            SDKLog.d(TAG, "sect force id empty");
        }
        if (SwitchManager.isDisable(Constant.CHAT_SECT_FORCES_TOGGLE)) {
            SDKLog.d(TAG, "sect force is not enabled");
            return;
        }
        if (UserManager.getInstance().getCurrentUser() != null && str.equals(UserManager.getInstance().getCurrentUser().sectForceId) && j == UserManager.getInstance().getCurrentUser().last_sect_force_change_time_stamp) {
            SDKLog.d(TAG, "重复加入势力聊天室，请不要重复操作");
            return;
        }
        if ((UserManager.getInstance().getCurrentUser() != null && !TextUtils.isEmpty(UserManager.getInstance().getCurrentUser().sectForceId) && !UserManager.getInstance().getCurrentUser().sectForceId.equals(str)) || TextUtils.isEmpty(str)) {
            WebSocketManager.getInstance().leaveCurrentSectForceRoom();
        }
        if (UserManager.getInstance().getCurrentUser() != null) {
            UserManager.getInstance().getCurrentUser().sectForceId = str;
            UserManager.getInstance().getCurrentUser().last_sect_force_change_time_stamp = j;
        }
        if (WebSocketManager.getInstance().isConnected()) {
            WebSocketManager.getInstance().joinSectForceRoom();
            SDKLog.d(TAG, "LiveDataBus joinSectForce send Message" + str);
            if (ChatUIManager.getInstance().hasInitChatUI()) {
                LiveDataBus.get().with("sectForceRoomChanged").postValue(str);
            }
        }
    }

    public static void setBattleInfo(int i, int i2, int i3, String str) {
        MsgItem msgItem;
        MsgItem msgItem2;
        ChatServiceController.isBattleChatRoomJoined = false;
        if (i == 1) {
            ChatServiceController.battleType = i2;
            ChatServiceController.battleId = str;
            ChatServiceController.battleCampId = i3;
            if (ChatServiceController.isBattleChatEnable() && WebSocketManager.getInstance().isConnected()) {
                joinBattleChat();
                joinBattleCampChat();
                ChatServiceController.isBattleChatRoomJoined = true;
                if (ChatServiceController.getInstance().battleAlreadyJoined.containsKey(WebSocketManager.getBattleChannelId()) && (msgItem2 = ChatServiceController.getInstance().battleAlreadyJoined.get(WebSocketManager.getBattleChannelId())) != null) {
                    ChatServiceController.getInstance().postLatestChatMessage(msgItem2);
                }
                if (!ChatServiceController.getInstance().battleAlreadyJoined.containsKey(WebSocketManager.getBattleCampChannelId()) || (msgItem = ChatServiceController.getInstance().battleAlreadyJoined.get(WebSocketManager.getBattleCampChannelId())) == null) {
                    return;
                }
                ChatServiceController.getInstance().postLatestChatMessage(msgItem);
                return;
            }
            return;
        }
        ChatServiceController.battleType = -1;
        ChatServiceController.battleId = "";
        ChatServiceController.battleCampId = -1;
    }

    public static void joinBattleChat() {
        String battleRoomId = WebSocketManager.getBattleRoomId();
        if (TextUtils.isEmpty(battleRoomId)) {
            SDKLog.d(TAG, "joinBattleChat called,but getBattleRoomId is empty");
            return;
        }
        if (WebSocketManager.getInstance().isConnected()) {
            WebSocketManager.getInstance().joinBattleChatRoom();
            SDKLog.d(TAG, "LiveDataBus joinBattleChat send Message" + battleRoomId);
            if (ChatUIManager.getInstance().hasInitChatUI()) {
                LiveDataBus.get().with("battleRoomChanged").postValue(battleRoomId);
            }
        }
    }

    public static void joinBattleCampChat() {
        String battleCampRoomId = WebSocketManager.getBattleCampRoomId();
        if (TextUtils.isEmpty(battleCampRoomId)) {
            SDKLog.d(TAG, "joinBattleCampChat called,but getBattleCampRoomId is empty");
            return;
        }
        if (WebSocketManager.getInstance().isConnected()) {
            WebSocketManager.getInstance().joinBattleCampRoom();
            SDKLog.d(TAG, "LiveDataBus joinBattleChat send Message" + battleCampRoomId);
            if (ChatUIManager.getInstance().hasInitChatUI()) {
                LiveDataBus.get().with("battleCampRoomChanged").postValue(battleCampRoomId);
            }
        }
    }

    public static void joinOBChannel(String str) {
        WebSocketManager.getInstance().joinOBChannel(str);
    }

    public static void leaveOBChannel(String str) {
        WebSocketManager.getInstance().leaveOBChannel(str);
    }

    public static void pendIngShowFloatNotice(int i, String str) {
        ChatServiceController.sect_tip_notice_message = str;
        Log.e(TAG, "LiveDataBus pendIngShowFloatNotice send Message" + str);
        LiveDataBus.get().with("onSectNotice").postValue(str);
    }

    public static void exitSaCamp() {
        ChatServiceController.saCampId = "";
    }
}
