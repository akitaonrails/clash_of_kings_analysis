package com.elex.chatservice.model.db;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.graphics.Point;
import android.text.TextUtils;
import android.util.Pair;
import com.alibaba.fastjson.JSON;
import com.elex.chatservice.chatui.database.ChatDBManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.video.SplashVideoManager;
import com.elex.chatservice.chatui.video.VideoManager;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.DetectMailInfo;
import com.elex.chatservice.model.ErrorUpdateMailInfo;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.model.mail.detectreport.DetectReportMailContents;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.thread.ThreadExecutorWrapper;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.PermissionManager;
import com.elex.chatservice.util.SharePreferenceUtil;
import com.elex.ecg.chatui.helper.MessageSpanList;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import net.sf.json.util.JSONUtils;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Marker;

/* JADX INFO: loaded from: classes3.dex */
public class DBManager {
    public static final int CONFIG_TYPE_DELETE = 3;
    public static final int CONFIG_TYPE_READ = 1;
    public static final int CONFIG_TYPE_REWARD = 4;
    public static final int CONFIG_TYPE_SAVE = 2;
    private static final String TAG = "DBManager";
    private static boolean attemptedGetStoragePermissionsBefore = false;
    private static boolean initDatabaseParam = false;
    private static volatile boolean isInited = false;
    private static volatile boolean isIniting = false;
    static Object lockObj = new Object();
    private static boolean notopenTracked = false;
    private static boolean nullTracked = false;
    private SQLiteDatabase db;
    private final ExecutorService executorService;
    private DBHelper helper;
    private Map<String, String> mDetectInfoMap;

    private static final class DBManagerHolder {
        static final DBManager instance = new DBManager();

        private DBManagerHolder() {
        }
    }

    public static DBManager getInstance() {
        return DBManagerHolder.instance;
    }

    private DBManager() {
        this.mDetectInfoMap = new HashMap();
        this.executorService = Executors.newFixedThreadPool(Runtime.getRuntime().availableProcessors(), ThreadFactoryUtils.threadFactory(TAG));
    }

    public static void initDatabase(boolean z, boolean z2) {
        if (getInstance().clearDatabase(false, z2)) {
            JniController.getInstance().excuteJNIVoidMethod("completeInitDatabase", null);
            if (SwitchManager.isEnable(Constant.CHAT_LIST_LOAD_OP)) {
                ChannelManager.getInstance().initDatabase();
            }
        }
    }

    public void deleteinformationChannel(ArrayList<ChatChannel> arrayList) {
        int i = 0;
        int sharePreferenceInt = SharePreferenceUtil.getSharePreferenceInt(ChatServiceController.hostActivity, SharePreferenceUtil.MESSAGE_MAIL_COUNT, 0);
        if (sharePreferenceInt > 0 && arrayList != null && arrayList.size() >= sharePreferenceInt) {
            SDKLog.e(TAG, "deleteinformationChannel dbChannels.size() is: " + arrayList.size());
            ArrayList arrayList2 = new ArrayList();
            for (int size = arrayList.size() + (-1); size >= 0; size--) {
                if ((arrayList.get(size).channelType == 2 || arrayList.get(size).channelType == 3 || arrayList.get(size).channelType == 11) && (i = i + 1) > sharePreferenceInt) {
                    arrayList2.add(Integer.valueOf(size));
                    ChatChannel chatChannel = arrayList.get(size);
                    if (chatChannel != null) {
                        ChannelManager.getInstance().userChatChannelInDB.remove(chatChannel.channelID);
                        getInstance().deleteChannel(chatChannel.getChatTable());
                    }
                }
            }
            for (int size2 = arrayList2.size() - 1; size2 >= 0; size2--) {
                arrayList.remove(((Integer) arrayList2.get(size2)).intValue());
            }
            SDKLog.e(TAG, "deleteinformationChannel after del now dbChannels.size() is: " + arrayList.size());
        }
    }

    public boolean clearDatabase(final boolean z, boolean z2) {
        isIniting = true;
        SDKLog.d(TAG, "clearDatabase isAccountChanged: " + z + ", isNewUser: " + z2 + ", DBManager.getInstance().isDBAvailable(): " + getInstance().isDBAvailable() + ", msExternalStoragePermissionsAvaiable(): " + PermissionManager.isExternalStoragePermissionsAvaiable() + ", attemptedGetStoragePermissionsBefore: " + attemptedGetStoragePermissionsBefore);
        if (!z2 && needGetStoragePermissions()) {
            SDKLog.d(TAG, "!isNewUser && needGetStoragePermissions()");
            if (VideoManager.getInstance().getSplashManager().isSplashPlayed()) {
                VideoManager.getInstance().getSplashManager().addSplashFinishListener(new SplashVideoManager.Listener() { // from class: com.elex.chatservice.model.db.DBManager$$ExternalSyntheticLambda1
                    @Override // com.elex.chatservice.chatui.video.SplashVideoManager.Listener
                    public final void onSplashFinish() {
                        DBManager.getStoragePermissions(z);
                    }
                });
            } else {
                getStoragePermissions(z);
            }
            isIniting = false;
            return false;
        }
        if (z && getInstance().isDBAvailable()) {
            getInstance().closeDB();
        }
        if (!getInstance().isDBAvailable()) {
            getInstance().initDB(ChatServiceController.hostActivity);
        }
        if (z) {
            ChatServiceController.getInstance().reset();
            WebSocketManager.getInstance().forceClose();
        }
        isIniting = false;
        return true;
    }

    public static boolean needGetStoragePermissions() {
        return (PermissionManager.isExternalStoragePermissionsAvaiable() || attemptedGetStoragePermissionsBefore) ? false : true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void getStoragePermissions(boolean z) {
        String packageName;
        attemptedGetStoragePermissionsBefore = true;
        initDatabaseParam = z;
        if (ChatServiceController.hostActivity == null) {
            packageName = "";
        } else {
            packageName = ChatServiceController.hostActivity.getPackageName();
        }
        if (!TextUtils.isEmpty(packageName) && "com.hcg.cok.huawei".equals(packageName)) {
            initDatabase(z, false);
        } else {
            PermissionManager.getInstance().getDBStoragePermission();
        }
    }

    public void onRequestPermissionsResult() {
        initDatabase(initDatabaseParam, false);
    }

    public void initDB(Context context) {
        try {
            DBHelper dBHelper = new DBHelper(context);
            this.helper = dBHelper;
            this.db = dBHelper.getWritableDatabase();
            isInited = true;
            getDetectMailInfo();
            SDKLog.d(TAG, "initDB");
        } catch (Exception e) {
            SDKLog.e(TAG, "initDB err:", e);
        }
    }

    public void setAtMeMsgReaded(ChatTable chatTable, int i) {
        SDKLog.d(TAG, "setAtMeMsgReaded minCreateTime: " + i + ", chatTable:" + chatTable + ", chatTable.channelType: " + chatTable.channelType);
        if (isDBAvailable() && chatTable != null && chatTable.channelType == 1) {
            try {
                try {
                    String str = "";
                    String systemChatTableExtraSql = getSystemChatTableExtraSql(chatTable);
                    String str2 = "'%\"uid\":\"" + UserManager.getInstance().getCurrentUserId() + "\"%'";
                    if (i > 0) {
                        if (StringUtils.isNotEmpty(systemChatTableExtraSql)) {
                            systemChatTableExtraSql = " AND " + systemChatTableExtraSql;
                        }
                        str = String.format(Locale.US, "%s >= %d %s %s AND %s LIKE %s AND %s = 0", "CreateTime", Integer.valueOf(i), getDoNotIncludeWSMsgSQL(chatTable.channelType, false), systemChatTableExtraSql, DBDefinition.CHAT_COLUMN_AT_UIDS, str2, DBDefinition.CHAT_COLUMN_AT_READ_STATUS);
                    }
                    SDKLog.d(TAG, "setAtMeMsgReaded sql: " + str);
                    ContentValues contentValues = new ContentValues();
                    contentValues.put(DBDefinition.CHAT_COLUMN_AT_READ_STATUS, (Integer) 1);
                    this.db.update(chatTable.getTableNameAndCreate(), contentValues, str, null);
                } catch (Exception e) {
                    SDKLog.e(TAG, "setAtMeMsgReaded err:", e);
                }
            } finally {
                closeCursor(null);
            }
        }
    }

    public void rmDatabaseFile() {
        if (this.helper != null) {
            SDKLog.d(TAG, "rmDatabaseFile delete database file by user");
            this.helper.rmDirectory();
            isInited = false;
            ChannelManager.getInstance().reset();
        }
    }

    public void closeDB() {
        if (isDBAvailable()) {
            try {
                DBHelper dBHelper = this.helper;
                if (dBHelper != null) {
                    dBHelper.close();
                    this.helper = null;
                }
                SQLiteDatabase sQLiteDatabase = this.db;
                if (sQLiteDatabase != null) {
                    if (sQLiteDatabase.isOpen()) {
                        this.db.close();
                    }
                    this.db = null;
                }
                isInited = false;
            } catch (Exception e) {
                SDKLog.e(TAG, "closeDB err:", e);
            }
        }
    }

    public boolean isDBAvailable() {
        boolean z = false;
        if (!isInited) {
            return false;
        }
        SQLiteDatabase sQLiteDatabase = this.db;
        if (sQLiteDatabase != null && sQLiteDatabase.isOpen()) {
            z = true;
        }
        if (!z) {
            if (this.db == null) {
                if (isInited && !isIniting && !nullTracked) {
                    SDKLog.e(TAG, "isDBAvailable database is unavailable (db is null)");
                    nullTracked = true;
                }
            } else if (!isIniting && !notopenTracked) {
                SDKLog.e(TAG, "isDBAvailable database is unavailable (db is not open)");
                notopenTracked = true;
            }
        }
        return z;
    }

    /* JADX WARN: Not initialized variable reg: 7, insn: 0x00db: MOVE (r5 I:??[long, double]) = (r7 I:??[long, double]), block:B:60:0x00db */
    public ErrorUpdateMailInfo getEarliestErrorUpdateMail() {
        long j;
        Cursor cursor;
        Cursor cursorRawQuery;
        long j2;
        boolean zIsDBAvailable = isDBAvailable();
        ErrorUpdateMailInfo errorUpdateMailInfo = null;
        cursorRawQuery = null;
        Cursor cursorRawQuery2 = null;
        errorUpdateMailInfo = null;
        errorUpdateMailInfo = null;
        errorUpdateMailInfo = null;
        long j3 = 0;
        try {
            if (zIsDBAvailable) {
                try {
                    try {
                        this.db.beginTransaction();
                    } catch (Throwable th) {
                        th = th;
                        j3 = j;
                        cursor = zIsDBAvailable;
                    }
                    try {
                        SDKLog.d(TAG, "getEarliestErrorUpdateMail querySql: SELECT * FROM Mail WHERE Type = 16 AND FromUser = '' ");
                        cursorRawQuery = this.db.rawQuery("SELECT * FROM Mail WHERE Type = 16 AND FromUser = '' ", null);
                        j2 = 0;
                        if (cursorRawQuery != null) {
                            while (cursorRawQuery.moveToNext()) {
                                try {
                                    if (cursorRawQuery.getColumnIndex("CreateTime") >= 0) {
                                        long j4 = cursorRawQuery.getLong(cursorRawQuery.getColumnIndex("CreateTime"));
                                        if (j4 > 0 && (j2 == 0 || j4 < j2)) {
                                            j2 = j4;
                                        }
                                    }
                                } catch (Exception e) {
                                    e = e;
                                    SDKLog.e(TAG, "getEarliestErrorUpdateMail 1 err:", e);
                                }
                            }
                        }
                    } catch (Exception e2) {
                        e = e2;
                        cursorRawQuery = null;
                        j2 = 0;
                    } catch (Throwable th2) {
                        th = th2;
                        cursor = null;
                        closeCursor(cursor);
                        throw th;
                    }
                    try {
                        closeCursor(cursorRawQuery);
                        if (j2 > 0) {
                            ErrorUpdateMailInfo errorUpdateMailInfo2 = new ErrorUpdateMailInfo();
                            try {
                                errorUpdateMailInfo2.setCreateTime(j2);
                                try {
                                    try {
                                        String str = "SELECT max(CreateTime),* FROM Mail WHERE CreateTime < " + j2;
                                        SDKLog.d(TAG, "getEarliestErrorUpdateMail queryUpdateSql:" + str);
                                        cursorRawQuery2 = this.db.rawQuery(str, null);
                                        if (cursorRawQuery2 != null && cursorRawQuery2.moveToFirst()) {
                                            errorUpdateMailInfo2.setMailData(new MailData(cursorRawQuery2));
                                        }
                                    } finally {
                                        closeCursor(cursorRawQuery2);
                                    }
                                } catch (Exception e3) {
                                    SDKLog.e(TAG, "getEarliestErrorUpdateMail 2 err:" + e3);
                                }
                                errorUpdateMailInfo = errorUpdateMailInfo2;
                            } catch (Exception e4) {
                                errorUpdateMailInfo = errorUpdateMailInfo2;
                                e = e4;
                                j3 = j2;
                                SDKLog.e(TAG, "getEarliestErrorUpdateMail 3 err:", e);
                            }
                        }
                        this.db.setTransactionSuccessful();
                        try {
                            this.db.endTransaction();
                        } catch (Exception e5) {
                            SDKLog.e(TAG, "getEarliestErrorUpdateMail 4 err:", e5);
                        }
                        j3 = j2;
                    } catch (Exception e6) {
                        e = e6;
                    }
                } catch (Exception e7) {
                    e = e7;
                }
            }
            SDKLog.d(TAG, "getEarliestErrorUpdateMail earliestMailTime:" + j3);
            return errorUpdateMailInfo;
        } finally {
            try {
                this.db.endTransaction();
            } catch (Exception e8) {
                SDKLog.e(TAG, "getEarliestErrorUpdateMail 4 err:", e8);
            }
        }
    }

    public ArrayList<UserInfo> getAllianceMembers(String str) {
        ArrayList<UserInfo> arrayList = new ArrayList<>();
        if (StringUtils.isEmpty(str) || !isDBAvailable()) {
            return arrayList;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = '%s'", DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_ALLIANCE_ID, str), null);
                if (cursorRawQuery != null) {
                    while (cursorRawQuery.moveToNext()) {
                        arrayList.add(new UserInfo(cursorRawQuery));
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getAllianceMembers err:", e);
            }
            return arrayList;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r1v0 */
    /* JADX WARN: Type inference failed for: r1v1 */
    /* JADX WARN: Type inference failed for: r1v2, types: [android.database.Cursor] */
    /* JADX WARN: Type inference failed for: r1v6 */
    /* JADX WARN: Type inference failed for: r6v0, types: [com.elex.chatservice.model.db.DBManager] */
    /* JADX WARN: Type inference failed for: r7v1 */
    /* JADX WARN: Type inference failed for: r7v10 */
    /* JADX WARN: Type inference failed for: r7v11 */
    /* JADX WARN: Type inference failed for: r7v4, types: [android.database.Cursor] */
    /* JADX WARN: Type inference failed for: r7v9 */
    public UserInfo getUser(String str) throws Throwable {
        Cursor cursorRawQuery;
        ?? r1 = 0;
        userInfo = null;
        r1 = 0;
        UserInfo userInfo = null;
        if (!StringUtils.isEmpty(str)) {
            try {
                if (isDBAvailable()) {
                    try {
                    } catch (Exception e) {
                        e = e;
                    } catch (Throwable th) {
                        th = th;
                    }
                    try {
                        cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = '%s'", DBDefinition.TABEL_USER, "UserID", str), null);
                        try {
                            boolean zMoveToFirst = cursorRawQuery.moveToFirst();
                            str = cursorRawQuery;
                            if (zMoveToFirst) {
                                userInfo = new UserInfo(cursorRawQuery);
                                str = cursorRawQuery;
                            }
                        } catch (Exception e2) {
                            e = e2;
                            SDKLog.e(TAG, "getUser err:", e);
                            str = cursorRawQuery;
                        }
                    } catch (Exception e3) {
                        e = e3;
                        cursorRawQuery = null;
                        SDKLog.e(TAG, "getUser err:", e);
                        str = cursorRawQuery;
                        closeCursor(str);
                        return userInfo;
                    } catch (Throwable th2) {
                        th = th2;
                        closeCursor(r1);
                        throw th;
                    }
                    closeCursor(str);
                    return userInfo;
                }
            } catch (Throwable th3) {
                th = th3;
                r1 = str;
            }
        }
        return null;
    }

    public void insertUser(UserInfo userInfo) {
        if (userInfo == null || !isDBAvailable()) {
            return;
        }
        try {
            this.db.insert(DBDefinition.TABEL_USER, null, userInfo.getContentValues());
        } catch (Exception e) {
            SDKLog.e(TAG, "insertUser err:", e);
        }
    }

    public void updateUser(UserInfo userInfo) {
        if (userInfo == null || !isDBAvailable()) {
            return;
        }
        try {
            if (getUser(userInfo.uid) != null) {
                this.db.update(DBDefinition.TABEL_USER, userInfo.getContentValues(), String.format(Locale.US, "%s = '%s'", "UserID", userInfo.uid), null);
            } else {
                insertUser(userInfo);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "updateUser err:", e);
        }
    }

    public void updateMyMessageStatus(MsgItem msgItem, ChatTable chatTable) {
        if (msgItem == null || StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return;
        }
        try {
            this.db.update(chatTable.getTableNameAndCreate(), msgItem.getContentValues(), String.format(Locale.US, "%s = %s AND %s = '%s'", DBDefinition.CHAT_COLUMN_LOCAL_SEND_TIME, Integer.valueOf(msgItem.sendLocalTime), "UserID", msgItem.uid), null);
        } catch (Exception e) {
            SDKLog.e(TAG, "updateMyMessageStatus err:", e);
        }
    }

    public void updateMessage(MsgItem msgItem, ChatTable chatTable) {
        String str;
        if (msgItem == null || StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return;
        }
        SDKLog.d(TAG, "updateMessage channelType: " + chatTable.channelType + ", mgod:" + UserManager.getInstance().getCurrentUser().mGmod);
        chatTable.getTableNameAndCreate();
        try {
            if (msgItem.channelType != 2) {
                str = String.format(Locale.US, "%s = %s AND %s = '%s' AND %s = %s", "CreateTime", Integer.valueOf(msgItem.createTime), "UserID", msgItem.uid, "Type", Integer.valueOf(msgItem.post));
            } else {
                str = String.format(Locale.US, "%s = '%s' AND %s = '%s'", DBDefinition.CHAT_COLUMN_MAIL_ID, msgItem.mailId, "UserID", msgItem.uid);
            }
            if (StringUtils.isNotEmpty(msgItem.atUids)) {
                SDKLog.d(TAG, "updateMessage msg: " + msgItem.msg + ", readStatus:" + msgItem.readStatus + ", where: " + str);
            }
        } catch (Exception e) {
            e = e;
        }
        try {
            this.db.update(chatTable.getTableNameAndCreate(), msgItem.getContentValues(), str, null);
        } catch (Exception e2) {
            e = e2;
            SDKLog.e(TAG, "updateMessage err:", e);
        }
    }

    public void insertMessages(ArrayList<MsgItem> arrayList, ChatTable chatTable) {
        insertMessages((MsgItem[]) arrayList.toArray(new MsgItem[0]), chatTable);
    }

    public void insertGetNewMailData(List<MailData> list) {
        int i;
        SDKLog.d(TAG, "insertGetNewMailData");
        if (isDBAvailable()) {
            ArrayList<ChatChannel> arrayList = new ArrayList();
            int i2 = 0;
            try {
                try {
                    this.db.beginTransaction();
                    i = 0;
                    while (i2 < list.size()) {
                        try {
                            MailData mailData = list.get(i2);
                            if (mailData != null && ((mailData.getType() == 16 && !isUpdateMailDataExists(mailData.getUid())) || (mailData.getType() != 16 && !isMailDataExists(mailData.getUid())))) {
                                mailData.setContentFromContentArr();
                                mailData.channelId = mailData.getChannelId();
                                SDKLog.d(TAG, "insertGetNewMailData CreateTime: " + mailData.getCreateTime());
                                if (i == 0 && mailData.getType() == 8) {
                                    i = 1;
                                }
                                ServiceInterface.handleActivityMail(mailData);
                                ChatChannel channel = ChannelManager.getInstance().getChannel(4, mailData.channelId);
                                if (channel != null && !arrayList.contains(channel)) {
                                    arrayList.add(channel);
                                }
                                this.db.insert(DBDefinition.TABEL_MAIL, DBDefinition.MAIL_ID, mailData.getContentValues());
                            }
                            i2++;
                        } catch (Exception e) {
                            e = e;
                            i2 = i;
                            SDKLog.d(TAG, "insertGetNewMailData err:", e);
                            try {
                                this.db.endTransaction();
                            } catch (Exception e2) {
                                SDKLog.d(TAG, "insertGetNewMailData 1 err:", e2);
                            }
                            i = i2;
                        }
                    }
                    this.db.setTransactionSuccessful();
                } finally {
                    try {
                        this.db.endTransaction();
                    } catch (Exception e3) {
                        SDKLog.d(TAG, "insertGetNewMailData 1 err:", e3);
                    }
                }
            } catch (Exception e4) {
                e = e4;
            }
            SDKLog.d(TAG, "insertGetNewMailData end");
            if (i != 0) {
                getInstance().getDetectMailInfo();
            }
            if (arrayList.size() <= 0) {
                return;
            }
            for (ChatChannel chatChannel : arrayList) {
                if (chatChannel != null) {
                    chatChannel.querySysMailCountFromDB();
                    chatChannel.queryUnreadSysMailCountFromDB();
                    chatChannel.unreadCount = chatChannel.getUnreadSysMailCountInDB();
                    chatChannel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                    updateChannel(chatChannel);
                    if (!MailManager.cocosMailListEnable) {
                        chatChannel.refreshRenderData();
                        if (ChannelManager.getInstance().needParseFirstChannel(chatChannel.channelID)) {
                            ChannelManager.getInstance().parseFirstChannelID();
                        }
                    }
                }
            }
        }
    }

    public void insertMailData(MailData mailData, ChatChannel chatChannel) {
        mailData.channelId = mailData.getChannelId();
        try {
            try {
                if (isDBAvailable()) {
                    try {
                        this.db.beginTransaction();
                        if (!isMailDataExists(mailData.getUid())) {
                            SDKLog.d(TAG, "insertMailData mailUid: " + mailData.getUid());
                            this.db.insert(DBDefinition.TABEL_MAIL, DBDefinition.MAIL_ID, mailData.getContentValues());
                            checkChannel(mailData, chatChannel);
                        }
                        this.db.setTransactionSuccessful();
                        this.db.endTransaction();
                    } catch (Exception e) {
                        SDKLog.e(TAG, "insertMailData err:", e);
                        this.db.endTransaction();
                    }
                }
            } catch (Throwable th) {
                try {
                    this.db.endTransaction();
                } catch (Exception e2) {
                    SDKLog.e(TAG, "insertMailData 1 err:", e2);
                }
                throw th;
            }
        } catch (Exception e3) {
            SDKLog.e(TAG, "insertMailData 1 err:", e3);
        }
    }

    public ArrayList<MailData> getPresigitionMailFromDB(int i) {
        ArrayList<MailData> arrayList = new ArrayList<>();
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = " + i, DBDefinition.TABEL_MAIL, "Type"), null);
                while (cursorRawQuery != null) {
                    if (!cursorRawQuery.moveToNext()) {
                        break;
                    }
                    arrayList.add(new MailData(cursorRawQuery));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getPresigitionMailFromDB err:", e);
            }
            return arrayList;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public void updateMail(MailData mailData, ChatChannel chatChannel) {
        if (mailData == null || !isDBAvailable()) {
            return;
        }
        try {
            this.db.update(DBDefinition.TABEL_MAIL, mailData.getContentValues(), String.format(Locale.US, "%s = '%s'", DBDefinition.MAIL_ID, mailData.getUid()), null);
            checkChannel(mailData, chatChannel);
            SDKLog.d(TAG, "updateMail maildata:" + mailData + ", channel:" + chatChannel);
        } catch (Exception e) {
            SDKLog.e(TAG, "updateMail err:", e);
        }
    }

    public void updateMail(MailData mailData) {
        if (mailData == null || !isDBAvailable()) {
            return;
        }
        try {
            SDKLog.d(TAG, "updateMail mail data: " + mailData);
            ChatChannel channel = ChannelManager.getInstance().getChannel(4, mailData.getChannelId());
            if (channel != null) {
                channel.updateMailStatus(mailData);
            }
            this.db.update(DBDefinition.TABEL_MAIL, mailData.getContentValues(), String.format(Locale.US, "%s = '%s'", DBDefinition.MAIL_ID, mailData.getUid()), null);
        } catch (Exception e) {
            SDKLog.e(TAG, "updateMail err:", e);
        }
    }

    public void insertMessages(MsgItem[] msgItemArr, ChatTable chatTable) {
        if (StringUtils.isEmpty(chatTable.channelID) || ChannelUtils.isRandomChat(chatTable.channelType) || !isDBAvailable()) {
            return;
        }
        String tableNameAndCreate = chatTable.getTableNameAndCreate();
        ChatDot.modMessageDot(msgItemArr, chatTable);
        try {
            try {
                try {
                    this.db.beginTransaction();
                    for (MsgItem msgItem : msgItemArr) {
                        try {
                            boolean zIsMsgExistsNew = chatTable.channelType != 2 ? isMsgExistsNew(chatTable, msgItem) : false;
                            if ((chatTable.channelType != 2 && !zIsMsgExistsNew) || (chatTable.channelType == 2 && !isUserMailExists(chatTable, msgItem))) {
                                this.db.insert(tableNameAndCreate, null, msgItem.getContentValues());
                                checkChannel(msgItem, chatTable);
                                if (msgItem.inputAtList != null && msgItem.inputAtList.size() > 0) {
                                    Iterator<InputAtContent> it = msgItem.inputAtList.iterator();
                                    while (true) {
                                        if (it.hasNext()) {
                                            if (it.next().getUid().equals(UserManager.getInstance().getCurrentUserId())) {
                                                SDKLog.d(TAG, "insertMessages at_receive");
                                                break;
                                            }
                                        } else {
                                            break;
                                        }
                                    }
                                }
                            }
                            Map<String, MsgItem> unHandleRedPackageMap = ChannelManager.getInstance().getUnHandleRedPackageMap();
                            if (unHandleRedPackageMap != null && msgItem.isRedPackageMessage() && msgItem.messageState == 1 && StringUtils.isNotEmpty(msgItem.attachmentId) && !unHandleRedPackageMap.containsKey(msgItem.attachmentId)) {
                                if (!SwitchManager.isEnable(Constant.CHAT_UNREAD_RED_ENVELOPE)) {
                                    unHandleRedPackageMap.put(msgItem.attachmentId, msgItem);
                                } else if (!zIsMsgExistsNew) {
                                    unHandleRedPackageMap.put(msgItem.attachmentId, msgItem);
                                }
                            }
                        } catch (Exception e) {
                            SDKLog.e(TAG, "insertMessages MsgItem is not Valid sequenceId: " + msgItem.sequenceId + ", channelType:" + msgItem.channelType + ", err:", e);
                        }
                    }
                    this.db.setTransactionSuccessful();
                    this.db.endTransaction();
                } catch (Exception e2) {
                    SDKLog.e(TAG, "insertMessages err: ", e2);
                    this.db.endTransaction();
                }
            } catch (Exception e3) {
                SDKLog.e(TAG, "insertMessages 1 err: ", e3);
            }
        } catch (Throwable th) {
            try {
                this.db.endTransaction();
            } catch (Exception e4) {
                SDKLog.e(TAG, "insertMessages 1 err: ", e4);
            }
            throw th;
        }
    }

    public List<String> getUpdateChannelIds(String str) {
        ArrayList arrayList = new ArrayList();
        try {
            try {
                if (!isDBAvailable()) {
                    return arrayList;
                }
                try {
                    this.db.beginTransaction();
                    String strReplaceAll = str.replaceAll(",", "\",\"");
                    if (StringUtils.isNotEmpty(strReplaceAll)) {
                        strReplaceAll = JSONUtils.DOUBLE_QUOTE + strReplaceAll + JSONUtils.DOUBLE_QUOTE;
                    }
                    Cursor cursorRawQuery = null;
                    try {
                        try {
                            cursorRawQuery = this.db.rawQuery("SELECT ChannelID FROM Mail WHERE ID IN (" + strReplaceAll + ")", null);
                            while (cursorRawQuery != null) {
                                if (!cursorRawQuery.moveToNext()) {
                                    break;
                                }
                                String string = cursorRawQuery.getString(cursorRawQuery.getColumnIndex("ChannelID"));
                                if (StringUtils.isNotEmpty(string) && !arrayList.contains(string)) {
                                    arrayList.add(string);
                                }
                            }
                        } finally {
                            closeCursor(cursorRawQuery);
                        }
                    } catch (Exception e) {
                        SDKLog.e(TAG, "getUpdateChannelIds err: ", e);
                    }
                    this.db.setTransactionSuccessful();
                    this.db.endTransaction();
                } catch (Exception e2) {
                    SDKLog.e(TAG, "getUpdateChannelIds 1 err: ", e2);
                    this.db.endTransaction();
                }
            } catch (Exception e3) {
                SDKLog.e(TAG, "getUpdateChannelIds 2 err: ", e3);
            }
            return arrayList;
        } catch (Throwable th) {
            try {
                this.db.endTransaction();
            } catch (Exception e4) {
                SDKLog.e(TAG, "getUpdateChannelIds 2 err: ", e4);
            }
            throw th;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:22:0x0098 A[Catch: all -> 0x01e7, Exception -> 0x01eb, TRY_ENTER, TRY_LEAVE, TryCatch #2 {Exception -> 0x01eb, blocks: (B:6:0x0046, B:8:0x0059, B:12:0x006e, B:20:0x008f, B:22:0x0098, B:25:0x00a1), top: B:72:0x0046 }] */
    /* JADX WARN: Removed duplicated region for block: B:25:0x00a1 A[Catch: all -> 0x0069, Exception -> 0x01eb, TRY_ENTER, TRY_LEAVE, TryCatch #2 {Exception -> 0x01eb, blocks: (B:6:0x0046, B:8:0x0059, B:12:0x006e, B:20:0x008f, B:22:0x0098, B:25:0x00a1), top: B:72:0x0046 }] */
    /* JADX WARN: Removed duplicated region for block: B:27:0x00bd  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void updateSystemMailInDB(java.lang.String r19, int r20, boolean r21) throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 523
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.db.DBManager.updateSystemMailInDB(java.lang.String, int, boolean):void");
    }

    private void checkChannel(MsgItem msgItem, ChatTable chatTable) {
        SDKLog.d(TAG, "checkChannel msg:" + msgItem.getChatChannel() + " chatTable:channelType:" + chatTable.channelType + " ---channelID:" + chatTable.channelID + " ---ChannelName:" + chatTable.getChannelName());
        ChatChannel channel = ChannelManager.getInstance().getChannel(chatTable);
        if (channel == null) {
            return;
        }
        if (msgItem.isNewMsg && !msgItem.isSelfMsg() && !ChatServiceController.isInTheSameChannel(chatTable.channelID) && !MaskWordManager.isMaskWord(msgItem) && !MaskWordManager.isCountryFilter(msgItem)) {
            channel.unreadCount++;
            updateChannel(channel);
            try {
                if (ChatDBManager.isAllianceSystem(msgItem.post, channel.channelType)) {
                    ChatChannel allianceSysChannel = ChannelManager.getInstance().getAllianceSysChannel();
                    if (allianceSysChannel != null) {
                        allianceSysChannel.unreadCount++;
                        updateChannel(allianceSysChannel);
                    }
                } else if (ChatDBManager.isCountrySystem(msgItem.post, channel.channelType)) {
                    ChannelManager.getInstance().getCountrySysChannel().unreadCount++;
                    updateChannel(ChannelManager.getInstance().getCountrySysChannel());
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "checkChannel err:", e);
            }
        }
        if (channel.channelType == 2) {
            if (msgItem.createTime > channel.latestTime) {
                channel.latestTime = msgItem.createTime;
                channel.latestId = msgItem.mailId;
                updateChannel(channel);
                return;
            }
            return;
        }
        if (msgItem.sequenceId > 0) {
            if (channel.dbMinSeqId == -1) {
                channel.dbMinSeqId = msgItem.sequenceId;
            }
            if (channel.dbMaxSeqId == -1) {
                channel.dbMaxSeqId = msgItem.sequenceId;
            }
            if (msgItem.sequenceId < channel.dbMinSeqId) {
                channel.dbMinSeqId = msgItem.sequenceId;
            }
            if (msgItem.sequenceId > channel.dbMaxSeqId) {
                channel.dbMaxSeqId = msgItem.sequenceId;
            }
        }
        if (msgItem.createTime > channel.latestTime || (msgItem.createTime == channel.latestTime && StringUtils.isNotEmpty(channel.latestId) && msgItem.sequenceId > Integer.parseInt(channel.latestId))) {
            channel.latestTime = msgItem.createTime;
            if (msgItem.sequenceId > 0) {
                channel.latestId = "" + msgItem.sequenceId;
            }
        }
        updateChannel(channel);
    }

    private void checkChannel(MailData mailData, ChatChannel chatChannel) {
        if (chatChannel == null) {
            return;
        }
        if (mailData.isUnread() && !ChatServiceController.isInTheSameChannel(mailData.getChannelId())) {
            chatChannel.unreadCount++;
            if (StringUtils.isNotEmpty(chatChannel.channelID) && ((chatChannel.channelID.equals(MailManager.CHANNELID_REPUTATION) || chatChannel.channelID.equals(MailManager.CHANNELID_MONSTER) || chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE)) && chatChannel.unreadCount > 1)) {
                chatChannel.unreadCount = 1;
            }
        }
        updateChannel(chatChannel);
    }

    public void updateChannel(final ChatChannel chatChannel) {
        if (chatChannel == null || chatChannel.channelType < 0 || StringUtils.isEmpty(chatChannel.channelID) || !isDBAvailable()) {
            return;
        }
        ThreadExecutorWrapper.executeTask(new Runnable() { // from class: com.elex.chatservice.model.db.DBManager$$ExternalSyntheticLambda2
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m314lambda$updateChannel$1$comelexchatservicemodeldbDBManager(chatChannel);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$updateChannel$1$com-elex-chatservice-model-db-DBManager, reason: not valid java name */
    /* synthetic */ void m314lambda$updateChannel$1$comelexchatservicemodeldbDBManager(ChatChannel chatChannel) {
        synchronized (lockObj) {
            Cursor cursor = null;
            try {
                try {
                } catch (Throwable th) {
                    th = th;
                }
            } catch (Exception e) {
                e = e;
            }
            if (!isDBAvailable()) {
                closeCursor(null);
                return;
            }
            this.db.beginTransaction();
            Cursor cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = %d AND %s = '%s'", DBDefinition.TABEL_CHANNEL, "ChannelType", Integer.valueOf(chatChannel.channelType), "ChannelID", chatChannel.channelID), null);
            try {
                if (cursorRawQuery.moveToFirst() && cursorRawQuery.getInt(0) > 0) {
                    this.db.insert(DBDefinition.TABEL_CHANNEL, null, chatChannel.getContentValues());
                }
                this.db.update(DBDefinition.TABEL_CHANNEL, chatChannel.getContentValues(), String.format(Locale.US, "%s = %d AND %s = '%s'", "ChannelType", Integer.valueOf(chatChannel.channelType), "ChannelID", chatChannel.channelID), null);
                this.db.setTransactionSuccessful();
                if (this.db.inTransaction()) {
                    this.db.endTransaction();
                }
                closeCursor(cursorRawQuery);
            } catch (Exception e2) {
                e = e2;
                cursor = cursorRawQuery;
                SDKLog.e(TAG, "updateChannel err:", e);
                closeCursor(cursor);
            } catch (Throwable th2) {
                th = th2;
                cursor = cursorRawQuery;
                closeCursor(cursor);
                throw th;
            }
            SDKLog.e(TAG, "updateChannel err:", e);
            closeCursor(cursor);
        }
    }

    public ArrayList<ChatChannel> getAllChannel() {
        ArrayList<ChatChannel> arrayList = new ArrayList<>();
        SDKLog.d(TAG, "getAllChannel isDBAvailable(): " + isDBAvailable());
        if (!isDBAvailable() || !isTableExists(DBDefinition.TABEL_CHANNEL)) {
            return arrayList;
        }
        SDKLog.d(TAG, "getAllChannel ");
        int sharePreferenceInt = SharePreferenceUtil.getSharePreferenceInt(ChatServiceController.hostActivity, SharePreferenceUtil.MESSAGE_MAIL_COUNT, 0);
        if (sharePreferenceInt <= 0) {
            sharePreferenceInt = MessageSpanList.ALLIANCE_ALL_COLOR_INDEX;
        }
        ArrayList<ChatTable> arrayList2 = new ArrayList<>();
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s ORDER BY %s DESC", DBDefinition.TABEL_CHANNEL, DBDefinition.CHANNEL_LATEST_TIME), null);
                if (cursorRawQuery != null) {
                    HashMap map = new HashMap();
                    int i = 0;
                    while (cursorRawQuery.moveToNext()) {
                        ChatChannel chatChannel = new ChatChannel(cursorRawQuery);
                        if (StringUtils.isNotEmpty(chatChannel.channelID) && !chatChannel.hasNoItemInChannel()) {
                            if (chatChannel.isUserChatChannel()) {
                                if (!chatChannel.channelID.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG) || !UserManager.getInstance().isAccountDestroyed(ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID))) {
                                    i++;
                                    if (i > sharePreferenceInt) {
                                        SDKLog.d(TAG, "getAllChannel add delTable channelID[" + chatChannel.channelID + "] count is: " + i);
                                        arrayList2.add(chatChannel.getChatTable());
                                    } else if (chatChannel.canUserChannelShow()) {
                                        if (ConfigManager.useWebSocketServer && (ConfigManager.pm_standalone_read || (!ConfigManager.pm_standalone_read && chatChannel.isNearbyChannel()))) {
                                            if (chatChannel.channelID.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG)) {
                                                arrayList.add(chatChannel);
                                            } else if (!map.containsKey(chatChannel.channelID)) {
                                                map.put(chatChannel.channelID, chatChannel);
                                            }
                                        } else if (!chatChannel.channelID.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG)) {
                                            arrayList.add(chatChannel);
                                        }
                                    }
                                }
                            } else {
                                arrayList.add(chatChannel);
                            }
                        }
                    }
                    if (ConfigManager.useWebSocketServer && ConfigManager.pm_standalone_read) {
                        if (map.size() > 0 && arrayList.size() > 0) {
                            for (int i2 = 0; i2 < arrayList.size(); i2++) {
                                ChatChannel chatChannel2 = arrayList.get(i2);
                                if (chatChannel2 != null && chatChannel2.isUserChatChannel()) {
                                    String strSubstring = chatChannel2.channelID;
                                    if (strSubstring.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG)) {
                                        strSubstring = strSubstring.substring(11);
                                    }
                                    map.remove(strSubstring);
                                }
                            }
                        }
                        if (map.size() > 0) {
                            for (ChatChannel chatChannel3 : map.values()) {
                                if (chatChannel3 != null) {
                                    arrayList.add(chatChannel3);
                                    ChannelManager.getInstance().userChatChannelInDB.add(chatChannel3.channelID);
                                }
                            }
                        }
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getAllChannel err:", e);
            }
            closeCursor(cursorRawQuery);
            if (arrayList2.size() > 0) {
                deleteMutiChannel(arrayList2);
            }
            SDKLog.d(TAG, "getAllChannel DBManager getAllChannel result.size() is: " + arrayList.size());
            return arrayList;
        } catch (Throwable th) {
            closeCursor(cursorRawQuery);
            throw th;
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r1v0 */
    /* JADX WARN: Type inference failed for: r1v1 */
    /* JADX WARN: Type inference failed for: r1v2, types: [android.database.Cursor] */
    /* JADX WARN: Type inference failed for: r1v6 */
    /* JADX WARN: Type inference failed for: r7v0, types: [com.elex.chatservice.model.db.DBManager] */
    /* JADX WARN: Type inference failed for: r8v0, types: [com.elex.chatservice.model.db.ChatTable] */
    /* JADX WARN: Type inference failed for: r8v1 */
    /* JADX WARN: Type inference failed for: r8v10 */
    /* JADX WARN: Type inference failed for: r8v11 */
    /* JADX WARN: Type inference failed for: r8v12 */
    /* JADX WARN: Type inference failed for: r8v4, types: [android.database.Cursor] */
    public ChatChannel getChannel(ChatTable chatTable) throws Throwable {
        Cursor cursorRawQuery;
        ?? r1 = 0;
        chatChannel = null;
        r1 = 0;
        ChatChannel chatChannel = null;
        if (!StringUtils.isEmpty(chatTable.channelID)) {
            try {
                if (isDBAvailable()) {
                    try {
                        try {
                            cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = %d AND %s = '%s'", DBDefinition.TABEL_CHANNEL, "ChannelType", Integer.valueOf(chatTable.channelType), "ChannelID", chatTable.channelID), null);
                            try {
                                boolean zMoveToFirst = cursorRawQuery.moveToFirst();
                                chatTable = cursorRawQuery;
                                if (zMoveToFirst) {
                                    chatChannel = new ChatChannel(cursorRawQuery);
                                    chatTable = cursorRawQuery;
                                }
                            } catch (Exception e) {
                                e = e;
                                SDKLog.e(TAG, "getChannel err:", e);
                                chatTable = cursorRawQuery;
                            }
                        } catch (Exception e2) {
                            e = e2;
                            cursorRawQuery = null;
                            SDKLog.e(TAG, "getChannel err:", e);
                            chatTable = cursorRawQuery;
                            closeCursor(chatTable);
                            return chatChannel;
                        } catch (Throwable th) {
                            th = th;
                            closeCursor(r1);
                            throw th;
                        }
                    } catch (Exception e3) {
                        e = e3;
                    } catch (Throwable th2) {
                        th = th2;
                    }
                    closeCursor(chatTable);
                    return chatChannel;
                }
            } catch (Throwable th3) {
                th = th3;
                r1 = chatTable;
            }
        }
        return null;
    }

    public void deleteMutiChannel(final ArrayList<ChatTable> arrayList) {
        if (!isDBAvailable() || arrayList == null || arrayList.size() <= 0) {
            return;
        }
        this.executorService.execute(new Runnable() { // from class: com.elex.chatservice.model.db.DBManager$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m313x624eeae3(arrayList);
            }
        });
        SDKLog.d(TAG, "deleteMutiChannel DBManager deleteMutiChannel execute 222222");
    }

    /* JADX INFO: renamed from: lambda$deleteMutiChannel$2$com-elex-chatservice-model-db-DBManager, reason: not valid java name */
    /* synthetic */ void m313x624eeae3(ArrayList arrayList) {
        try {
            try {
                try {
                    this.db.beginTransaction();
                    Iterator it = arrayList.iterator();
                    while (it.hasNext()) {
                        ChatTable chatTable = (ChatTable) it.next();
                        SDKLog.d(TAG, "deleteMutiChannel DBManager deleteMutiChannel channelID is: " + chatTable.channelID);
                        if (StringUtils.isNotEmpty(chatTable.channelID)) {
                            if (chatTable.channelType != 3 && chatTable.channelType != 11) {
                                this.db.delete(DBDefinition.TABEL_CHANNEL, String.format(Locale.US, "%s = %d AND %s = '%s'", "ChannelType", Integer.valueOf(chatTable.channelType), "ChannelID", chatTable.channelID), null);
                            }
                            this.db.execSQL("DROP TABLE IF EXISTS '" + chatTable.getTableName() + JSONUtils.SINGLE_QUOTE);
                        }
                    }
                    this.db.setTransactionSuccessful();
                    this.db.endTransaction();
                } catch (Exception e) {
                    SDKLog.e(TAG, "deleteMutiChannel err:", e);
                    this.db.endTransaction();
                }
            } catch (Throwable th) {
                try {
                    this.db.endTransaction();
                } catch (Exception e2) {
                    SDKLog.e(TAG, "deleteMutiChannel 1 err:", e2);
                }
                throw th;
            }
        } catch (Exception e3) {
            SDKLog.e(TAG, "deleteMutiChannel 1 err:", e3);
        }
    }

    public void deleteChannel(ChatTable chatTable) {
        if (StringUtils.isEmpty(chatTable.channelID)) {
            return;
        }
        try {
            try {
                if (isDBAvailable()) {
                    try {
                        this.db.beginTransaction();
                        if (chatTable.channelType != 11) {
                            this.db.delete(DBDefinition.TABEL_CHANNEL, String.format(Locale.US, "%s = %d AND %s = '%s'", "ChannelType", Integer.valueOf(chatTable.channelType), "ChannelID", chatTable.channelID), null);
                        }
                        this.db.execSQL("DROP TABLE IF EXISTS '" + chatTable.getTableName() + JSONUtils.SINGLE_QUOTE);
                        this.db.setTransactionSuccessful();
                        this.db.endTransaction();
                    } catch (Exception e) {
                        SDKLog.e(TAG, "deleteChannel err:", e);
                        this.db.endTransaction();
                    }
                }
            } catch (Exception e2) {
                SDKLog.e(TAG, "deleteChannel 1 err:", e2);
            }
        } catch (Throwable th) {
            try {
                this.db.endTransaction();
            } catch (Exception e3) {
                SDKLog.e(TAG, "deleteChannel 1 err:", e3);
            }
            throw th;
        }
    }

    public void deleteDialogMailChannel(ChatTable chatTable) {
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return;
        }
        try {
            try {
                try {
                    this.db.beginTransaction();
                    this.db.delete(DBDefinition.TABEL_CHANNEL, String.format(Locale.US, "%s = %d AND %s = '%s'", "ChannelType", Integer.valueOf(chatTable.channelType), "ChannelID", chatTable.channelID), null);
                    this.db.delete(DBDefinition.TABEL_MAIL, (getSqlByChannelId(chatTable.channelID) + " AND RewardStatus <> 0 AND SaveFlag <> 1").replace("WHERE", ""), null);
                    this.db.setTransactionSuccessful();
                    closeCursor(null);
                    this.db.endTransaction();
                } catch (Exception e) {
                    SDKLog.e(TAG, "deleteDialogMailChannel err:", e);
                    closeCursor(null);
                    this.db.endTransaction();
                }
            } catch (Exception e2) {
                SDKLog.e(TAG, "deleteDialogMailChannel 1 err:", e2);
            }
        } catch (Throwable th) {
            closeCursor(null);
            try {
                this.db.endTransaction();
            } catch (Exception e3) {
                SDKLog.e(TAG, "deleteDialogMailChannel 1 err:", e3);
            }
            throw th;
        }
    }

    public void deleteSysMailChannel(ChatTable chatTable) {
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return;
        }
        try {
            try {
                try {
                    this.db.beginTransaction();
                    this.db.delete(DBDefinition.TABEL_CHANNEL, String.format(Locale.US, "%s = %d AND %s = '%s'", "ChannelType", Integer.valueOf(chatTable.channelType), "ChannelID", chatTable.channelID), null);
                    this.db.delete(DBDefinition.TABEL_MAIL, String.format(Locale.US, "%s = '%s' AND %s <> %d AND %s <> %d", "ChannelID", chatTable.channelID, DBDefinition.MAIL_REWARD_STATUS, 0, DBDefinition.MAIL_SAVE_FLAG, 1), null);
                    this.db.setTransactionSuccessful();
                    if (chatTable.channelID.equals(MailManager.CHANNELID_FIGHT)) {
                        getDetectMailInfo();
                    }
                    closeCursor(null);
                    this.db.endTransaction();
                } finally {
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "deleteSysMailChannel err:", e);
                closeCursor(null);
                this.db.endTransaction();
            }
        } catch (Exception e2) {
            SDKLog.e(TAG, "deleteSysMailChannel 1 err:", e2);
        }
    }

    public void deleteSysMailFromDB(String str) {
        if (StringUtils.isEmpty(str) || !isDBAvailable()) {
            return;
        }
        try {
            try {
                try {
                    this.db.beginTransaction();
                    this.db.delete(DBDefinition.TABEL_MAIL, String.format(Locale.US, "%s = '%s'", DBDefinition.MAIL_ID, str), null);
                    this.db.setTransactionSuccessful();
                    MailData sysMailByID = getSysMailByID(str);
                    if (sysMailByID != null && sysMailByID.getType() == 8) {
                        getDetectMailInfo();
                    }
                    this.db.endTransaction();
                } catch (Exception e) {
                    SDKLog.e(TAG, "deleteSysMailFromDB err:", e);
                    this.db.endTransaction();
                }
            } catch (Exception e2) {
                SDKLog.e(TAG, "deleteSysMailFromDB 1 err:", e2);
            }
        } catch (Throwable th) {
            try {
                this.db.endTransaction();
            } catch (Exception e3) {
                SDKLog.e(TAG, "deleteSysMailFromDB 1 err:", e3);
            }
            throw th;
        }
    }

    public void deleteSysMailByCreateTimeFromDB(String str, long j) {
        if (StringUtils.isEmpty(str)) {
            return;
        }
        try {
            try {
                if (isDBAvailable()) {
                    try {
                        this.db.beginTransaction();
                        String strReplace = getSqlByChannelId(str) + " AND Status=1 AND CreateTime <= " + j;
                        if (StringUtils.isNotEmpty(strReplace) && strReplace.contains("WHERE")) {
                            strReplace = strReplace.replace("WHERE", " ");
                        }
                        SDKLog.d(TAG, "deleteSysMailByCreateTimeFromDB where:" + strReplace);
                        this.db.delete(DBDefinition.TABEL_MAIL, strReplace, null);
                        this.db.setTransactionSuccessful();
                        this.db.endTransaction();
                    } catch (Exception e) {
                        SDKLog.e(TAG, "deleteSysMailByCreateTimeFromDB err:", e);
                        this.db.endTransaction();
                    }
                }
            } catch (Throwable th) {
                try {
                    this.db.endTransaction();
                } catch (Exception e2) {
                    SDKLog.e(TAG, "deleteSysMailByCreateTimeFromDB 1 err:", e2);
                }
                throw th;
            }
        } catch (Exception e3) {
            SDKLog.e(TAG, "deleteSysMailByCreateTimeFromDB 1 err:", e3);
        }
    }

    public void deleteSysMail(ChatChannel chatChannel, String str) {
        if (StringUtils.isEmpty(str)) {
            return;
        }
        try {
            if (isDBAvailable()) {
                try {
                    try {
                        this.db.beginTransaction();
                        MailData sysMailByID = getSysMailByID(str);
                        if (sysMailByID != null) {
                            if (sysMailByID.getType() == 8) {
                                getDetectMailInfo();
                            }
                            if (sysMailByID.isUnread()) {
                                if (ChannelManager.getInstance().hasNewestReport(sysMailByID.getUid()) == 1) {
                                    getInstance().getLatestUnReadReportByType(1);
                                } else if (ChannelManager.getInstance().hasNewestReport(sysMailByID.getUid()) == 2) {
                                    getInstance().getLatestUnReadReportByType(2);
                                }
                            }
                        }
                        this.db.delete(DBDefinition.TABEL_MAIL, String.format(Locale.US, "%s = '%s'", DBDefinition.MAIL_ID, str), null);
                        this.db.setTransactionSuccessful();
                        this.db.endTransaction();
                    } catch (Exception e) {
                        SDKLog.e(TAG, "deleteSysMail err:", e);
                        this.db.endTransaction();
                    }
                } catch (Throwable th) {
                    try {
                        this.db.endTransaction();
                    } catch (Exception e2) {
                        SDKLog.e(TAG, "deleteSysMail 1 err:", e2);
                    }
                    throw th;
                }
            }
        } catch (Exception e3) {
            SDKLog.e(TAG, "deleteSysMail 1 err:", e3);
        }
    }

    private boolean isMsgExistsNew(ChatTable chatTable, MsgItem msgItem) {
        int i;
        String str;
        if (chatTable == null || msgItem == null || StringUtils.isEmpty(chatTable.getTableNameAndCreate()) || !isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                if (msgItem.isSelfMsg() && msgItem.isVoiceMessage()) {
                    str = String.format(Locale.US, "SELECT * FROM %s WHERE %s = '%s' AND %s = %d", chatTable.getTableNameAndCreate(), "UserID", msgItem.uid, DBDefinition.CHAT_COLUMN_LOCAL_SEND_TIME, Integer.valueOf(msgItem.sendLocalTime));
                } else {
                    str = String.format(Locale.US, "SELECT * FROM %s WHERE %s = '%s' AND %s = %d", chatTable.getTableNameAndCreate(), "UserID", msgItem.uid, "CreateTime", Integer.valueOf(msgItem.createTime));
                }
                cursorRawQuery = this.db.rawQuery(str, null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "isMsgExistsNew err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public boolean isMsgExists(ChatTable chatTable, int i, long j) {
        int i2;
        String str;
        if (chatTable == null || StringUtils.isEmpty(chatTable.getTableNameAndCreate()) || !isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                if (j != -1) {
                    str = String.format(Locale.US, "SELECT * FROM %s WHERE %s = %d AND %s = %d", chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_SEQUENCE_ID, Integer.valueOf(i), "CreateTime", Long.valueOf(j));
                } else {
                    str = String.format(Locale.US, "SELECT * FROM %s WHERE %s = %d", chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_SEQUENCE_ID, Integer.valueOf(i));
                }
                cursorRawQuery = this.db.rawQuery(str, null);
                i2 = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "isMsgExists err:", e);
                closeCursor(cursorRawQuery);
                i2 = 0;
            }
            return i2 > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public boolean isMessageChannelExist() {
        int i;
        if (!isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery("SELECT * FROM Channel WHERE (ChannelType = 2 AND ChannelID NOT LIKE '%@mod' AND ChannelID <> 'mod' AND ChannelID <> 'message') OR ChannelType = 3", null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "isMessageChannelExist err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public boolean isModChannelExist() {
        int i;
        if (!isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery("SELECT * FROM Channel WHERE ChannelType = 2 AND ChannelID LIKE '%@mod' AND ChannelID <> 'mod'", null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "isModChannelExist err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public boolean isDriftingBottleChannelExist() {
        int i;
        if (!isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery("SELECT * FROM Channel WHERE ChannelType = 2 AND ChannelID LIKE '%@driftingbottle' AND ChannelID <> 'driftingbottle'", null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "isDriftingBottleChannelExist err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public boolean isNearbyChannelExist() {
        int i;
        if (!isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery("SELECT * FROM Channel WHERE ChannelType = 2 AND ChannelID LIKE '%@nearby' AND ChannelID <> 'nearby'", null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "isNearbyChannelExist err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public boolean isChannelExists(ChatChannel chatChannel) {
        int i;
        if (chatChannel == null || chatChannel.channelType < 0 || StringUtils.isEmpty(chatChannel.channelID) || !isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = %d AND %s = '%s'", DBDefinition.TABEL_CHANNEL, "ChannelType", Integer.valueOf(chatChannel.channelType), "ChannelID", chatChannel.channelID), null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "isChannelExists err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    private boolean isUserMailExists(ChatTable chatTable, MsgItem msgItem) {
        int i;
        String str;
        if (chatTable == null || msgItem == null || StringUtils.isEmpty(chatTable.getTableNameAndCreate()) || !isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                if (msgItem.isSelfMsg() && msgItem.isVoiceMessage()) {
                    str = String.format(Locale.US, "SELECT * FROM %s WHERE %s = '%s'", chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_LOCAL_SEND_TIME, Integer.valueOf(msgItem.sendLocalTime));
                } else {
                    if (StringUtils.isEmpty(msgItem.mailId)) {
                        return false;
                    }
                    str = String.format(Locale.US, "SELECT * FROM %s WHERE %s = '%s'", chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_MAIL_ID, msgItem.mailId);
                }
                cursorRawQuery = this.db.rawQuery(str, null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "isUserMailExists err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public boolean isMailDataExists(String str) {
        int i;
        if (!isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = '%s'", DBDefinition.TABEL_MAIL, DBDefinition.MAIL_ID, str), null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "isMailDataExists err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public boolean isUpdateMailDataExists(String str) throws Throwable {
        Cursor cursorRawQuery;
        boolean z = false;
        if (!isDBAvailable()) {
            return false;
        }
        Cursor cursor = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = '%s'", DBDefinition.TABEL_MAIL, DBDefinition.MAIL_ID, str), null);
            } catch (Throwable th) {
                th = th;
            }
        } catch (Exception e) {
            e = e;
        }
        try {
            if (cursorRawQuery.moveToFirst()) {
                MailData mailData = new MailData(cursorRawQuery);
                if (mailData.getType() == 16 && StringUtils.isEmpty(mailData.getFromUser())) {
                    this.db.delete(DBDefinition.TABEL_MAIL, String.format(Locale.US, "%s = '%s'", DBDefinition.MAIL_ID, str), null);
                } else {
                    z = true;
                }
            }
            closeCursor(cursorRawQuery);
        } catch (Exception e2) {
            e = e2;
            cursor = cursorRawQuery;
            SDKLog.e(TAG, "isUpdateMailDataExists err:", e);
            closeCursor(cursor);
        } catch (Throwable th2) {
            th = th2;
            cursor = cursorRawQuery;
            closeCursor(cursor);
            throw th;
        }
        return z;
    }

    public String getSystemMailLatestId() {
        String string = "";
        if (!isDBAvailable()) {
            return "";
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = (SELECT %s(%s) FROM %s)", DBDefinition.TABEL_MAIL, "CreateTime", "max", "CreateTime", DBDefinition.TABEL_MAIL), null);
                if (cursorRawQuery.moveToFirst()) {
                    string = cursorRawQuery.getString(cursorRawQuery.getColumnIndex(DBDefinition.MAIL_ID));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getSystemMailLatestId err:", e);
            }
            return string;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r0v0, types: [boolean] */
    /* JADX WARN: Type inference failed for: r0v1 */
    /* JADX WARN: Type inference failed for: r0v12 */
    /* JADX WARN: Type inference failed for: r0v13 */
    /* JADX WARN: Type inference failed for: r0v14 */
    /* JADX WARN: Type inference failed for: r0v2, types: [android.database.Cursor] */
    /* JADX WARN: Type inference failed for: r0v4 */
    /* JADX WARN: Type inference failed for: r0v7, types: [android.database.Cursor] */
    /* JADX WARN: Type inference failed for: r9v0, types: [com.elex.chatservice.model.db.DBManager] */
    public MailData getLatestSystemMail() throws Throwable {
        Cursor cursorRawQuery;
        ?? IsDBAvailable = isDBAvailable();
        MailData mailData = null;
        try {
            if (IsDBAvailable == 0) {
                return null;
            }
            try {
                try {
                    try {
                        cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = (SELECT %s(%s) FROM %s)", DBDefinition.TABEL_MAIL, "CreateTime", "max", "CreateTime", DBDefinition.TABEL_MAIL), null);
                    } catch (Exception e) {
                        e = e;
                        cursorRawQuery = null;
                        SDKLog.e(TAG, "getLatestSystemMail err:", e);
                        IsDBAvailable = cursorRawQuery;
                        closeCursor(IsDBAvailable);
                        return mailData;
                    }
                    try {
                        boolean zMoveToFirst = cursorRawQuery.moveToFirst();
                        IsDBAvailable = cursorRawQuery;
                        if (zMoveToFirst) {
                            mailData = new MailData(cursorRawQuery);
                            IsDBAvailable = cursorRawQuery;
                        }
                    } catch (Exception e2) {
                        e = e2;
                        SDKLog.e(TAG, "getLatestSystemMail err:", e);
                        IsDBAvailable = cursorRawQuery;
                    }
                } catch (Throwable th) {
                    th = th;
                    IsDBAvailable = 0;
                }
            } catch (Exception e3) {
                e = e3;
            }
            closeCursor(IsDBAvailable);
            return mailData;
        } catch (Throwable th2) {
            th = th2;
        }
        closeCursor(IsDBAvailable);
        throw th;
    }

    public long getSystemMailLatestModifyTime() {
        long j = -1;
        if (!isDBAvailable()) {
            return -1L;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = (SELECT %s(%s) FROM %s)", DBDefinition.TABEL_CHANNEL, DBDefinition.CHANNEL_LATEST_MODIFY_TIME, "max", DBDefinition.CHANNEL_LATEST_MODIFY_TIME, DBDefinition.TABEL_CHANNEL), null);
                if (cursorRawQuery.moveToFirst()) {
                    j = cursorRawQuery.getLong(cursorRawQuery.getColumnIndex(DBDefinition.CHANNEL_LATEST_MODIFY_TIME));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getSystemMailLatestModifyTime err:", e);
            }
            return j;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public long getChatLatestTime(ChatTable chatTable) {
        long j = 0;
        if (chatTable == null || StringUtils.isEmpty(chatTable.getTableNameAndCreate()) || !isDBAvailable()) {
            return 0L;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT max(%s),%s FROM %s%s", "CreateTime", "CreateTime", chatTable.getTableNameAndCreate(), getDoNotIncludeWSMsgSQL(chatTable.channelType, true)), null);
                if (cursorRawQuery.moveToFirst() && cursorRawQuery.getColumnIndex("CreateTime") >= 0) {
                    j = cursorRawQuery.getLong(cursorRawQuery.getColumnIndex("CreateTime"));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getChatLatestTime err:", e);
            }
            return j;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public long getChatFirstTime(ChatTable chatTable) {
        long j = 0;
        if (chatTable == null || StringUtils.isEmpty(chatTable.getTableNameAndCreate()) || !isDBAvailable()) {
            return 0L;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT min(%s),%s FROM %s%s", "CreateTime", "CreateTime", chatTable.getTableNameAndCreate(), getDoNotIncludeWSMsgSQL(chatTable.channelType, true)), null);
                if (cursorRawQuery.moveToFirst() && cursorRawQuery.getColumnIndex("CreateTime") >= 0) {
                    j = cursorRawQuery.getLong(cursorRawQuery.getColumnIndex("CreateTime"));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getChatLatestTime err:", e);
            }
            return j;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    private String getDoNotIncludeWSMsgSQL(int i, boolean z) {
        return (WebSocketManager.isWebSocketEnabled() || !WebSocketManager.isSupportedType(i)) ? "" : (z ? " WHERE " : " AND ").concat("SequenceID > 0");
    }

    public MsgItem getChatLatestMsg(ChatTable chatTable, boolean z) throws Throwable {
        Cursor cursor;
        Cursor cursor2;
        MsgItem msgItem;
        if (chatTable == null || StringUtils.isEmpty(chatTable.getTableNameAndCreate()) || !isDBAvailable()) {
            return null;
        }
        String tableNameAndCreate = chatTable.getTableNameAndCreate();
        try {
            String doNotIncludeWSMsgSQL = getDoNotIncludeWSMsgSQL(chatTable.channelType, true);
            String strConcat = "";
            if (z && ChatServiceController.isAllianceTreasureHiden()) {
                strConcat = (StringUtils.isEmpty(doNotIncludeWSMsgSQL) ? " WHERE " : " AND ").concat(" Type <> 14 ");
            }
            String str = doNotIncludeWSMsgSQL + strConcat;
            String str2 = SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OP) ? String.format(Locale.US, "SELECT * FROM %s WHERE %s = (SELECT max(%s) FROM %s%s %s) ORDER BY %s DESC", tableNameAndCreate, "CreateTime", "CreateTime", tableNameAndCreate, str, MaskWordManager.getLanguageFilterWhereSql(), "CreateTime") : String.format(Locale.US, "SELECT * FROM %s WHERE %s = (SELECT max(%s) FROM %s%s) ORDER BY %s DESC", tableNameAndCreate, "CreateTime", "CreateTime", tableNameAndCreate, str, "CreateTime");
            SDKLog.v(TAG, "getChatLatestMsg channelID:" + chatTable.channelID + ", channelType:" + chatTable.channelType + ", sql:" + str2);
            Cursor cursorRawQuery = this.db.rawQuery(str2, null);
            while (true) {
                try {
                    if (!cursorRawQuery.moveToNext()) {
                        msgItem = null;
                        break;
                    }
                    MsgItem msgItem2 = new MsgItem(cursorRawQuery);
                    if (!MaskWordManager.isMaskWord(msgItem2) && !MaskWordManager.isCountryFilter(msgItem2)) {
                        msgItem = msgItem2;
                        break;
                    }
                } catch (Exception e) {
                    e = e;
                    cursor2 = cursorRawQuery;
                    try {
                        SDKLog.e(TAG, "getChatLatestMsg err:", e);
                        closeCursor(cursor2);
                        return null;
                    } catch (Throwable th) {
                        th = th;
                        cursor = cursor2;
                        closeCursor(cursor);
                        throw th;
                    }
                } catch (Throwable th2) {
                    th = th2;
                    cursor = cursorRawQuery;
                    closeCursor(cursor);
                    throw th;
                }
            }
            closeCursor(cursorRawQuery);
            return msgItem;
        } catch (Exception e2) {
            e = e2;
            cursor2 = null;
        } catch (Throwable th3) {
            th = th3;
            cursor = null;
        }
    }

    public long getSysMailChannelLatestTime(String str) {
        long j = 0;
        if (!isDBAvailable()) {
            return 0L;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                String sqlByChannelId = getSqlByChannelId(str);
                if (StringUtils.isNotEmpty(sqlByChannelId)) {
                    cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT max(%s),%s FROM %s %s", "CreateTime", "CreateTime", DBDefinition.TABEL_MAIL, sqlByChannelId), null);
                    if (cursorRawQuery.moveToFirst() && cursorRawQuery.getColumnIndex("CreateTime") >= 0) {
                        j = cursorRawQuery.getLong(cursorRawQuery.getColumnIndex("CreateTime"));
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getSysMailChannelLatestTime err:", e);
            }
            return j;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public long getSysMailChannelFirstTime(String str) {
        long j = 0;
        if (!isDBAvailable()) {
            return 0L;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                String sqlByChannelId = getSqlByChannelId(str);
                if (StringUtils.isNotEmpty(sqlByChannelId)) {
                    cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT min(%s),%s FROM %s %s", "CreateTime", "CreateTime", DBDefinition.TABEL_MAIL, sqlByChannelId), null);
                    if (cursorRawQuery.moveToFirst() && cursorRawQuery.getColumnIndex("CreateTime") >= 0) {
                        j = cursorRawQuery.getLong(cursorRawQuery.getColumnIndex("CreateTime"));
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getSysMailChannelLatestTime err:", e);
            }
            return j;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public int getMaxDBSeqId(ChatTable chatTable) {
        int i = 0;
        if (chatTable == null || StringUtils.isEmpty(chatTable.getTableNameAndCreate()) || !isDBAvailable()) {
            return 0;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT max(%s),%s FROM %s WHERE %s >= 0", "CreateTime", DBDefinition.CHAT_COLUMN_SEQUENCE_ID, chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_SEQUENCE_ID), null);
                if (cursorRawQuery.moveToFirst() && cursorRawQuery.getColumnIndex(DBDefinition.CHAT_COLUMN_SEQUENCE_ID) > 0) {
                    i = cursorRawQuery.getInt(cursorRawQuery.getColumnIndex(DBDefinition.CHAT_COLUMN_SEQUENCE_ID));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getMaxDBSeqId err:", e);
            }
            return i;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public int getMinDBSeqId(ChatTable chatTable) {
        int i = 0;
        if (chatTable == null || StringUtils.isEmpty(chatTable.getTableNameAndCreate()) || !isDBAvailable()) {
            return 0;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT min(%s),%s FROM %s WHERE %s >= 0", "CreateTime", DBDefinition.CHAT_COLUMN_SEQUENCE_ID, chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_SEQUENCE_ID), null);
                if (cursorRawQuery.moveToFirst() && cursorRawQuery.getColumnIndex(DBDefinition.CHAT_COLUMN_SEQUENCE_ID) > 0) {
                    i = cursorRawQuery.getInt(cursorRawQuery.getColumnIndex(DBDefinition.CHAT_COLUMN_SEQUENCE_ID));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getMinDBSeqId err:", e);
            }
            return i;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:12:0x0036 A[PHI: r2
      0x0036: PHI (r2v3 android.database.Cursor) = (r2v0 android.database.Cursor), (r2v5 android.database.Cursor) binds: [B:7:0x0012, B:9:0x002f] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public boolean hasMailDataInDB(java.lang.String r8) {
        /*
            r7 = this;
            boolean r0 = r7.isDBAvailable()
            r1 = 0
            if (r0 != 0) goto L8
            return r1
        L8:
            r0 = 1
            r2 = 0
            java.lang.String r8 = r7.getSqlByChannelId(r8)     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            boolean r3 = org.apache.commons.lang3.StringUtils.isNotEmpty(r8)     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            if (r3 == 0) goto L36
            java.util.Locale r3 = java.util.Locale.US     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            java.lang.String r4 = "SELECT * FROM %s %s"
            r5 = 2
            java.lang.Object[] r5 = new java.lang.Object[r5]     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            java.lang.String r6 = "Mail"
            r5[r1] = r6     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            r5[r0] = r8     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            java.lang.String r8 = java.lang.String.format(r3, r4, r5)     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            android.database.sqlite.SQLiteDatabase r3 = r7.db     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            android.database.Cursor r2 = r3.rawQuery(r8, r2)     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            boolean r8 = r2.moveToFirst()     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            if (r8 == 0) goto L36
            int r8 = r2.getInt(r1)     // Catch: java.lang.Throwable -> L3b java.lang.Exception -> L3d
            goto L37
        L36:
            r8 = 0
        L37:
            r7.closeCursor(r2)
            goto L49
        L3b:
            r8 = move-exception
            goto L4d
        L3d:
            r8 = move-exception
            java.lang.String r3 = "DBManager"
            java.lang.String r4 = "hasMailDataInDB err:"
            com.elex.chatservice.chatui.log.SDKLog.e(r3, r4, r8)     // Catch: java.lang.Throwable -> L3b
            r7.closeCursor(r2)
            r8 = 0
        L49:
            if (r8 <= 0) goto L4c
            r1 = 1
        L4c:
            return r1
        L4d:
            r7.closeCursor(r2)
            throw r8
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.db.DBManager.hasMailDataInDB(java.lang.String):boolean");
    }

    /* JADX WARN: Removed duplicated region for block: B:15:0x0040 A[PHI: r2
      0x0040: PHI (r2v3 android.database.Cursor) = (r2v0 android.database.Cursor), (r2v5 android.database.Cursor) binds: [B:7:0x0012, B:12:0x0039] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public boolean hasMailDataInDBByType(java.lang.String r8, int r9) {
        /*
            r7 = this;
            boolean r0 = r7.isDBAvailable()
            r1 = 0
            if (r0 != 0) goto L8
            return r1
        L8:
            r0 = 1
            r2 = 0
            java.lang.String r8 = r7.getSqlByChannelId(r8)     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            boolean r3 = org.apache.commons.lang3.StringUtils.isNotEmpty(r8)     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            if (r3 == 0) goto L40
            java.lang.String r3 = ""
            r4 = 4
            if (r9 != r4) goto L1b
            java.lang.String r3 = " AND RewardId <> '' AND RewardStatus = 0"
        L1b:
            java.util.Locale r9 = java.util.Locale.US     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            java.lang.String r4 = "SELECT * FROM %s %s %s"
            r5 = 3
            java.lang.Object[] r5 = new java.lang.Object[r5]     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            java.lang.String r6 = "Mail"
            r5[r1] = r6     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            r5[r0] = r8     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            r8 = 2
            r5[r8] = r3     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            java.lang.String r8 = java.lang.String.format(r9, r4, r5)     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            android.database.sqlite.SQLiteDatabase r9 = r7.db     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            android.database.Cursor r2 = r9.rawQuery(r8, r2)     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            boolean r8 = r2.moveToFirst()     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            if (r8 == 0) goto L40
            int r8 = r2.getInt(r1)     // Catch: java.lang.Throwable -> L45 java.lang.Exception -> L47
            goto L41
        L40:
            r8 = 0
        L41:
            r7.closeCursor(r2)
            goto L53
        L45:
            r8 = move-exception
            goto L57
        L47:
            r8 = move-exception
            java.lang.String r9 = "DBManager"
            java.lang.String r3 = "hasMailDataInDBByType err:"
            com.elex.chatservice.chatui.log.SDKLog.e(r9, r3, r8)     // Catch: java.lang.Throwable -> L45
            r7.closeCursor(r2)
            r8 = 0
        L53:
            if (r8 <= 0) goto L56
            r1 = 1
        L56:
            return r1
        L57:
            r7.closeCursor(r2)
            throw r8
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.db.DBManager.hasMailDataInDBByType(java.lang.String, int):boolean");
    }

    public void getLatestUnReadReportByType(int i) throws Throwable {
        Cursor cursor;
        MailData mailData;
        SDKLog.d(TAG, "getLatestUnReadReportByType type:" + i);
        if (isDBAvailable()) {
            Cursor cursor2 = null;
            Cursor cursor3 = null;
            MailData mailData2 = null;
            String str = "";
            if (i == 1) {
                str = "SELECT * FROM Mail WHERE Status = 0 AND Type = 4 AND Contents NOT LIKE '%\"battleType\":6%' AND Contents NOT LIKE '%\"msReport\":1%' ORDER BY CreateTime DESC";
            } else if (i == 2) {
                str = "SELECT * FROM Mail WHERE Status = 0 AND Type = 8 ORDER BY CreateTime DESC";
            }
            try {
                if (StringUtils.isNotEmpty(str)) {
                    Cursor cursorRawQuery = this.db.rawQuery(str, null);
                    try {
                        mailData = cursorRawQuery.moveToFirst() ? new MailData(cursorRawQuery) : null;
                        cursor3 = cursorRawQuery;
                    } catch (Exception e) {
                        cursor = cursorRawQuery;
                        e = e;
                        try {
                            SDKLog.e(TAG, "getLatestUnReadReportByType err:", e);
                            closeCursor(cursor);
                        } catch (Throwable th) {
                            th = th;
                            cursor2 = cursor;
                            closeCursor(cursor2);
                            throw th;
                        }
                    } catch (Throwable th2) {
                        th = th2;
                        cursor2 = cursorRawQuery;
                        closeCursor(cursor2);
                        throw th;
                    }
                } else {
                    mailData = null;
                }
                closeCursor(cursor3);
                mailData2 = mailData;
            } catch (Exception e2) {
                e = e2;
                cursor = null;
            } catch (Throwable th3) {
                th = th3;
            }
            ChannelManager.getInstance().setNewMailReport(i, mailData2);
        }
    }

    public String getSysMailChannelLatestId(String str) {
        String string = "";
        if (!isDBAvailable()) {
            return "";
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                String sqlByChannelId = getSqlByChannelId(str);
                if (StringUtils.isNotEmpty(sqlByChannelId)) {
                    cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT max(%s),%s FROM %s %s", "CreateTime", DBDefinition.MAIL_ID, DBDefinition.TABEL_MAIL, sqlByChannelId), null);
                    if (cursorRawQuery.moveToFirst()) {
                        string = cursorRawQuery.getString(cursorRawQuery.getColumnIndex(DBDefinition.MAIL_ID));
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getSysMailChannelLatestId err:", e);
            }
            return string;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public String getLatestId(ChatTable chatTable) {
        String string;
        String str = "";
        if (chatTable == null || StringUtils.isEmpty(chatTable.getTableNameAndCreate()) || !isDBAvailable()) {
            return "";
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = (SELECT %s(%s) FROM %s)", chatTable.getTableNameAndCreate(), "CreateTime", "max", "CreateTime", chatTable.getTableNameAndCreate()), null);
                if (cursorRawQuery.moveToFirst()) {
                    if (chatTable.channelType == 2) {
                        string = cursorRawQuery.getString(cursorRawQuery.getColumnIndex(DBDefinition.CHAT_COLUMN_MAIL_ID));
                    } else if (chatTable.channelType == 4) {
                        string = cursorRawQuery.getString(cursorRawQuery.getColumnIndex(DBDefinition.MAIL_ID));
                    }
                    str = string;
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getLatestId err:", e);
            }
            return str;
        } finally {
            closeCursor(null);
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r1v0 */
    /* JADX WARN: Type inference failed for: r1v1 */
    /* JADX WARN: Type inference failed for: r1v2, types: [android.database.Cursor] */
    /* JADX WARN: Type inference failed for: r1v6 */
    /* JADX WARN: Type inference failed for: r6v0, types: [com.elex.chatservice.model.db.DBManager] */
    /* JADX WARN: Type inference failed for: r7v1 */
    /* JADX WARN: Type inference failed for: r7v10 */
    /* JADX WARN: Type inference failed for: r7v11 */
    /* JADX WARN: Type inference failed for: r7v4, types: [android.database.Cursor] */
    /* JADX WARN: Type inference failed for: r7v9 */
    public MailData getSysMailByID(String str) {
        Cursor cursorRawQuery;
        ?? r1 = 0;
        mailData = null;
        r1 = 0;
        MailData mailData = null;
        if (!StringUtils.isEmpty(str)) {
            try {
                if (isDBAvailable()) {
                    try {
                    } catch (Exception e) {
                        e = e;
                    } catch (Throwable th) {
                        th = th;
                    }
                    try {
                        cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = '%s'", DBDefinition.TABEL_MAIL, DBDefinition.MAIL_ID, str), null);
                        try {
                            boolean zMoveToFirst = cursorRawQuery.moveToFirst();
                            str = cursorRawQuery;
                            if (zMoveToFirst) {
                                mailData = new MailData(cursorRawQuery);
                                str = cursorRawQuery;
                            }
                        } catch (Exception e2) {
                            e = e2;
                            SDKLog.e(TAG, "getSysMailByID err:", e);
                            str = cursorRawQuery;
                        }
                    } catch (Exception e3) {
                        e = e3;
                        cursorRawQuery = null;
                        SDKLog.e(TAG, "getSysMailByID err:", e);
                        str = cursorRawQuery;
                        closeCursor(str);
                        return mailData;
                    } catch (Throwable th2) {
                        th = th2;
                        closeCursor(r1);
                        throw th;
                    }
                    closeCursor(str);
                    return mailData;
                }
            } catch (Throwable th3) {
                th = th3;
                r1 = str;
            }
        }
        return null;
    }

    public MsgItem getUserMailByID(ChatTable chatTable, String str) throws Throwable {
        Cursor cursorRawQuery;
        Cursor cursor = null;
        msgItem = null;
        cursor = null;
        MsgItem msgItem = null;
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return null;
        }
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = '%s'", chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_MAIL_ID, str), null);
                try {
                    try {
                        if (cursorRawQuery.moveToFirst()) {
                            msgItem = new MsgItem(cursorRawQuery);
                        }
                    } catch (Exception e) {
                        e = e;
                        SDKLog.e(TAG, "getUserMailByID err:", e);
                    }
                } catch (Throwable th) {
                    th = th;
                    cursor = cursorRawQuery;
                    closeCursor(cursor);
                    throw th;
                }
            } catch (Exception e2) {
                e = e2;
                cursorRawQuery = null;
                SDKLog.e(TAG, "getUserMailByID err:", e);
                closeCursor(cursorRawQuery);
                return msgItem;
            } catch (Throwable th2) {
                th = th2;
                closeCursor(cursor);
                throw th;
            }
        } catch (Exception e3) {
            e = e3;
        } catch (Throwable th3) {
            th = th3;
        }
        closeCursor(cursorRawQuery);
        return msgItem;
    }

    private boolean isUserMailExistByType(ChatTable chatTable, int i) {
        boolean zMoveToFirst = false;
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = %d LIMIT 1", chatTable.getTableNameAndCreate(), "Type", Integer.valueOf(i)), null);
                zMoveToFirst = cursorRawQuery.moveToFirst();
            } catch (Exception e) {
                SDKLog.e(TAG, "isUserMailExistByType err:", e);
            }
            return zMoveToFirst;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public boolean isUserMailExistDifferentType(ChatTable chatTable) {
        boolean zMoveToFirst = false;
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s <> %d AND %s <> %d LIMIT 1", chatTable.getTableNameAndCreate(), "Type", 200, "Type", 300), null);
                zMoveToFirst = cursorRawQuery.moveToFirst();
            } catch (Exception e) {
                SDKLog.e(TAG, "isUserMailExistDifferentType err:", e);
            }
            return zMoveToFirst;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r1v0 */
    /* JADX WARN: Type inference failed for: r1v1 */
    /* JADX WARN: Type inference failed for: r1v2, types: [android.database.Cursor] */
    /* JADX WARN: Type inference failed for: r1v6 */
    /* JADX WARN: Type inference failed for: r6v0, types: [com.elex.chatservice.model.db.DBManager] */
    /* JADX WARN: Type inference failed for: r7v0, types: [com.elex.chatservice.model.db.ChatTable] */
    /* JADX WARN: Type inference failed for: r7v1 */
    /* JADX WARN: Type inference failed for: r7v12 */
    /* JADX WARN: Type inference failed for: r7v13 */
    /* JADX WARN: Type inference failed for: r7v14 */
    /* JADX WARN: Type inference failed for: r7v4, types: [android.database.Cursor] */
    public MsgItem getChatBySequeueId(ChatTable chatTable, int i) throws Throwable {
        Cursor cursorRawQuery;
        ?? r1 = 0;
        msgItem = null;
        r1 = 0;
        MsgItem msgItem = null;
        if (!StringUtils.isEmpty(chatTable.channelID) && isDBAvailable()) {
            try {
                if (i >= 1) {
                    try {
                    } catch (Exception e) {
                        e = e;
                    } catch (Throwable th) {
                        th = th;
                    }
                    try {
                        cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT * FROM %s WHERE %s = %d", chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_SEQUENCE_ID, Integer.valueOf(i)), null);
                        try {
                            boolean zMoveToFirst = cursorRawQuery.moveToFirst();
                            chatTable = cursorRawQuery;
                            if (zMoveToFirst) {
                                msgItem = new MsgItem(cursorRawQuery);
                                chatTable = cursorRawQuery;
                            }
                        } catch (Exception e2) {
                            e = e2;
                            SDKLog.e(TAG, "getChatBySequeueId err:", e);
                            chatTable = cursorRawQuery;
                        }
                    } catch (Exception e3) {
                        e = e3;
                        cursorRawQuery = null;
                        SDKLog.e(TAG, "getChatBySequeueId err:", e);
                        chatTable = cursorRawQuery;
                        closeCursor(chatTable);
                        return msgItem;
                    } catch (Throwable th2) {
                        th = th2;
                        closeCursor(r1);
                        throw th;
                    }
                    closeCursor(chatTable);
                    return msgItem;
                }
            } catch (Throwable th3) {
                th = th3;
                r1 = chatTable;
            }
        }
        return null;
    }

    public List<MsgItem> getMsgsByTime(ChatTable chatTable, int i, int i2) {
        ArrayList arrayList = new ArrayList();
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return arrayList;
        }
        Cursor cursorQueryMsgsByCreateTime = null;
        try {
            try {
                cursorQueryMsgsByCreateTime = queryMsgsByCreateTime(chatTable, i, i2);
                while (cursorQueryMsgsByCreateTime != null) {
                    if (!cursorQueryMsgsByCreateTime.moveToNext()) {
                        break;
                    }
                    MsgItem msgItem = new MsgItem(cursorQueryMsgsByCreateTime);
                    if (!MaskWordManager.isMaskWord(msgItem) && !MaskWordManager.isCountryFilter(msgItem)) {
                        arrayList.add(msgItem);
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getMsgsByTime err:", e);
            }
            return arrayList;
        } finally {
            closeCursor(cursorQueryMsgsByCreateTime);
        }
    }

    public List<MsgItem> getMsgsByTimeRange(ChatTable chatTable, int i, int i2) {
        ArrayList arrayList = new ArrayList();
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return arrayList;
        }
        Cursor cursorQueryMsgsByCreateTimeRange = null;
        try {
            try {
                cursorQueryMsgsByCreateTimeRange = queryMsgsByCreateTimeRange(chatTable, i, i2);
                while (cursorQueryMsgsByCreateTimeRange != null) {
                    if (!cursorQueryMsgsByCreateTimeRange.moveToNext()) {
                        break;
                    }
                    arrayList.add(new MsgItem(cursorQueryMsgsByCreateTimeRange));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getMsgsByTimeRange err:", e);
            }
            return arrayList;
        } finally {
            closeCursor(cursorQueryMsgsByCreateTimeRange);
        }
    }

    public boolean hasMsgItemInTable(ChatTable chatTable) {
        int i;
        if (!isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT count(*) FROM %s%s", chatTable.getTableNameAndCreate(), getDoNotIncludeWSMsgSQL(chatTable.channelType, true)), null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "hasMsgItemInTable err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public boolean hasMoreMsgItemInTable(ChatTable chatTable) {
        int i;
        if (!isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT count(*) FROM %s%s", chatTable.getTableNameAndCreate(), getDoNotIncludeWSMsgSQL(chatTable.channelType, true)), null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "hasMoreMsgItemInTable err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:39:0x00f4 A[PHI: r3
      0x00f4: PHI (r3v6 java.lang.String) = (r3v1 java.lang.String), (r3v8 java.lang.String) binds: [B:37:0x00f0, B:34:0x00e9] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private android.database.Cursor queryMsgsByCreateTime(com.elex.chatservice.model.db.ChatTable r19, int r20, int r21) {
        /*
            Method dump skipped, instruction units count: 343
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.db.DBManager.queryMsgsByCreateTime(com.elex.chatservice.model.db.ChatTable, int, int):android.database.Cursor");
    }

    private Cursor queryMsgsByCreateTimeRange(ChatTable chatTable, int i, int i2) {
        String str;
        String str2;
        if (!isDBAvailable() || i2 >= i) {
            return null;
        }
        String systemChatTableExtraSql = getSystemChatTableExtraSql(chatTable);
        if (chatTable.channelType == 0 || chatTable.channelType == 7) {
            str = "ChannelType = " + chatTable.channelType;
        } else {
            str = "";
        }
        if (StringUtils.isNotEmpty(str)) {
            str = " AND " + str;
        }
        if (i > 0) {
            if (StringUtils.isNotEmpty(systemChatTableExtraSql)) {
                systemChatTableExtraSql = " AND " + systemChatTableExtraSql;
            }
            if (SwitchUtils.atBugFixDisable) {
                str2 = String.format(Locale.US, "SELECT * FROM %s WHERE %s <= %d AND %s >= %d%s %s AND %s = %d %s ORDER BY %s DESC", chatTable.getTableNameAndCreate(), "CreateTime", Integer.valueOf(i), "CreateTime", Integer.valueOf(i2), getDoNotIncludeWSMsgSQL(chatTable.channelType, false), systemChatTableExtraSql, str, "CreateTime");
            } else {
                str2 = String.format(Locale.US, "SELECT * FROM %s WHERE %s <= %d AND %s >= %d %s %s %s ORDER BY %s DESC", chatTable.getTableNameAndCreate(), "CreateTime", Integer.valueOf(i), "CreateTime", Integer.valueOf(i2), getDoNotIncludeWSMsgSQL(chatTable.channelType, false), systemChatTableExtraSql, str, "CreateTime");
            }
        } else {
            String doNotIncludeWSMsgSQL = getDoNotIncludeWSMsgSQL(chatTable.channelType, true);
            if (StringUtils.isNotEmpty(systemChatTableExtraSql)) {
                if (StringUtils.isNotEmpty(doNotIncludeWSMsgSQL)) {
                    systemChatTableExtraSql = " AND " + systemChatTableExtraSql;
                } else {
                    systemChatTableExtraSql = " WHERE " + systemChatTableExtraSql;
                }
            }
            str2 = String.format(Locale.US, "SELECT * FROM %s %s %s %s %s >= %d %s ORDER BY %s DESC", chatTable.getTableNameAndCreate(), getDoNotIncludeWSMsgSQL(chatTable.channelType, true), systemChatTableExtraSql, (StringUtils.isEmpty(systemChatTableExtraSql) && StringUtils.isEmpty(doNotIncludeWSMsgSQL)) ? "WHERE" : "AND", "CreateTime", Integer.valueOf(i2), str, "CreateTime");
        }
        Cursor cursorRawQuery = this.db.rawQuery(str2, null);
        SDKLog.v(TAG, "queryMsgsByCreateTimeRange channelID:" + chatTable.channelID + ", channelType:" + chatTable.channelType + ", sql:" + str2);
        return cursorRawQuery;
    }

    public List<MsgItem> getChatMsgBySection(ChatTable chatTable, int i, int i2) {
        ArrayList arrayList = new ArrayList();
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return arrayList;
        }
        Cursor cursorQueryChatBySection = null;
        try {
            try {
                cursorQueryChatBySection = queryChatBySection(chatTable, i, i2);
                while (cursorQueryChatBySection != null) {
                    if (!cursorQueryChatBySection.moveToNext()) {
                        break;
                    }
                    MsgItem msgItem = new MsgItem(cursorQueryChatBySection);
                    if (!MaskWordManager.isMaskWord(msgItem) && !MaskWordManager.isCountryFilter(msgItem)) {
                        arrayList.add(msgItem);
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getChatMsgBySection err:", e);
            }
            return arrayList;
        } finally {
            closeCursor(cursorQueryChatBySection);
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r2v0 */
    /* JADX WARN: Type inference failed for: r2v1 */
    /* JADX WARN: Type inference failed for: r2v12 */
    /* JADX WARN: Type inference failed for: r2v14 */
    /* JADX WARN: Type inference failed for: r2v2, types: [android.database.Cursor] */
    /* JADX WARN: Type inference failed for: r2v4 */
    /* JADX WARN: Type inference failed for: r2v5, types: [android.graphics.Point] */
    /* JADX WARN: Type inference failed for: r2v7 */
    /* JADX WARN: Type inference failed for: r7v0, types: [com.elex.chatservice.model.db.DBManager] */
    public Point getHistorySeqIdRange(ChatTable chatTable, int i, int i2) throws Throwable {
        Point point;
        ?? r2 = 0;
        Point point2 = null;
        r2 = 0;
        Cursor cursor = null;
        if (!StringUtils.isEmpty(chatTable.channelID)) {
            try {
                if (isDBAvailable()) {
                    try {
                    } catch (Exception e) {
                        e = e;
                    }
                    try {
                        Cursor cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT %s FROM %s WHERE %s < %d AND %s > 0 ORDER BY %s DESC LIMIT %d", DBDefinition.CHAT_COLUMN_SEQUENCE_ID, chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_SEQUENCE_ID, Integer.valueOf(i), DBDefinition.CHAT_COLUMN_SEQUENCE_ID, DBDefinition.CHAT_COLUMN_SEQUENCE_ID, Integer.valueOf(i2)), null);
                        while (cursorRawQuery.moveToNext()) {
                            try {
                                int i3 = cursorRawQuery.getInt(cursorRawQuery.getColumnIndex(DBDefinition.CHAT_COLUMN_SEQUENCE_ID));
                                if (point2 == null) {
                                    point2 = new Point(i3, i3);
                                } else {
                                    point2.x = i3;
                                }
                            } catch (Exception e2) {
                                e = e2;
                                Point point3 = point2;
                                cursor = cursorRawQuery;
                                point = point3;
                                SDKLog.e(TAG, "getHistorySeqIdRange err:", e);
                                closeCursor(cursor);
                                r2 = point;
                            } catch (Throwable th) {
                                th = th;
                                r2 = cursorRawQuery;
                                closeCursor(r2);
                                throw th;
                            }
                        }
                        closeCursor(cursorRawQuery);
                        r2 = point2;
                    } catch (Exception e3) {
                        e = e3;
                        point = null;
                        SDKLog.e(TAG, "getHistorySeqIdRange err:", e);
                        closeCursor(cursor);
                        r2 = point;
                        return r2;
                    } catch (Throwable th2) {
                        th = th2;
                    }
                    return r2;
                }
            } catch (Throwable th3) {
                th = th3;
            }
        }
        return null;
    }

    private String getSystemChatTableExtraSql(ChatTable chatTable) {
        return ChatDBManager.queryMessageTypeWhere(chatTable);
    }

    public Pair<Long, Long> getHistoryTimeRange(ChatTable chatTable, int i, int i2) throws Throwable {
        Cursor cursor;
        Pair<Long, Long> pair;
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return null;
        }
        try {
            String systemChatTableExtraSql = getSystemChatTableExtraSql(chatTable);
            if (StringUtils.isNotEmpty(systemChatTableExtraSql)) {
                systemChatTableExtraSql = " AND " + systemChatTableExtraSql;
            }
            String str = "";
            if ((chatTable.channelType == 0 || chatTable.channelType == 7) && SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OP)) {
                String languageFilterSql = MaskWordManager.getLanguageFilterSql();
                if (!TextUtils.isEmpty(languageFilterSql)) {
                    str = " AND (" + languageFilterSql + ") ";
                }
            }
            String str2 = String.format(Locale.US, "SELECT %s FROM %s WHERE %s < %d%s %s %s ORDER BY %s DESC LIMIT %d", "CreateTime", chatTable.getTableNameAndCreate(), "CreateTime", Integer.valueOf(i), getDoNotIncludeWSMsgSQL(chatTable.channelType, false), systemChatTableExtraSql, str, "CreateTime", Integer.valueOf(i2));
            Cursor cursorRawQuery = this.db.rawQuery(str2, null);
            try {
                try {
                    SDKLog.v(TAG, "getHistoryTimeRange channelID:" + chatTable.channelID + ", channelType:" + chatTable.channelType + ", sql:" + str2);
                    Pair<Long, Long> pair2 = null;
                    while (cursorRawQuery.moveToNext()) {
                        try {
                            long j = cursorRawQuery.getLong(cursorRawQuery.getColumnIndex("CreateTime"));
                            pair2 = pair2 == null ? new Pair<>(Long.valueOf(j), Long.valueOf(j)) : new Pair<>(Long.valueOf(j), (Long) pair2.second);
                        } catch (Exception e) {
                            e = e;
                            pair = pair2;
                            cursor = cursorRawQuery;
                            try {
                                SDKLog.e(TAG, "getHistoryTimeRange err:", e);
                                closeCursor(cursor);
                                return pair;
                            } catch (Throwable th) {
                                th = th;
                                closeCursor(cursor);
                                throw th;
                            }
                        }
                    }
                    closeCursor(cursorRawQuery);
                    return pair2;
                } catch (Exception e2) {
                    e = e2;
                    cursor = cursorRawQuery;
                    pair = null;
                    SDKLog.e(TAG, "getHistoryTimeRange err:", e);
                    closeCursor(cursor);
                    return pair;
                }
            } catch (Throwable th2) {
                th = th2;
                cursor = cursorRawQuery;
                closeCursor(cursor);
                throw th;
            }
        } catch (Exception e3) {
            e = e3;
            cursor = null;
        } catch (Throwable th3) {
            th = th3;
            cursor = null;
        }
    }

    private Cursor queryChatBySection(ChatTable chatTable, int i, int i2) {
        if (!isDBAvailable()) {
            return null;
        }
        int iMin = Math.min(i, i2);
        int iMax = Math.max(i, i2);
        String systemChatTableExtraSql = getSystemChatTableExtraSql(chatTable);
        if (StringUtils.isNotEmpty(systemChatTableExtraSql)) {
            systemChatTableExtraSql = " AND " + systemChatTableExtraSql;
        }
        String str = chatTable.channelType + "";
        if ((chatTable.channelType == 0 || chatTable.channelType == 7) && SwitchManager.isEnable(Constant.CHAT_LATEST_MESSAGE_OP)) {
            String languageFilterSql = MaskWordManager.getLanguageFilterSql();
            if (!TextUtils.isEmpty(languageFilterSql)) {
                str = str + " AND (" + languageFilterSql + ") ";
            }
        }
        String str2 = String.format(Locale.US, "SELECT * FROM %s WHERE %s >= %d AND %s <= %d %s AND %s = %s ORDER BY %s DESC", chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_SEQUENCE_ID, Integer.valueOf(iMin), DBDefinition.CHAT_COLUMN_SEQUENCE_ID, Integer.valueOf(iMax), systemChatTableExtraSql, "Type", str, DBDefinition.CHAT_COLUMN_SEQUENCE_ID);
        Cursor cursorRawQuery = this.db.rawQuery(str2, null);
        SDKLog.v(TAG, "queryChatBySection channelID:" + chatTable.channelID + ", channelType:" + chatTable.channelType + ", sql:" + str2);
        return cursorRawQuery;
    }

    public int getUnreadCountOfSysMail(ChatTable chatTable) {
        int i = 0;
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return 0;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT COUNT(*) FROM %s %s AND %s = %s", DBDefinition.TABEL_MAIL, getSqlByChannelId(chatTable.channelID), "Status", 0), null);
                if (cursorRawQuery.moveToFirst()) {
                    i = cursorRawQuery.getInt(0);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getUnreadCountOfSysMail err:", e);
            }
            return i;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public ArrayList<MailData> getSysMailByTime(ChatTable chatTable, long j, int i) {
        Cursor cursorQueryMailByCreateTime;
        ArrayList<MailData> arrayList = new ArrayList<>();
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return arrayList;
        }
        Cursor cursor = null;
        try {
            try {
                if (ChatServiceController.isNewMailUIEnable) {
                    cursorQueryMailByCreateTime = queryMailByCreateTime(chatTable.channelID, j, i, false);
                } else {
                    cursorQueryMailByCreateTime = queryMailByCreateTime(chatTable, j, i, false);
                }
                cursor = cursorQueryMailByCreateTime;
                while (cursor != null) {
                    if (!cursor.moveToNext()) {
                        break;
                    }
                    arrayList.add(new MailData(cursor));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getSysMailByTime err:", e);
            }
            return arrayList;
        } finally {
            closeCursor(cursor);
        }
    }

    public ArrayList<MailData> getRecycleMailByTime(ChatTable chatTable, long j, int i) {
        SDKLog.d(TAG, "getRecycleMailByTime recycleTime:" + j);
        ArrayList<MailData> arrayList = new ArrayList<>();
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return arrayList;
        }
        Cursor cursorQueryMailByRecycleTime = null;
        try {
            try {
                cursorQueryMailByRecycleTime = queryMailByRecycleTime(chatTable.channelID, j, i, false);
                ChatChannel channel = ChannelManager.getInstance().getChannel(chatTable);
                while (cursorQueryMailByRecycleTime != null) {
                    if (!cursorQueryMailByRecycleTime.moveToNext()) {
                        break;
                    }
                    MailData mailData = new MailData(cursorQueryMailByRecycleTime);
                    if (channel != null && (channel.latestLoadedMailRecycleTime == -1 || channel.latestLoadedMailRecycleTime > mailData.getRecycleTime())) {
                        channel.latestLoadedMailRecycleTime = mailData.getRecycleTime();
                    }
                    arrayList.add(mailData);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getRecycleMailByTime err:", e);
            }
            return arrayList;
        } finally {
            closeCursor(cursorQueryMailByRecycleTime);
        }
    }

    public ArrayList<MailData> getUnreadSysMailByTime(ChatTable chatTable, long j, int i) {
        ArrayList<MailData> arrayList = new ArrayList<>();
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return arrayList;
        }
        Cursor cursorQueryUnreadMailByCreateTime = null;
        try {
            try {
                cursorQueryUnreadMailByCreateTime = queryUnreadMailByCreateTime(chatTable.channelID, j, i, false);
                while (cursorQueryUnreadMailByCreateTime != null) {
                    if (!cursorQueryUnreadMailByCreateTime.moveToNext()) {
                        break;
                    }
                    arrayList.add(new MailData(cursorQueryUnreadMailByCreateTime));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getUnreadSysMailByTime err:", e);
            }
            return arrayList;
        } finally {
            closeCursor(cursorQueryUnreadMailByCreateTime);
        }
    }

    public int getSysMailDBCountByTime(ChatTable chatTable, int i) {
        Cursor cursorQueryMailByCreateTime;
        int i2 = 0;
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return 0;
        }
        Cursor cursor = null;
        try {
            try {
                if (ChatServiceController.isNewMailUIEnable) {
                    cursorQueryMailByCreateTime = queryMailByCreateTime(chatTable.channelID, i, -1, true);
                } else {
                    cursorQueryMailByCreateTime = queryMailByCreateTime(chatTable, i, -1, true);
                }
                cursor = cursorQueryMailByCreateTime;
                if (cursor != null && cursor.moveToFirst()) {
                    i2 = cursor.getInt(0);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getSysMailDBCountByTime err:", e);
            }
            return i2;
        } finally {
            closeCursor(cursor);
        }
    }

    public int getUnreadSysMailDBCountByTime(ChatTable chatTable, int i) {
        int i2 = 0;
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return 0;
        }
        Cursor cursorQueryUnreadMailByCreateTime = null;
        try {
            try {
                cursorQueryUnreadMailByCreateTime = queryUnreadMailByCreateTime(chatTable.channelID, i, -1, true);
                if (cursorQueryUnreadMailByCreateTime != null && cursorQueryUnreadMailByCreateTime.moveToFirst()) {
                    i2 = cursorQueryUnreadMailByCreateTime.getInt(0);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getUnreadSysMailDBCountByTime err:", e);
            }
            return i2;
        } finally {
            closeCursor(cursorQueryUnreadMailByCreateTime);
        }
    }

    public int getNearbyUnreadChannelCount(ChatTable chatTable) {
        int i = 0;
        if (StringUtils.isEmpty(chatTable.channelID) || !isDBAvailable()) {
            return 0;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                SDKLog.d(TAG, "getNearbyUnreadChannelCount sql:SELECT count(*) FROM Channel WHERE ChannelID LIKE '%@nearby' AND ChannelID <> 'nearby' AND UnreadCount > 0");
                cursorRawQuery = this.db.rawQuery("SELECT count(*) FROM Channel WHERE ChannelID LIKE '%@nearby' AND ChannelID <> 'nearby' AND UnreadCount > 0", null);
                if (cursorRawQuery != null && cursorRawQuery.moveToFirst()) {
                    i = cursorRawQuery.getInt(0);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getNearbyUnreadChannelCount err:", e);
            }
            return i;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public int getLoadMoreMaxSeqId(ChatTable chatTable, int i) throws Throwable {
        Cursor cursor;
        Cursor cursorRawQuery;
        int i2;
        int i3 = i - 1;
        if (chatTable == null || StringUtils.isEmpty(chatTable.getTableNameAndCreate()) || !isDBAvailable()) {
            return i3;
        }
        Cursor cursorRawQuery2 = null;
        try {
            cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT max(%s),%s FROM %s WHERE %s < %d AND %s > 0 %s", DBDefinition.CHAT_COLUMN_SEQUENCE_ID, DBDefinition.CHAT_COLUMN_SEQUENCE_ID, chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_SEQUENCE_ID, Integer.valueOf(i), DBDefinition.CHAT_COLUMN_SEQUENCE_ID, UserManager.getInstance().getShieldSql()), null);
            try {
            } catch (Exception e) {
                e = e;
                cursor = null;
                cursorRawQuery2 = cursorRawQuery;
                try {
                    SDKLog.e(TAG, "getLoadMoreMaxSeqId err:", e);
                    closeCursor(cursorRawQuery2);
                    closeCursor(cursor);
                } catch (Throwable th) {
                    th = th;
                    closeCursor(cursorRawQuery2);
                    closeCursor(cursor);
                    throw th;
                }
            } catch (Throwable th2) {
                th = th2;
                cursor = null;
                cursorRawQuery2 = cursorRawQuery;
                closeCursor(cursorRawQuery2);
                closeCursor(cursor);
                throw th;
            }
        } catch (Exception e2) {
            e = e2;
            cursor = null;
        } catch (Throwable th3) {
            th = th3;
            cursor = null;
        }
        if (cursorRawQuery.moveToFirst() && cursorRawQuery.getInt(cursorRawQuery.getColumnIndex(DBDefinition.CHAT_COLUMN_SEQUENCE_ID)) > 0) {
            i2 = cursorRawQuery.getInt(cursorRawQuery.getColumnIndex(DBDefinition.CHAT_COLUMN_SEQUENCE_ID));
        } else {
            cursorRawQuery2 = this.db.rawQuery(String.format(Locale.US, "SELECT min(%s),%s FROM %s WHERE %s < %d AND %s > 0", DBDefinition.CHAT_COLUMN_SEQUENCE_ID, DBDefinition.CHAT_COLUMN_SEQUENCE_ID, chatTable.getTableNameAndCreate(), DBDefinition.CHAT_COLUMN_SEQUENCE_ID, Integer.valueOf(i), DBDefinition.CHAT_COLUMN_SEQUENCE_ID), null);
            if (cursorRawQuery2.moveToFirst() && cursorRawQuery2.getInt(cursorRawQuery2.getColumnIndex(DBDefinition.CHAT_COLUMN_SEQUENCE_ID)) > 0) {
                i2 = cursorRawQuery2.getInt(cursorRawQuery2.getColumnIndex(DBDefinition.CHAT_COLUMN_SEQUENCE_ID)) - 1;
            }
            closeCursor(cursorRawQuery);
            closeCursor(cursorRawQuery2);
            return i3;
        }
        i3 = i2;
        closeCursor(cursorRawQuery);
        closeCursor(cursorRawQuery2);
        return i3;
    }

    public ArrayList<MailData> getSysMailFromDB(String str, int i) {
        ArrayList<MailData> arrayList = new ArrayList<>();
        if (StringUtils.isEmpty(str) || !isDBAvailable()) {
            return arrayList;
        }
        Cursor cursorQueryMail = null;
        try {
            try {
                cursorQueryMail = queryMail(str, i);
                while (cursorQueryMail != null) {
                    if (!cursorQueryMail.moveToNext()) {
                        break;
                    }
                    arrayList.add(new MailData(cursorQueryMail));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getSysMailFromDB err:", e);
            }
            return arrayList;
        } finally {
            closeCursor(cursorQueryMail);
        }
    }

    public int getSysMailCountByTypeInDB(String str) {
        int i = 0;
        if ((StringUtils.isEmpty(str) && !isDBAvailable()) || StringUtils.isEmpty(getSqlByChannelId(str))) {
            return 0;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery("SELECT count(*) FROM Mail" + getSqlByChannelId(str), null);
                if (cursorRawQuery.moveToFirst()) {
                    i = cursorRawQuery.getInt(0);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getSysMailCountByTypeInDB err:", e);
            }
            return i;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    private Cursor queryMailByCreateTime(ChatTable chatTable, long j, int i, boolean z) {
        String str;
        String str2;
        if (!isDBAvailable()) {
            return null;
        }
        String str3 = "";
        if (!z) {
            str = Marker.ANY_MARKER;
            str2 = " ORDER BY CreateTime DESC";
        } else {
            str = "COUNT(*)";
            str2 = "";
        }
        if (j == -1) {
            if (chatTable.isChannelType()) {
                int mailTypeByChannelId = chatTable.getMailTypeByChannelId();
                if (mailTypeByChannelId > 0) {
                    str3 = String.format(Locale.US, "SELECT %s FROM %s WHERE %s='%s' OR %s=%d ".concat(str2), str, DBDefinition.TABEL_MAIL, "ChannelID", chatTable.channelID, "Type", Integer.valueOf(mailTypeByChannelId));
                }
            } else {
                str3 = String.format(Locale.US, "SELECT %s FROM %s WHERE %s='%s' AND %s<>%d AND %s<>%d AND %s<>%d AND %s<>%d ".concat(str2), str, DBDefinition.TABEL_MAIL, "ChannelID", chatTable.channelID, "Type", 5, "Type", 18, "Type", 21, "Type", 42);
            }
        } else if (chatTable.isChannelType()) {
            int mailTypeByChannelId2 = chatTable.getMailTypeByChannelId();
            if (mailTypeByChannelId2 > 0) {
                str3 = String.format(Locale.US, "SELECT %s FROM %s WHERE ( %s='%s' OR %s=%d ) AND %s <= %d ".concat(str2), str, DBDefinition.TABEL_MAIL, "ChannelID", chatTable.channelID, "Type", Integer.valueOf(mailTypeByChannelId2), "CreateTime", Long.valueOf(j));
            }
        } else {
            str3 = String.format(Locale.US, "SELECT %s FROM %s WHERE %s='%s' AND %s<>%d AND %s<>%d AND %s<>%d AND %s <= %d ".concat(str2), str, DBDefinition.TABEL_MAIL, "ChannelID", chatTable.channelID, "Type", 5, "Type", 21, "Type", 18, "CreateTime", Long.valueOf(j));
        }
        if (i > 0) {
            str3 = str3 + " LIMIT " + i;
        }
        SDKLog.d(TAG, "queryMailByCreateTime sql:" + str3);
        return this.db.rawQuery(str3, null);
    }

    private String getSqlByChannelId(String str) {
        String str2;
        String str3;
        List<Integer> list;
        if (str.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            return " WHERE (RewardId <> '' AND RewardStatus = 1 AND SaveFlag <> 1 AND Status = 1 ) ";
        }
        List<Integer> channelTypeArrayByChannel = MailManager.getInstance().getChannelTypeArrayByChannel(str);
        if (channelTypeArrayByChannel == null || channelTypeArrayByChannel.size() <= 0) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        String[] strArr = {LanguageKeys.MAIL_TITLE_114111, LanguageKeys.MAIL_TITLE_105726, LanguageKeys.MAIL_TITLE_105727, LanguageKeys.MAIL_TITLE_105728, LanguageKeys.MAIL_TITLE_105729, LanguageKeys.MAIL_TITLE_105730, LanguageKeys.MAIL_TITLE_115429, "9100164", "9100165", "9100166", "9100167", "9100168"};
        StringBuilder sb2 = new StringBuilder();
        StringBuilder sb3 = new StringBuilder();
        if (!MailManager.dragonTowerMailEnable) {
            str2 = "";
            str3 = str2;
        } else {
            str2 = "Contents NOT LIKE '%\"battleType\":10%' AND Contents NOT LIKE '%\"battleType\":11%' AND ";
            str3 = "Contents LIKE '%\"battleType\":10%' OR Contents LIKE '%\"battleType\":11%'";
        }
        String str4 = "Contents NOT LIKE '%\"battleType\":6%' AND " + str2 + "Contents NOT LIKE '%\"msReport\":1%'";
        int i = 0;
        for (int i2 = 0; i2 < 12; i2++) {
            if (i2 > 0) {
                sb2.append(" OR ");
                sb3.append(" AND ");
            }
            sb2.append("Title = ");
            sb2.append(strArr[i2]);
            sb3.append("Title <> ");
            sb3.append(strArr[i2]);
        }
        if (StringUtils.isNotEmpty(sb3.toString())) {
            sb3.append(" AND Title <> '137460' AND Title <> '2910539' AND Title <> '133270' AND Title <> '150335' AND Title <> '105742' AND Title <> '150717'");
        } else {
            sb3.append("Title <> '137460' AND Title <> '2910539' AND Title <> '133270' AND Title <> '150335' AND Title <> '105742' AND Title <> '150717'");
        }
        while (i < channelTypeArrayByChannel.size()) {
            int iIntValue = channelTypeArrayByChannel.get(i).intValue();
            if (iIntValue > 0) {
                if (i > 0) {
                    sb.append(" OR ");
                }
                list = channelTypeArrayByChannel;
                if (str.equals("alliance") && iIntValue == 2 && StringUtils.isNotEmpty(sb2.toString())) {
                    sb.append("(Type = ");
                    sb.append(iIntValue);
                    sb.append(" AND (");
                    sb.append((CharSequence) sb2);
                    sb.append("))");
                } else if (str.equals(MailManager.CHANNELID_SYSTEM) && iIntValue == 2 && StringUtils.isNotEmpty(sb3.toString())) {
                    sb.append("(Type = ");
                    sb.append(iIntValue);
                    sb.append(" AND (");
                    sb.append((CharSequence) sb3);
                    sb.append("))");
                } else if (str.equals(MailManager.CHANNELID_FIGHT) && iIntValue == 4 && StringUtils.isNotEmpty(str4)) {
                    sb.append("(Type = ");
                    sb.append(iIntValue);
                    sb.append(" AND (");
                    sb.append(str4);
                    sb.append("))");
                } else if (str.equals(MailManager.CHANNELID_KNIGHT) && iIntValue == 4 && StringUtils.isNotEmpty("Contents LIKE '%\"battleType\":6%'")) {
                    sb.append("(Type = ");
                    sb.append(iIntValue);
                    sb.append(" AND (Contents LIKE '%\"battleType\":6%'))");
                } else if (str.equals(MailManager.CHANNELID_FIGHT) && iIntValue == 2) {
                    sb.append("(Type = ");
                    sb.append(iIntValue);
                    sb.append(" AND (Title = '105742' ))");
                } else if (str.equals("event") && iIntValue == 4 && StringUtils.isNotEmpty("Contents LIKE '%\"msReport\":1%'")) {
                    sb.append("(Type = ");
                    sb.append(iIntValue);
                    sb.append(" AND (Contents LIKE '%\"msReport\":1%'))");
                } else if (str.equals(MailManager.CHANNELID_DRAGON_TOWER) && iIntValue == 4 && StringUtils.isNotEmpty(str3)) {
                    sb.append("(Type = ");
                    sb.append(iIntValue);
                    sb.append(" AND (");
                    sb.append(str3);
                    sb.append("))");
                } else {
                    sb.append("Type = ");
                    sb.append(iIntValue);
                }
            } else {
                list = channelTypeArrayByChannel;
            }
            i++;
            channelTypeArrayByChannel = list;
        }
        if (str.equals("event")) {
            if (StringUtils.isNotEmpty(sb.toString())) {
                sb.append(" OR (Type = 2 AND (Title = '137460' OR Title = '2910539' OR Title = '133270' OR Title = '150335' OR Title = '150717'))");
            } else {
                sb.append("(Type = 2 AND (Title = '137460' OR Title = '2910539' OR Title = '133270' OR Title = '150335' OR Title = '150717'))");
            }
        }
        if (!StringUtils.isNotEmpty(sb.toString())) {
            return "";
        }
        sb.append(" )");
        return (" WHERE (" + ((Object) sb)) + " AND NOT ( RewardId <> '' AND RewardStatus = 1 AND SaveFlag <> 1 AND Status = 1 )";
    }

    private Cursor queryMailByRecycleTime(String str, long j, int i, boolean z) {
        String str2;
        String str3;
        String str4;
        if (!isDBAvailable() || StringUtils.isEmpty(str) || StringUtils.isEmpty(getSqlByChannelId(str))) {
            return null;
        }
        if (!z) {
            str2 = Marker.ANY_MARKER;
            str3 = " ORDER BY RecycleTime DESC";
        } else {
            str2 = "COUNT(*)";
            str3 = "";
        }
        String str5 = "SELECT " + str2 + " FROM Mail" + getSqlByChannelId(str);
        if (!z) {
            Cursor cursorRawQuery = this.db.rawQuery("SELECT COUNT(*) FROM Mail" + getSqlByChannelId(str) + " AND RecycleTime = " + j, null);
            int i2 = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            closeCursor(cursorRawQuery);
            SDKLog.d(TAG, "queryMailByRecycleTime count: " + i2);
            if (i2 >= 20) {
                i = i2 + 1;
            }
        }
        if (j == -1) {
            str4 = str5 + str3;
        } else {
            str4 = str5 + " AND RecycleTime <= " + j + str3;
        }
        SDKLog.d(TAG, "queryMailByRecycleTime sql: " + str4);
        if (i > 0) {
            str4 = str4 + " LIMIT " + i;
        }
        SDKLog.d(TAG, "queryMailByRecycleTime 1 sql:" + str4);
        return this.db.rawQuery(str4, null);
    }

    private Cursor queryMailByCreateTime(String str, long j, int i, boolean z) {
        String str2;
        String str3;
        String str4;
        if (!isDBAvailable() || StringUtils.isEmpty(str) || StringUtils.isEmpty(getSqlByChannelId(str))) {
            return null;
        }
        if (!z) {
            str2 = Marker.ANY_MARKER;
            str3 = " ORDER BY CreateTime DESC";
        } else {
            str2 = "COUNT(*)";
            str3 = "";
        }
        String str5 = "SELECT " + str2 + " FROM Mail" + getSqlByChannelId(str);
        if (!z) {
            Cursor cursorRawQuery = this.db.rawQuery("SELECT COUNT(*) FROM Mail" + getSqlByChannelId(str) + " AND CreateTime = " + j, null);
            int i2 = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            closeCursor(cursorRawQuery);
            SDKLog.d(TAG, "queryMailByCreateTime count:" + i2);
            if (i2 >= 20) {
                i = i2 + 1;
            }
        }
        if (j == -1) {
            str4 = str5 + str3;
        } else {
            str4 = str5 + " AND CreateTime <= " + j + str3;
        }
        if (i > 0) {
            str4 = str4 + " LIMIT " + i;
        }
        SDKLog.d(TAG, "queryMailByCreateTime sql:" + str4);
        return this.db.rawQuery(str4, null);
    }

    private Cursor queryUnreadMailByCreateTime(String str, long j, int i, boolean z) {
        String str2;
        String str3;
        String str4;
        if (!isDBAvailable() || StringUtils.isEmpty(str) || StringUtils.isEmpty(getSqlByChannelId(str))) {
            return null;
        }
        if (!z) {
            str2 = Marker.ANY_MARKER;
            str3 = " ORDER BY CreateTime DESC";
        } else {
            str2 = "COUNT(*)";
            str3 = "";
        }
        String str5 = "SELECT " + str2 + " FROM Mail" + getSqlByChannelId(str) + " AND Status=0 ";
        if (!z) {
            Cursor cursorRawQuery = this.db.rawQuery("SELECT COUNT(*) FROM Mail" + getSqlByChannelId(str) + " AND CreateTime = " + j + " AND Status=0 ", null);
            int i2 = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            closeCursor(cursorRawQuery);
            SDKLog.d(TAG, "queryUnreadMailByCreateTime count:" + i2);
            if (i2 >= 20) {
                i = i2 + 1;
            }
        }
        if (j == -1) {
            str4 = str5 + str3;
        } else {
            str4 = str5 + " AND CreateTime <= " + j + str3;
        }
        if (i > 0) {
            str4 = str4 + " LIMIT " + i;
        }
        return this.db.rawQuery(str4, null);
    }

    private Cursor queryMail(String str, int i) {
        if (!isDBAvailable() || StringUtils.isEmpty(str) || StringUtils.isEmpty(getSqlByChannelId(str))) {
            return null;
        }
        String str2 = "SELECT * FROM Mail" + getSqlByChannelId(str);
        if (i == 1) {
            str2 = str2 + " AND Status = 0";
        } else if (i == 2) {
            str2 = str2 + " AND SaveFlag = 0";
        } else if (i == 4) {
            str2 = str2 + " AND RewardId <> '' AND RewardStatus = 0";
        }
        SDKLog.d(TAG, "queryMail sql: " + str2 + ", channelId: " + str);
        return this.db.rawQuery(str2, null);
    }

    public void prepareChatTable(ChatTable chatTable) {
        if (StringUtils.isEmpty(chatTable.channelID) || ChannelUtils.isRandomChat(chatTable.channelType) || !isDBAvailable() || isTableExists(chatTable.getTableName())) {
            return;
        }
        if (chatTable.channelType != 4) {
            createChatTable(chatTable.getTableName());
        } else {
            createMailTable();
        }
        if (chatTable.channelType != 4) {
            UserInfo userInfo = new UserInfo();
            userInfo.uid = chatTable.getChannelName();
            insertUser(userInfo);
        }
        if (getChannel(chatTable) == null) {
            insertChannel(ChannelManager.getInstance().getChannel(chatTable));
        }
    }

    public void insertChannel(ChatChannel chatChannel) {
        if (chatChannel == null || chatChannel.needNotSaveDB()) {
            return;
        }
        try {
            if (isDBAvailable()) {
                try {
                    try {
                        this.db.beginTransaction();
                        this.db.insert(DBDefinition.TABEL_CHANNEL, null, chatChannel.getContentValues());
                        this.db.setTransactionSuccessful();
                        this.db.endTransaction();
                    } catch (Exception e) {
                        SDKLog.e(TAG, "insertChannel err:", e);
                        this.db.endTransaction();
                    }
                } catch (Throwable th) {
                    try {
                        this.db.endTransaction();
                    } catch (Exception e2) {
                        SDKLog.e(TAG, "insertChannel 1 err:", e2);
                    }
                    throw th;
                }
            }
        } catch (Exception e3) {
            SDKLog.e(TAG, "insertChannel 1 err:", e3);
        }
    }

    public boolean isTableExists(String str) {
        int i;
        if (StringUtils.isEmpty(str) || !isDBAvailable()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery(String.format(Locale.US, "SELECT COUNT(*) FROM %s WHERE type = '%s' AND name = '%s'", DBDefinition.TABLE_SQLITE_MASTER, "table", str), null);
                i = cursorRawQuery.moveToFirst() ? cursorRawQuery.getInt(0) : 0;
            } catch (Exception e) {
                SDKLog.e(TAG, "isTableExists err:", e);
                closeCursor(cursorRawQuery);
                i = 0;
            }
            return i > 0;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    private void createChatTable(String str) {
        if (StringUtils.isEmpty(str) || !isDBAvailable()) {
            return;
        }
        try {
            this.db.execSQL(DBDefinition.CREATE_TABLE_CHAT.replace(DBDefinition.CHAT_TABLE_NAME_PLACEHOLDER, str));
        } catch (Exception e) {
            SDKLog.e(TAG, "createChatTable err:", e);
        }
    }

    private void createMailTable() {
        if (isDBAvailable()) {
            try {
                this.db.execSQL(DBDefinition.CREATE_TABEL_MAIL);
            } catch (Exception e) {
                SDKLog.e(TAG, "createMailTable err:", e);
            }
        }
    }

    public static String sqliteEscape(String str) {
        return str.replace("/", "//").replace(JSONUtils.SINGLE_QUOTE, "''").replace("[", "/[").replace("]", "/]").replace("%", "/%").replace("&", "/&").replace(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR, "/_").replace("(", "/(").replace(")", "/)");
    }

    private void addDetectInMap(Map<String, DetectMailInfo> map, String str, String str2, long j) {
        if (map.containsKey(str)) {
            DetectMailInfo detectMailInfo = map.get(str);
            if (detectMailInfo == null || detectMailInfo.getCreateTime() >= j) {
                return;
            }
            DetectMailInfo detectMailInfo2 = new DetectMailInfo();
            detectMailInfo2.setName(str);
            detectMailInfo2.setMailUid(str2);
            detectMailInfo2.setCreateTime(j);
            map.remove(str);
            map.put(str, detectMailInfo2);
            return;
        }
        DetectMailInfo detectMailInfo3 = new DetectMailInfo();
        detectMailInfo3.setName(str);
        detectMailInfo3.setMailUid(str2);
        detectMailInfo3.setCreateTime(j);
        map.put(str, detectMailInfo3);
    }

    public void getDetectMailInfo() {
        DetectMailInfo detectMailInfo;
        DetectMailInfo detectMailInfo2;
        if (ChatServiceController.isDetectInfoEnable && isDBAvailable()) {
            Cursor cursorRawQuery = null;
            try {
                try {
                    cursorRawQuery = this.db.rawQuery("SELECT * FROM Mail WHERE Type = 8", null);
                    ArrayList arrayList = new ArrayList();
                    ArrayList arrayList2 = new ArrayList();
                    Map<String, DetectMailInfo> map = new HashMap<>();
                    while (cursorRawQuery != null && cursorRawQuery.moveToNext()) {
                        MailData mailData = new MailData(cursorRawQuery);
                        if (StringUtils.isNotEmpty(mailData.getContents())) {
                            if (mailData.getContents().contains("user")) {
                                try {
                                    DetectReportMailContents detectReportMailContents = (DetectReportMailContents) JSON.parseObject(mailData.getContents(), DetectReportMailContents.class);
                                    if (detectReportMailContents != null && detectReportMailContents.getUser() != null && StringUtils.isNotEmpty(detectReportMailContents.getUser().getName()) && detectReportMailContents.getPointType() == 1) {
                                        addDetectInMap(map, detectReportMailContents.getUser().getName(), mailData.getUid(), mailData.getCreateTime());
                                    }
                                } catch (Exception e) {
                                    SDKLog.e(TAG, "getDetectMailInfo err:", e);
                                }
                            } else if (StringUtils.isNotEmpty(mailData.getFromUser())) {
                                addDetectInMap(map, mailData.getFromUser(), mailData.getUid(), mailData.getCreateTime());
                            }
                        }
                    }
                    if (this.mDetectInfoMap == null) {
                        this.mDetectInfoMap = new HashMap();
                    }
                    boolean z = this.mDetectInfoMap.size() > 0;
                    if (map.size() > 0) {
                        Set<String> setKeySet = map.keySet();
                        for (String str : setKeySet) {
                            if (StringUtils.isNotEmpty(str) && (detectMailInfo2 = map.get(str)) != null) {
                                if (z && (!this.mDetectInfoMap.containsKey(str) || (StringUtils.isNotEmpty(this.mDetectInfoMap.get(str)) && !Objects.equals(this.mDetectInfoMap.get(str), detectMailInfo2.getMailUid())))) {
                                    arrayList.add(map.get(str));
                                } else if (!z) {
                                    this.mDetectInfoMap.put(str, detectMailInfo2.getMailUid());
                                    arrayList.add(map.get(str));
                                }
                            }
                        }
                        if (arrayList.size() > 0) {
                            String jSONString = JSON.toJSONString(arrayList);
                            if (StringUtils.isNotEmpty(jSONString)) {
                                if (z) {
                                    JniController.getInstance().excuteJNIVoidMethod("postChangedDetectMailInfo", new Object[]{jSONString});
                                } else {
                                    JniController.getInstance().excuteJNIVoidMethod("postDetectMailInfo", new Object[]{jSONString});
                                }
                            }
                        }
                        if (z) {
                            for (String str2 : this.mDetectInfoMap.keySet()) {
                                if (StringUtils.isNotEmpty(str2) && !map.containsKey(str2)) {
                                    DetectMailInfo detectMailInfo3 = new DetectMailInfo();
                                    detectMailInfo3.setName(str2);
                                    arrayList2.add(detectMailInfo3);
                                }
                            }
                            if (arrayList2.size() > 0) {
                                String jSONString2 = JSON.toJSONString(arrayList2);
                                if (StringUtils.isNotEmpty(jSONString2)) {
                                    JniController.getInstance().excuteJNIVoidMethod("postDeletedDetectMailInfo", new Object[]{jSONString2});
                                }
                            }
                            this.mDetectInfoMap.clear();
                            for (String str3 : setKeySet) {
                                if (StringUtils.isNotEmpty(str3) && (detectMailInfo = map.get(str3)) != null) {
                                    this.mDetectInfoMap.put(str3, detectMailInfo.getMailUid());
                                }
                            }
                        }
                    } else if (z) {
                        for (String str4 : this.mDetectInfoMap.keySet()) {
                            if (StringUtils.isNotEmpty(str4)) {
                                DetectMailInfo detectMailInfo4 = new DetectMailInfo();
                                detectMailInfo4.setName(str4);
                                arrayList2.add(detectMailInfo4);
                            }
                        }
                        if (arrayList2.size() > 0) {
                            String jSONString3 = JSON.toJSONString(arrayList2);
                            if (StringUtils.isNotEmpty(jSONString3)) {
                                JniController.getInstance().excuteJNIVoidMethod("postDeletedDetectMailInfo", new Object[]{jSONString3});
                            }
                        }
                        this.mDetectInfoMap.clear();
                    }
                } finally {
                    closeCursor(null);
                }
            } catch (Exception e2) {
                SDKLog.e(TAG, "getDetectMailInfo 1 err:", e2);
            }
        }
    }

    public List<MsgItem> getUnHandleRedPackage(ChatTable chatTable) {
        ArrayList arrayList = new ArrayList();
        if (!isDBAvailable()) {
            return arrayList;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery("SELECT * FROM " + chatTable.getTableNameAndCreate() + " WHERE Type = 12" + getDoNotIncludeWSMsgSQL(chatTable.channelType, false) + " AND (messageState = 1 OR messageState < 0)", null);
                while (cursorRawQuery.moveToNext()) {
                    arrayList.add(new MsgItem(cursorRawQuery));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "getUnHandleRedPackage err:", e);
            }
            return arrayList;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public int queryEarlistUnreadMailCreateTime(String str) {
        int i = -1;
        Cursor cursorRawQuery = null;
        try {
            try {
                String str2 = "SELECT min(CreateTime),CreateTime FROM Mail" + getSqlByChannelId(str) + " AND Status = 0";
                SDKLog.v(TAG, "queryEarlistUnreadMailCreateTime sql:" + str2);
                cursorRawQuery = this.db.rawQuery(str2, null);
                if (cursorRawQuery.moveToFirst() && cursorRawQuery.getColumnIndex("CreateTime") >= 0) {
                    i = cursorRawQuery.getInt(cursorRawQuery.getColumnIndex("CreateTime"));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "queryEarlistUnreadMailCreateTime err:", e);
            }
            return i;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public int queryEarlist20MailCreateTime(String str) {
        int i = -1;
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = this.db.rawQuery("SELECT * FROM Mail" + getSqlByChannelId(str) + " ORDER BY CreateTime DESC LIMIT 20", null);
                if (cursorRawQuery.moveToLast() && cursorRawQuery.getColumnIndex("CreateTime") >= 0) {
                    i = cursorRawQuery.getInt(cursorRawQuery.getColumnIndex("CreateTime"));
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "queryEarlist20MailCreateTime err:", e);
            }
            return i;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    public int getEarlistDeleteableMailCreateTime(int i, int i2, String str) {
        if (i < 20) {
            return -1;
        }
        if (i2 >= 20) {
            return queryEarlistUnreadMailCreateTime(str);
        }
        return queryEarlist20MailCreateTime(str);
    }

    public int getEarlistAtMeMsgCreateTime(ChatTable chatTable, int i) {
        Cursor cursor;
        Cursor cursor2;
        String str;
        SDKLog.d(TAG, "getEarlistAtMeMsgCreateTime createTime:" + i + ", chatTable:" + chatTable + ", chatTable.channelType: " + chatTable.channelType);
        if (!isDBAvailable() || chatTable == null || (chatTable.channelType == 1 && chatTable.channelType == 0)) {
            return 0;
        }
        try {
            String systemChatTableExtraSql = getSystemChatTableExtraSql(chatTable);
            String str2 = " AtUids LIKE '%\"uid\":\"" + UserManager.getInstance().getCurrentUserId() + "\"%'";
            try {
                if (i > 0) {
                    if (StringUtils.isNotEmpty(systemChatTableExtraSql)) {
                        systemChatTableExtraSql = " AND " + systemChatTableExtraSql;
                    }
                    str = String.format(Locale.US, "SELECT min(%s),%s FROM %s WHERE %s <= %d %s %s AND %s AND %s = 0", "CreateTime", Marker.ANY_MARKER, chatTable.getTableNameAndCreate(), "CreateTime", Integer.valueOf(i), getDoNotIncludeWSMsgSQL(chatTable.channelType, false), systemChatTableExtraSql, str2, DBDefinition.CHAT_COLUMN_AT_READ_STATUS);
                } else {
                    String doNotIncludeWSMsgSQL = getDoNotIncludeWSMsgSQL(chatTable.channelType, true);
                    if (StringUtils.isNotEmpty(systemChatTableExtraSql)) {
                        if (StringUtils.isNotEmpty(doNotIncludeWSMsgSQL)) {
                            systemChatTableExtraSql = " AND " + systemChatTableExtraSql;
                        } else {
                            systemChatTableExtraSql = " WHERE " + systemChatTableExtraSql;
                        }
                    }
                    if (StringUtils.isNotEmpty(str2)) {
                        if (StringUtils.isNotEmpty(systemChatTableExtraSql) || StringUtils.isNotEmpty(doNotIncludeWSMsgSQL)) {
                            str2 = " AND " + str2;
                        } else {
                            str2 = " WHERE " + str2;
                        }
                    }
                    str = String.format(Locale.US, "SELECT min(%s),%s FROM %s %s %s %s AND %s = 0", "CreateTime", Marker.ANY_MARKER, chatTable.getTableNameAndCreate(), doNotIncludeWSMsgSQL, systemChatTableExtraSql, str2, DBDefinition.CHAT_COLUMN_AT_READ_STATUS);
                }
                SDKLog.d(TAG, "getEarlistAtMeMsgCreateTime sql: " + str);
                cursor = null;
                try {
                    Cursor cursorRawQuery = this.db.rawQuery(str, null);
                    try {
                        if (cursorRawQuery.moveToFirst()) {
                            i = cursorRawQuery.getColumnIndex("CreateTime") >= 0 ? cursorRawQuery.getInt(cursorRawQuery.getColumnIndex("CreateTime")) : 0;
                            if (cursorRawQuery.getColumnIndex(DBDefinition.CHAT_COLUMN_MSG) >= 0) {
                                SDKLog.d(TAG, "getEarlistAtMeMsgCreateTime msg:" + cursorRawQuery.getString(cursorRawQuery.getColumnIndex(DBDefinition.CHAT_COLUMN_MSG)));
                            }
                        }
                        closeCursor(cursorRawQuery);
                    } catch (Exception e) {
                        e = e;
                        cursor2 = cursorRawQuery;
                        try {
                            SDKLog.e(TAG, "getEarlistAtMeMsgCreateTime err:", e);
                            closeCursor(cursor2);
                        } catch (Throwable th) {
                            th = th;
                            closeCursor(cursor2);
                            throw th;
                        }
                    } catch (Throwable th2) {
                        th = th2;
                        cursor2 = cursorRawQuery;
                        closeCursor(cursor2);
                        throw th;
                    }
                } catch (Exception e2) {
                    e = e2;
                    cursor2 = cursor;
                    SDKLog.e(TAG, "getEarlistAtMeMsgCreateTime err:", e);
                    closeCursor(cursor2);
                    return i;
                } catch (Throwable th3) {
                    th = th3;
                    cursor2 = cursor;
                    closeCursor(cursor2);
                    throw th;
                }
            } catch (Exception e3) {
                e = e3;
                cursor2 = null;
            } catch (Throwable th4) {
                th = th4;
                cursor2 = null;
            }
        } catch (Exception e4) {
            e = e4;
            cursor = null;
        } catch (Throwable th5) {
            th = th5;
            cursor = null;
        }
        return i;
    }

    private void closeCursor(Cursor cursor) {
        if (cursor != null) {
            try {
                cursor.close();
            } catch (Exception e) {
                SDKLog.e(TAG, "closeCursor err:", e);
            }
        }
    }

    public void dropTable(String str) {
        if (StringUtils.isEmpty(str) || !isDBAvailable()) {
            return;
        }
        try {
            this.db.execSQL("DROP TABLE IF EXISTS '" + str + JSONUtils.SINGLE_QUOTE);
        } catch (Exception e) {
            SDKLog.e(TAG, "dropTable err:", e);
        }
    }

    public ArrayList<ChatChannel> getChannelListByType(int i) {
        ArrayList<ChatChannel> arrayList = new ArrayList<>();
        Cursor cursorQuery = this.db.query(DBDefinition.TABEL_CHANNEL, null, "ChannelType=?", new String[]{String.valueOf(i)}, null, null, null);
        while (cursorQuery.moveToNext()) {
            ChatChannel chatChannel = new ChatChannel(cursorQuery);
            if (chatChannel.isMember) {
                arrayList.add(chatChannel);
            }
        }
        cursorQuery.close();
        return arrayList;
    }

    /* JADX WARN: Removed duplicated region for block: B:45:0x00e3  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void deleteOldChatData(int r19) throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 241
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.db.DBManager.deleteOldChatData(int):void");
    }

    /* JADX WARN: Removed duplicated region for block: B:67:0x013b  */
    /* JADX WARN: Removed duplicated region for block: B:69:0x0140  */
    /* JADX WARN: Removed duplicated region for block: B:78:0x0152  */
    /* JADX WARN: Removed duplicated region for block: B:80:0x0157  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void deleteOldChatData(int r20, int r21) {
        /*
            Method dump skipped, instruction units count: 357
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.db.DBManager.deleteOldChatData(int, int):void");
    }

    public SQLiteDatabase getSQLiteDatabase() {
        return this.db;
    }

    public ExecutorService getExecutorService() {
        return this.executorService;
    }
}
