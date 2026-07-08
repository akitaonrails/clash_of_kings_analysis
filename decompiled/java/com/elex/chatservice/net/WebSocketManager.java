package com.elex.chatservice.net;

import android.os.Build;
import android.text.TextUtils;
import android.util.Log;
import androidx.work.WorkRequest;
import com.elex.chatservice.chat.knight.KnightTeamHelper;
import com.elex.chatservice.chat.knight.model.KnightRooms;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.RallyMessageHelper;
import com.elex.chatservice.chatui.listener.GroupWrapper;
import com.elex.chatservice.chatui.listener.MessageWrapper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.ChatServiceManager;
import com.elex.chatservice.chatui.mamager.ChatUserManager;
import com.elex.chatservice.chatui.webview.WebViewActivity;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.CrossServiceChatManager;
import com.elex.chatservice.controller.LogController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LocalConfig;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.RoomGroupCmd;
import com.elex.chatservice.model.RoomInfoCommand;
import com.elex.chatservice.model.RoomInfoPush;
import com.elex.chatservice.model.RoomPushData;
import com.elex.chatservice.model.RoomResponseAll;
import com.elex.chatservice.model.RoomResponseCommand;
import com.elex.chatservice.model.TeamInfo;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.ChatTable;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.chatservice.util.AQUtility;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.chatservice.util.HeadPicUtil;
import com.elex.chatservice.util.HttpRequestUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.MathUtil;
import com.elex.chatservice.util.MessageUtils;
import com.elex.chatservice.util.NetworkUtil;
import com.elex.chatservice.util.RoomUtils;
import com.elex.chatservice.util.SharePreferenceUtil;
import com.elex.chatservice.view.ChatActivity;
import com.elex.chatservice.view.ChatFragmentNew;
import com.elex.chatservice.view.emoj.EmojGroupEntity;
import com.elex.optc.log.Utils;
import com.elex.timeline.view.fragment.TimelineFragment;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.facebook.internal.NativeProtocol;
import com.facebook.internal.security.CertificateUtil;
import com.google.android.gcm.GCMConstants;
import com.google.gson.Gson;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import com.vk.api.sdk.exceptions.VKApiCodes;
import java.lang.ref.WeakReference;
import java.net.URISyntaxException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Timer;
import java.util.TimerTask;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import org.WsClient;
import org.apache.commons.lang3.BooleanUtils;
import org.apache.commons.lang3.StringUtils;
import org.java_websocket.enums.ReadyState;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class WebSocketManager {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private static final String ANOTHER_LOGIN_COMMAND = "another.login";
    private static final String APP_ID = "100001";
    public static final String CHAT_ROOM_MSG_DELETE = "chat.setRoomLastTimePoint";
    private static final String CHAT_USER_DEL = "chat.userDel";
    private static final String CHAT_USER_MARK_READ = "chat.userMarkRead";
    public static final String CHAT_USER_MSG_DELETE = "chat.setUserLastTimePoint";
    private static final String CLEAR_LOCATION = "user.delPosition";
    public static final int DEFAULT_TEST_RESULT_VALID_TIME = 432000000;
    private static final String GET_HISTORY_MSGS_BY_TIME_COMMAND = "history.roomv2";
    private static final String GET_NEARBY_USER = "user.getNearBy";
    private static final String GET_NEW_MSGS_BY_TIME_COMMAND = "history.roomsv2";
    private static final String GET_NEW_USERCHAT_BY_TIME_COMMAND = "history.users";
    private static final String GET_RANDOM_CHATROOM_GLOBAL = "room.getGlobalRoom";
    private static final String GET_RANDOM_CHATROOM_LOCAL = "room.getLocalRoom";
    public static final String GROUP_ALLIANCE = "alliance";
    public static final String GROUP_BATTLE_CHAT = "battle";
    public static final String GROUP_BATTLE_CHAT_CAMP = "battleCamp";
    public static final String GROUP_CAMP = "camp";
    public static final String GROUP_COUNTRY = "country";
    public static final String GROUP_DRAGON_DANMU = "danmu";
    public static final String GROUP_DRAGON_OBSERVER = "observer";
    public static final String GROUP_GAME_TEAM = "gameTeam";
    public static final String GROUP_LIVE = "live";
    public static final String GROUP_ORIGINAL = "original";
    public static final String GROUP_RANDOM_GLOBAL = "global";
    public static final String GROUP_RANDOM_LOCAL = "local";
    public static final String GROUP_SECT_FORCE = "force";
    private static final String INIT_USER_COMMAND = "user.init";
    private static final String JOIN_ROOM_MULTI_COMMAND = "room.joinMulti";
    private static final String LEAVE_ROOM_COMMAND = "room.leave";
    private static final String LOGIN_FAILED_COMMAND = "login.failed";
    private static final String LOGIN_SUCCESS_COMMAND = "login.success";
    private static final String NEARBY_LIKE = "like.add";
    private static final String NEARBY_LIKE_CANCEL = "like.del";
    private static final String PUSH_EXEPRESSION_BUY = "push.player.expression";
    public static final String PUSH_LIVE_DATA_COMMAND = "push.live.room";
    private static final String PUSH_RANDOM_CHATROOM_DESTORY = "push.room.change";
    private static final String PUSH_ROOM_MID_SYS_MSG = "push.room.midSystemMsg";
    private static final String RECIEVE_ROOM_MSG_COMMAND = "push.chat.room";
    private static final String RECIEVE_USER_MSG_COMMAND = "push.chat.user";
    private static final int RECONNECT_INTERVAL = 5;
    private static final int RECONNECT_MAX_RETRY = 99;
    public static final String SEND_ROOM_MSG_COMMAND = "chat.room";
    public static final String SEND_USER_MSG_COMMAND = "chat.user";
    private static final String SET_DEVICE_COMMAND = "user.setDevice";
    private static final String SET_USER_INFO_COMMAND = "user.setInfo";
    public static final String TAG = "WebSocketManager";
    private static final String UPLOAD_LOCATION = "user.setPosition";
    public static final int USER_CHAT_MODE_ALLIANCE_EMAIL = 20;
    public static final int USER_CHAT_MODE_DRIFTING_BOTTLE = 3;
    public static final int USER_CHAT_MODE_MOD = 2;
    public static final int USER_CHAT_MODE_NEARBY = 4;
    public static final int USER_CHAT_MODE_NORMAL = 1;
    private static final int USER_CHAT_MSG_TYPE_AUDIO = 1;
    private static final int USER_CHAT_MSG_TYPE_TEXT = 0;
    private static final String VN_AUDIT_APP_ID = "200001";

    @Deprecated
    public static final String WS_ALL_SERVER_LIST_URL = "https://cok-chat-cdn-service.elex-tech.net/server/all";

    @Deprecated
    public static final String WS_SERVER_LIST_URL = "https://cok-chat-cdn-service.elex-tech.net/server/links";
    private static WebSocketManager instance;
    private WsClient client;
    private volatile boolean connecting;
    StandaloneServerInfo currentServer;
    private ScheduledExecutorService getServerListService;
    private String mDotCommand;
    private String mDotRoomId;
    private int mDotSendTime;
    private long mDotStartTime;
    private volatile boolean mUseConfiUrl;
    private ScheduledExecutorService reconnectService;
    private JSONObject roomsParams;
    private long startConnectTime;
    private IWebSocketStatusListener statusListener;
    private Timer testServerTimer;
    private static final StandaloneServerInfo DEFAULT_SERVER = new StandaloneServerInfo("wss", "gcdn.servers.cok.chat", "443");
    private static final StandaloneServerInfo DEFAULT_SERVER_ALI = new StandaloneServerInfo("wss", "cok.middle.elexapp.com", "443");

    @Deprecated
    public static String randomGroup = "";

    @Deprecated
    public static String randomRoomId = "";
    public static String globalRandomGroup = "";
    public static String globalRandomRoomId = "";
    public static String localRandomGroup = "";
    public static String localRandomRoomId = "";
    private static boolean isInDragonObserverChatRoom = false;
    private static boolean isInDragonObserverDanmuRoom = false;
    private static int joinDragonObserverRoomStatus = 0;
    public static boolean isChangeAccountReconnect = false;
    public static long latestDisconnectTime = 0;
    private static int connectionCount = 0;
    public static int draftVersion = -1;
    private CopyOnWriteArrayList<StandaloneServerInfo> serversInfos = new CopyOnWriteArrayList<>();
    public boolean enableNetworkOptimization = false;
    public long networkOptimizationTimeout = 432000000;
    public long networkOptimizationTestDelay = 0;
    public boolean connectAsSupervisor = false;
    private boolean isJoinRoom = false;
    private boolean randomChatRoomDestoryed = false;
    private Timer joinRoomTimer = null;
    private TimerTask joinRoomTimerTask = null;
    private long joinStartTime = 0;
    private boolean isReconnectProcessing = false;
    private boolean forceDisconnect = false;
    private boolean forceReconnect = false;
    private int reconnectRetryAvailableCount = 99;
    private int reconnectCountDown = 0;
    private int reconnectAdditionalInterval = -5;
    private boolean needInit = true;
    private String rooms = "";
    private boolean testConfigLoaded = false;
    private boolean serverListLoaded = false;
    private boolean isTestingServers = false;
    private final List<WeakReference<IChatListener>> mChatListenerRefs = new ArrayList();

    private int getContactModeByUserChatType(int i) {
        if (i == 1) {
            return 0;
        }
        if (i == 2) {
            return 1;
        }
        if (i == 3) {
            return 2;
        }
        return i == 4 ? 3 : -1;
    }

    private int getUserChatPostByMsgType(int i) {
        if (i == 15) {
            return 1;
        }
        return i == 303 ? 303 : 0;
    }

    private int getUserChatTypeByContactMode(int i) {
        if (i == 0) {
            return 1;
        }
        if (i == 1) {
            return 2;
        }
        if (i == 2) {
            return 3;
        }
        return i == 3 ? 4 : 0;
    }

    public void handleDisconnect() {
    }

    private void startJoinRoomTimer() {
        if (this.joinRoomTimer == null) {
            this.joinRoomTimer = new Timer(ThreadFactoryUtils.timerName("WebSocketManager-JoinRoom"));
        }
        this.joinStartTime = System.currentTimeMillis();
        TimerTask timerTask = new TimerTask() { // from class: com.elex.chatservice.net.WebSocketManager.1
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                long jCurrentTimeMillis = System.currentTimeMillis();
                if (WebSocketManager.joinDragonObserverRoomStatus != 1 || jCurrentTimeMillis - WebSocketManager.this.joinStartTime <= WorkRequest.DEFAULT_BACKOFF_DELAY_MILLIS) {
                    return;
                }
                int unused = WebSocketManager.joinDragonObserverRoomStatus = 2;
                if (ChatServiceController.getChatFragment() != null) {
                    ChatServiceController.getChatFragment().refreshDragonObserverJoinStatus();
                }
                WebSocketManager.this.stopJoinRoomTimer();
            }
        };
        this.joinRoomTimerTask = timerTask;
        Timer timer = this.joinRoomTimer;
        if (timer != null) {
            timer.scheduleAtFixedRate(timerTask, 0L, 1000L);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void stopJoinRoomTimer() {
        Timer timer = this.joinRoomTimer;
        if (timer != null) {
            timer.cancel();
            this.joinRoomTimer.purge();
            this.joinRoomTimer = null;
        }
        TimerTask timerTask = this.joinRoomTimerTask;
        if (timerTask != null) {
            timerTask.cancel();
        }
    }

    public boolean isJoiningRandomRoom() {
        return this.isJoinRoom;
    }

    public boolean isRandomChatRoomDestoryed() {
        return this.randomChatRoomDestoryed;
    }

    public void setRandomChatRoomDestoryed(boolean z) {
        this.randomChatRoomDestoryed = z;
    }

    public static WebSocketManager getInstance() {
        if (instance == null) {
            instance = new WebSocketManager();
        }
        return instance;
    }

    protected WebSocketManager() {
    }

    public void setStatusListener(IWebSocketStatusListener iWebSocketStatusListener) {
        this.statusListener = iWebSocketStatusListener;
    }

    public IWebSocketStatusListener getStatusListener() {
        return this.statusListener;
    }

    public void connect() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "isWebSocketEnabled()", Boolean.valueOf(isWebSocketEnabled()));
        if (isWebSocketEnabled() && ChatServiceManager.hasInitChatService()) {
            ScheduledExecutorService scheduledExecutorService = this.getServerListService;
            if ((scheduledExecutorService == null || scheduledExecutorService.isShutdown()) && !ChatServiceController.isValidateChat) {
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "connectAsSupervisor", Boolean.valueOf(this.connectAsSupervisor));
                if (!this.connectAsSupervisor) {
                    loadInitMsgs();
                }
                if (SharePreferenceUtil.checkSession()) {
                    WsClient wsClient = this.client;
                    if (wsClient != null && wsClient.isOpen) {
                        getNewMsgs();
                        return;
                    }
                    if (this.statusListener == null) {
                        this.statusListener = WebSocketStatusHandler.getInstance();
                    }
                    connect2ws();
                    if (SwitchManager.isEnable(Constant.CHAT_OPT_GET_WS_SERVER_LIST)) {
                        startGetServerList();
                    }
                    startReconnectChecker();
                }
            }
        }
    }

    private void loadInitMsgs() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, new Object[0]);
        ArrayList arrayList = new ArrayList();
        arrayList.add(ChannelManager.getInstance().getCountryChannel());
        arrayList.add(ChannelManager.getInstance().getAllianceChannel());
        arrayList.add(ChannelManager.getInstance().getAllianceSysChannel());
        arrayList.add(ChannelManager.getInstance().getBattleFieldChannel());
        for (int i = 0; i < arrayList.size(); i++) {
            ChatChannel chatChannel = (ChatChannel) arrayList.get(i);
            if (chatChannel != null && !chatChannel.hasInitLoaded()) {
                chatChannel.loadMoreMsg();
            }
        }
    }

    @Deprecated
    private void startGetServerList() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, new Object[0]);
        ScheduledExecutorService scheduledExecutorService = this.getServerListService;
        if (scheduledExecutorService == null || scheduledExecutorService.isShutdown()) {
            this.serversInfos = new CopyOnWriteArrayList<>();
            this.getServerListService = Executors.newSingleThreadScheduledExecutor(ThreadFactoryUtils.threadFactory("WebSocketManager-GetServerList"));
            this.getServerListService.scheduleWithFixedDelay(new TimerTask() { // from class: com.elex.chatservice.net.WebSocketManager.2
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() throws Throwable {
                    try {
                        WebSocketManager.this.getServerList();
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            }, 100L, 5000L, TimeUnit.MILLISECONDS);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    @Deprecated
    public void getServerList() throws Throwable {
        URLManager uRLManager;
        String str;
        String str2;
        String string = Integer.toString(TimeManager.getInstance().getCurrentTime());
        String strStringMD5 = HeadPicUtil.MD5.stringMD5(getAppId() + UserManager.getInstance().getCurrentUserId() + HeadPicUtil.MD5.stringMD5(HeadPicUtil.MD5.stringMD5(string.substring(0, 3)) + HeadPicUtil.MD5.stringMD5(string.substring(string.length() - 3))));
        if (this.connectAsSupervisor) {
            uRLManager = URLManager.getInstance();
            str = URLManager.SERVER_ALL_URL_PATH;
            str2 = WS_ALL_SERVER_LIST_URL;
        } else {
            uRLManager = URLManager.getInstance();
            str = URLManager.SERVER_LINKS_URL_PATH;
            str2 = WS_SERVER_LIST_URL;
        }
        String funcURL = uRLManager.getFuncURL(str, str2);
        String str3 = "t=" + string + "&s=" + strStringMD5 + "&a=" + getAppId() + "&u=" + UserManager.getInstance().getCurrentUserId() + "&ct=" + TimeManager.getInstance().getCurrentTimeMS() + "&sid=" + UserManager.getInstance().getCurrentUser().serverId;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "getServerUrl", funcURL + "?" + str3);
        this.statusListener.onConsoleOutput("getServerList: " + funcURL + "?" + str3);
        String strSendGet = HttpRequestUtil.sendGet(funcURL, str3);
        if (!StringUtils.isEmpty(strSendGet)) {
            LogUtil.trackChatConnectTimeTime(TimeManager.getInstance().getCurrentTimeMS() - r4, LogUtil.CHAT_CONNECT_SERVER_LIST);
            onGetServerList(strSendGet);
        } else {
            LogUtil.trackChatConnectTimeTime(-1.0d, LogUtil.CHAT_CONNECT_SERVER_LIST);
        }
        if (this.serversInfos.size() == 0) {
            SDKLog.d(TAG, "serversInfos size is 0");
            return;
        }
        this.serverListLoaded = true;
        if (this.connectAsSupervisor) {
            testServerAsSupervisor();
        } else if (canTestServer()) {
            try {
                testServers();
            } catch (Throwable th) {
                th.printStackTrace();
            }
        }
        this.getServerListService.shutdown();
    }

    private void connect2ws() {
        int i = connectionCount + 1;
        connectionCount = i;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "connectionCount", Integer.valueOf(i));
        if (this.connecting) {
            return;
        }
        this.connecting = true;
        WsClient wsClient = this.client;
        if (wsClient != null && wsClient.isClosed()) {
            this.isReconnectProcessing = true;
        }
        if (this.client != null) {
            try {
                this.forceDisconnect = true;
                if (SwitchManager.isEnable(Constant.ECG_CHAT_CLOSE_WEBSOCKET_OPT_DISABLE)) {
                    this.client.closeBlocking();
                } else {
                    this.client.close();
                    this.client.closeConnection(1000, "Developer close manually");
                }
            } catch (InterruptedException e) {
                LogUtil.printException(e);
            }
            this.client = null;
        }
        createClient();
        if (this.client != null) {
            this.forceDisconnect = false;
            this.statusListener.onConsoleOutput("Connecting");
            this.statusListener.onStatus(LanguageManager.getLangByKey(LanguageKeys.WEB_SOCKET_CONNECTING));
            ServiceInterface.notifyWebSocketEventType(7);
            this.client.connect();
            this.connecting = false;
        }
        HashMap map = new HashMap();
        map.put("connectionCount", connectionCount + "");
        if (ChatServiceController.hostActivity != null) {
            map.put("net", Utils.getAPNType(ChatServiceController.hostActivity.getApplicationContext()) + "");
        }
        LogController.getInstance().event("WSconnect2ws", map);
    }

    /* JADX INFO: Access modifiers changed from: private */
    @Deprecated
    public ArrayList<StandaloneServerInfo> getServersInfosCopy() {
        return new ArrayList<>(this.serversInfos);
    }

    public String getCurrentServerInfo() {
        StandaloneServerInfo standaloneServerInfo = this.currentServer;
        return standaloneServerInfo == null ? "" : standaloneServerInfo.toString();
    }

    private void createClient() {
        try {
            this.currentServer = null;
            StandaloneServerInfo standaloneServerInfoSelectPrimaryServer = StandaloneServerInfoManager.getInstance().selectPrimaryServer(getServersInfosCopy());
            this.currentServer = standaloneServerInfoSelectPrimaryServer;
            if (standaloneServerInfoSelectPrimaryServer == null || !standaloneServerInfoSelectPrimaryServer.isValid()) {
                if (SwitchManager.isEnable(Constant.ECG_CHAT_GOOGLE_TO_ALI)) {
                    this.currentServer = DEFAULT_SERVER_ALI;
                } else {
                    this.currentServer = DEFAULT_SERVER;
                }
            }
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "connectAsSupervisor", Boolean.valueOf(this.connectAsSupervisor), "connecting server", this.currentServer);
            this.statusListener.onConsoleOutput("Connecting server: " + this.currentServer);
            this.startConnectTime = TimeManager.getInstance().getCurrentTimeMS();
            String strSelect = WebSocketUrlManager.getInstance().select();
            if (!TextUtils.isEmpty(strSelect)) {
                this.mUseConfiUrl = true;
                this.client = new WsClient(strSelect, getHeader(), this, this.statusListener);
                SDKLog.d(TAG, "select url:" + strSelect);
                return;
            }
            this.mUseConfiUrl = false;
            if (!this.connectAsSupervisor) {
                this.client = new WsClient(this.currentServer.protocol + "://" + this.currentServer.address + CertificateUtil.DELIMITER + this.currentServer.port, getHeader(), this, this.statusListener);
                return;
            }
            this.client = new WsClient(this.currentServer.protocol + "://" + this.currentServer.address + CertificateUtil.DELIMITER + this.currentServer.port + "/supervisor/100001", new HashMap(), this, this.statusListener);
        } catch (URISyntaxException e) {
            e.printStackTrace();
        }
    }

    public Map<String, String> getHeader() {
        HashMap map = new HashMap();
        String currentUserId = UserManager.getInstance().getCurrentUserId();
        long currentTimeMS = TimeManager.getInstance().getCurrentTimeMS();
        map.put("APPID", getAppId());
        map.put("TIME", String.valueOf(currentTimeMS));
        map.put("UID", currentUserId);
        map.put("SIGN", calcSign(getAppId(), currentUserId, currentTimeMS));
        map.put("SESSION", SharePreferenceUtil.getSharePreferenceString(ChatServiceController.hostActivity, SharePreferenceUtil.getChatSessionTokenKey(), ""));
        return map;
    }

    public void forceClose() {
        if (this.client != null) {
            this.forceDisconnect = true;
            closeClient();
        }
    }

    private void closeClient() {
        this.client.close();
        this.client.isOpen = false;
    }

    public void forceReconnect() {
        this.forceReconnect = true;
        closeClient();
    }

    public void resetReconnectInterval() {
        this.reconnectAdditionalInterval = -5;
    }

    public synchronized void onConnectError() {
        if (this.currentServer != null && !this.mUseConfiUrl) {
            this.currentServer.lastErrorTime = TimeManager.getInstance().getCurrentTimeMS();
            StandaloneServerInfoManager.getInstance().updateLastErrorTime(this.currentServer);
        }
        if (this.connectAsSupervisor) {
            if (this.forceReconnect) {
                this.statusListener.onConnectError();
                this.forceReconnect = false;
            }
            return;
        }
        synchronized (this) {
            if (this.reconnectCountDown == 0 && this.reconnectRetryAvailableCount >= 0 && !this.forceDisconnect) {
                int i = this.reconnectAdditionalInterval;
                if (i < 10) {
                    this.reconnectAdditionalInterval = i + 5;
                }
                this.reconnectCountDown = this.reconnectAdditionalInterval + 6;
            }
        }
    }

    private synchronized void startReconnectChecker() {
        if (this.reconnectService != null) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, new Object[0]);
        this.reconnectService = Executors.newSingleThreadScheduledExecutor(ThreadFactoryUtils.threadFactory("WebSocketManager-Reconnect"));
        this.reconnectService.scheduleWithFixedDelay(new TimerTask() { // from class: com.elex.chatservice.net.WebSocketManager.3
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                try {
                    WebSocketManager.this.checkReconnect();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        }, 1000L, 1000L, TimeUnit.MILLISECONDS);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public synchronized void checkReconnect() {
        synchronized (this) {
            int i = this.reconnectCountDown;
            if (i <= 0) {
                return;
            }
            int i2 = i - 1;
            this.reconnectCountDown = i2;
            if (i2 <= 0 && !this.forceDisconnect) {
                this.statusListener.onStatus(LanguageManager.getLangByKey(LanguageKeys.WEB_SOCKET_RECONNECTING));
                ServiceInterface.notifyWebSocketEventType(7);
                this.reconnectRetryAvailableCount--;
                resetState();
                connect2ws();
            } else {
                this.statusListener.onStatus(LanguageManager.getLangByKey(LanguageKeys.WEB_SOCKET_CONNECT_FAIL, this.reconnectCountDown + ""));
                ServiceInterface.notifyWebSocketEventType(7);
            }
        }
    }

    public static final String bytesToHexString(byte[] bArr) {
        StringBuffer stringBuffer = new StringBuffer(bArr.length);
        for (byte b : bArr) {
            String hexString = Integer.toHexString(b & 255);
            if (hexString.length() < 2) {
                stringBuffer.append(0);
            }
            stringBuffer.append(hexString.toUpperCase());
        }
        return stringBuffer.toString();
    }

    public void onOpen() {
        LogUtil.trackChatConnectTimeTime(TimeManager.getInstance().getCurrentTimeMS() - this.startConnectTime, "connect");
        if (this.isReconnectProcessing && !isChangeAccountReconnect) {
            HashMap map = new HashMap();
            long currentTimeMS = TimeManager.getInstance().getCurrentTimeMS();
            try {
                map.put("t1", Long.valueOf(this.startConnectTime - latestDisconnectTime));
                map.put("t2", Long.valueOf(currentTimeMS - this.startConnectTime));
                map.put("t3", Long.valueOf(currentTimeMS - latestDisconnectTime));
            } catch (Exception unused) {
            } catch (Throwable th) {
                ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_CONNECT_COST_TIME, map);
                this.isReconnectProcessing = false;
                isChangeAccountReconnect = false;
                throw th;
            }
            ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_CONNECT_COST_TIME, map);
            this.isReconnectProcessing = false;
            isChangeAccountReconnect = false;
        }
        this.roomsParams = getRoomsParams();
    }

    public void onLoginSuccess(JSONObject jSONObject) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, new Object[0]);
        this.statusListener.onConsoleOutput("Login success");
        try {
            if (jSONObject.optBoolean("enableNetworkOptimization")) {
                this.enableNetworkOptimization = jSONObject.getBoolean("enableNetworkOptimization");
            }
            if (jSONObject.opt("networkOptimizationTimeout") != null) {
                this.networkOptimizationTimeout = jSONObject.optLong("networkOptimizationTimeout");
            }
            if (jSONObject.opt("networkOptimizationTestDelay") != null) {
                this.networkOptimizationTestDelay = jSONObject.optLong("networkOptimizationTestDelay");
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
        this.testConfigLoaded = true;
        if (this.connectAsSupervisor) {
            return;
        }
        setUserInfo();
        initUser();
        UserManager.getInstance().init();
        setDevice();
        if (!SwitchManager.isEnable(Constant.CHAT_LOAD_CHANNEL_OPT)) {
            loadMsgChannel();
        }
        notifyGameChatInitFinish();
    }

    private void loadMsgChannel() {
        List<ChatChannel> allMsgChannelById = ChannelManager.getInstance().getAllMsgChannelById("message");
        if (allMsgChannelById == null || allMsgChannelById.isEmpty()) {
            return;
        }
        ArrayList arrayList = new ArrayList(allMsgChannelById.size());
        ArrayList arrayList2 = new ArrayList();
        for (ChatChannel chatChannel : allMsgChannelById) {
            if (chatChannel != null) {
                if (!chatChannel.hasInitLoaded()) {
                    arrayList2.add(chatChannel);
                }
                arrayList.add(chatChannel);
            }
        }
        Iterator it = arrayList2.iterator();
        while (it.hasNext()) {
            ((ChatChannel) it.next()).loadMoreMsg();
        }
    }

    private void notifyGameChatInitFinish() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "notifyGameChatInitFinish");
        try {
            ECGNativeJniAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.net.WebSocketManager$$ExternalSyntheticLambda0
                @Override // java.lang.Runnable
                public final void run() {
                    ECGNativeJniAdapter.notifyGameChatInitFinish();
                }
            });
        } catch (Exception e) {
            LogUtil.printVariablesWithFuctionName(6, LogUtil.TAG_WS_STATUS, "notifyGameChatInitFinish", e);
        }
    }

    public void onLoginFailed(JSONObject jSONObject) {
        try {
            JSONObject jSONObject2 = jSONObject.getJSONObject("data");
            if (jSONObject2.opt("error") == null || !jSONObject2.optString("error").equals("session error") || SharePreferenceUtil.createSessionCount >= 3) {
                return;
            }
            SharePreferenceUtil.createSession();
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    private void testServerAsSupervisor() {
        this.enableNetworkOptimization = true;
        this.networkOptimizationTestDelay = 3L;
        testServers();
    }

    private static String calcSign(String str, String str2, long j) {
        return HeadPicUtil.MD5.stringMD5(HeadPicUtil.MD5.stringMD5(str + str2) + j);
    }

    public void setUserInfo() {
        sendCommand(SET_USER_INFO_COMMAND, "info", getUserInfo());
    }

    private JSONObject getUserInfo() {
        try {
            JSONObject jSONObject = new JSONObject();
            long j = ((long) UserManager.getInstance().getCurrentUser().lastUpdateTime) * 1000;
            jSONObject.put(Oauth2AccessToken.KEY_SCREEN_NAME, UserManager.getInstance().getCurrentUser().userName);
            jSONObject.put(TimelineFragment.SORT_TYPE_HOT, j);
            return jSONObject;
        } catch (JSONException e) {
            LogUtil.printException(e);
            return null;
        }
    }

    public void initUser() {
        sendCommand(INIT_USER_COMMAND, "info", getCompleteUserInfo());
    }

    private JSONObject getCompleteUserInfo() {
        UserInfo currentUser = UserManager.getInstance().getCurrentUser();
        if (TextUtils.isEmpty(currentUser.lang)) {
            currentUser.lang = ConfigManager.getInstance().gameLang;
        }
        JSONObject completeUserInfo = currentUser.getCompleteUserInfo();
        if (TextUtils.isEmpty(currentUser.lang)) {
            ChatDot.userLanguageEmpty(completeUserInfo);
        }
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "params:" + completeUserInfo.toString());
        return completeUserInfo;
    }

    public void sendUserMsg(String str, int i, String str2, int i2, int i3) {
        int userChatTypeByContactMode = (TextUtils.isEmpty(str) || !str.equals(UserManager.getInstance().getCurrentUserId())) ? getUserChatTypeByContactMode(i2) : 20;
        int userChatPostByMsgType = getUserChatPostByMsgType(i3);
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_SEND, "2" + str2);
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("userLang", ConfigManager.getInstance().gameLang);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
        if (ECGUtils.formatMessageEnable()) {
            sendMessageCommand("chat.user", str, str2, userChatPostByMsgType, userChatTypeByContactMode, i, jSONObject);
        } else {
            sendCommand("chat.user", "channelType", 2, "sendTime", Integer.valueOf(i), "uid", str, "msg", str2, "type", Integer.valueOf(userChatTypeByContactMode), "post", Integer.valueOf(userChatPostByMsgType), WebViewActivity.EXTRA_KEY, jSONObject.toString());
        }
    }

    public void sendNearbyLikeMsg(String str, int i, String str2) {
        JSONObject jSONObject;
        Exception e;
        try {
            jSONObject = new JSONObject();
        } catch (Exception e2) {
            jSONObject = null;
            e = e2;
        }
        try {
            jSONObject.put("post", 302);
            jSONObject.put("dialog", LanguageKeys.NEARBY_LIKE_TEXT);
            if (ChatServiceController.newLastUpdateTime > 0) {
                jSONObject.put(TimelineFragment.SORT_TYPE_HOT, ((long) ChatServiceController.newLastUpdateTime) * 1000);
            }
            jSONObject.put("userLang", ConfigManager.getInstance().gameLang);
        } catch (Exception e3) {
            e = e3;
            LogUtil.printException(e);
        }
        JSONObject jSONObject2 = jSONObject;
        if (ECGUtils.formatMessageEnable()) {
            sendMessageCommand("chat.user", str, str2, 0, 4, i, jSONObject2);
        } else {
            sendCommand("chat.user", "channelType", 2, "sendTime", Integer.valueOf(i), "uid", str, "msg", str2, "type", 4, "post", 0, WebViewActivity.EXTRA_KEY, jSONObject2);
        }
    }

    public void setDevice() {
        this.needInit = true;
        sendCommand(SET_DEVICE_COMMAND, "info", getDeviceInfo());
    }

    public void sendDevice() {
        this.needInit = false;
        sendCommand(SET_DEVICE_COMMAND, "info", getDeviceInfo());
    }

    private JSONObject getDeviceInfo() {
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("appName", ChatServiceController.getApplicationName());
            jSONObject.put("appVersion", ChatServiceController.getApplicationVersionName());
            jSONObject.put("deviceId", MailManager.getInstance().getDeviceId());
            jSONObject.put("deviceName", Build.MODEL);
            jSONObject.put("deviceType", "android");
            jSONObject.put("systemVersion", Build.VERSION.RELEASE);
            if (SwitchUtils.reportDisable) {
                jSONObject.put("serverNum", UserManager.getInstance().getCurrentUser().serverId);
                jSONObject.put("gameLanguage", ConfigManager.getInstance().gameLang);
            } else {
                jSONObject.put("buildVersion", String.valueOf(ChatServiceController.getApplicationVersionCode()));
                jSONObject.put("serverNum", String.valueOf(UserManager.getInstance().getCurrentUser().serverId));
            }
            LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "params:" + jSONObject);
            return jSONObject;
        } catch (JSONException e) {
            LogUtil.printException(e);
            return null;
        }
    }

    public void onSetDevice() {
        joinRoom();
    }

    public void joinRoom() {
        JSONArray joinRoomsArray = getJoinRoomsArray();
        if (!this.rooms.equals(joinRoomsArray.toString())) {
            this.rooms = joinRoomsArray.toString();
        }
        sendCommand(JOIN_ROOM_MULTI_COMMAND, "rooms", joinRoomsArray);
    }

    private void onJoinRoom() {
        this.statusListener.onStatus("");
        ServiceInterface.notifyWebSocketEventType(8);
        LogUtil.trackChatConnectTimeTime(TimeManager.getInstance().getCurrentTimeMS() - this.startConnectTime, LogUtil.CHAT_CONNECT_TOTAL);
        getNewMsgs();
    }

    private void resetState() {
        this.rooms = "";
    }

    public String getRoomId(int i) {
        if (i == 0) {
            return getCountryRoomId();
        }
        if (i == 1) {
            return getAllianceRoomId();
        }
        if (i == 7) {
            return getBattleFieldRoomId();
        }
        if (i == 1000) {
            return getSaCampId();
        }
        return "";
    }

    public String getExtraRoomId(int i) {
        if (i == 7 && ChatServiceController.kingdomBattleEnemyServerId != -1 && !ChatServiceController.canEnterDragonObserverRoom() && ChatServiceController.getInstance().isInKingdomBattleField()) {
            return getRoomIdPrefix() + "country_" + ChatServiceController.kingdomBattleEnemyServerId;
        }
        return "";
    }

    private JSONArray getJoinRoomsArray() {
        JSONArray jSONArray;
        JSONException e;
        try {
            jSONArray = new JSONArray();
            try {
                if (!ChatServiceController.isBattleChatEnable()) {
                    if (ChatServiceController.isBattleChatEnable) {
                        JSONObject jSONObject = new JSONObject();
                        jSONObject.put("id", getCountryRoomId());
                        jSONObject.put("group", GROUP_ORIGINAL);
                        jSONArray.put(jSONObject);
                        JSONObject jSONObject2 = new JSONObject();
                        jSONObject2.put("id", getBattleFieldRoomId());
                        jSONObject2.put("group", getBattleFieldGroup());
                        jSONArray.put(jSONObject2);
                    } else {
                        JSONObject jSONObject3 = new JSONObject();
                        jSONObject3.put("id", getCountryRoomId());
                        jSONObject3.put("group", "country");
                        jSONArray.put(jSONObject3);
                    }
                    if (UserManager.getInstance().isCurrentUserInAlliance()) {
                        JSONObject jSONObject4 = new JSONObject();
                        jSONObject4.put("id", getAllianceRoomId());
                        jSONObject4.put("group", "alliance");
                        jSONArray.put(jSONObject4);
                    }
                } else {
                    JSONObject jSONObject5 = new JSONObject();
                    jSONObject5.put("id", getBattleRoomId());
                    jSONObject5.put("group", GROUP_BATTLE_CHAT);
                    jSONArray.put(jSONObject5);
                    JSONObject jSONObject6 = new JSONObject();
                    jSONObject6.put("id", getBattleCampRoomId());
                    jSONObject6.put("group", GROUP_BATTLE_CHAT_CAMP);
                    jSONArray.put(jSONObject6);
                }
                if (SwitchManager.isDisable(Constant.CHAT_SA_CAMP_CHANNEL_DONT_SHOW_TOGGLE) && !TextUtils.isEmpty(ChatServiceController.saCampId)) {
                    JSONObject jSONObject7 = new JSONObject();
                    jSONObject7.put("id", getSaCampId());
                    jSONObject7.put("group", GROUP_CAMP);
                    jSONArray.put(jSONObject7);
                }
                if (ChatServiceController.isSectForceEnable()) {
                    JSONObject jSONObject8 = new JSONObject();
                    jSONObject8.put("id", getSectForceId());
                    jSONObject8.put("group", GROUP_SECT_FORCE);
                    jSONArray.put(jSONObject8);
                }
                if (ChatServiceController.canEnterDragonObserverDanmuRoom()) {
                    JSONObject jSONObject9 = new JSONObject();
                    jSONObject9.put("id", getDanmuRoomId());
                    jSONObject9.put("group", GROUP_DRAGON_DANMU);
                    jSONArray.put(jSONObject9);
                }
                if (ChatServiceController.hasInGameTeam()) {
                    JSONObject jSONObject10 = new JSONObject();
                    jSONObject10.put("id", getGameTeamRoomId());
                    jSONObject10.put("group", GROUP_GAME_TEAM);
                    jSONArray.put(jSONObject10);
                }
            } catch (JSONException e2) {
                e = e2;
                LogUtil.printException(e);
            }
        } catch (JSONException e3) {
            jSONArray = null;
            e = e3;
        }
        return jSONArray;
    }

    public void uploadLocation(String str, String str2) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "logitude", str, "latitude", str2);
        sendCommand(UPLOAD_LOCATION, "longitude", str, "latitude", str2);
    }

    public void clearLocation() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, new Object[0]);
        sendCommand(CLEAR_LOCATION, new Object[0]);
    }

    public void leaveAllianceRoom(String str) {
        sendCommand(LEAVE_ROOM_COMMAND, "roomId", str);
    }

    public void leaveCountryRoom() {
        sendCommand(LEAVE_ROOM_COMMAND, "roomId", getCountryRoomId());
    }

    public void leaveOriginalCountryRoom() {
        sendCommand(LEAVE_ROOM_COMMAND, "roomId", getRoomIdPrefix() + "original_" + getOriginalCountryId());
    }

    public void leaveCurrentSectForceRoom() {
        sendCommand(LEAVE_ROOM_COMMAND, "roomId", getSectForceId());
    }

    public void sendRoomMsg(String str, int i, ChatChannel chatChannel) {
        sendRoomMsg(str, i, chatChannel, 0, null);
    }

    public void sendDanmuMsg(String str, int i, int i2) {
        JSONObject jSONObject;
        JSONObject jSONObject2 = null;
        try {
            jSONObject = new JSONObject();
        } catch (Exception e) {
            e = e;
        }
        try {
            jSONObject.put("colorIndex", i);
            jSONObject.put("userLang", ConfigManager.getInstance().gameLang);
        } catch (Exception e2) {
            e = e2;
            jSONObject2 = jSONObject;
            LogUtil.printException(e);
            jSONObject = jSONObject2;
        }
        sendCommand("chat.room", "group", GROUP_DRAGON_DANMU, "roomId", ChatServiceController.dragonObserverDanmuRoomId, "type", 1, "msg", str, "sendTime", Integer.valueOf(i2), WebViewActivity.EXTRA_KEY, jSONObject);
    }

    public void sendChatMsgFromGame(String str, int i, int i2, int i3, JSONObject jSONObject) {
        if (ECGUtils.formatMessageEnable()) {
            sendMessageCommand("chat.room", i2, str, i3, i, jSONObject);
        } else {
            sendCommand("chat.room", "channelType", Integer.valueOf(i2), "roomId", MessageUtils.getMessageRoomId(i2), "type", 1, "extraRoom", getExtraRoomId(i2), "msg", str, "sendTime", Integer.valueOf(i), WebViewActivity.EXTRA_KEY, jSONObject);
        }
    }

    public void sendRoomSysMsg(String str, int i, ChatChannel chatChannel, int i2, String str2) {
        if (ECGUtils.formatMessageEnable()) {
            sendMessageCommand("chat.room", MessageUtils.getMessageRoomId(chatChannel), chatChannel.channelType, str, i2, i, str2);
        } else {
            sendCommand("chat.room", "channelType", Integer.valueOf(chatChannel.channelType), "roomId", MessageUtils.getMessageRoomId(chatChannel.channelType), "type", 1, "extraRoom", getExtraRoomId(chatChannel.channelType), "msg", str, "sendTime", Integer.valueOf(i), WebViewActivity.EXTRA_KEY, getMsgExtra(i2, str2));
        }
    }

    public void sendRoomMsg(String str, int i, ChatChannel chatChannel, int i2, String str2) {
        String messageRoomId;
        String battleFieldGroup;
        if (ECGUtils.formatMessageEnable()) {
            sendMessageCommand("chat.room", MessageUtils.getMessageRoomId(chatChannel), chatChannel.channelType, str, i2, i, str2, 14 == chatChannel.channelType ? chatChannel.getTeamReceiveUserArray() : null);
            return;
        }
        if (chatChannel.channelType == 11) {
            messageRoomId = chatChannel.channelID;
        } else {
            messageRoomId = MessageUtils.getMessageRoomId(chatChannel.channelType);
        }
        if (chatChannel.channelType != 7) {
            battleFieldGroup = "";
        } else {
            battleFieldGroup = getBattleFieldGroup();
        }
        JSONObject msgExtra = getMsgExtra(chatChannel.channelType, i2, str2);
        if (i2 == 15 && StringUtils.isNotEmpty(str2)) {
            sendCommand("chat.room", "channelType", Integer.valueOf(chatChannel.channelType), "group", battleFieldGroup, "roomId", messageRoomId, "type", 2, "extraRoom", getExtraRoomId(chatChannel.channelType), "msg", str, "sendTime", Integer.valueOf(i), WebViewActivity.EXTRA_KEY, msgExtra);
        } else {
            sendCommand("chat.room", "channelType", Integer.valueOf(chatChannel.channelType), "group", battleFieldGroup, "roomId", messageRoomId, "extraRoom", getExtraRoomId(chatChannel.channelType), "msg", str, "sendTime", Integer.valueOf(i), WebViewActivity.EXTRA_KEY, msgExtra);
        }
    }

    public void sendRoomMsgWithAt(String str, int i, ChatChannel chatChannel, int i2, String str2, String str3) {
        if (ECGUtils.formatMessageEnable()) {
            sendMessageCommand("chat.room", MessageUtils.getMessageRoomId(chatChannel), chatChannel.channelType, str, i2, i, str2, str3, 14 == chatChannel.channelType ? chatChannel.getTeamReceiveUserArray() : null);
            return;
        }
        String messageRoomId = MessageUtils.getMessageRoomId(chatChannel.channelType);
        JSONObject msgExtra = getMsgExtra(chatChannel.channelType, i2, str2);
        if (i2 == 15 && StringUtils.isNotEmpty(str2)) {
            sendCommand("chat.room", "channelType", Integer.valueOf(chatChannel.channelType), "roomId", messageRoomId, "type", 2, "extraRoom", getExtraRoomId(chatChannel.channelType), "msg", str, "sendTime", Integer.valueOf(i), WebViewActivity.EXTRA_KEY, msgExtra);
            return;
        }
        if (chatChannel.isCountryOrAllianceChannel()) {
            if (msgExtra == null) {
                try {
                    msgExtra = new JSONObject();
                } catch (JSONException e) {
                    e.printStackTrace();
                }
            }
            if (StringUtils.isNotEmpty(str3)) {
                msgExtra.put("atUids", new JSONArray(str3));
            }
            sendCommand("chat.room", "channelType", Integer.valueOf(chatChannel.channelType), "roomId", messageRoomId, "extraRoom", getExtraRoomId(chatChannel.channelType), "msg", str, "sendTime", Integer.valueOf(i), WebViewActivity.EXTRA_KEY, msgExtra);
            return;
        }
        sendCommand("chat.room", "channelType", Integer.valueOf(chatChannel.channelType), "roomId", messageRoomId, "extraRoom", getExtraRoomId(chatChannel.channelType), "msg", str, "sendTime", Integer.valueOf(i), WebViewActivity.EXTRA_KEY, msgExtra);
    }

    private JSONObject getMsgExtra(int i, int i2, String str) {
        if (SwitchUtils.messageLimitDisable) {
            return getMsgExtra(i2, str);
        }
        if (i == 0 || i == 7) {
            JSONObject jSONObject = new JSONObject();
            try {
                jSONObject.put("limit", SwitchManager.isEnable(Constant.ECG_CHAT_SHOW_CHAT_OPT_LIMIT) ? 2 : 1);
                if (i2 != 0) {
                    jSONObject.put("post", i2);
                }
                if (StringUtils.isNotEmpty(str)) {
                    if (i2 == 22) {
                        jSONObject.put("shareExtra", new JSONObject(str));
                    } else {
                        jSONObject.put("media", str);
                    }
                }
                if (ChatServiceController.newLastUpdateTime > 0) {
                    jSONObject.put(TimelineFragment.SORT_TYPE_HOT, ((long) ChatServiceController.newLastUpdateTime) * 1000);
                }
                jSONObject.put("userLang", ConfigManager.getInstance().gameLang);
            } catch (Exception e) {
                LogUtil.printException(e);
            }
            return jSONObject;
        }
        return getMsgExtra(i2, str);
    }

    private JSONObject getMsgExtra(int i, String str) {
        JSONObject jSONObject = null;
        try {
            JSONObject jSONObject2 = new JSONObject();
            if (i != 0) {
                try {
                    jSONObject2.put("post", i);
                } catch (Exception e) {
                    e = e;
                    jSONObject = jSONObject2;
                    LogUtil.printException(e);
                    return jSONObject;
                }
            }
            if (StringUtils.isNotEmpty(str)) {
                if (i == 22) {
                    jSONObject2.put("shareExtra", new JSONObject(str));
                } else {
                    jSONObject2.put("media", str);
                }
            }
            if (ChatServiceController.newLastUpdateTime > 0) {
                jSONObject2.put(TimelineFragment.SORT_TYPE_HOT, ((long) ChatServiceController.newLastUpdateTime) * 1000);
            }
            jSONObject2.put("userLang", ConfigManager.getInstance().gameLang);
            return jSONObject2;
        } catch (Exception e2) {
            e = e2;
        }
    }

    public void getNewMsgs() {
        JSONObject jSONObject = this.roomsParams;
        if (jSONObject != null) {
            sendCommand(GET_NEW_MSGS_BY_TIME_COMMAND, "rooms", jSONObject);
            this.roomsParams = null;
        } else {
            sendCommand(GET_NEW_MSGS_BY_TIME_COMMAND, "rooms", getRoomsParams());
        }
        getNewUserMsg();
        if (ECGUtils.customWebSocketEnable()) {
            roomGroupAll();
        }
    }

    public void getRoomGroupNewMsgs(List<ChatChannel> list) {
        JSONObject jSONObject;
        if (list == null || list.size() == 0) {
            return;
        }
        JSONObject jSONObject2 = null;
        try {
            jSONObject = new JSONObject();
            for (int i = 0; i < list.size(); i++) {
                try {
                    ChatChannel chatChannel = list.get(i);
                    if (chatChannel != null) {
                        if (chatChannel.channelType == 14) {
                            jSONObject.put(KnightTeamHelper.getKnightTeamRoomId(chatChannel.channelID), TimeManager.getTimeInMS(chatChannel.getLatestTime()));
                        } else {
                            jSONObject.put(chatChannel.channelID, TimeManager.getTimeInMS(chatChannel.getLatestTime()));
                        }
                    }
                } catch (JSONException e) {
                    e = e;
                    jSONObject2 = jSONObject;
                    LogUtil.printException(e);
                    jSONObject = jSONObject2;
                }
            }
        } catch (JSONException e2) {
            e = e2;
        }
        sendCommand(GET_NEW_MSGS_BY_TIME_COMMAND, "rooms", jSONObject);
    }

    public void getNewUserMsg() {
        if (ConfigManager.useWebSocketServer) {
            if (ConfigManager.pm_standalone_read || (!ConfigManager.pm_standalone_read && MailManager.nearbyEnable)) {
                long latestUserChatTime = ChannelManager.getInstance().getLatestUserChatTime();
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_WS_SEND, RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getTimeInMS(latestUserChatTime)));
                sendCommand(GET_NEW_USERCHAT_BY_TIME_COMMAND, RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getTimeInMS(latestUserChatTime)));
            }
        }
    }

    public void getRandomChatRoomId(String str) {
        if (ChatServiceController.randomChatEnable) {
            leaveCurrentRandomRoom();
            this.isJoinRoom = true;
            if (ChatServiceController.getChatFragment() != null) {
                ChatServiceController.getChatFragment().refreshRandomJoinTip(true, true);
            }
            if (StringUtils.isNotEmpty(str)) {
                sendCommand(GET_RANDOM_CHATROOM_LOCAL, VKApiCodes.PARAM_LANG, str);
            } else {
                sendCommand(GET_RANDOM_CHATROOM_GLOBAL, new Object[0]);
            }
        }
    }

    private JSONObject getRoomsParams() {
        long timeInMS;
        JSONObject jSONObject = null;
        try {
            JSONObject jSONObject2 = new JSONObject();
            try {
                ArrayList arrayList = new ArrayList();
                arrayList.add(ChannelManager.getInstance().getCountryChannel());
                arrayList.add(ChannelManager.getInstance().getAllianceChannel());
                arrayList.add(ChannelManager.getInstance().getSaCampChannel());
                if (ChatServiceController.isBattleChatEnable) {
                    arrayList.add(ChannelManager.getInstance().getBattleFieldChannel());
                }
                if (ChatServiceController.hasInGameTeam()) {
                    arrayList.add(ChannelManager.getInstance().getGameTeamChannel());
                }
                if (ChatServiceController.isSectForceEnable()) {
                    ChatChannel sectForceChannel = ChannelManager.getInstance().getSectForceChannel();
                    if (TimeManager.getTimeInMS(sectForceChannel.getFirstTime()) < TimeManager.getTimeInMS(UserManager.getInstance().getCurrentUser().last_sect_force_change_time_stamp)) {
                        DBManager.getInstance().deleteChannel(sectForceChannel.getChatTable());
                    }
                    arrayList.add(ChannelManager.getInstance().getSectForceChannel());
                }
                if (ChatServiceController.isBattleChatEnable()) {
                    ChatChannel battleChannel = ChannelManager.getInstance().getBattleChannel();
                    ChatChannel battleCampChannel = ChannelManager.getInstance().getBattleCampChannel();
                    arrayList.add(battleChannel);
                    arrayList.add(battleCampChannel);
                }
                for (int i = 0; i < arrayList.size(); i++) {
                    ChatChannel chatChannel = (ChatChannel) arrayList.get(i);
                    if (chatChannel != null) {
                        if (chatChannel.channelType == 0) {
                            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_WS_SEND, "latestTime", Long.valueOf(TimeManager.getTimeInMS(chatChannel.getLatestTime())));
                            this.statusListener.onConsoleOutput("latestTime = " + chatChannel.getLatestTime());
                            this.statusListener.onConsoleOutput("latestTime = " + TimeManager.getTimeInMS(chatChannel.getLatestTime()));
                            jSONObject2.put(getCountryRoomId(), TimeManager.getTimeInMS(chatChannel.getLatestTime()));
                        } else if (chatChannel.channelType == 1) {
                            jSONObject2.put(getAllianceRoomId(), TimeManager.getTimeInMS(chatChannel.getLatestTime()));
                        } else if (chatChannel.channelType == 7) {
                            jSONObject2.put(getBattleFieldRoomId(), TimeManager.getTimeInMS(chatChannel.getLatestTime()));
                        } else if (chatChannel.channelType == 15) {
                            jSONObject2.put(getGameTeamRoomId(), TimeManager.getTimeInMS(chatChannel.getLatestTime()));
                        } else if (chatChannel.channelType == 1000) {
                            jSONObject2.put(getSaCampId(), TimeManager.getTimeInMS(chatChannel.getLatestTime()));
                        } else if (ChatServiceController.isSectForceEnable() && chatChannel.channelType == 1001) {
                            if (TimeManager.getTimeInMS(chatChannel.getLatestTime()) == 0 || TimeManager.getTimeInMS(chatChannel.getFirstTime()) <= TimeManager.getTimeInMS(UserManager.getInstance().getCurrentUser().last_sect_force_change_time_stamp)) {
                                timeInMS = TimeManager.getTimeInMS(UserManager.getInstance().getCurrentUser().last_sect_force_change_time_stamp);
                            } else {
                                timeInMS = TimeManager.getTimeInMS(chatChannel.getLatestTime());
                            }
                            jSONObject2.put(getSectForceId(), timeInMS);
                        } else if (ChatServiceController.isBattleChatEnable() && chatChannel.channelType == 1002) {
                            jSONObject2.put(getBattleRoomId(), TimeManager.getTimeInMS(chatChannel.getLatestTime()));
                        } else if (ChatServiceController.isBattleChatEnable() && chatChannel.channelType == 1003) {
                            jSONObject2.put(getBattleCampRoomId(), TimeManager.getTimeInMS(chatChannel.getLatestTime()));
                        }
                    }
                }
                return jSONObject2;
            } catch (JSONException e) {
                e = e;
                jSONObject = jSONObject2;
                LogUtil.printException(e);
                return jSONObject;
            }
        } catch (JSONException e2) {
            e = e2;
        }
    }

    private void getHistoryMsgs(String str, long j, long j2) {
        sendCommand(GET_HISTORY_MSGS_BY_TIME_COMMAND, "roomId", str, "start", Long.valueOf(j), "end", Long.valueOf(j2));
    }

    public static boolean isWebSocketEnabled() {
        return ConfigManager.useWebSocketServer;
    }

    public static boolean isRecieveFromWebSocket(int i) {
        return isWebSocketEnabled() && ((ConfigManager.isRecieveFromWebSocket && i != 2) || (ConfigManager.pm_standalone_read && i == 2)) && isSupportedType(i);
    }

    public static boolean isSendFromWebSocket(int i) {
        return isWebSocketEnabled() && ((ConfigManager.isSendFromWebSocket && i != 2) || ((ConfigManager.pm_standalone_write && i == 2) || ChatServiceController.getInstance().isUsingDummyHost())) && isSupportedType(i);
    }

    public static boolean isSupportedType(int i) {
        return i == 0 || i == 1 || i == 1000 || i == 1001 || i == 1002 || i == 1003 || i == 8 || i == 7 || ChannelUtils.isRandomChat(i) || i == 10 || i == 2 || i == 11 || i == 14 || i == 15;
    }

    public boolean isConnected() {
        WsClient wsClient = this.client;
        return wsClient != null && wsClient.isOpen();
    }

    public void sendCommand(String str, Object... objArr) {
        if (isConnected()) {
            this.statusListener.onConsoleOutput("send: " + str);
            try {
                JSONObject jSONObject = new JSONObject();
                for (int i = 0; i < objArr.length; i += 2) {
                    int i2 = i + 1;
                    if (i2 < objArr.length) {
                        jSONObject.put((String) objArr[i], objArr[i2]);
                    }
                }
                actualSendCommand(str, jSONObject);
            } catch (JSONException e) {
                LogUtil.printException(e);
            }
        }
    }

    private void actualSendCommand(String str, JSONObject jSONObject) throws JSONException {
        if (isConnected()) {
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("cmd", str);
            if (jSONObject.has("sendTime")) {
                jSONObject2.put("sendTime", jSONObject.getInt("sendTime"));
                jSONObject.remove("sendTime");
            } else {
                jSONObject2.put("sendTime", TimeManager.getInstance().getCurrentTimeMS());
            }
            jSONObject2.put(NativeProtocol.WEB_DIALOG_PARAMS, jSONObject);
            String str2 = String.format("%s: %s", str, jSONObject2);
            LogUtil.printVariables(4, LogUtil.TAG_WS_SEND, str2);
            this.statusListener.onConsoleOutput(str2);
            this.client.send(jSONObject2.toString());
        }
    }

    public void handleMessage(String str) {
        if (str.equals("heartbeat")) {
            LogUtil.printVariables(4, LogUtil.TAG_WS_RECIEVE, "heartbeat");
            return;
        }
        try {
            JSONObject jSONObject = new JSONObject(str);
            String string = jSONObject.getString("cmd");
            LogUtil.printVariables(4, LogUtil.TAG_WS_RECIEVE, String.format("%s: %s", string, str));
            if (this.client.isMyMessage(jSONObject)) {
                return;
            }
            if (jSONObject.has("data")) {
                this.statusListener.onConsoleOutput("push: " + string);
                onRecieveMessage(str);
            } else if (jSONObject.has("result")) {
                this.statusListener.onConsoleOutput("send success: " + string);
                onCommandSuccess(str);
            } else if (jSONObject.has("error")) {
                this.statusListener.onConsoleOutput("send error: " + string);
            }
            if (jSONObject.has("sendTime") || !jSONObject.has("pushtime") || jSONObject.optLong("pushtime") <= 0) {
                return;
            }
            LogUtil.trackWSPushTime(TimeManager.getInstance().getCurrentTimeMS() - jSONObject.optLong("pushtime"));
        } catch (JSONException e) {
            LogUtil.printVariables(4, LogUtil.TAG_WS_RECIEVE, "JSONException: " + str);
            LogUtil.printException(e);
        }
    }

    public void joinDragonObserverRoom() {
        if (ChatServiceController.dragonObserverEnable) {
            try {
                startJoinRoomTimer();
                joinDragonObserverRoomStatus = 1;
                JSONArray jSONArray = new JSONArray();
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("id", ChatServiceController.dragonObserverRoomId);
                jSONObject.put("group", GROUP_DRAGON_OBSERVER);
                jSONArray.put(jSONObject);
                sendCommand(JOIN_ROOM_MULTI_COMMAND, "rooms", jSONArray);
            } catch (JSONException e) {
                LogUtil.printException(e);
            }
        }
    }

    public void likeNearbyUser(String str) {
        if (MailManager.nearbyLikeEnable) {
            sendCommand(NEARBY_LIKE, "uid", str);
            LogUtil.trackNearby("nearby_like");
        }
    }

    public void cancelLikeNearbyUser(String str) {
        if (MailManager.nearbyLikeEnable) {
            sendCommand(NEARBY_LIKE_CANCEL, "uid", str);
            LogUtil.trackNearby("nearby_like_cancel");
        }
    }

    public void joinSectForceRoom() {
        if (ChatServiceController.isSectForceEnable()) {
            try {
                JSONArray jSONArray = new JSONArray();
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("id", getSectForceId());
                jSONObject.put("group", GROUP_SECT_FORCE);
                jSONArray.put(jSONObject);
                ChatChannel sectForceChannel = ChannelManager.getInstance().getSectForceChannel();
                if (TimeManager.getTimeInMS(sectForceChannel.getFirstTime()) < TimeManager.getTimeInMS(UserManager.getInstance().getCurrentUser().last_sect_force_change_time_stamp)) {
                    DBManager.getInstance().deleteChannel(sectForceChannel.getChatTable());
                    ChannelManager.getInstance().removeChannelFromMap(sectForceChannel.getChatTable().getChannelName());
                    JSONObject jSONObject2 = this.roomsParams;
                    if (jSONObject2 != null) {
                        jSONObject2.putOpt(getSectForceId(), Long.valueOf(TimeManager.getTimeInMS(UserManager.getInstance().getCurrentUser().last_sect_force_change_time_stamp)));
                    }
                }
                sendCommand(JOIN_ROOM_MULTI_COMMAND, "rooms", jSONArray);
            } catch (JSONException e) {
                LogUtil.printException(e);
            }
        }
    }

    public void joinBattleChatRoom() {
        if (ChatServiceController.isBattleChatEnable()) {
            try {
                JSONArray jSONArray = new JSONArray();
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("id", getBattleRoomId());
                jSONObject.put("group", GROUP_BATTLE_CHAT);
                jSONArray.put(jSONObject);
                ChannelManager.getInstance().getBattleChannel();
                sendCommand(JOIN_ROOM_MULTI_COMMAND, "rooms", jSONArray);
            } catch (JSONException e) {
                LogUtil.printException(e);
            }
        }
    }

    public void joinCountryRoom() {
        JSONArray jSONArray = new JSONArray();
        try {
            if (ChatServiceController.isBattleChatEnable) {
                JSONObject jSONObject = new JSONObject();
                JSONObject jSONObject2 = new JSONObject();
                jSONObject.put("id", getCountryRoomId());
                jSONObject.put("group", GROUP_ORIGINAL);
                jSONObject2.put("id", getBattleFieldRoomId());
                jSONObject2.put("group", getBattleFieldGroup());
                jSONArray.put(jSONObject);
                jSONArray.put(jSONObject2);
            } else {
                JSONObject jSONObject3 = new JSONObject();
                jSONObject3.put("id", getCountryRoomId());
                jSONObject3.put("group", "country");
                jSONArray.put(jSONObject3);
            }
        } catch (Exception unused) {
        }
        sendCommand(JOIN_ROOM_MULTI_COMMAND, "rooms", jSONArray);
    }

    public void joinAllianceRoom() {
        JSONArray jSONArray = new JSONArray();
        try {
            if (UserManager.getInstance().isCurrentUserInAlliance()) {
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("id", getAllianceRoomId());
                jSONObject.put("group", "alliance");
                jSONArray.put(jSONObject);
            }
        } catch (Exception unused) {
        }
        sendCommand(JOIN_ROOM_MULTI_COMMAND, "rooms", jSONArray);
    }

    public void joinBattleCampRoom() {
        if (ChatServiceController.isBattleChatEnable()) {
            try {
                JSONArray jSONArray = new JSONArray();
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("id", getBattleCampRoomId());
                jSONObject.put("group", GROUP_BATTLE_CHAT_CAMP);
                jSONArray.put(jSONObject);
                ChannelManager.getInstance().getBattleChannel();
                sendCommand(JOIN_ROOM_MULTI_COMMAND, "rooms", jSONArray);
            } catch (JSONException e) {
                LogUtil.printException(e);
            }
        }
    }

    public void joinOBChannel(String str) {
        if (ChatServiceController.isOBEnable()) {
            try {
                JSONArray jSONArray = new JSONArray();
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("id", str);
                jSONObject.put("group", GROUP_LIVE);
                jSONArray.put(jSONObject);
                sendCommand(JOIN_ROOM_MULTI_COMMAND, "rooms", jSONArray);
            } catch (JSONException e) {
                LogUtil.printException(e);
            }
        }
    }

    public void leaveOBChannel(String str) {
        sendCommand(LEAVE_ROOM_COMMAND, "roomId", str);
    }

    public void leaveChatRoom(String str) {
        sendCommand(LEAVE_ROOM_COMMAND, "roomId", str);
    }

    public void joinDragonObserverRoomWrap() {
        if (ChatServiceController.dragonObserverEnable) {
            startJoinRoomTimer();
            joinDragonObserverRoomStatus = 1;
        }
    }

    public static boolean isInDragonObserverRoom() {
        return ChatServiceController.canEnterDragonObserverRoom() && isInDragonObserverChatRoom;
    }

    public static boolean isInDragonObserverDanmuRoom() {
        return ChatServiceController.canEnterDragonObserverDanmuRoom() && isInDragonObserverDanmuRoom;
    }

    public static boolean joinDragonObserverRoomFailed() {
        return ChatServiceController.dragonObserverEnable && StringUtils.isNotEmpty(ChatServiceController.dragonObserverRoomId) && !isInDragonObserverRoom() && joinDragonObserverRoomStatus == 2;
    }

    public static boolean joinDragonObserverRooming() {
        return ChatServiceController.dragonObserverEnable && StringUtils.isNotEmpty(ChatServiceController.dragonObserverRoomId) && !isInDragonObserverRoom() && joinDragonObserverRoomStatus == 1;
    }

    public void leaveDragonObserverRoom() {
        if (ChatServiceController.dragonObserverEnable && isInDragonObserverRoom()) {
            sendCommand(LEAVE_ROOM_COMMAND, "group", GROUP_DRAGON_OBSERVER, "roomId", ChatServiceController.dragonObserverRoomId);
        }
    }

    public void leaveDragonObserverDanmuRoom() {
        if (ChatServiceController.dragonObserverDanmuEnable && isInDragonObserverDanmuRoom()) {
            sendCommand(LEAVE_ROOM_COMMAND, "group", GROUP_DRAGON_DANMU, "roomId", ChatServiceController.dragonObserverDanmuRoomId);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:356:0x06f1 A[Catch: JSONException -> 0x0817, TryCatch #1 {JSONException -> 0x0817, blocks: (B:3:0x0010, B:6:0x002f, B:8:0x0035, B:10:0x003f, B:12:0x0043, B:13:0x0048, B:16:0x005f, B:18:0x0065, B:20:0x006b, B:22:0x0071, B:25:0x0078, B:27:0x007e, B:29:0x0088, B:31:0x008e, B:36:0x009a, B:38:0x00a2, B:41:0x00ab, B:43:0x00b1, B:45:0x00b7, B:47:0x00bd, B:49:0x00c7, B:51:0x00cf, B:53:0x00d3, B:55:0x00d9, B:57:0x00e3, B:59:0x00eb, B:61:0x00f9, B:62:0x0108, B:64:0x0110, B:66:0x0114, B:68:0x011a, B:70:0x0124, B:72:0x012c, B:73:0x012f, B:75:0x0135, B:77:0x013f, B:78:0x0144, B:80:0x014c, B:85:0x017d, B:87:0x0186, B:90:0x0194, B:92:0x01a6, B:97:0x01c1, B:93:0x01ac, B:95:0x01b4, B:98:0x01c4, B:100:0x01ca, B:101:0x01d1, B:103:0x01d7, B:81:0x0160, B:83:0x0168, B:104:0x01e1, B:34:0x0096, B:105:0x01e6, B:107:0x01ee, B:108:0x01f3, B:110:0x01fb, B:111:0x0200, B:113:0x0208, B:114:0x020d, B:117:0x0217, B:119:0x021d, B:121:0x0223, B:123:0x0229, B:125:0x0233, B:127:0x0239, B:130:0x0240, B:131:0x0247, B:133:0x024d, B:137:0x025c, B:139:0x0262, B:141:0x0266, B:134:0x0252, B:136:0x0258, B:142:0x026f, B:144:0x027a, B:147:0x0284, B:150:0x0290, B:153:0x0298, B:156:0x02a3, B:158:0x02a9, B:160:0x02b3, B:161:0x02cb, B:163:0x02d4, B:165:0x02da, B:167:0x02e4, B:168:0x0303, B:171:0x030f, B:173:0x0317, B:175:0x031f, B:176:0x0325, B:178:0x032b, B:180:0x0335, B:182:0x033b, B:183:0x033e, B:184:0x0341, B:185:0x0348, B:187:0x0351, B:188:0x0372, B:190:0x0378, B:192:0x037e, B:194:0x0384, B:196:0x038a, B:198:0x03ac, B:200:0x03b5, B:202:0x03c0, B:206:0x03ce, B:207:0x03d2, B:209:0x03dc, B:211:0x03e7, B:213:0x03ef, B:215:0x03f7, B:217:0x040c, B:218:0x041c, B:219:0x0420, B:221:0x042e, B:222:0x0437, B:223:0x0451, B:225:0x0459, B:228:0x0463, B:230:0x046b, B:233:0x0474, B:235:0x047a, B:237:0x0480, B:238:0x0485, B:240:0x048d, B:241:0x0494, B:243:0x049c, B:244:0x04a3, B:246:0x04a9, B:248:0x04af, B:250:0x04c0, B:251:0x04c4, B:253:0x04cc, B:254:0x04e7, B:256:0x04ef, B:257:0x04f9, B:259:0x04ff, B:261:0x0505, B:263:0x0519, B:264:0x0520, B:266:0x0529, B:268:0x0532, B:270:0x053e, B:271:0x0544, B:273:0x054c, B:274:0x0552, B:277:0x055c, B:280:0x0567, B:282:0x056d, B:284:0x058a, B:285:0x058e, B:289:0x059e, B:291:0x05a4, B:293:0x05aa, B:295:0x05b0, B:297:0x05b6, B:299:0x05bc, B:302:0x05c3, B:304:0x05c9, B:306:0x05cf, B:313:0x05e3, B:316:0x05ef, B:317:0x0601, B:288:0x0599, B:318:0x0606, B:320:0x0625, B:322:0x062d, B:324:0x0659, B:326:0x0661, B:327:0x0667, B:329:0x066f, B:331:0x0675, B:333:0x067d, B:335:0x068d, B:337:0x0693, B:339:0x06a2, B:341:0x06a8, B:343:0x06ae, B:344:0x06b3, B:354:0x06e9, B:356:0x06f1, B:360:0x070e, B:357:0x0701, B:359:0x0707, B:345:0x06bb, B:347:0x06c1, B:349:0x06d2, B:351:0x06da, B:323:0x0653, B:361:0x0714, B:364:0x071c, B:366:0x0722, B:368:0x072c, B:370:0x0732, B:371:0x0735, B:373:0x073b, B:374:0x073d, B:376:0x0745, B:378:0x074f, B:380:0x0755, B:381:0x0758, B:383:0x075e, B:384:0x0760, B:386:0x0766, B:390:0x07a3, B:392:0x07ab, B:407:0x0803, B:394:0x07b3, B:396:0x07bb, B:408:0x0807, B:410:0x080d, B:387:0x0782, B:389:0x0788, B:398:0x07c3, B:400:0x07d3, B:404:0x07ee, B:401:0x07de, B:403:0x07e4), top: B:417:0x0010, inners: #0, #2 }] */
    /* JADX WARN: Removed duplicated region for block: B:357:0x0701 A[Catch: JSONException -> 0x0817, TryCatch #1 {JSONException -> 0x0817, blocks: (B:3:0x0010, B:6:0x002f, B:8:0x0035, B:10:0x003f, B:12:0x0043, B:13:0x0048, B:16:0x005f, B:18:0x0065, B:20:0x006b, B:22:0x0071, B:25:0x0078, B:27:0x007e, B:29:0x0088, B:31:0x008e, B:36:0x009a, B:38:0x00a2, B:41:0x00ab, B:43:0x00b1, B:45:0x00b7, B:47:0x00bd, B:49:0x00c7, B:51:0x00cf, B:53:0x00d3, B:55:0x00d9, B:57:0x00e3, B:59:0x00eb, B:61:0x00f9, B:62:0x0108, B:64:0x0110, B:66:0x0114, B:68:0x011a, B:70:0x0124, B:72:0x012c, B:73:0x012f, B:75:0x0135, B:77:0x013f, B:78:0x0144, B:80:0x014c, B:85:0x017d, B:87:0x0186, B:90:0x0194, B:92:0x01a6, B:97:0x01c1, B:93:0x01ac, B:95:0x01b4, B:98:0x01c4, B:100:0x01ca, B:101:0x01d1, B:103:0x01d7, B:81:0x0160, B:83:0x0168, B:104:0x01e1, B:34:0x0096, B:105:0x01e6, B:107:0x01ee, B:108:0x01f3, B:110:0x01fb, B:111:0x0200, B:113:0x0208, B:114:0x020d, B:117:0x0217, B:119:0x021d, B:121:0x0223, B:123:0x0229, B:125:0x0233, B:127:0x0239, B:130:0x0240, B:131:0x0247, B:133:0x024d, B:137:0x025c, B:139:0x0262, B:141:0x0266, B:134:0x0252, B:136:0x0258, B:142:0x026f, B:144:0x027a, B:147:0x0284, B:150:0x0290, B:153:0x0298, B:156:0x02a3, B:158:0x02a9, B:160:0x02b3, B:161:0x02cb, B:163:0x02d4, B:165:0x02da, B:167:0x02e4, B:168:0x0303, B:171:0x030f, B:173:0x0317, B:175:0x031f, B:176:0x0325, B:178:0x032b, B:180:0x0335, B:182:0x033b, B:183:0x033e, B:184:0x0341, B:185:0x0348, B:187:0x0351, B:188:0x0372, B:190:0x0378, B:192:0x037e, B:194:0x0384, B:196:0x038a, B:198:0x03ac, B:200:0x03b5, B:202:0x03c0, B:206:0x03ce, B:207:0x03d2, B:209:0x03dc, B:211:0x03e7, B:213:0x03ef, B:215:0x03f7, B:217:0x040c, B:218:0x041c, B:219:0x0420, B:221:0x042e, B:222:0x0437, B:223:0x0451, B:225:0x0459, B:228:0x0463, B:230:0x046b, B:233:0x0474, B:235:0x047a, B:237:0x0480, B:238:0x0485, B:240:0x048d, B:241:0x0494, B:243:0x049c, B:244:0x04a3, B:246:0x04a9, B:248:0x04af, B:250:0x04c0, B:251:0x04c4, B:253:0x04cc, B:254:0x04e7, B:256:0x04ef, B:257:0x04f9, B:259:0x04ff, B:261:0x0505, B:263:0x0519, B:264:0x0520, B:266:0x0529, B:268:0x0532, B:270:0x053e, B:271:0x0544, B:273:0x054c, B:274:0x0552, B:277:0x055c, B:280:0x0567, B:282:0x056d, B:284:0x058a, B:285:0x058e, B:289:0x059e, B:291:0x05a4, B:293:0x05aa, B:295:0x05b0, B:297:0x05b6, B:299:0x05bc, B:302:0x05c3, B:304:0x05c9, B:306:0x05cf, B:313:0x05e3, B:316:0x05ef, B:317:0x0601, B:288:0x0599, B:318:0x0606, B:320:0x0625, B:322:0x062d, B:324:0x0659, B:326:0x0661, B:327:0x0667, B:329:0x066f, B:331:0x0675, B:333:0x067d, B:335:0x068d, B:337:0x0693, B:339:0x06a2, B:341:0x06a8, B:343:0x06ae, B:344:0x06b3, B:354:0x06e9, B:356:0x06f1, B:360:0x070e, B:357:0x0701, B:359:0x0707, B:345:0x06bb, B:347:0x06c1, B:349:0x06d2, B:351:0x06da, B:323:0x0653, B:361:0x0714, B:364:0x071c, B:366:0x0722, B:368:0x072c, B:370:0x0732, B:371:0x0735, B:373:0x073b, B:374:0x073d, B:376:0x0745, B:378:0x074f, B:380:0x0755, B:381:0x0758, B:383:0x075e, B:384:0x0760, B:386:0x0766, B:390:0x07a3, B:392:0x07ab, B:407:0x0803, B:394:0x07b3, B:396:0x07bb, B:408:0x0807, B:410:0x080d, B:387:0x0782, B:389:0x0788, B:398:0x07c3, B:400:0x07d3, B:404:0x07ee, B:401:0x07de, B:403:0x07e4), top: B:417:0x0010, inners: #0, #2 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void onCommandSuccess(java.lang.String r32) {
        /*
            Method dump skipped, instruction units count: 2076
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.net.WebSocketManager.onCommandSuccess(java.lang.String):void");
    }

    private void onRoomGroupCommandSuccess(String str) {
        String strOptString;
        RoomInfoCommand roomInfoCommand;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        try {
            strOptString = new JSONObject(str).optString("cmd");
        } catch (JSONException e) {
            e.printStackTrace();
            strOptString = "";
        }
        if (RoomGroupCmd.get(strOptString) != RoomGroupCmd.ROOMGROUP_ROOMALL) {
            RoomResponseCommand roomResponseCommand = (RoomResponseCommand) new Gson().fromJson(str, RoomResponseCommand.class);
            if (roomResponseCommand == null || (roomInfoCommand = roomResponseCommand.roomInfo) == null) {
                return;
            }
            final int i = CrossServiceChatHelper.isCrossServiceGroup(roomInfoCommand.id) ? 11 : 3;
            ChatChannel channel = ChannelManager.getInstance().getChannel(ChatTable.createChatTable(i, roomInfoCommand.id));
            channel.createScenes = MathUtil.parseInt(roomInfoCommand.createScenes);
            if (UserManager.getInstance().isMySelf(roomResponseCommand.uid)) {
                MsgItem[] msgItemArr = new MsgItem[0];
                RoomGroupCmd roomGroupCmd = RoomGroupCmd.get(strOptString);
                int i2 = AnonymousClass5.$SwitchMap$com$elex$chatservice$model$RoomGroupCmd[roomGroupCmd.ordinal()];
                if (i2 == 1) {
                    ChatDot.dotGroupChat(roomResponseCommand);
                    channel.roomOwner = UserManager.getInstance().getCurrentUserId();
                    channel.isMember = true;
                    if (!TextUtils.isEmpty(roomInfoCommand.members)) {
                        channel.memberUidArray = RoomUtils.removeDuplicate(RoomUtils.getUidArr(roomInfoCommand.members));
                    }
                    if (!TextUtils.isEmpty(roomInfoCommand.name)) {
                        channel.customName = roomInfoCommand.name;
                    }
                    DBManager.getInstance().updateChannel(channel);
                    msgItemArr = new MsgItem[]{MsgItem.createMsgItem(roomResponseCommand, RoomUtils.getMsgStr(102, roomResponseCommand.uid, roomInfoCommand.members), true)};
                    if (CrossServiceChatHelper.isCrossServiceGroup(channel)) {
                        if (ChatServiceController.hostActivity != null) {
                            CrossServiceChatManager.getInstance().onHandlerCreateSuccess(channel);
                            ServiceInterface.setMailInfo(3, channel.channelID, channel.getCustomName());
                            if (!ChatUIManager.enableChatUI()) {
                                ServiceInterface.showMaillListActivity(ChatServiceController.hostActivity, 11, "message");
                            }
                            ServiceInterface.showChatActivity(ChatServiceController.hostActivity, i, false);
                        }
                    } else if (ChatServiceController.getCurrentActivity() != null) {
                        ServiceInterface.setMailInfo(3, channel.channelID, channel.customName);
                        if (!ChatUIManager.enableChatUI()) {
                            ServiceInterface.showMaillListActivity(ChatServiceController.getCurrentActivity(), 2, "message");
                        }
                        AQUtility.postDelayed(new Runnable() { // from class: com.elex.chatservice.net.WebSocketManager$$ExternalSyntheticLambda2
                            @Override // java.lang.Runnable
                            public final void run() {
                                ServiceInterface.showChatActivity(ChatServiceController.getCurrentActivity(), i, false);
                            }
                        }, 1000L);
                    }
                } else if (i2 == 2) {
                    if (TextUtils.isEmpty(roomInfoCommand.members)) {
                        return;
                    }
                    channel.memberUidArray = RoomUtils.addUidsToArr(channel.memberUidArray, RoomUtils.getUidArr(roomInfoCommand.members));
                    DBManager.getInstance().updateChannel(channel);
                    msgItemArr = new MsgItem[]{MsgItem.createMsgItem(roomResponseCommand, RoomUtils.getMsgStr(102, roomResponseCommand.uid, roomInfoCommand.members), true)};
                    if (CrossServiceChatHelper.isCrossServiceGroup(channel) && UserManager.getInstance().isMySelf(roomResponseCommand.uid) && ChatServiceController.hostActivity != null) {
                        ServiceInterface.setMailInfo(3, channel.channelID, channel.getCustomName());
                        ServiceInterface.showMaillListActivity(ChatServiceController.hostActivity, 11, "message");
                        ServiceInterface.showChatActivity(ChatServiceController.hostActivity, i, false);
                    }
                } else if (i2 == 3) {
                    channel.customName = roomInfoCommand.name;
                    DBManager.getInstance().updateChannel(channel);
                    msgItemArr = new MsgItem[]{MsgItem.createMsgItem(roomResponseCommand, RoomUtils.getMsgStr(105, roomResponseCommand.uid, roomInfoCommand.name), true)};
                    ServiceInterface.notifyChatRoomNameChanged(roomInfoCommand.name);
                } else if (i2 == 4) {
                    if (TextUtils.isEmpty(roomInfoCommand.members)) {
                        return;
                    }
                    channel.memberUidArray = RoomUtils.removeUidsFromArr(channel.memberUidArray, RoomUtils.getUidArr(roomInfoCommand.members));
                    DBManager.getInstance().updateChannel(channel);
                    msgItemArr = new MsgItem[]{MsgItem.createMsgItem(roomResponseCommand, RoomUtils.getMsgStr(103, roomResponseCommand.uid, roomInfoCommand.members), true)};
                } else if (i2 == 5) {
                    if (ChatUIManager.enableChatUI()) {
                        ChannelManager.getInstance().deleteChannel(channel);
                    }
                    DBManager.getInstance().dropTable(channel.getChatTable().getTableName());
                    DBManager.getInstance().deleteChannel(channel.getChatTable());
                    if (ChatServiceController.getChatRoomSettingActivity() != null && !ChatServiceController.getChatRoomSettingActivity().isFinishing()) {
                        ChatServiceController.getChatRoomSettingActivity().finish();
                    }
                    if (ChatServiceController.getCurrentActivity() != null && (ChatServiceController.getCurrentActivity() instanceof ChatActivity) && !ChatServiceController.getCurrentActivity().isFinishing()) {
                        ChatServiceController.getCurrentActivity().finish();
                    }
                    notifyChatListener(RoomGroupCmd.get(strOptString), channel, null);
                }
                if (msgItemArr.length == 0) {
                    GroupWrapper.getInstance().notifyGroupCmd(roomGroupCmd, roomInfoCommand, channel);
                    return;
                }
                ServiceInterface.handleMessage(msgItemArr, channel.channelID, channel.customName, false, true);
                if (ChatServiceController.getChatRoomSettingActivity() != null) {
                    ChatServiceController.getChatRoomSettingActivity().refreshData();
                }
                GroupWrapper.getInstance().notifyGroupCmd(roomGroupCmd, roomInfoCommand, channel);
                return;
            }
            return;
        }
        RoomResponseAll roomResponseAll = (RoomResponseAll) new Gson().fromJson(str, RoomResponseAll.class);
        if (roomResponseAll == null || roomResponseAll.rooms == null) {
            return;
        }
        ArrayList arrayList = new ArrayList();
        if (roomResponseAll.rooms.roomInfoList != null) {
            for (RoomInfoPush roomInfoPush : roomResponseAll.rooms.roomInfoList) {
                ChatChannel channel2 = ChannelManager.getInstance().getChannel(ChatTable.createChatTable(CrossServiceChatHelper.isCrossServiceGroup(roomInfoPush.id) ? 11 : 3, roomInfoPush.id));
                channel2.roomOwner = roomInfoPush.founder;
                channel2.createScenes = MathUtil.parseInt(roomInfoPush.createScenes);
                channel2.memberUidArray = RoomUtils.removeDuplicate(roomInfoPush.members);
                if (channel2.memberUidArray != null && channel2.memberUidArray.contains(UserManager.getInstance().getCurrentUserId())) {
                    channel2.isMember = true;
                }
                DBManager.getInstance().updateChannel(channel2);
                arrayList.add(channel2);
            }
        }
        if (roomResponseAll.rooms.knightRooms != null) {
            KnightRooms knightRooms = roomResponseAll.rooms.knightRooms;
            ChatChannel channel3 = ChannelManager.getInstance().getChannel(ChatTable.createChatTable(knightRooms.getChannelType(), knightRooms.getChannelId()));
            channel3.roomOwner = knightRooms.getCreatorUserId();
            channel3.setTeamMember(knightRooms);
            DBManager.getInstance().updateChannel(channel3);
            if (!channel3.hasInitLoaded()) {
                channel3.loadMoreMsg();
            }
            arrayList.add(channel3);
        }
        getRoomGroupNewMsgs(arrayList);
    }

    /* JADX INFO: renamed from: com.elex.chatservice.net.WebSocketManager$5, reason: invalid class name */
    static /* synthetic */ class AnonymousClass5 {
        static final /* synthetic */ int[] $SwitchMap$com$elex$chatservice$model$RoomGroupCmd;

        static {
            int[] iArr = new int[RoomGroupCmd.values().length];
            $SwitchMap$com$elex$chatservice$model$RoomGroupCmd = iArr;
            try {
                iArr[RoomGroupCmd.ROOMGROUP_CREATE.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$com$elex$chatservice$model$RoomGroupCmd[RoomGroupCmd.ROOMGROUP_INVITE.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                $SwitchMap$com$elex$chatservice$model$RoomGroupCmd[RoomGroupCmd.ROOMGROUP_MODIFYNAME.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                $SwitchMap$com$elex$chatservice$model$RoomGroupCmd[RoomGroupCmd.ROOMGROUP_KICK.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
            try {
                $SwitchMap$com$elex$chatservice$model$RoomGroupCmd[RoomGroupCmd.ROOMGROUP_QUIT.ordinal()] = 5;
            } catch (NoSuchFieldError unused5) {
            }
        }
    }

    private void onRoomGroupPush(String str) {
        int i;
        boolean z;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        RoomPushData roomPushData = (RoomPushData) new Gson().fromJson(str, RoomPushData.class);
        ChatUserManager.addChatUser(str);
        if (roomPushData == null || UserManager.getInstance().isMySelf(roomPushData.sender)) {
            return;
        }
        String str2 = roomPushData.roomId;
        RoomInfoPush roomInfoPush = roomPushData.roomInfo;
        if (CrossServiceChatHelper.isCrossServiceGroup(str2)) {
            i = 11;
        } else {
            i = KnightTeamHelper.isKnightTeam(str2) ? 14 : 3;
        }
        ChatChannel channel = ChannelManager.getInstance().getChannel(ChatTable.createChatTable(i, str2));
        if (roomInfoPush != null) {
            if (14 == i) {
                channel = ChannelManager.getInstance().getChannel(ChatTable.createChatTable(i, roomInfoPush.getChannelId()));
                channel.roomOwner = roomInfoPush.getCreatorUserId();
                channel.setTeamMember(roomInfoPush);
            } else {
                channel.memberUidArray = RoomUtils.removeDuplicate(roomInfoPush.members);
                channel.roomOwner = roomInfoPush.founder;
                channel.createScenes = MathUtil.parseInt(roomInfoPush.createScenes);
                channel.isMember = true;
                channel.customName = roomInfoPush.name;
            }
        }
        MsgItem[] msgItemArr = new MsgItem[0];
        switch (roomPushData.type) {
            case 100:
                break;
            case 101:
            case 102:
                DBManager.getInstance().updateChannel(channel);
                msgItemArr = new MsgItem[]{MsgItem.createMsgItem(roomPushData, true, RoomUtils.getMsgStr(102, roomPushData.sender, roomPushData.msg))};
                break;
            case 103:
                if (UserManager.getInstance().isMySelf(roomPushData.msg)) {
                    ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.net.WebSocketManager$$ExternalSyntheticLambda3
                        @Override // java.lang.Runnable
                        public final void run() {
                            WebSocketManager.lambda$onRoomGroupPush$1();
                        }
                    });
                    z = false;
                } else {
                    z = true;
                }
                channel.isMember = z;
                DBManager.getInstance().updateChannel(channel);
                msgItemArr = new MsgItem[]{MsgItem.createMsgItem(roomPushData, true, RoomUtils.getMsgStr(103, roomPushData.sender, roomPushData.msg))};
                break;
            case 104:
                DBManager.getInstance().updateChannel(channel);
                msgItemArr = new MsgItem[]{MsgItem.createMsgItem(roomPushData, true, RoomUtils.getMsgStr(104, roomPushData.sender, roomPushData.msg))};
                break;
            case 105:
                DBManager.getInstance().updateChannel(channel);
                msgItemArr = new MsgItem[]{MsgItem.createMsgItem(roomPushData, true, RoomUtils.getMsgStr(105, roomPushData.sender, roomPushData.msg))};
                ServiceInterface.notifyChatRoomNameChanged(roomPushData.msg);
                break;
            case 106:
            default:
                DBManager.getInstance().updateChannel(channel);
                msgItemArr = new MsgItem[]{MsgItem.createMsgItem(roomPushData, false, (String) null)};
                break;
            case 107:
                ChannelManager.getInstance().deleteChannel(channel);
                break;
        }
        if (msgItemArr.length == 0) {
            GroupWrapper.getInstance().notifyGroupPush(roomPushData, channel);
            return;
        }
        ServiceInterface.handleMessage(msgItemArr, channel.channelID, channel.customName, true, true);
        if (ChatServiceController.getChatRoomSettingActivity() != null) {
            ChatServiceController.getChatRoomSettingActivity().refreshData();
        }
        GroupWrapper.getInstance().notifyGroupPush(roomPushData, channel);
        if (TranslateHelper.isInChatTranslate()) {
            TranslateHelper.autoTranslate(i, channel.channelID, msgItemArr);
        }
    }

    static /* synthetic */ void lambda$onRoomGroupPush$1() {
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

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:90:0x01e8  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private com.elex.chatservice.model.ParseResult parseTextFromExtra(org.json.JSONObject r21) {
        /*
            Method dump skipped, instruction units count: 491
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.net.WebSocketManager.parseTextFromExtra(org.json.JSONObject):com.elex.chatservice.model.ParseResult");
    }

    public void getNearByUserList() {
        sendCommand(GET_NEARBY_USER, new Object[0]);
    }

    public void readUserChat(int i, String str) {
        sendCommand(CHAT_USER_MARK_READ, "type", String.valueOf(getUserChatTypeByContactMode(i)), "uids", str);
    }

    public void deleteUserChat(int i, String str) {
        sendCommand(CHAT_USER_DEL, "type", String.valueOf(getUserChatTypeByContactMode(i)), "uids", str);
    }

    public boolean isInRandomRoom() {
        return (StringUtils.isNotEmpty(localRandomGroup) && StringUtils.isNotEmpty(localRandomRoomId)) || (StringUtils.isNotEmpty(globalRandomGroup) && StringUtils.isNotEmpty(globalRandomRoomId));
    }

    public void leaveCurrentRandomRoom() {
        if (isInRandomRoom()) {
            if (StringUtils.isNotEmpty(localRandomGroup) && StringUtils.isNotEmpty(localRandomRoomId)) {
                sendCommand(LEAVE_ROOM_COMMAND, "group", localRandomGroup, "roomId", localRandomRoomId);
            } else if (StringUtils.isNotEmpty(globalRandomGroup) && StringUtils.isNotEmpty(globalRandomRoomId)) {
                sendCommand(LEAVE_ROOM_COMMAND, "group", globalRandomGroup, "roomId", globalRandomRoomId);
            }
        }
    }

    @Deprecated
    private void onGetServerList(String str) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "serverlist", str);
        this.statusListener.onConsoleOutput("onGetServerList:" + str);
        try {
            JSONObject jSONObject = new JSONObject(str);
            if (jSONObject.opt("data") == null || !(jSONObject.getJSONArray("data") instanceof JSONArray)) {
                return;
            }
            JSONArray jSONArray = jSONObject.getJSONArray("data");
            for (int i = 0; i < jSONArray.length(); i++) {
                JSONObject jSONObject2 = jSONArray.getJSONObject(i);
                if (isStringExist(jSONObject2, "protocol") && isStringExist(jSONObject2, "ip") && isStringExist(jSONObject2, "port")) {
                    this.serversInfos.add(new StandaloneServerInfo(jSONObject2.getString("protocol"), jSONObject2.getString("ip"), jSONObject2.getString("port")));
                }
            }
        } catch (JSONException e) {
            LogUtil.printException(e);
        }
    }

    public void onRecieveMessage(String str) {
        try {
            JSONObject jSONObject = new JSONObject(str);
            String string = jSONObject.getString("cmd");
            JSONObject jSONObject2 = jSONObject.getJSONObject("data");
            if (string.equals(RECIEVE_USER_MSG_COMMAND)) {
                onRecieveUserChatMessage(jSONObject2, 0, true);
            } else if (string.equals(RECIEVE_ROOM_MSG_COMMAND)) {
                onRecieveRoomMessage(jSONObject2);
            } else if (PUSH_LIVE_DATA_COMMAND.equals(string)) {
                Log.d(TAG, String.format("command: %s message:%s", string, str));
                if (ChatServiceController.isOBEnable()) {
                    ECGNativeJniAdapter.pushOBBattleData(jSONObject2.toString());
                }
            } else if (string.equals(ANOTHER_LOGIN_COMMAND)) {
                this.statusListener.onStatus(LanguageManager.getLangByKey(LanguageKeys.ANOTHER_LOGIN));
                ServiceInterface.notifyWebSocketEventType(10);
                forceClose();
            } else if (string.equals(LOGIN_SUCCESS_COMMAND)) {
                this.client.setClientID(jSONObject);
                onLoginSuccess(jSONObject);
            } else if (string.equals(LOGIN_FAILED_COMMAND)) {
                onLoginFailed(jSONObject);
            } else if (string.equals(PUSH_RANDOM_CHATROOM_DESTORY)) {
                onDetoryRandomChat(jSONObject2);
            } else if (string.equals(PUSH_ROOM_MID_SYS_MSG)) {
                onRecieveRoomMessage(jSONObject2);
            } else if (string.equals(PUSH_EXEPRESSION_BUY)) {
                onSubExpressionResponse(jSONObject2);
            } else if (string.equals(RoomGroupCmd.ROOMGROUP_PUSH.cmd) && ECGUtils.customWebSocketEnable()) {
                onRoomGroupPush(jSONObject2.toString());
            }
        } catch (JSONException e) {
            LogUtil.printException(e);
        }
    }

    private void onSubExpressionResponse(JSONObject jSONObject) {
        if (jSONObject == null || jSONObject.opt("groupId") == null || jSONObject.opt(SDKConstants.PARAM_END_TIME) == null) {
            return;
        }
        String strOptString = jSONObject.optString("groupId");
        EmojSubscribeManager.getInstance().addSubedEmojEntity(strOptString, jSONObject.optLong(SDKConstants.PARAM_END_TIME));
        EmojSubscribeManager.getInstance().setEmojGroupDownLoadEntity();
        EmojGroupEntity emojGroupEntity = EmojSubscribeManager.getInstance().getEmojGroupEntity(strOptString);
        if (emojGroupEntity != null) {
            EmojSubscribeManager.getInstance().downEmojGroupResource(emojGroupEntity.getDownLoadEntity());
        }
        if (ChatServiceController.getChatFragment() != null) {
            ChatServiceController.getChatFragment().onEmojPanelChanged();
        } else {
            ChatFragmentNew.emojPanelChanged = true;
        }
        if (ChatServiceController.getEmojSubscribActivity() != null) {
            ChatServiceController.getEmojSubscribActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.net.WebSocketManager$$ExternalSyntheticLambda1
                @Override // java.lang.Runnable
                public final void run() {
                    WebSocketManager.lambda$onSubExpressionResponse$2();
                }
            });
        }
        EmojiManager.getInstance().reinstall();
    }

    static /* synthetic */ void lambda$onSubExpressionResponse$2() {
        if (ChatServiceController.getEmojSubscribActivity() != null) {
            ChatServiceController.getEmojSubscribActivity().notifyDataSetChanged();
        }
    }

    private void onDetoryRandomChat(JSONObject jSONObject) {
        if (jSONObject == null || !ChatServiceController.randomChatEnable || jSONObject.opt("roomId") == null) {
            return;
        }
        String strOptString = jSONObject.optString("roomId");
        if (StringUtils.isNotEmpty(strOptString)) {
            if (StringUtils.isNotEmpty(localRandomRoomId) || StringUtils.isNotEmpty(globalRandomRoomId)) {
                if (StringUtils.isNotEmpty(localRandomRoomId) && localRandomRoomId.equals(strOptString)) {
                    localRandomRoomId = "";
                    localRandomGroup = "";
                } else if (StringUtils.isNotEmpty(globalRandomRoomId) && globalRandomRoomId.equals(strOptString)) {
                    globalRandomRoomId = "";
                    globalRandomGroup = "";
                }
                this.randomChatRoomDestoryed = true;
                LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                if (localConfig == null) {
                    localConfig = new LocalConfig();
                }
                localConfig.setCustomChannelType(-1);
                localConfig.setCustomChannelId("");
                localConfig.randomChannelId = "";
                localConfig.randomChatMode = 0;
                LogUtil.trackAction("custom_channel_removed");
                ChatServiceController.getInstance().postLatestCustomChatMessage(null);
                if (ChatServiceController.getChatFragment() == null || this.isJoinRoom) {
                    return;
                }
                ChatServiceController.getChatFragment().refreshRandomDestoryTip();
            }
        }
    }

    private MsgItem parseUserMsgItem(JSONObject jSONObject) {
        MsgItem msgItem;
        WebSocketManager webSocketManager;
        JSONObject jSONObject2;
        String string = "";
        if (jSONObject == null) {
            return null;
        }
        try {
            msgItem = new MsgItem();
        } catch (Exception e) {
            e = e;
        }
        try {
            msgItem.isNewMsg = true;
            msgItem.uid = jSONObject.getString(GCMConstants.EXTRA_SENDER);
            ChatUserManager.addChatUser(jSONObject);
            if (jSONObject.opt("read") != null) {
                try {
                    if (!msgItem.uid.equals(UserManager.getInstance().getCurrentUserId()) && jSONObject.getBoolean("read")) {
                        msgItem.isNewMsg = false;
                    }
                } catch (JSONException e2) {
                    e2.printStackTrace();
                }
            }
            msgItem.sequenceId = -1;
            msgItem.msg = "";
            if (jSONObject.opt("content") != null) {
                msgItem.msg = jSONObject.getString("content");
            }
            try {
                if (msgItem.uid.equals(UserManager.getInstance().getCurrentUserId()) && isStringExist(jSONObject, "sendTime")) {
                    msgItem.sendLocalTime = Integer.parseInt(jSONObject.getString("sendTime"));
                }
            } catch (JSONException e3) {
                e3.printStackTrace();
            }
            msgItem.createTime = TimeManager.getTimeInS(jSONObject.getLong(RtspHeaders.Values.TIME));
            msgItem.channelType = 2;
            if (jSONObject.opt("originalLang") != null) {
                msgItem.originalLang = jSONObject.getString("originalLang");
            }
            if (jSONObject.opt("translationMsg") != null) {
                msgItem.translateMsg = jSONObject.getString("translationMsg");
            }
            msgItem.mailId = "";
            if (jSONObject.opt("seqid") != null) {
                msgItem.mailId = jSONObject.getString("seqid");
            }
            int i = jSONObject.opt("type") != null ? jSONObject.getInt("type") : 1;
            msgItem.post = 0;
            if (jSONObject.opt("post") != null) {
                int i2 = jSONObject.getInt("post");
                if (i2 == 0) {
                    if (i == 1) {
                        msgItem.post = 0;
                    } else if (i == 2) {
                        msgItem.post = 200;
                    } else if (i == 3) {
                        msgItem.post = 300;
                    } else if (i == 20) {
                        msgItem.post = MsgItem.MSG_TYPE_ALLIANCE_ALL;
                    }
                } else if (i2 == 1) {
                    if (i != 1 && i != 20 && i == 2) {
                        msgItem.post = 201;
                    } else {
                        msgItem.post = 15;
                    }
                } else if (i2 == 303 || i2 == 500 || i2 == 39 || i2 == 40 || i2 == 501) {
                    msgItem.post = i2;
                }
            }
            if (jSONObject.optJSONObject(WebViewActivity.EXTRA_KEY) != null) {
                jSONObject2 = jSONObject.getJSONObject(WebViewActivity.EXTRA_KEY);
                if (jSONObject2.opt("seqId") != null && jSONObject2.getInt("seqId") > 0) {
                    msgItem.sequenceId = jSONObject2.getInt("seqId");
                }
                if (isStringExist(jSONObject2, TimelineFragment.SORT_TYPE_HOT)) {
                    String string2 = jSONObject2.getString(TimelineFragment.SORT_TYPE_HOT);
                    if (StringUtils.isNotEmpty(string2)) {
                        if (string2.length() == 13) {
                            msgItem.lastUpdateTime = (int) (Long.parseLong(string2) / 1000);
                        } else if (string2.length() <= 10) {
                            msgItem.lastUpdateTime = Integer.parseInt(string2);
                        }
                    }
                }
                if (jSONObject2.opt("post") != null) {
                    msgItem.post = jSONObject2.getInt("post");
                }
                if (jSONObject2.opt("media") != null) {
                    msgItem.media = jSONObject2.getString("media");
                }
                webSocketManager = this;
                try {
                    try {
                        webSocketManager.parseAttachment(jSONObject2, msgItem);
                    } catch (Exception e4) {
                        LogUtil.printException(e4);
                    }
                } catch (Exception e5) {
                    e = e5;
                    LogUtil.printException(e);
                    return null;
                }
            } else {
                webSocketManager = this;
                jSONObject2 = null;
            }
            if (!msgItem.isRedPackageMessage() && (msgItem.isSelfMsg() || !msgItem.isAudioMessage())) {
                msgItem.sendState = 2;
            }
            if (msgItem.isNearbyLikeMsg() || msgItem.isSingleChatCommon()) {
                if (jSONObject2 != null) {
                    string = jSONObject2.toString();
                }
                msgItem.attachmentId = string;
            }
            if (jSONObject2 != null && jSONObject2.opt("userLang") != null) {
                msgItem.originalLang = jSONObject2.getString("userLang");
            }
            webSocketManager.parseSpamCheckResult(jSONObject, msgItem);
            msgItem.isTrackAble = false;
            return msgItem;
        } catch (Exception e6) {
            e = e6;
            LogUtil.printException(e);
            return null;
        }
    }

    private void onRecieveUserChatMessage(JSONObject jSONObject, int i, boolean z) {
        int i2;
        try {
            MsgItem userMsgItem = parseUserMsgItem(jSONObject);
            if (userMsgItem.sendLocalTime <= 0 && i > 0) {
                userMsgItem.sendLocalTime = i;
            }
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_SEND, "解析msg,如果失败了，就不会进行任何的刷新操作");
            if (userMsgItem != null) {
                int i3 = jSONObject.opt("type") != null ? jSONObject.getInt("type") : 1;
                String string = "";
                if (jSONObject.opt("other") != null) {
                    string = jSONObject.getString("other");
                }
                if (!SwitchUtils.pushchatrusersenderinfoDisable) {
                    String strOptString = jSONObject.optString(GCMConstants.EXTRA_SENDER);
                    String currentUserId = UserManager.getInstance().getCurrentUserId();
                    if (z && !TextUtils.isEmpty(strOptString) && strOptString.equals(currentUserId)) {
                        return;
                    }
                    ChatUserManager.addChatUser(jSONObject);
                    UserInfo user = UserManager.getInstance().getUser(strOptString);
                    if (user != null) {
                        if (jSONObject.optJSONObject("senderInfo") != null) {
                            JSONObject jSONObjectOptJSONObject = jSONObject.optJSONObject("senderInfo");
                            long jOptLong = jSONObjectOptJSONObject.optLong(TimelineFragment.SORT_TYPE_HOT);
                            String strOptString2 = jSONObjectOptJSONObject.optString(Oauth2AccessToken.KEY_SCREEN_NAME);
                            if (!TextUtils.isEmpty(strOptString2)) {
                                user.userName = strOptString2;
                            }
                            if (jOptLong != 0 && user.lastUpdateTime < (i2 = (int) (jOptLong / 1000))) {
                                user.lastUpdateTime = i2;
                            }
                            UserManager.getInstance().updateUser(user);
                        }
                    } else if (user != null && user.isAccountDestroy()) {
                        return;
                    }
                }
                MsgItem[] msgItemArr = {userMsgItem};
                handleUserChatMessage(i3, string, msgItemArr, userMsgItem.isNewMsg, "");
                if (TranslateHelper.isInChatTranslate()) {
                    TranslateHelper.autoTranslate(userMsgItem.channelType, string, msgItemArr);
                }
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:22:0x0064  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void onRecieveRoomMessage(org.json.JSONObject r12) {
        /*
            Method dump skipped, instruction units count: 437
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.net.WebSocketManager.onRecieveRoomMessage(org.json.JSONObject):void");
    }

    public static boolean isStringExist(JSONObject jSONObject, String str) {
        try {
            if (jSONObject.opt(str) != null) {
                return StringUtils.isNotEmpty(jSONObject.getString(str));
            }
            return false;
        } catch (JSONException e) {
            e.printStackTrace();
            return false;
        }
    }

    private MsgItem parseMsgItem(JSONObject jSONObject) {
        try {
            MsgItem msgItem = new MsgItem();
            msgItem.isNewMsg = true;
            msgItem.sequenceId = -1;
            msgItem.uid = jSONObject.getString(GCMConstants.EXTRA_SENDER);
            msgItem.msg = jSONObject.getString("msg");
            msgItem.isSelfMsg = msgItem.isSelfMsg();
            ChatUserManager.addChatUser(jSONObject);
            try {
                if (isStringExist(jSONObject, "sendTime")) {
                    msgItem.sendLocalTime = TimeManager.getTimeInS(jSONObject.getLong("sendTime"));
                }
            } catch (JSONException e) {
                e.printStackTrace();
            }
            msgItem.chatEvent_sendLocalTime = TimeManager.getTimeInMS(jSONObject.optLong("sendTime"));
            msgItem.chatEvent_serverTime = TimeManager.getTimeInMS(jSONObject.optLong("serverTime"));
            msgItem.chatEvent_pushTime = TimeManager.getTimeInMS(jSONObject.optLong("pushTime"));
            if (msgItem.chatEvent_sendLocalTime == 0 || msgItem.chatEvent_serverTime == 0) {
                msgItem.isTrackAble = false;
            } else {
                msgItem.isTrackAble = true;
            }
            msgItem.createTime = TimeManager.getTimeInS(jSONObject.getLong("serverTime"));
            if (jSONObject.has("roomId")) {
                msgItem.channelType = group2channelType(jSONObject.getString("group"), jSONObject.getString("roomId"));
            } else {
                msgItem.channelType = group2channelType(jSONObject.getString("group"));
            }
            if (jSONObject.opt("originalLang") != null) {
                msgItem.originalLang = jSONObject.getString("originalLang");
            }
            if (jSONObject.opt("translationMsg") != null) {
                msgItem.translateMsg = jSONObject.getString("translationMsg");
            }
            if (jSONObject.opt("seqId") != null && jSONObject.getInt("seqId") > 0) {
                msgItem.sequenceId = jSONObject.getInt("seqId");
            }
            msgItem.post = 0;
            msgItem.mailId = "";
            if (jSONObject.optJSONObject(WebViewActivity.EXTRA_KEY) != null) {
                JSONObject jSONObject2 = jSONObject.getJSONObject(WebViewActivity.EXTRA_KEY);
                if (jSONObject2.opt("seqId") != null && jSONObject2.getInt("seqId") > 0) {
                    msgItem.sequenceId = jSONObject2.getInt("seqId");
                }
                if (jSONObject2.opt("atUids") != null) {
                    msgItem.atUids = jSONObject2.getString("atUids");
                    msgItem.parseInputAtList();
                    if (msgItem.isSelfMsg) {
                        msgItem.readStatus = 1;
                    }
                }
                if (isStringExist(jSONObject2, TimelineFragment.SORT_TYPE_HOT)) {
                    try {
                        String string = jSONObject2.getString(TimelineFragment.SORT_TYPE_HOT);
                        if (StringUtils.isNotEmpty(string)) {
                            if (string.length() == 13) {
                                msgItem.lastUpdateTime = (int) (Long.parseLong(string) / 1000);
                            } else if (string.length() <= 10) {
                                msgItem.lastUpdateTime = Integer.parseInt(string);
                            }
                        }
                    } catch (Exception e2) {
                        LogUtil.printException(e2);
                    }
                }
                if (jSONObject2.opt("post") != null) {
                    msgItem.post = jSONObject2.getInt("post");
                } else {
                    msgItem.post = 0;
                }
                if (jSONObject2.opt("media") != null) {
                    msgItem.media = jSONObject2.getString("media");
                }
                try {
                    parseAttachment(jSONObject2, msgItem);
                    if (msgItem.isEquipMessage()) {
                        if (SwitchManager.isEnable(Constant.EQUIP_MESSAGE_OPT)) {
                            msgItem.msg = jSONObject2.toString();
                        } else if (jSONObject2.opt("attachmentId") != null && StringUtils.isNotEmpty(jSONObject2.getString("attachmentId"))) {
                            msgItem.msg = jSONObject2.getString("attachmentId");
                        }
                    } else if (!msgItem.isLordShowdownMessage() && !msgItem.isOldDialogMessage()) {
                        msgItem.attachmentId = jSONObject2.toString();
                    }
                } catch (Exception e3) {
                    LogUtil.printException(e3);
                }
                if (jSONObject2.opt("userLang") != null) {
                    msgItem.originalLang = jSONObject2.getString("userLang");
                }
            }
            if (jSONObject.has("type")) {
                int iOptInt = jSONObject.optInt("type");
                if (RoomGroupCmd.isSystemCmd(iOptInt)) {
                    msgItem.msg = RoomUtils.getMsgStr(iOptInt, msgItem.uid, msgItem.msg);
                    msgItem.post = 100;
                }
            }
            if (jSONObject.optJSONObject("senderInfo") != null) {
                JSONObject jSONObject3 = jSONObject.getJSONObject("senderInfo");
                if (jSONObject3.opt(TimelineFragment.SORT_TYPE_HOT) != null) {
                    String string2 = jSONObject3.getString(TimelineFragment.SORT_TYPE_HOT);
                    if (StringUtils.isNotEmpty(string2)) {
                        if (string2.length() == 13) {
                            msgItem.lastUpdateTime = (int) (Long.parseLong(string2) / 1000);
                        } else if (string2.length() <= 10) {
                            msgItem.lastUpdateTime = Integer.parseInt(string2);
                        }
                    }
                }
            }
            if (!msgItem.isRedPackageMessage() && (msgItem.isSelfMsg() || !msgItem.isAudioMessage())) {
                msgItem.sendState = 2;
            }
            parseSpamCheckResult(jSONObject, msgItem);
            return msgItem;
        } catch (Exception e4) {
            LogUtil.printException(e4);
            return null;
        }
    }

    private void parseSpamCheckResult(JSONObject jSONObject, MsgItem msgItem) {
        JSONObject jSONObjectOptJSONObject;
        if (jSONObject != null) {
            try {
                if (jSONObject.has("spamCheckResult") && (jSONObjectOptJSONObject = jSONObject.optJSONObject("spamCheckResult")) != null) {
                    msgItem.originalMsg = jSONObjectOptJSONObject.optString("originalMessage");
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "parseSpamCheckResult err:", e);
            }
        }
    }

    private void parseAttachment(JSONObject jSONObject, MsgItem msgItem) throws JSONException {
        if (jSONObject.opt("allianceId") != null) {
            msgItem.attachmentId = jSONObject.getString("allianceId");
        } else if (jSONObject.opt("reportUid") != null) {
            msgItem.attachmentId = jSONObject.getString("reportUid");
        } else if (jSONObject.opt("detectReportUid") != null) {
            msgItem.attachmentId = jSONObject.getString("detectReportUid");
        } else if (jSONObject.opt("equipId") != null) {
            msgItem.attachmentId = jSONObject.getString("equipId");
        } else if (jSONObject.opt("teamUuid") != null) {
            msgItem.attachmentId = jSONObject.getString("teamUuid");
        } else if (jSONObject.opt("lotteryInfo") != null) {
            msgItem.attachmentId = jSONObject.getString("lotteryInfo");
        } else if (jSONObject.opt("redPackets") != null && jSONObject.opt("server") != null) {
            msgItem.attachmentId = jSONObject.getString("redPackets") + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + jSONObject.getString("server");
        } else if (jSONObject.opt("attachmentId") != null) {
            msgItem.attachmentId = jSONObject.getString("attachmentId");
        }
        if (RallyMessageHelper.isRallyMessage(msgItem)) {
            msgItem.attachmentId = jSONObject.toString();
            return;
        }
        if (CommonMessageHelper.isCommonMessage(msgItem) || CommonMessageHelper.isGameShare(msgItem)) {
            msgItem.attachmentId = jSONObject.toString();
            return;
        }
        if (msgItem.isVoiceMessage()) {
            msgItem.attachmentId = jSONObject.toString();
            msgItem.mediaUrl = jSONObject.optString(DBDefinition.CHAT_COLUMN_MEDIA_URL);
            msgItem.mediaMd5 = jSONObject.optString("fileMd5");
            msgItem.mediaDuration = jSONObject.optInt("duration");
            return;
        }
        if (msgItem.isRedPackageMessage()) {
            String strOptString = jSONObject.optString("redPacketShowDialogId");
            if (!TextUtils.isEmpty(strOptString)) {
                msgItem.mediaUrl = strOptString;
            }
            msgItem.mediaDuration = jSONObject.optInt("redPacketType", 0);
            String strOptString2 = jSONObject.optString("redPacketPropsId");
            if (!TextUtils.isEmpty(strOptString2)) {
                msgItem.mediaMd5 = strOptString2;
            }
            if (jSONObject.optString("isAnonymous").equals(BooleanUtils.YES)) {
                msgItem.isClicked = true;
            }
            String strOptString3 = jSONObject.optString("redPacketMainUIShowDialogId");
            if (TextUtils.isEmpty(strOptString3)) {
                return;
            }
            msgItem.localFilePath = strOptString3;
            return;
        }
        if (msgItem.isLordShowdownMessage()) {
            msgItem.attachmentId = jSONObject.optString("deathMatch");
        }
    }

    private ChatChannel getChannel(String str, String str2) {
        if (KnightTeamHelper.isKnightTeam(str2)) {
            return ChannelManager.getInstance().getChannel(14, KnightTeamHelper.getKnightTeamChannelId(str2));
        }
        return ChannelManager.getInstance().getChannel(group2channelType(str, str2), str2);
    }

    private void onGetNewMsg(JSONObject jSONObject) {
        String str;
        JSONArray jSONArray;
        int i;
        WebSocketManager webSocketManager = this;
        String str2 = "name";
        try {
            JSONArray jSONArray2 = jSONObject.getJSONArray("rooms");
            int i2 = 0;
            while (i2 < jSONArray2.length()) {
                JSONObject jSONObject2 = jSONArray2.getJSONObject(i2);
                String string = jSONObject2.getString("roomId");
                ChatChannel channel = webSocketManager.getChannel(jSONObject2.getString("group"), string);
                if (channel == null) {
                    str = str2;
                    jSONArray = jSONArray2;
                } else {
                    long latestTime = channel.getLatestTime();
                    channel.preDBMaxSeqId = channel.dbMaxSeqId;
                    long j = jSONObject2.getLong("firstMsgTime");
                    long j2 = jSONObject2.getLong("lastMsgTime");
                    jSONObject2.getInt("firstSeqId");
                    int i3 = jSONObject2.getInt("lastSeqId");
                    channel.serverMaxTime = j2;
                    channel.serverMinTime = j;
                    if (jSONObject2.has(str2)) {
                        channel.setCustomName(jSONObject2.optString(str2));
                    }
                    JSONArray jSONArray3 = jSONObject2.getJSONArray("msgs");
                    channel.wsNewMsgCount = jSONArray3.length();
                    if (jSONArray3.length() == 0) {
                        channel.loadMoreMsg();
                        str = str2;
                        jSONArray = jSONArray2;
                    } else {
                        int length = jSONArray3.length();
                        MsgItem[] msgItemArr = new MsgItem[length];
                        MsgItem msgItem = null;
                        str = str2;
                        int i4 = 0;
                        while (i4 < jSONArray3.length()) {
                            JSONObject jSONObject3 = jSONArray3.getJSONObject(i4);
                            JSONArray jSONArray4 = jSONArray2;
                            MsgItem msgItem2 = webSocketManager.parseMsgItem(jSONObject3);
                            msgItem2.isTrackAble = false;
                            JSONObject jSONObjectOptJSONObject = jSONObject3.optJSONObject("room_info");
                            if (jSONObjectOptJSONObject == null || i3 != msgItem2.sequenceId) {
                                i = i3;
                            } else {
                                i = i3;
                                RoomInfoPush roomInfoPush = (RoomInfoPush) new Gson().fromJson(jSONObjectOptJSONObject.toString(), RoomInfoPush.class);
                                channel.customName = roomInfoPush.name;
                                channel.memberUidArray = RoomUtils.removeDuplicate(roomInfoPush.members);
                                channel.roomOwner = roomInfoPush.founder;
                                DBManager.getInstance().updateChannel(channel);
                            }
                            if (msgItem2 != null) {
                                msgItemArr[i4] = msgItem2;
                                if (msgItem == null || msgItem2.createTime < msgItem.createTime) {
                                    msgItem = msgItem2;
                                }
                            }
                            i4++;
                            webSocketManager = this;
                            jSONArray2 = jSONArray4;
                            i3 = i;
                        }
                        jSONArray = jSONArray2;
                        if (jSONArray3.length() > 1) {
                            if (channel.wsNewMsgCount < 200) {
                                msgItem.firstNewMsgState = 1;
                            } else {
                                msgItem.firstNewMsgState = 2;
                            }
                        }
                        ServiceInterface.handleMessage(msgItemArr, roomId2channelId(string), "", true, true);
                        TranslateHelper.autoTranslateHistory(channel.channelType, channel.channelID, msgItemArr);
                        if (!SwitchManager.isEnable(Constant.CHAT_GET_HISTORY_MSG_OPT) && length >= 101) {
                            getHistoryMsgs(string, latestTime, j);
                        }
                    }
                }
                i2++;
                webSocketManager = this;
                str2 = str;
                jSONArray2 = jSONArray;
            }
        } catch (JSONException e) {
            LogUtil.printException(e);
        }
        if (this.connectAsSupervisor || !canTestServer()) {
            return;
        }
        testServers();
    }

    private void onGetHistoryMsgs(JSONObject jSONObject) {
        try {
            JSONArray jSONArray = jSONObject.getJSONArray("msg");
            if (jSONArray.length() == 0) {
                return;
            }
            int length = jSONArray.length();
            MsgItem[] msgItemArr = new MsgItem[length];
            ChatChannel channel = null;
            String string = "";
            MsgItem msgItem = null;
            MsgItem msgItem2 = null;
            for (int i = 0; i < jSONArray.length(); i++) {
                JSONObject jSONObject2 = jSONArray.getJSONObject(i);
                MsgItem msgItem3 = parseMsgItem(jSONObject2);
                msgItem3.isTrackAble = false;
                string = jSONObject2.getString("roomId");
                channel = getChannel(jSONObject2.getString("group"), string);
                if (channel != null && msgItem3 != null) {
                    msgItemArr[i] = msgItem3;
                    if (msgItem2 == null || msgItem3.createTime < msgItem2.createTime) {
                        msgItem2 = msgItem3;
                    }
                    if (i == jSONArray.length() - 1) {
                        msgItem = msgItem3;
                    }
                }
            }
            ServiceInterface.handleMessage(msgItemArr, roomId2channelId(string), "", true, true);
            TranslateHelper.autoTranslateHistory(channel.channelType, channel.channelID, msgItemArr);
            if (length < 100 || msgItem == null || channel.preDBMaxSeqId >= msgItem.sequenceId) {
                return;
            }
            getHistoryMsgs(string, 0L, ((long) msgItem.createTime) * 1000);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    private void onGetNewUserMsg(JSONObject jSONObject) {
        JSONArray jSONArray;
        if (ConfigManager.useWebSocketServer) {
            try {
                Iterator<String> itKeys = jSONObject.keys();
                while (itKeys.hasNext()) {
                    String next = itKeys.next();
                    if (!StringUtils.isEmpty(next) && jSONObject.opt(next) != null && (jSONArray = jSONObject.getJSONArray(next)) != null) {
                        MsgItem[] msgItemArr = new MsgItem[jSONArray.length()];
                        int i = 0;
                        boolean z = false;
                        int i2 = 0;
                        for (int i3 = 0; i3 < jSONArray.length(); i3++) {
                            JSONObject jSONObject2 = jSONArray.getJSONObject(i3);
                            MsgItem userMsgItem = parseUserMsgItem(jSONObject2);
                            if (userMsgItem != null) {
                                int i4 = i2 + 1;
                                msgItemArr[i2] = userMsgItem;
                                if (i == 0 && jSONObject2.opt("type") != null) {
                                    i = jSONObject2.getInt("type");
                                }
                                z = z || userMsgItem.isNewMsg;
                                i2 = i4;
                            }
                        }
                        if (i2 > 0) {
                            handleUserChatMessage(i, next, msgItemArr, z, "");
                        }
                    }
                }
            } catch (JSONException e) {
                LogUtil.printException(e);
            }
        }
    }

    private void handleUserChatMessage(int i, String str, MsgItem[] msgItemArr, boolean z, String str2) {
        if ((i == 4 || (i != 4 && ConfigManager.pm_standalone_read)) && !StringUtils.isEmpty(str)) {
            if (i != 3 || MailManager.isDriftingBottleEnable) {
                if (i != 4 || MailManager.nearbyEnable) {
                    if (i == 2 && !str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
                        str = str + DBDefinition.CHANNEL_ID_POSTFIX_MOD;
                    } else if (i == 3 && !str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
                        str = str + DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE;
                    } else if (i == 4 && !str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY)) {
                        str = str + DBDefinition.CHANNEL_ID_POSTFIX_NEARBY;
                    }
                    if (ChannelManager.getInstance().getChannel(2, str) != null) {
                        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_SEND, "handleUserChatMessage - ServiceInterface.handleMessage" + str);
                        ServiceInterface.handleMessage(msgItemArr, str, str2, z, true);
                    }
                }
            }
        }
    }

    private boolean canTestServer() {
        return this.testConfigLoaded && this.serverListLoaded;
    }

    private synchronized void testServers() {
        if (this.enableNetworkOptimization && !this.isTestingServers) {
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, new Object[0]);
            Timer timer = this.testServerTimer;
            if (timer != null) {
                timer.cancel();
                this.testServerTimer.purge();
                this.testServerTimer = null;
            }
            this.isTestingServers = true;
            this.testServerTimer = new Timer(ThreadFactoryUtils.timerName("WebSocketManager-TestServer"));
            TimerTask timerTask = new TimerTask() { // from class: com.elex.chatservice.net.WebSocketManager.4
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    try {
                        NetworkUtil.testServerAndSaveResult(WebSocketManager.this.getServersInfosCopy(), WebSocketManager.this.statusListener);
                        WebSocketManager.this.isTestingServers = false;
                        WebSocketManager.this.statusListener.onConsoleOutput("Ping complete");
                        WebSocketManager.this.statusListener.onTestComplete();
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            };
            long j = this.networkOptimizationTestDelay * 1000;
            Timer timer2 = this.testServerTimer;
            if (j == 0) {
                j = 20000;
            }
            timer2.schedule(timerTask, j);
        }
    }

    private static String roomId2channelId(String str) {
        try {
            if (KnightTeamHelper.isKnightTeam(str)) {
                return KnightTeamHelper.getKnightTeamChannelId(str);
            }
            if (!CrossServiceChatHelper.isCrossServiceGroup(str) && !str.startsWith(GROUP_CAMP)) {
                if (!str.startsWith(getRoomIdPrefix() + GROUP_CAMP) && !str.startsWith(GROUP_SECT_FORCE)) {
                    if (!str.startsWith(getRoomIdPrefix() + GROUP_SECT_FORCE) && !str.startsWith(GROUP_BATTLE_CHAT)) {
                        if (!str.startsWith(getRoomIdPrefix() + GROUP_BATTLE_CHAT) && !str.startsWith(GROUP_BATTLE_CHAT_CAMP)) {
                            if (!str.startsWith(getRoomIdPrefix() + GROUP_BATTLE_CHAT_CAMP)) {
                                if (ChatServiceController.isEatChickenBattle()) {
                                    return str.substring(str.lastIndexOf("country") + 8);
                                }
                                return str.substring(str.lastIndexOf(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR) + 1);
                            }
                        }
                    }
                }
            }
            return str;
        } catch (Exception e) {
            Log.e("roomId2channelId", "error:", e);
            return str;
        }
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    public static int group2channelType(String str) {
        if (StringUtils.isNotEmpty(str)) {
            str.hashCode();
            switch (str) {
                case "gameTeam":
                    return 15;
                case "battle":
                    return 1002;
                case "global":
                    return 12;
                case "camp":
                    return 1000;
                case "danmu":
                    if (ChatServiceController.dragonObserverDanmuEnable) {
                        return 7;
                    }
                    break;
                case "force":
                    return 1001;
                case "local":
                    return 13;
                case "observer":
                    if (ChatServiceController.dragonObserverEnable) {
                        return 7;
                    }
                    break;
                case "country":
                    return ChatServiceController.isBattleChatEnable ? 7 : 0;
                case "original":
                    return 0;
                case "alliance":
                    return 1;
                case "battleCamp":
                    return 1003;
            }
        }
        return 3;
    }

    public static int group2channelType(String str, String str2) {
        if (CrossServiceChatHelper.isCrossServiceGroup(str2)) {
            return 11;
        }
        if (KnightTeamHelper.isKnightTeam(str2)) {
            return 14;
        }
        return group2channelType(str);
    }

    public static String getCountryRoomId() {
        if (ChatServiceController.isBattleChatEnable) {
            return getOriginalRoomIdPrefix() + "original_" + getOriginalCountryId();
        }
        return getOriginalRoomIdPrefix() + "country_" + UserManager.getInstance().getCurrentUser().serverId;
    }

    public static String getAllianceRoomId() {
        return "alliance_" + getOriginalCountryId() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + UserManager.getInstance().getCurrentUser().allianceId;
    }

    public static String getSaCampId() {
        if (TextUtils.isEmpty(ChatServiceController.saCampId)) {
            return "";
        }
        return "camp_" + ChatServiceController.saCampId;
    }

    public static String getSectForceId() {
        if (UserManager.getInstance().getCurrentUser() == null || TextUtils.isEmpty(UserManager.getInstance().getCurrentUser().sectForceId)) {
            return "";
        }
        return getRoomIdPrefix() + "force_" + UserManager.getInstance().getCurrentUser().sectForceId;
    }

    public static String getBattleRoomId() {
        if (UserManager.getInstance().getCurrentUser() == null || ChatServiceController.battleType == -1 || TextUtils.isEmpty(ChatServiceController.battleId)) {
            return "";
        }
        String battleChannelId = getBattleChannelId();
        if (TextUtils.isEmpty(battleChannelId)) {
            return "";
        }
        return getRoomIdPrefix() + "battle_" + battleChannelId;
    }

    public static String getBattleChannelId() {
        if (UserManager.getInstance().getCurrentUser() == null || ChatServiceController.battleType == -1 || TextUtils.isEmpty(ChatServiceController.battleId)) {
            return "";
        }
        return ChatServiceController.battleType + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + ChatServiceController.battleId;
    }

    public static String getBattleCampRoomId() {
        if (UserManager.getInstance().getCurrentUser() == null || ChatServiceController.battleType == -1 || ChatServiceController.battleCampId == -1) {
            return "";
        }
        String battleCampChannelId = getBattleCampChannelId();
        if (TextUtils.isEmpty(battleCampChannelId)) {
            return "";
        }
        return getRoomIdPrefix() + "battleCamp_" + battleCampChannelId;
    }

    public static String getBattleCampChannelId() {
        if (UserManager.getInstance().getCurrentUser() == null || ChatServiceController.battleType == -1 || TextUtils.isEmpty(ChatServiceController.battleId) || ChatServiceController.battleCampId == -1) {
            return "";
        }
        return ChatServiceController.battleType + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + ChatServiceController.battleId + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + ChatServiceController.battleCampId;
    }

    public static String getGameTeamRoomId() {
        TeamInfo teamInfo = ChatServiceController.getTeamInfo();
        if (teamInfo != null && teamInfo.isTeamMode()) {
            return "gameTeam_" + teamInfo.getUuid();
        }
        return "";
    }

    public static String getBattleFieldRoomId() {
        if (ChatServiceController.canJoinDragonRoom()) {
            return ChatServiceController.dragonRoomId;
        }
        if (ChatServiceController.canEnterDragonObserverRoom()) {
            return ChatServiceController.dragonObserverRoomId;
        }
        if (ChatServiceController.isEmpireServer() || ChatServiceController.isMysteriousSeaNew()) {
            return "country_" + UserManager.getInstance().getCurrentUser().serverId;
        }
        if (ChatServiceController.isEatChickenBattle()) {
            return "country_" + UserManager.getInstance().getCurrentUser().serverId + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + UserManager.getInstance().getCurrentUser().worldId;
        }
        return getRoomIdPrefix() + "country_" + UserManager.getInstance().getCurrentUser().serverId;
    }

    private static String getDanmuRoomId() {
        if (ChatServiceController.canEnterDragonObserverRoom()) {
            return ChatServiceController.dragonObserverDanmuRoomId;
        }
        return "";
    }

    public static String getBattleFieldGroup() {
        return (!ChatServiceController.canJoinDragonRoom() && ChatServiceController.canEnterDragonObserverRoom()) ? GROUP_DRAGON_OBSERVER : "country";
    }

    private static int getOriginalCountryId() {
        return UserManager.getInstance().isInBattleField() ? UserManager.getInstance().getCurrentUser().crossFightSrcServerId : UserManager.getInstance().getCurrentUser().serverId;
    }

    private static String getOriginalRoomIdPrefix() {
        if (ChatServiceController.isInnerVersion() || ChatServiceController.getInstance().isUsingDummyHost() || ChatServiceController.isBetaVersion() || !ChatServiceController.isNotTestServer()) {
            return "test_";
        }
        return "";
    }

    public static String getRoomIdPrefix() {
        if (ChatServiceController.isNotTestServer()) {
            if (ChatServiceController.isNotTestServer()) {
                if (ChatServiceController.isInnerVersion() || ChatServiceController.getInstance().isUsingDummyHost() || ChatServiceController.isBetaVersion()) {
                    return "test_";
                }
                return "";
            }
            return "";
        }
        return "test_";
    }

    public void roomGroupCreate(String str, String str2) {
        sendCommand(RoomGroupCmd.ROOMGROUP_CREATE.cmd, "name", str, "members", str2, DBDefinition.CHANNEL_CREATE_SCENCES, 1);
    }

    public void roomGroupCreate(String str, String str2, int i) {
        if (i == 3) {
            ChatDot.dotGroupChatStart();
        }
        sendCommand(RoomGroupCmd.ROOMGROUP_CREATE.cmd, "name", str, "members", str2, DBDefinition.CHANNEL_CREATE_SCENCES, i + "");
    }

    public void roomGroupInvite(String str, String str2) {
        sendCommand(RoomGroupCmd.ROOMGROUP_INVITE.cmd, "roomId", str, "members", str2);
    }

    public void roomGroupModifyName(String str, String str2) {
        sendCommand(RoomGroupCmd.ROOMGROUP_MODIFYNAME.cmd, "roomId", str, "name", str2);
    }

    public void roomGroupKick(String str, String str2) {
        sendCommand(RoomGroupCmd.ROOMGROUP_KICK.cmd, "roomId", str, "members", str2);
    }

    public void roomGroupQuit(String str) {
        sendCommand(RoomGroupCmd.ROOMGROUP_QUIT.cmd, "roomId", str);
    }

    public void roomGroupAll() {
        sendCommand(RoomGroupCmd.ROOMGROUP_ROOMALL.cmd, new Object[0]);
    }

    public void roomGroupSendMsg(String str, String str2, int i, String str3, int i2) {
        roomGroupSendMsg(str, str2, i, str3, i2, null);
    }

    public void roomGroupSendMsg(String str, String str2, int i, String str3, int i2, String[] strArr) {
        if (ECGUtils.formatMessageEnable()) {
            sendMessageCommand("chat.room", str, str2, i, i2, str3, strArr);
            return;
        }
        int i3 = (i == 6 || i == 0) ? 0 : 1;
        if (i == 15) {
            i3 = 2;
        }
        sendCommand("chat.room", "roomId", str, "msg", str2, "type", Integer.valueOf(i3), WebViewActivity.EXTRA_KEY, getExtra(i, str3), "sendTime", Integer.valueOf(i2));
    }

    private JSONObject getExtra(int i, String str) {
        JSONObject jSONObject;
        JSONObject jSONObject2 = null;
        try {
            jSONObject = new JSONObject();
        } catch (Exception e) {
            e = e;
        }
        try {
            jSONObject.put("post", i);
            if (StringUtils.isNotEmpty(str)) {
                jSONObject.put("media", str);
            }
            jSONObject.put("userLang", ConfigManager.getInstance().gameLang);
            return jSONObject;
        } catch (Exception e2) {
            e = e2;
            jSONObject2 = jSONObject;
            LogUtil.printException(e);
            return jSONObject2;
        }
    }

    public void registerChatListener(IChatListener iChatListener) {
        this.mChatListenerRefs.add(new WeakReference<>(iChatListener));
    }

    public void removeChatListener(IChatListener iChatListener) {
        for (int i = 0; i < this.mChatListenerRefs.size(); i++) {
            WeakReference<IChatListener> weakReference = this.mChatListenerRefs.get(i);
            if (weakReference != null && weakReference.get() != null && iChatListener == weakReference.get()) {
                weakReference.clear();
                this.mChatListenerRefs.remove(weakReference);
                return;
            }
        }
    }

    public void notifyChatListener(RoomGroupCmd roomGroupCmd, ChatChannel chatChannel, MsgItem msgItem) {
        IChatListener iChatListener;
        for (int i = 0; i < this.mChatListenerRefs.size(); i++) {
            WeakReference<IChatListener> weakReference = this.mChatListenerRefs.get(i);
            if (weakReference != null && weakReference.get() != null && (iChatListener = weakReference.get()) != null) {
                iChatListener.onReceiveChatCmd(roomGroupCmd, chatChannel, msgItem);
            }
        }
        MessageWrapper.getInstance().onReceive(chatChannel);
    }

    private void sendMessageCommand(String str, String str2, int i, String str3, int i2, int i3, String str4) {
        sendMessageCommand(str, str2, i, str3, i2, i3, str4, null, null);
    }

    private void sendMessageCommand(String str, String str2, int i, String str3, int i2, int i3, String str4, String[] strArr) {
        sendMessageCommand(str, str2, i, str3, i2, i3, str4, null, strArr);
    }

    private void sendMessageCommand(String str, String str2, int i, String str3, int i2, int i3, String str4, String str5, String[] strArr) {
        sendMessageCommand(str, str2, str3, MessageUtils.getMessageType(i2), i3, MessageUtils.getMessageExtra(i, i2, str4, str5, strArr), MessageUtils.getMessageExtraRoomId(i), MessageUtils.getMessageGroup(i));
    }

    public void sendMessageCommand(String str, int i, String str2, int i2, int i3, JSONObject jSONObject) {
        sendMessageCommand(str, MessageUtils.getMessageRoomId(i), str2, MessageUtils.getMessageType(i2), i3, jSONObject, (String) null, (String) null);
    }

    private void sendMessageCommand(String str, String str2, String str3, int i, int i2, String str4, String[] strArr) {
        sendMessageCommand(str, str2, str3, MessageUtils.getMessageType(i), i2, MessageUtils.getMessageExtra(-1, i, str4, null, strArr), (String) null, (String) null);
    }

    public void sendMessageCommand(String str, String str2, String str3, int i, int i2, JSONObject jSONObject, String str4, String str5) {
        HashMap map = new HashMap();
        map.put("roomId", str2);
        map.put("msg", str3);
        map.put("type", Integer.valueOf(i));
        map.put("sendTime", Integer.valueOf(i2));
        map.put(WebViewActivity.EXTRA_KEY, jSONObject);
        if (StringUtils.isNotEmpty(str4)) {
            map.put("extraRoom", str4);
        }
        if (StringUtils.isNotEmpty(str5)) {
            map.put("group", str5);
        }
        dotSendMessageStart(str, str2, i2);
        sendMessageCommand(str, map);
    }

    public void sendMessageCommand(String str, String str2, String str3, int i, int i2, int i3, JSONObject jSONObject) {
        HashMap map = new HashMap();
        map.put("uid", str2);
        map.put("msg", str3);
        map.put("type", Integer.valueOf(i2));
        map.put("post", Integer.valueOf(i));
        map.put("sendTime", Integer.valueOf(i3));
        if (jSONObject != null) {
            map.put(WebViewActivity.EXTRA_KEY, jSONObject);
        }
        sendMessageCommand(str, map);
    }

    public void sendRoomMessage(String str, String str2, int i, JSONObject jSONObject) {
        sendMessageCommand("chat.room", str, str2, 0, i, jSONObject, (String) null, (String) null);
    }

    public void sendMessageCommand(String str, Map<String, Object> map) {
        try {
            if (isConnected()) {
                IWebSocketStatusListener iWebSocketStatusListener = this.statusListener;
                if (iWebSocketStatusListener != null) {
                    iWebSocketStatusListener.onConsoleOutput("send: " + str);
                }
                JSONObject jSONObject = new JSONObject();
                for (Map.Entry<String, Object> entry : map.entrySet()) {
                    jSONObject.put(entry.getKey(), entry.getValue());
                }
                actualSendCommand(str, jSONObject);
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public void singleChatSendMessageToUser(String str, String str2, String str3) {
        JSONObject jSONObject;
        try {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
            if (!StringUtils.isEmpty(str2)) {
                jSONObject = new JSONObject(str2);
                jSONObject.put("userLang", ConfigManager.getInstance().gameLang);
            } else {
                jSONObject = new JSONObject();
                jSONObject.put("userLang", ConfigManager.getInstance().gameLang);
            }
            int currentTime = TimeManager.getInstance().getCurrentTime();
            ChannelManager.getInstance().getChannel(2, str);
            sendMessageCommand("chat.user", str, str3, 500, 1, currentTime, jSONObject);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public void deleteUserMessage(String str, int i) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("UserIdd is null!");
            }
            SDKLog.d(TAG, "deleteUserMessage userId:" + str + ", userType:" + i);
            HashMap map = new HashMap();
            map.put("userId", str);
            map.put("userType", Integer.valueOf(i));
            map.put("sendTime", Integer.valueOf(TimeManager.getInstance().getCurrentTime()));
            sendMessageCommand(CHAT_USER_MSG_DELETE, map);
        } catch (Exception e) {
            SDKLog.e(TAG, "deleteUserMessage err:", e);
        }
    }

    public void deleteRoomMessage(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("RoomId is null!");
            }
            SDKLog.d(TAG, "deleteRoomMessage roomId:" + str);
            HashMap map = new HashMap();
            map.put("channelId", str);
            map.put("sendTime", Integer.valueOf(TimeManager.getInstance().getCurrentTime()));
            sendMessageCommand(CHAT_ROOM_MSG_DELETE, map);
        } catch (Exception e) {
            SDKLog.e(TAG, "deleteRoomMessage err:", e);
        }
    }

    public static String getAppId() {
        return ECGNativeJniAdapter.isVnAuditVersion() ? VN_AUDIT_APP_ID : "100001";
    }

    public void sendMessage(String str) {
        if (isConnected()) {
            String str2 = String.format("%s: %s", "json", str);
            LogUtil.printVariables(4, LogUtil.TAG_WS_SEND, str2);
            this.statusListener.onConsoleOutput(str2);
            this.client.send(str);
        }
    }

    public int getState() {
        try {
            WsClient wsClient = this.client;
            if (wsClient == null) {
                return -1;
            }
            ReadyState readyState = wsClient.getReadyState();
            if (ReadyState.NOT_YET_CONNECTED == readyState) {
                return 0;
            }
            if (ReadyState.OPEN == readyState) {
                return 2;
            }
            if (ReadyState.CLOSING == readyState) {
                return 3;
            }
            return ReadyState.CLOSED == readyState ? 4 : -1;
        } catch (Exception unused) {
            return -1;
        }
    }

    private void dotSendMessageStart(String str, String str2, int i) {
        if (TextUtils.isEmpty(this.mDotCommand)) {
            this.mDotCommand = str;
            this.mDotRoomId = str2;
            this.mDotSendTime = i;
            this.mDotStartTime = System.currentTimeMillis();
        }
    }

    private void dotSendMessageEnd(String str, String str2, String str3, String str4) {
        String str5;
        try {
            String str6 = this.mDotCommand;
            if (str6 != null && str6.equals(str) && (str5 = this.mDotRoomId) != null && str5.equals(str2)) {
                if ((this.mDotSendTime + "").equals(str3)) {
                    ChatDot.chatDotSendMessage(System.currentTimeMillis() - this.mDotStartTime, str2, null);
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "dotSendMessageEnd err:", e);
        }
    }
}
