package com.elex.chatservice.chatui.database;

import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.text.TextUtils;
import com.elex.chatservice.chatui.helper.AtMessageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.ChatSetting;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.ChatTable;
import com.elex.chatservice.model.db.DBManager;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class ChatDBManager {
    private static final int[] ALLIANCE_MESSAGE_TYPE = {0, 4, 5, 9, 12, 15, 22, 34, 39, 100, 200, 201, 300, 301, 303, 501};
    private static final int[] COUNTRY_MESSAGE_TYPE = {0, 6, 12, 15, 19, 22, 35, 39, 303, 501};
    public static final String TAG = "ChatDBManager";

    public static boolean isCountrySystem(int i, int i2) {
        ChatSetting chatSetting = ConfigManager.getInstance().getChatSetting();
        int[] systemMessageTypesByChannelType = SwitchManager.isEnable(Constant.CHAT_BASE_CONFIG_NEW) ? chatSetting.getSystemMessageTypesByChannelType(i2) : chatSetting.getCountrySystemMessageTypes();
        if (systemMessageTypesByChannelType != null) {
            for (int i3 : systemMessageTypesByChannelType) {
                if (i == i3) {
                    return true;
                }
            }
        }
        return false;
    }

    public static boolean isCountry(int i, int i2) {
        int[] normalMessageTypesByChannelType = ConfigManager.getInstance().getChatSetting().getNormalMessageTypesByChannelType(i2);
        if (normalMessageTypesByChannelType != null) {
            for (int i3 : normalMessageTypesByChannelType) {
                if (i == i3) {
                    return true;
                }
            }
        }
        return false;
    }

    public static boolean isAlliance(int i, int i2) {
        int[] normalMessageTypesByChannelType = ConfigManager.getInstance().getChatSetting().getNormalMessageTypesByChannelType(i2);
        if (normalMessageTypesByChannelType != null) {
            for (int i3 : normalMessageTypesByChannelType) {
                if (i == i3) {
                    return true;
                }
            }
        }
        return false;
    }

    public static boolean isAllianceSystem(int i, int i2) {
        ChatSetting chatSetting = ConfigManager.getInstance().getChatSetting();
        int[] systemMessageTypesByChannelType = SwitchManager.isEnable(Constant.CHAT_BASE_CONFIG_NEW) ? chatSetting.getSystemMessageTypesByChannelType(i2) : chatSetting.getAllianceSystemMessageTypes();
        if (systemMessageTypesByChannelType != null) {
            for (int i3 : systemMessageTypesByChannelType) {
                if (i == i3) {
                    return true;
                }
            }
        }
        return false;
    }

    public static boolean isKnightTeam(int i, int i2) {
        ChatSetting chatSetting = ConfigManager.getInstance().getChatSetting();
        int[] normalMessageTypesByChannelType = SwitchManager.isEnable(Constant.CHAT_BASE_CONFIG_NEW) ? chatSetting.getNormalMessageTypesByChannelType(i2) : chatSetting.getKnightTeamMessageTypes();
        if (normalMessageTypesByChannelType != null) {
            for (int i3 : normalMessageTypesByChannelType) {
                if (i == i3) {
                    return true;
                }
            }
        }
        return false;
    }

    public static boolean isMessageNormalFiler(int i, int i2) {
        int[] normalMessageTypesByChannelType = ConfigManager.getInstance().getChatSetting().getNormalMessageTypesByChannelType(i2);
        if (normalMessageTypesByChannelType != null) {
            for (int i3 : normalMessageTypesByChannelType) {
                if (i == i3) {
                    return true;
                }
            }
        }
        return false;
    }

    public static Map<String, Boolean> queryUnreadAtMessageState(List<ChatChannel> list) {
        long jCurrentTimeMillis = System.currentTimeMillis();
        HashMap map = new HashMap(list == null ? 0 : list.size());
        for (Map.Entry<String, Integer> entry : queryUnreadAtMessage(list).entrySet()) {
            Integer value = entry.getValue();
            map.put(entry.getKey(), Boolean.valueOf(value != null && value.intValue() > 0));
        }
        SDKLog.d(TAG, "queryUnreadAtMessageState duration:" + (System.currentTimeMillis() - jCurrentTimeMillis));
        return map;
    }

    public static HashMap<String, Integer> queryUnreadAtMessage(List<ChatChannel> list) throws Throwable {
        HashMap<String, Integer> map = new HashMap<>();
        try {
            if (checkDB()) {
                if ((list == null ? 0 : list.size()) > 0) {
                    queryUnreadAtMessage(map, list);
                }
            }
        } catch (Exception unused) {
        }
        return map;
    }

    private static void queryUnreadAtMessage(HashMap<String, Integer> map, List<ChatChannel> list) throws Throwable {
        String currentUserId = UserManager.getInstance().getCurrentUserId();
        if (TextUtils.isEmpty(currentUserId)) {
            return;
        }
        SQLiteDatabase sQLiteDatabase = DBManager.getInstance().getSQLiteDatabase();
        sQLiteDatabase.beginTransaction();
        Cursor cursor = null;
        try {
            Cursor cursorRawQuery = null;
            for (ChatChannel chatChannel : list) {
                try {
                    if (isSupport(chatChannel) && !TextUtils.isEmpty(chatChannel.channelID) && chatChannel.unreadCount > 0) {
                        cursorRawQuery = sQLiteDatabase.rawQuery(queryUnreadAtMessageCountSql(new ChatTable(chatChannel.channelID, chatChannel.channelType), currentUserId, chatChannel.unreadCount), null);
                        int i = 0;
                        while (cursorRawQuery != null && cursorRawQuery.moveToNext()) {
                            if (AtMessageHelper.isAtMessage(new MsgItem(cursorRawQuery), currentUserId)) {
                                i++;
                            }
                        }
                        map.put(chatChannel.channelID, Integer.valueOf(i));
                    }
                } catch (Exception unused) {
                    cursor = cursorRawQuery;
                    if (cursor != null) {
                        cursor.close();
                    }
                } catch (Throwable th) {
                    th = th;
                    cursor = cursorRawQuery;
                    if (cursor != null) {
                        cursor.close();
                    }
                    sQLiteDatabase.endTransaction();
                    throw th;
                }
            }
            sQLiteDatabase.setTransactionSuccessful();
            if (cursorRawQuery != null) {
                cursorRawQuery.close();
            }
        } catch (Exception unused2) {
        } catch (Throwable th2) {
            th = th2;
        }
        sQLiteDatabase.endTransaction();
    }

    public static boolean hasUnreadAtMessage(ChatChannel chatChannel) {
        return queryUnreadAtMessageCount(chatChannel) > 0;
    }

    public static int queryUnreadAtMessageCount(ChatChannel chatChannel) {
        if (!isSupport(chatChannel) || chatChannel.unreadCount <= 0) {
            return 0;
        }
        return queryUnreadAtMessageCount(new ChatTable(chatChannel.channelID, chatChannel.channelType), chatChannel.unreadCount);
    }

    public static int queryUnreadAtMessageCount(ChatTable chatTable, int i) {
        int i2 = 0;
        if (!checkDB() || chatTable == null || TextUtils.isEmpty(chatTable.channelID)) {
            return 0;
        }
        String currentUserId = UserManager.getInstance().getCurrentUserId();
        if (TextUtils.isEmpty(currentUserId)) {
            return 0;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                String strQueryUnreadAtMessageCountSql = queryUnreadAtMessageCountSql(chatTable, currentUserId, i);
                cursorRawQuery = DBManager.getInstance().getSQLiteDatabase().rawQuery(strQueryUnreadAtMessageCountSql, null);
                while (cursorRawQuery != null && cursorRawQuery.moveToNext()) {
                    if (AtMessageHelper.isAtMessage(new MsgItem(cursorRawQuery), currentUserId)) {
                        i2++;
                    }
                }
                SDKLog.d(TAG, "queryUnreadAtMessageCount unreadCount:" + i + " ,sql:" + strQueryUnreadAtMessageCountSql + ", count:" + i2);
            } catch (Exception e) {
                SDKLog.e(TAG, "queryUnreadAtMessageCount err:", e);
            }
            return i2;
        } finally {
            closeCursor(cursorRawQuery);
        }
    }

    private static String queryUnreadAtMessageCountSql(ChatTable chatTable, String str, int i) {
        StringBuffer stringBuffer = new StringBuffer("SELECT *  FROM (");
        stringBuffer.append(queryUnreadMessageSql(chatTable, str, i)).append(") WHERE ");
        stringBuffer.append(queryUnreadAtMessageCountSelect(str)).append(" ");
        return stringBuffer.toString();
    }

    private static String queryUnreadMessageSql(ChatTable chatTable, String str, int i) {
        StringBuffer stringBuffer = new StringBuffer("SELECT *  FROM ");
        stringBuffer.append(chatTable.getTableNameAndCreate());
        stringBuffer.append(" WHERE UserID != ");
        stringBuffer.append(str);
        String strQueryChannelTypeWhere = queryChannelTypeWhere(chatTable);
        if (!TextUtils.isEmpty(strQueryChannelTypeWhere)) {
            stringBuffer.append(" AND (").append(strQueryChannelTypeWhere).append(")");
        }
        String strQueryMessageTypeWhere = queryMessageTypeWhere(chatTable);
        if (!TextUtils.isEmpty(strQueryMessageTypeWhere)) {
            stringBuffer.append(" AND (").append(strQueryMessageTypeWhere).append(")");
        }
        stringBuffer.append(" ORDER BY ").append(queryUnreadAtMessageCountSortOrder());
        stringBuffer.append(" LIMIT ").append(i);
        return stringBuffer.toString();
    }

    private static String queryChannelTypeWhere(ChatTable chatTable) {
        if (chatTable == null) {
            return "";
        }
        StringBuffer stringBuffer = new StringBuffer();
        if (chatTable.channelType == 0 || chatTable.channelType == 7) {
            stringBuffer.append("ChannelType = ");
            stringBuffer.append(chatTable.channelType);
        }
        return stringBuffer.toString();
    }

    public static String queryMessageTypeWhere(ChatTable chatTable) {
        if (chatTable == null) {
            return "";
        }
        ChatSetting chatSetting = ConfigManager.getInstance().getChatSetting();
        if (chatTable.isNormalCountryChannel() || chatTable.isBattleChannel()) {
            return queryMessageTypeWhere(chatSetting.getCountryNormalMessageTypes(), false);
        }
        if (chatTable.isSysCountryChannel()) {
            return queryMessageTypeWhere(chatSetting.getCountrySystemMessageTypes(), false);
        }
        if (chatTable.isNormalAllianceChannel() || chatTable.isWorldChpTeamTeamChannel()) {
            return queryMessageTypeWhere(chatSetting.getAllianceNormalMessageTypes(), false);
        }
        if (chatTable.isSysAllianceChannel()) {
            return queryMessageTypeWhere(chatSetting.getAllianceSystemMessageTypes(), false);
        }
        if (chatTable.isGroupChannel()) {
            return queryMessageTypeWhere(chatSetting.getGroupNormalMessageTypes(), false);
        }
        if (chatTable.isSingleChannel()) {
            return queryMessageTypeWhere(chatSetting.getSingleNormalMessageTypes(), false);
        }
        if (!chatTable.isKnightTeamChannel()) {
            return "";
        }
        return queryMessageTypeWhere(chatSetting.getKnightTeamMessageTypes(), false);
    }

    private static String queryMessageTypeWhere(int[] iArr, boolean z) {
        StringBuffer stringBuffer = new StringBuffer();
        if (iArr != null && iArr.length > 0) {
            stringBuffer.append("(");
            for (int i = 0; i < iArr.length; i++) {
                stringBuffer.append("Type");
                stringBuffer.append(z ? " <> " : " = ");
                stringBuffer.append(iArr[i]);
                if (i != iArr.length - 1) {
                    stringBuffer.append(z ? " AND " : " OR ");
                }
            }
            if (z) {
                stringBuffer.append(" AND Type > 0 ");
            }
            stringBuffer.append(")");
        }
        return stringBuffer.toString();
    }

    private static String queryUnreadAtMessageCountSelect(String str) {
        StringBuffer stringBuffer = new StringBuffer("UserID != ");
        stringBuffer.append(str);
        stringBuffer.append(" AND AtUids IS NOT NULL AND AtUids <> '' ");
        return stringBuffer.toString();
    }

    private static String queryUnreadAtMessageCountSortOrder() {
        return "LocalSendTime DESC ";
    }

    private static boolean isSupport(ChatChannel chatChannel) {
        return (chatChannel == null || 2 == chatChannel.channelType || 8 == chatChannel.channelType || 10 == chatChannel.channelType) ? false : true;
    }

    public static void closeCursor(Cursor cursor) {
        if (cursor != null) {
            try {
                cursor.close();
            } catch (Exception unused) {
            }
        }
    }

    private static boolean checkDB() {
        return DBManager.getInstance().isDBAvailable();
    }
}
