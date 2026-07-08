package com.elex.chatservice.model;

import android.text.TextUtils;
import android.util.Base64;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.ChatUserManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.chatservice.util.DESUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.MathUtil;
import com.elex.chatservice.util.SharePreferenceUtil;
import java.io.UnsupportedEncodingException;
import java.security.InvalidAlgorithmParameterException;
import java.security.InvalidKeyException;
import java.security.NoSuchAlgorithmException;
import java.security.spec.InvalidKeySpecException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.TimerTask;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import javax.crypto.BadPaddingException;
import javax.crypto.IllegalBlockSizeException;
import javax.crypto.NoSuchPaddingException;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class UserManager {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private static final String ACCOUNT_DESTROYED_USER_LIST_URL = " https://cok-chat-cdn-service.elex-tech.net/player/destroyed_list";
    public static final int BAN_LIST = 2;
    public static final int BAN_NOTICE_LIST = 6;
    public static final int BLOCK_LIST = 1;
    private static final int GET_USER_INFO_UID_COUNT = 20;
    public static final String LAST_DESTROYED_ACCOUNT_UPDATE_TIME = "last_destroyed_account_update_time";
    public static final int NOTIFY_USERINFO_TYPE_ALLIANCE = 0;
    public static final int NOTIFY_USERINFO_TYPE_FRIEND = 1;
    public static final int REPORT_CONTETN_LIST = 4;
    public static final int REPORT_LIST = 3;
    public static final int REPORT_TRANSLATION_LIST = 5;
    private static final String TAG = "UserManager";
    private static final String USER_DESTROYED_PREFIX = "destroy_";
    private static final String USER_SPECTOR = "user_spt";
    private List<String> accountDestroyedUsersIds;
    private List<String> allianceCurrentLoadUid;
    public ConcurrentHashMap<String, UserInfo> allianceMemberInfoMap;
    private HashMap<String, ArrayList<UserInfo>> allianceMemberMap;
    private ArrayList<String> banNoticeUidList;
    private ArrayList<String> banUidList;
    private ArrayList<String> blockUidList;
    private List<UserInfo> countryCurrentLoadUser;
    private MailInfo currentMail;
    private String currentUserId;
    private ExecutorService executorService;
    private CopyOnWriteArrayList<String> fechingUids;
    private HashMap<String, UserInfo> friendApplicationMap;
    private HashMap<String, UserInfo> friendMemberMap;
    private long lastAddUidTime;
    private long lastCallSuccessTime;
    private long lastCallTime;
    public HashMap<String, UserInfo> nonAllianceMemberInfoMap;
    private Map<String, String> officerMap;
    private CopyOnWriteArrayList<String> queueUids;
    private HashMap<String, Integer> rankMap;
    private ArrayList<MsgItem> reportContentList;
    private ArrayList<MsgItem> reportContentTranslationList;
    private ArrayList<String> reportUidList;
    private ScheduledExecutorService service;
    private HashMap<String, UserInfo> starFriendMemberMap;
    private CopyOnWriteArrayList<String> unknownUids;
    private CopyOnWriteArrayList<UserInfo> userList;

    private UserManager() {
        this.lastAddUidTime = 0L;
        this.lastCallSuccessTime = 0L;
        this.lastCallTime = 0L;
        this.fechingUids = new CopyOnWriteArrayList<>();
        this.queueUids = new CopyOnWriteArrayList<>();
        this.unknownUids = new CopyOnWriteArrayList<>();
        this.allianceCurrentLoadUid = null;
        this.countryCurrentLoadUser = null;
        reset();
        this.officerMap = new HashMap();
        this.blockUidList = new ArrayList<>();
        this.executorService = Executors.newSingleThreadExecutor(ThreadFactoryUtils.threadFactory(TAG));
    }

    public void reset() {
        this.banUidList = new ArrayList<>();
        this.banNoticeUidList = new ArrayList<>();
        this.reportUidList = new ArrayList<>();
        this.reportContentList = new ArrayList<>();
        this.reportContentTranslationList = new ArrayList<>();
        this.userList = new CopyOnWriteArrayList<>();
        this.currentMail = new MailInfo();
        this.allianceMemberMap = new HashMap<>();
        this.rankMap = new HashMap<>();
        this.allianceMemberInfoMap = new ConcurrentHashMap<>();
        this.nonAllianceMemberInfoMap = new HashMap<>();
        this.accountDestroyedUsersIds = new ArrayList();
        this.friendMemberMap = new HashMap<>();
        this.allianceCurrentLoadUid = new ArrayList();
        this.countryCurrentLoadUser = new ArrayList();
    }

    private static final class UserManagerHolder {
        static final UserManager instance = new UserManager();

        private UserManagerHolder() {
        }
    }

    public static UserManager getInstance() {
        return UserManagerHolder.instance;
    }

    public String getOfficerName(String str) {
        if (this.officerMap != null && StringUtils.isNotEmpty(str)) {
            if (this.officerMap.containsKey(str)) {
                return this.officerMap.get(str);
            }
            String str2 = (String) JniController.getInstance().excuteJNIMethod("getNameById", new Object[]{str});
            this.officerMap.put(str, str2);
            return str2;
        }
        return "";
    }

    public void init() {
        if (SwitchManager.isEnable(Constant.CHAT_DO_NOT_HANDLE_ACCOUNT_DESTROYED_MESSAGE)) {
            return;
        }
        try {
            List<String> allDestroyedUserIds = getAllDestroyedUserIds();
            if (!allDestroyedUserIds.isEmpty()) {
                this.accountDestroyedUsersIds.addAll(allDestroyedUserIds);
            }
            asyncDestroyedAccountsFromServer();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private synchronized void asyncDestroyedAccountsFromServer() {
        this.executorService.execute(new Runnable() { // from class: com.elex.chatservice.model.UserManager$$ExternalSyntheticLambda3
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m310xb7510a92();
            }
        });
    }

    /* JADX WARN: Removed duplicated region for block: B:35:0x01a8  */
    /* JADX INFO: renamed from: lambda$asyncDestroyedAccountsFromServer$0$com-elex-chatservice-model-UserManager, reason: not valid java name */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    /* synthetic */ void m310xb7510a92() {
        /*
            Method dump skipped, instruction units count: 485
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.UserManager.m310xb7510a92():void");
    }

    public void parseUserInfoArray(final List<HashMap<String, Object>> list) {
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_MSG, new Object[0]);
        runOnExecutorService(new Runnable() { // from class: com.elex.chatservice.model.UserManager$$ExternalSyntheticLambda1
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m311xe02a1074(list);
            }
        });
    }

    /* JADX WARN: Removed duplicated region for block: B:122:0x043b  */
    /* JADX INFO: renamed from: lambda$parseUserInfoArray$1$com-elex-chatservice-model-UserManager, reason: not valid java name */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    /* synthetic */ void m311xe02a1074(java.util.List r38) {
        /*
            Method dump skipped, instruction units count: 1158
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.UserManager.m311xe02a1074(java.util.List):void");
    }

    public void addUser(UserInfo userInfo) {
        if (userInfo == null || isUserExists(userInfo.uid)) {
            return;
        }
        _addUser(userInfo);
        if (userInfo.isDummy) {
            return;
        }
        DBManager.getInstance().insertUser(userInfo);
    }

    public void addCountryLoadUid(String str) {
        List<UserInfo> list;
        if (!StringUtils.isNotEmpty(str) || str.equals(getInstance().getCurrentUserId()) || str.equals(LanguageKeys.NPC_NAME) || str.equals("3000001") || (list = this.countryCurrentLoadUser) == null) {
            return;
        }
        for (UserInfo userInfo : list) {
            if (userInfo != null && StringUtils.isNotEmpty(userInfo.uid) && userInfo.uid.equals(str)) {
                return;
            }
        }
        checkUser(str, "", 0);
        UserInfo user = getUser(str);
        if (user == null || this.countryCurrentLoadUser.contains(user)) {
            return;
        }
        this.countryCurrentLoadUser.add(user);
    }

    public List<UserInfo> getCurrentCountryLoadUser() {
        try {
            checkUser(LanguageKeys.NPC_NAME, "", 0);
            UserInfo user = getUser(LanguageKeys.NPC_NAME);
            if (user != null && !this.countryCurrentLoadUser.contains(user)) {
                this.countryCurrentLoadUser.add(0, user);
            }
        } catch (Exception e) {
            LogUtil.printVariablesWithFuctionName(3, TAG, e.getMessage());
        }
        return this.countryCurrentLoadUser;
    }

    public void resetCountryCurrentLoadUid() {
        List<UserInfo> list = this.countryCurrentLoadUser;
        if (list != null) {
            list.clear();
        }
    }

    public void runOnExecutorService(Runnable runnable) {
        try {
            LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_MSG, "executorService.isShutdown() ", Boolean.valueOf(this.executorService.isShutdown()));
            if (runnable != null) {
                if (this.executorService.isShutdown()) {
                    new Thread(runnable).start();
                } else {
                    this.executorService.execute(runnable);
                }
            }
        } catch (Throwable th) {
            LogUtil.printVariablesWithFuctionName(3, TAG, th.getMessage());
        }
    }

    public void addAllianceLoadUid(String str) {
        List<String> list;
        if (!StringUtils.isNotEmpty(str) || str.equals(getInstance().getCurrentUserId()) || (list = this.allianceCurrentLoadUid) == null || list.size() <= 0 || this.allianceCurrentLoadUid.contains(str)) {
            return;
        }
        this.allianceCurrentLoadUid.add(str);
    }

    public List<String> getCurrentAllianceLoadUid() {
        return this.allianceCurrentLoadUid;
    }

    public void resetAllianceCurrentLoadUid() {
        List<String> list = this.allianceCurrentLoadUid;
        if (list != null) {
            list.clear();
        }
    }

    private void _addUser(UserInfo userInfo) {
        if (userInfo == null) {
            return;
        }
        this.userList.add(userInfo);
    }

    public void updateUser(UserInfo userInfo) {
        if (userInfo == null) {
            return;
        }
        for (int i = 0; i < this.userList.size(); i++) {
            if (userInfo.uid.equals(this.userList.get(i).uid)) {
                this.userList.set(i, userInfo);
            }
        }
        DBManager.getInstance().updateUser(userInfo);
    }

    public boolean isUserExists(String str) {
        for (int i = 0; i < this.userList.size(); i++) {
            if (str.equals(this.userList.get(i).uid)) {
                return true;
            }
        }
        return false;
    }

    public UserInfo getUser(String str) {
        if (TextUtils.isEmpty(str)) {
            return null;
        }
        for (int i = 0; i < this.userList.size(); i++) {
            try {
                UserInfo userInfo = this.userList.get(i);
                if (userInfo != null && str.equals(userInfo.uid)) {
                    return userInfo;
                }
            } catch (Exception e) {
                LogUtil.printVariablesWithFuctionName(3, TAG, e.getMessage());
            }
        }
        UserInfo user = DBManager.getInstance().getUser(str);
        if (user != null) {
            _addUser(user);
        }
        return user;
    }

    public void setCurrentUserId(String str) {
        if (StringUtils.isEmpty(str)) {
            return;
        }
        this.currentUserId = str;
    }

    public String getCurrentUserId() {
        return this.currentUserId;
    }

    public UserInfo getCurrentUser() {
        if (!StringUtils.isEmpty(this.currentUserId)) {
            UserInfo user = getUser(this.currentUserId);
            if (user == null) {
                user = new UserInfo();
                user.uid = this.currentUserId;
                addUser(user);
            }
            if (!SwitchUtils.userInitDisable) {
                user.cityLevel = ChatServiceController.currentMainCityLevel;
                user.lordLevel = ChatServiceController.currentLevel;
            }
            return user;
        }
        LogUtil.trackMessage("UserManager.getCurrentUser() currentUserId is empty");
        return null;
    }

    /* JADX INFO: renamed from: lambda$updateCurrentUser$2$com-elex-chatservice-model-UserManager, reason: not valid java name */
    /* synthetic */ void m312x869509df() {
        DBManager.getInstance().updateUser(getCurrentUser());
    }

    public void updateCurrentUser() {
        new Thread(new Runnable() { // from class: com.elex.chatservice.model.UserManager$$ExternalSyntheticLambda2
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m312x869509df();
            }
        }).start();
    }

    public boolean isCurrentUserInAlliance() {
        return getCurrentUser() != null && StringUtils.isNotEmpty(getCurrentUser().allianceId);
    }

    public MailInfo getCurrentMail() {
        return this.currentMail;
    }

    public void addRestrictUser(String str, int i) {
        ArrayList<String> arrayList;
        ArrayList<String> arrayList2;
        ArrayList<String> arrayList3;
        ArrayList<String> arrayList4;
        if (isInRestrictList(str, i)) {
            return;
        }
        if (i == 1 && (arrayList4 = this.blockUidList) != null) {
            arrayList4.add(str);
            return;
        }
        if (i == 2 && (arrayList3 = this.banUidList) != null) {
            arrayList3.add(str);
            return;
        }
        if (i == 3 && (arrayList2 = this.reportUidList) != null) {
            arrayList2.add(str);
        } else {
            if (i != 6 || (arrayList = this.banNoticeUidList) == null) {
                return;
            }
            arrayList.add(str);
        }
    }

    public String getShieldSql() {
        ArrayList<String> arrayList = this.blockUidList;
        if (arrayList == null || arrayList.size() <= 0) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < this.blockUidList.size(); i++) {
            String str = this.blockUidList.get(i);
            if (StringUtils.isNotEmpty(str)) {
                sb.append(" AND UserID <> ");
                sb.append(str);
            }
        }
        return sb.toString();
    }

    public void addReportContent(MsgItem msgItem, int i) {
        if (isInReportContentList(msgItem, i)) {
            return;
        }
        if (i == 4) {
            this.reportContentList.add(msgItem);
        } else {
            this.reportContentTranslationList.add(msgItem);
        }
    }

    public void removeRestrictUser(String str, int i) {
        if (i == 1) {
            for (int size = this.blockUidList.size() - 1; size >= 0; size--) {
                if (this.blockUidList.get(size).equals(str)) {
                    this.blockUidList.remove(size);
                }
            }
            return;
        }
        if (i == 2) {
            for (int size2 = this.banUidList.size() - 1; size2 >= 0; size2--) {
                if (this.banUidList.get(size2).equals(str)) {
                    this.banUidList.remove(size2);
                }
            }
            return;
        }
        if (i == 6) {
            for (int size3 = this.banNoticeUidList.size() - 1; size3 >= 0; size3--) {
                if (this.banNoticeUidList.get(size3).equals(str)) {
                    this.banNoticeUidList.remove(size3);
                }
            }
        }
    }

    public boolean isInReportContentList(MsgItem msgItem, int i) {
        ArrayList<MsgItem> arrayList;
        ArrayList<MsgItem> arrayList2;
        if (i == 4 && (arrayList2 = this.reportContentList) != null && arrayList2.contains(msgItem)) {
            return true;
        }
        return i == 5 && (arrayList = this.reportContentTranslationList) != null && arrayList.contains(msgItem);
    }

    public boolean isInRestrictList(String str, int i) {
        if (i == 1) {
            for (int i2 = 0; i2 < this.blockUidList.size(); i2++) {
                if (this.blockUidList.get(i2).equals(str)) {
                    return true;
                }
            }
        } else if (i == 2) {
            for (int i3 = 0; i3 < this.banUidList.size(); i3++) {
                if (this.banUidList.get(i3).equals(str)) {
                    return true;
                }
            }
        } else if (i == 6) {
            for (int i4 = 0; i4 < this.banNoticeUidList.size(); i4++) {
                if (this.banNoticeUidList.get(i4).equals(str)) {
                    return true;
                }
            }
        } else if (i == 3) {
            for (int i5 = 0; i5 < this.reportUidList.size(); i5++) {
                if (this.reportUidList.get(i5).equals(str)) {
                    return true;
                }
            }
        }
        return false;
    }

    public static void checkUser(String str, String str2, int i) {
        UserInfo user = getInstance().getUser(str);
        boolean z = user != null && i > 0 && i > user.lastUpdateTime;
        if (user == null || ((z && !user.uid.equals(getInstance().getCurrentUserId())) || user.lang == null)) {
            if (user != null && !ChatServiceController.getInstance().isUsingDummyHost()) {
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "uid", str, "user", user, "updateTime", Integer.valueOf(i), "user.lastUpdateTime", Integer.valueOf(user.lastUpdateTime), "isOld", Boolean.valueOf(z));
            } else if (!ChatServiceController.getInstance().isUsingDummyHost()) {
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "uid", str, "user", user, "updateTime", Integer.valueOf(i), "isOld", Boolean.valueOf(z));
            }
            if (user == null) {
                UserInfo userInfo = new UserInfo(str);
                if (StringUtils.isNotEmpty(str2)) {
                    userInfo.userName = str2;
                }
                getInstance().addUser(userInfo);
            }
            ArrayList<String> arrayList = new ArrayList<>();
            if (StringUtils.isNumeric(str) && !str.equals(LanguageKeys.NPC_NAME)) {
                arrayList.add(str);
            }
            getInstance().getMultiUserInfo(arrayList);
        }
    }

    private static String array2Str(CopyOnWriteArrayList<String> copyOnWriteArrayList) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < copyOnWriteArrayList.size(); i++) {
            try {
                if (i > 0) {
                    sb.append(",");
                }
                sb.append(copyOnWriteArrayList.get(i));
            } catch (Exception e) {
                SDKLog.e(TAG, "UserManager chat array2Str:" + e.getMessage());
            }
        }
        return sb.toString();
    }

    private synchronized void getMultiUserInfo(ArrayList<String> arrayList) {
        if (ChatServiceController.getInstance().isUsingDummyHost()) {
            return;
        }
        synchronized (this) {
            boolean z = false;
            for (int i = 0; i < arrayList.size(); i++) {
                String str = arrayList.get(i);
                if (!this.fechingUids.contains(str) && !this.queueUids.contains(str) && !this.unknownUids.contains(str)) {
                    this.queueUids.add(str);
                    this.lastAddUidTime = System.currentTimeMillis();
                    z = true;
                }
            }
            if (z && this.service == null) {
                startTimer();
            }
        }
    }

    private synchronized void startTimer() {
        if (this.service != null) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, new Object[0]);
        this.service = Executors.newSingleThreadScheduledExecutor(ThreadFactoryUtils.threadFactory("UserManager-Timer"));
        this.service.scheduleWithFixedDelay(new TimerTask() { // from class: com.elex.chatservice.model.UserManager.1
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                try {
                    UserManager.this.checkUidQueue();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        }, 100L, 10000L, TimeUnit.MILLISECONDS);
    }

    private boolean isQueueClear() {
        return this.queueUids.size() == 0 && this.fechingUids.size() == 0;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public synchronized void checkUidQueue() {
        if (isQueueClear()) {
            return;
        }
        synchronized (this) {
            long jCurrentTimeMillis = System.currentTimeMillis();
            if (jCurrentTimeMillis - this.lastAddUidTime > 500 && (!isCalling() || isLastCallTimeOut())) {
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "now", Long.valueOf(jCurrentTimeMillis), "lastAddUidTime", Long.valueOf(this.lastAddUidTime), "lastCallSuccessTime", Long.valueOf(this.lastCallSuccessTime), "lastCallTime", Long.valueOf(this.lastCallTime));
                callJNI();
            }
        }
    }

    private boolean isCalling() {
        return this.lastCallSuccessTime - System.currentTimeMillis() > 0;
    }

    private boolean isLastCallTimeOut() {
        return this.lastCallTime > 0 && System.currentTimeMillis() - this.lastCallTime > 8000;
    }

    private synchronized void callJNI() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "fechingUids", array2Str(this.fechingUids), "queueUids", array2Str(this.queueUids));
        if (this.fechingUids.size() > 0 && isCalling() && isLastCallTimeOut()) {
            LogUtil.trackMessage("超时：fechingUids is not empty");
            LogUtil.printVariablesWithFuctionName(5, LogUtil.TAG_MSG, "超时：fechingUids is not empty");
        }
        int iMin = Math.min(this.queueUids.size(), 20 - this.fechingUids.size());
        for (int i = 0; i < iMin; i++) {
            this.fechingUids.add(this.queueUids.remove(0));
        }
        String membersString = getMembersString(this.fechingUids);
        LogUtil.printVariables(4, LogUtil.TAG_MSG, "fechingUidsNew", array2Str(this.fechingUids), "queueUidsNew", array2Str(this.queueUids));
        JniController.getInstance().excuteJNIVoidMethod("getMultiUserInfo", new Object[]{membersString});
    }

    private static String getMembersString(CopyOnWriteArrayList<String> copyOnWriteArrayList) {
        StringBuilder sb = new StringBuilder();
        if (copyOnWriteArrayList == null) {
            return sb.toString();
        }
        int i = 0;
        while (i < copyOnWriteArrayList.size()) {
            try {
                sb.append(i > 0 ? AESEncryptionHelper.SEPARATOR : "");
                sb.append(copyOnWriteArrayList.get(i));
            } catch (Exception e) {
                LogUtil.printException(e);
            }
            i++;
        }
        return sb.toString();
    }

    public synchronized void onServerActualCalled() {
        this.lastCallTime = System.currentTimeMillis();
        this.lastCallSuccessTime = System.currentTimeMillis() * 2;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "fechingUids", array2Str(this.fechingUids), "queueUids", array2Str(this.queueUids));
    }

    public synchronized void onReceiveUserInfo(Object[] objArr) {
        if (objArr == null) {
            return;
        }
        synchronized (this) {
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, new Object[0]);
            for (Object obj : objArr) {
                UserInfo userInfo = (UserInfo) obj;
                LogUtil.printVariables(4, LogUtil.TAG_MSG, "uid", userInfo.uid);
                if (this.friendMemberMap.containsKey(userInfo.uid)) {
                    putFriendMemberInMap(userInfo);
                }
                if (this.allianceMemberInfoMap.containsKey(userInfo.uid)) {
                    putChatRoomMemberInMap(userInfo);
                }
                userInfo.initNullField();
                UserInfo user = getUser(userInfo.uid);
                removeFromFechList(userInfo.uid);
                if (user == null) {
                    LogUtil.trackMessage("onReceiveUserInfo(): oldUser is null (impossible): " + userInfo.uid);
                    LogUtil.printVariablesWithFuctionName(5, LogUtil.TAG_MSG, "oldUser is null (impossible):" + userInfo.uid);
                    addUser(userInfo);
                } else if (user.isDummy || userInfo.lastUpdateTime > user.lastUpdateTime || (user.lang == null && userInfo.lang != null)) {
                    updateUser(userInfo);
                } else {
                    LogUtil.trackMessage("onReceiveUserInfo(): user is not newer: " + userInfo.uid);
                    LogUtil.printVariablesWithFuctionName(5, LogUtil.TAG_MSG, "user is not newer:" + userInfo.uid);
                    LogUtil.printVariables(5, LogUtil.TAG_MSG, "compare user:\n" + LogUtil.compareObjects(new Object[]{user, userInfo}));
                }
            }
            loopFechUserInfo();
        }
    }

    public void removeFromFechList(String str) {
        CopyOnWriteArrayList<String> copyOnWriteArrayList = this.fechingUids;
        if (copyOnWriteArrayList != null) {
            copyOnWriteArrayList.remove(str);
        }
    }

    public void loopFechUserInfo() {
        if (this.fechingUids.size() > 0) {
            LogUtil.trackMessage("取不到：fechingUids is not empty");
            LogUtil.printVariablesWithFuctionName(5, LogUtil.TAG_MSG, "取不到：", array2Str(this.fechingUids));
            for (int i = 0; i < this.fechingUids.size(); i++) {
                this.unknownUids.add(this.fechingUids.get(i));
                LogUtil.printVariables(5, LogUtil.TAG_MSG, this.fechingUids.get(i));
            }
            this.fechingUids.clear();
        }
        this.lastCallSuccessTime = System.currentTimeMillis();
        this.lastAddUidTime = System.currentTimeMillis();
        ChatServiceController.getInstance().notifyUserDataChanged();
    }

    public void onReceiveSearchUserInfo(Object[] objArr) {
        if (objArr == null) {
            return;
        }
        final ArrayList arrayList = new ArrayList();
        ArrayList<String> selctedMemberArr = getSelctedMemberArr(false);
        for (Object obj : objArr) {
            UserInfo userInfo = (UserInfo) obj;
            if (!selctedMemberArr.contains(userInfo.uid)) {
                arrayList.add(userInfo);
                putChatRoomMemberInMap(userInfo);
                userInfo.initNullField();
                UserInfo user = getUser(userInfo.uid);
                if (user == null) {
                    addUser(userInfo);
                } else if (user.isDummy || userInfo.lastUpdateTime > user.lastUpdateTime || (user.lang == null && userInfo.lang != null)) {
                    updateUser(userInfo);
                    ChatServiceController.getInstance().notifyUserDataChanged();
                }
            }
        }
        ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.model.UserManager$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                UserManager.lambda$onReceiveSearchUserInfo$3(arrayList);
            }
        });
    }

    static /* synthetic */ void lambda$onReceiveSearchUserInfo$3(ArrayList arrayList) {
        try {
            if (ChatServiceController.getMemberSelectorFragment() != null) {
                ChatServiceController.getMemberSelectorFragment().refreshSearchListData(arrayList);
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public void putNonAllianceInMap(UserInfo userInfo) {
        if (userInfo == null) {
            return;
        }
        this.nonAllianceMemberInfoMap.put(userInfo.uid, userInfo);
    }

    public void putDestroyedUserInfo(Long l, List<String> list) throws BadPaddingException, NoSuchPaddingException, InvalidKeySpecException, IllegalBlockSizeException, NoSuchAlgorithmException, InvalidKeyException, UnsupportedEncodingException, InvalidAlgorithmParameterException {
        if (list.isEmpty()) {
            return;
        }
        for (String str : list) {
            if (!this.accountDestroyedUsersIds.contains(str)) {
                this.accountDestroyedUsersIds.add(str);
            }
        }
        updateAccountDestroyedUserToSP(l, this.accountDestroyedUsersIds);
    }

    private void updateAccountDestroyedUserToSP(Long l, List<String> list) throws BadPaddingException, NoSuchPaddingException, InvalidKeySpecException, IllegalBlockSizeException, NoSuchAlgorithmException, InvalidKeyException, InvalidAlgorithmParameterException {
        if (list == null || list.isEmpty()) {
            return;
        }
        String mD5Str = TranslateHelper.MD5.getMD5Str(USER_DESTROYED_PREFIX + l);
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < list.size(); i++) {
            if (i == 0) {
                sb.append(list.get(i));
            } else {
                sb.append(USER_SPECTOR);
                sb.append(list.get(i));
            }
        }
        SDKLog.d(TAG, "DES加密前:" + ((Object) sb));
        String strEncodeToString = Base64.encodeToString(DESUtil.encode(sb.toString()), 0);
        SDKLog.d(TAG, "DES加密后:" + strEncodeToString);
        if (SharePreferenceUtil.setPreferenceStringWithResult(ChatServiceController.hostActivity, mD5Str, strEncodeToString)) {
            long sharePreferenceLong = SharePreferenceUtil.getSharePreferenceLong(ChatServiceController.hostActivity, LAST_DESTROYED_ACCOUNT_UPDATE_TIME, 0L);
            SharePreferenceUtil.setSettingLong(ChatServiceController.hostActivity, LAST_DESTROYED_ACCOUNT_UPDATE_TIME, l.longValue());
            SharePreferenceUtil.removeSetting(ChatServiceController.hostActivity, TranslateHelper.MD5.getMD5Str(USER_DESTROYED_PREFIX + sharePreferenceLong));
        }
    }

    private List<String> getAllDestroyedUserIds() throws BadPaddingException, NoSuchPaddingException, InvalidKeySpecException, IllegalBlockSizeException, NoSuchAlgorithmException, InvalidKeyException {
        ArrayList arrayList = new ArrayList();
        long sharePreferenceLong = SharePreferenceUtil.getSharePreferenceLong(ChatServiceController.hostActivity, LAST_DESTROYED_ACCOUNT_UPDATE_TIME, 0L);
        if (sharePreferenceLong == 0) {
            return arrayList;
        }
        String sharePreferenceString = SharePreferenceUtil.getSharePreferenceString(ChatServiceController.hostActivity, TranslateHelper.MD5.getMD5Str(USER_DESTROYED_PREFIX + sharePreferenceLong), "");
        if (!TextUtils.isEmpty(sharePreferenceString)) {
            SDKLog.d(TAG, "DES解密前:" + sharePreferenceString);
            String str = new String(DESUtil.decode(Base64.decode(sharePreferenceString, 0)));
            SDKLog.d(TAG, "DES解密后:".concat(str));
            for (String str2 : str.split(USER_SPECTOR)) {
                if (!arrayList.contains(str2)) {
                    arrayList.add(str2);
                }
            }
        }
        return arrayList;
    }

    public void putAllianceInMap(UserInfo userInfo) {
        if (userInfo == null) {
            return;
        }
        this.allianceMemberInfoMap.put(userInfo.uid, userInfo);
        if (userInfo.allianceRank > 0) {
            String rankLang = getRankLang(userInfo.allianceRank);
            this.rankMap.put(rankLang, Integer.valueOf(userInfo.allianceRank));
            resetAllianceRank(rankLang);
            ArrayList<UserInfo> arrayList = this.allianceMemberMap.get(rankLang);
            if (arrayList != null) {
                for (int i = 0; i < arrayList.size(); i++) {
                    UserInfo userInfo2 = arrayList.get(i);
                    if (userInfo2.uid.equals(userInfo.uid)) {
                        ((ArrayList) Objects.requireNonNull(this.allianceMemberMap.get(rankLang))).remove(userInfo2);
                        ((ArrayList) Objects.requireNonNull(this.allianceMemberMap.get(rankLang))).add(userInfo);
                        return;
                    }
                }
            }
            ((ArrayList) Objects.requireNonNull(this.allianceMemberMap.get(rankLang))).add(userInfo);
        }
    }

    public void putChatRoomMemberInMap(UserInfo userInfo) {
        if (getInstance().getCurrentUser() == null) {
            return;
        }
        int i = userInfo.allianceRank;
        String str = userInfo.uid;
        String str2 = getInstance().getCurrentUser().allianceId;
        if (str2 != null && str2.equals(userInfo.allianceId)) {
            this.allianceMemberInfoMap.put(str, userInfo);
            if (i > 0) {
                String rankLang = getRankLang(i);
                this.rankMap.put(rankLang, Integer.valueOf(i));
                resetAllianceRank(rankLang);
                ArrayList<UserInfo> arrayList = this.allianceMemberMap.get(rankLang);
                if (arrayList != null) {
                    for (int i2 = 0; i2 < arrayList.size(); i2++) {
                        UserInfo userInfo2 = arrayList.get(i2);
                        if (userInfo2.uid.equals(userInfo.uid)) {
                            ((ArrayList) Objects.requireNonNull(this.allianceMemberMap.get(rankLang))).remove(userInfo2);
                            ((ArrayList) Objects.requireNonNull(this.allianceMemberMap.get(rankLang))).add(userInfo);
                            return;
                        }
                    }
                }
                ((ArrayList) Objects.requireNonNull(this.allianceMemberMap.get(rankLang))).add(userInfo);
                return;
            }
            return;
        }
        putNonAllianceInMap(userInfo);
    }

    public boolean containAllianceInMap(String str) {
        return this.allianceMemberInfoMap.contains(str);
    }

    public boolean containFriendMemberInMap(String str) {
        return this.friendMemberMap.containsKey(str);
    }

    public void putFriendMemberInMap(UserInfo userInfo) {
        if (userInfo == null) {
            return;
        }
        this.friendMemberMap.put(userInfo.uid, userInfo);
    }

    public String getRankLang(int i) {
        if (i == 1) {
            return LanguageManager.getLangByKey(LanguageKeys.TITLE_RANK1);
        }
        if (i == 2) {
            return LanguageManager.getLangByKey(LanguageKeys.TITLE_RANK2);
        }
        if (i == 3) {
            return LanguageManager.getLangByKey(LanguageKeys.TITLE_RANK3);
        }
        if (i == 4) {
            return LanguageManager.getLangByKey(LanguageKeys.TITLE_RANK4);
        }
        if (i != 5) {
            return "";
        }
        return LanguageManager.getLangByKey(LanguageKeys.TITLE_RANK5);
    }

    private void resetAllianceRank(String str) {
        if (this.allianceMemberMap.containsKey(str)) {
            return;
        }
        this.allianceMemberMap.put(str, new ArrayList<>());
    }

    public void clearAllianceMember() {
        HashMap<String, ArrayList<UserInfo>> map = this.allianceMemberMap;
        if (map != null) {
            map.clear();
        }
        ConcurrentHashMap<String, UserInfo> concurrentHashMap = this.allianceMemberInfoMap;
        if (concurrentHashMap != null) {
            concurrentHashMap.clear();
        }
        HashMap<String, Integer> map2 = this.rankMap;
        if (map2 != null) {
            map2.clear();
        }
    }

    public List<UserInfo> getAllianceMember() {
        ArrayList arrayList = new ArrayList();
        ConcurrentHashMap<String, UserInfo> concurrentHashMap = this.allianceMemberInfoMap;
        if (concurrentHashMap != null) {
            concurrentHashMap.values();
            for (UserInfo userInfo : this.allianceMemberInfoMap.values()) {
                if (userInfo != null && !userInfo.uid.equals(getInstance().getCurrentUserId())) {
                    arrayList.add(userInfo);
                }
            }
        }
        return arrayList;
    }

    public Set<String> getAllianceMemberUids() {
        ConcurrentHashMap<String, UserInfo> concurrentHashMap = this.allianceMemberInfoMap;
        if (concurrentHashMap != null) {
            return concurrentHashMap.keySet();
        }
        return null;
    }

    public List<UserInfo> getAllianceAtMemberList() {
        return getAllianceMember();
    }

    public void clearFriendMember() {
        HashMap<String, UserInfo> map = this.friendMemberMap;
        if (map != null) {
            map.clear();
        }
    }

    public void clearNonAllianceMember() {
        HashMap<String, UserInfo> map = this.nonAllianceMemberInfoMap;
        if (map != null) {
            map.clear();
        }
    }

    public void clearDestroyedUserMap() {
        List<String> list = this.accountDestroyedUsersIds;
        if (list != null) {
            list.clear();
        }
    }

    public HashMap<String, ArrayList<UserInfo>> getChatRoomMemberMap() {
        return this.allianceMemberMap;
    }

    public ConcurrentHashMap<String, UserInfo> getChatRoomMemberInfoMap() {
        return this.allianceMemberInfoMap;
    }

    public HashMap<String, UserInfo> getNonAllianceMemberInfoMap() {
        return this.nonAllianceMemberInfoMap;
    }

    public List<String> getAccountDestroyedUserIds() {
        return this.accountDestroyedUsersIds;
    }

    public HashMap<String, Integer> getRankMap() {
        return this.rankMap;
    }

    public boolean isMoreThanOneMember() {
        boolean z;
        Set<String> setKeySet = this.allianceMemberMap.keySet();
        if (setKeySet.size() > 1) {
            return true;
        }
        if (setKeySet.size() != 1) {
            return false;
        }
        Iterator<String> it = setKeySet.iterator();
        while (true) {
            while (it.hasNext()) {
                z = ((ArrayList) Objects.requireNonNull(this.allianceMemberMap.get(it.next()))).size() > 1;
            }
            return z;
        }
    }

    public String createUidStr(ArrayList<String> arrayList) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < arrayList.size(); i++) {
            if (!arrayList.get(i).equals("")) {
                if (!sb.toString().equals("")) {
                    sb.append(AESEncryptionHelper.SEPARATOR);
                    sb.append(arrayList.get(i));
                } else {
                    sb = new StringBuilder(arrayList.get(i));
                }
            }
        }
        return sb.toString();
    }

    public String getUidStr(ArrayList<String> arrayList) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < arrayList.size(); i++) {
            if (!TextUtils.isEmpty(arrayList.get(i))) {
                String strReplace = arrayList.get(i);
                if (strReplace.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG)) {
                    strReplace = strReplace.replace(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG, "");
                }
                sb.append(strReplace);
                if (i < arrayList.size() - 1) {
                    sb.append(",");
                }
            }
        }
        return sb.toString();
    }

    public String createNameStr(ArrayList<String> arrayList) {
        UserInfo user;
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < arrayList.size(); i++) {
            if (!arrayList.get(i).equals("")) {
                String str = arrayList.get(i);
                if (this.allianceMemberInfoMap.containsKey(str)) {
                    user = this.allianceMemberInfoMap.get(str);
                } else if (this.nonAllianceMemberInfoMap.containsKey(str)) {
                    user = this.nonAllianceMemberInfoMap.get(str);
                } else {
                    user = this.friendMemberMap.containsKey(str) ? this.friendMemberMap.get(str) : null;
                }
                if (user == null) {
                    user = getUser(str);
                }
                if (user != null) {
                    if (!sb.toString().equals("")) {
                        sb.append(",");
                        sb.append(user.userName);
                    } else {
                        sb = new StringBuilder(user.userName);
                    }
                }
            }
        }
        return sb.toString();
    }

    public ArrayList<String> getSelectMemberUidArr() {
        ArrayList<String> arrayList = new ArrayList<>();
        if (getInstance().getCurrentUser() == null) {
            return arrayList;
        }
        if (ChatServiceController.isCreateChatRoom) {
            if (getInstance().getCurrentUser().uid.equals("")) {
                return arrayList;
            }
            arrayList.add(getInstance().getCurrentUser().uid);
            return arrayList;
        }
        if (!ChatServiceController.isInMailDialog() && !ChatServiceController.isInChat()) {
            return arrayList;
        }
        if (!ChatServiceController.isInChatRoom()) {
            if (getInstance().getCurrentUser().uid.equals("")) {
                return arrayList;
            }
            arrayList.add(getInstance().getCurrentUser().uid);
            return arrayList;
        }
        return ChannelManager.getInstance().getChatRoomMemberArrayByKey(getCurrentMail().opponentUid);
    }

    public ArrayList<String> getSelctedMemberArr(boolean z) {
        ArrayList<String> arrayList = new ArrayList<>();
        if (getInstance().getCurrentUser() == null) {
            return arrayList;
        }
        boolean zEquals = getInstance().getCurrentUser().allianceId.equals("");
        if (ChatServiceController.isCreateChatRoom || (ChatServiceController.isInMailDialog() && !ChatServiceController.isInChatRoom())) {
            if (((!zEquals && z) || (zEquals && !z)) && !getInstance().getCurrentUser().uid.equals("")) {
                arrayList.add(getInstance().getCurrentUser().uid);
            }
        } else if (ChatServiceController.isInChatRoom()) {
            arrayList = new ArrayList<>();
            Set<String> setKeySet = getInstance().getChatRoomMemberInfoMap().keySet();
            ArrayList<String> chatRoomMemberArrayByKey = ChannelManager.getInstance().getChatRoomMemberArrayByKey(getCurrentMail().opponentUid);
            for (int i = 0; i < chatRoomMemberArrayByKey.size(); i++) {
                String str = chatRoomMemberArrayByKey.get(i);
                if ((!str.equals("") && z && setKeySet.contains(str)) || (!z && !setKeySet.contains(str))) {
                    arrayList.add(str);
                }
            }
        }
        return arrayList;
    }

    public HashMap<String, UserInfo> getFriendMember() {
        return this.friendMemberMap;
    }

    public ArrayList<String> getFriendMemberArr() {
        ArrayList<String> arrayList = new ArrayList<>();
        HashMap<String, UserInfo> map = this.friendMemberMap;
        if (map != null && map.size() > 0) {
            for (String str : this.friendMemberMap.keySet()) {
                if (StringUtils.isNotEmpty(str)) {
                    arrayList.add(str);
                }
            }
        }
        return arrayList;
    }

    public HashMap<String, ArrayList<UserInfo>> getFriendMemberMap(String str, List<String> list) {
        HashMap<String, ArrayList<UserInfo>> map = new HashMap<>();
        if (list != null && list.size() > 0) {
            ArrayList<UserInfo> arrayList = new ArrayList<>();
            for (int i = 0; i < list.size(); i++) {
                String str2 = list.get(i);
                if (!str2.equals("")) {
                    if (this.friendMemberMap.containsKey(str2) && this.friendMemberMap.get(str2) != null && !((UserInfo) Objects.requireNonNull(this.friendMemberMap.get(str2))).isDummy) {
                        arrayList.add(this.friendMemberMap.get(str2));
                    } else {
                        checkUser(str2, "", 0);
                        UserInfo user = getUser(str2);
                        if (user != null) {
                            arrayList.add(user);
                        }
                    }
                }
            }
            if (arrayList.size() > 0) {
                map.put(str, arrayList);
            }
        }
        return map;
    }

    public boolean isInBattleField() {
        return getCurrentUser() != null && getCurrentUser().crossFightSrcServerId > 0;
    }

    public HashMap<String, ArrayList<UserInfo>> getJoinedMemberMap(String str, List<String> list) {
        HashMap<String, ArrayList<UserInfo>> map = new HashMap<>();
        if (list != null && list.size() > 0) {
            ArrayList<UserInfo> arrayList = new ArrayList<>();
            HashMap<String, UserInfo> nonAllianceMemberInfoMap = getInstance().getNonAllianceMemberInfoMap();
            for (int i = 0; i < list.size(); i++) {
                String str2 = list.get(i);
                if (!str2.equals("")) {
                    if (nonAllianceMemberInfoMap.containsKey(str2)) {
                        arrayList.add(nonAllianceMemberInfoMap.get(str2));
                    } else {
                        checkUser(str2, "", 0);
                        UserInfo user = getUser(str2);
                        if (user != null) {
                            arrayList.add(user);
                        }
                    }
                }
            }
            if (arrayList.size() > 0) {
                map.put(str, arrayList);
            }
        }
        return map;
    }

    public boolean isMySelf(String str) {
        if (getInstance().getCurrentUserId() == null || str == null) {
            return false;
        }
        return getInstance().getCurrentUserId().equals(str);
    }

    public String getUserNameStr(String[] strArr) {
        String nameStr;
        StringBuffer stringBuffer = new StringBuffer();
        for (int i = 0; i < strArr.length; i++) {
            String str = strArr[i];
            if (TextUtils.isEmpty(str)) {
                return "";
            }
            if (getInstance().isMySelf(str)) {
                nameStr = LanguageManager.getLangByKey("105347");
            } else {
                nameStr = getNameStr(str);
            }
            stringBuffer.append(nameStr);
            if (i < strArr.length - 1 && !TextUtils.isEmpty(nameStr)) {
                stringBuffer.append("、");
            }
        }
        return stringBuffer.toString();
    }

    private String getFakeName(String str) {
        if (!TextUtils.isEmpty(str)) {
            StringBuffer stringBuffer = new StringBuffer("Empire");
            String strMd5 = MathUtil.md5(str);
            if (strMd5.length() >= 7) {
                stringBuffer.append(strMd5.substring(0, 6));
            }
            return stringBuffer.toString();
        }
        return "";
    }

    public String getNameStr(String str) {
        MailInfo mailInfo;
        if (TextUtils.isEmpty(str)) {
            return "";
        }
        if (!this.currentUserId.equals(str) && (mailInfo = this.currentMail) != null && str.equals(mailInfo.opponentUid)) {
            return this.currentMail.opponentName;
        }
        UserInfo user = getInstance().getUser(str);
        if (user != null && !TextUtils.isEmpty(user.userName) && !str.equalsIgnoreCase(user.userName)) {
            return user.userName;
        }
        String chatUserName = ChatUserManager.getInstance().getChatUserName(str);
        return !TextUtils.isEmpty(chatUserName) ? chatUserName : getFakeName(str);
    }

    public boolean isInBanAuthority(int i) {
        for (int i2 : com.elex.chatservice.config.ConfigManager.getInstance().getChatSetting().getBanAuthority()) {
            if (i2 == i) {
                return true;
            }
        }
        return false;
    }

    public List<String> getBlockList() {
        return this.blockUidList;
    }

    public void setBlockList(ArrayList<String> arrayList) {
        if (arrayList != null) {
            this.blockUidList = arrayList;
        }
    }

    public boolean isAccountDestroyed(String str) {
        if (getAccountDestroyedUserIds() == null || getAccountDestroyedUserIds().isEmpty()) {
            return false;
        }
        return getAccountDestroyedUserIds().contains(str);
    }
}
