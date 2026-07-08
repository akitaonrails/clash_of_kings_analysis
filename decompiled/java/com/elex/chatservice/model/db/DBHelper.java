package com.elex.chatservice.model.db;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.SQLException;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteOpenHelper;
import android.os.Environment;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.PermissionManager;
import com.hcg.cok.StorageAdapter;
import java.io.File;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class DBHelper extends SQLiteOpenHelper {
    public static final int CURRENT_DATABASE_VERSION = 26;
    private static final String DATABASE_NAME = "chat_service.db";
    private static final int VERSION_ADD_AT_CONTENT = 13;
    private static final int VERSION_ADD_CHANNEL_CREATE_SCENCES = 23;
    private static final int VERSION_ADD_CROSS_FIGHT_SRC_SERVER_ID = 2;
    private static final int VERSION_ADD_DRAFT = 9;
    private static final int VERSION_ADD_FLAG_COUNTRY = 17;
    private static final int VERSION_ADD_FRAME = 19;
    private static final int VERSION_ADD_KNIGHT_LEVELS = 24;
    private static final int VERSION_ADD_KNIGHT_LEVELS2 = 25;
    private static final int VERSION_ADD_MAIL_RECYCLE_TIME = 10;
    private static final int VERSION_ADD_MAIL_TABLE = 3;
    private static final int VERSION_ADD_MESSAGE_ORIGINAL_MSG = 22;
    private static final int VERSION_ADD_MESSAGE_STATE = 21;
    private static final int VERSION_ADD_OFFICER = 16;
    private static final int VERSION_ADD_PARSE_VERSION = 5;
    private static final int VERSION_ADD_PICFRAID = 18;
    private static final int VERSION_ADD_REWARD_LEVEL = 6;
    private static final int VERSION_ADD_TITLE_AND_SUMMARY = 4;
    private static final int VERSION_ADD_USER_BATTLE_OFFICIAL = 26;
    private static final int VERSION_ADD_USER_CHAT_BG = 11;
    private static final int VERSION_ADD_USER_CHAT_BG_TEXT_COLOR = 12;
    private static final int VERSION_ADD_USER_LANG = 7;
    private static final int VERSION_ADD_USER_SVIP = 8;
    private static final int VERSION_ADD_VOICE = 20;
    private static final int VERSION_BASIS = 1;
    private static final int VERSION_RECREATE_MAIL = 15;
    private static final int VERSION_UPDATE_MAIL_CREATETIME = 14;
    private static boolean mainTmpDirSet = false;
    private Context mContext;

    public DBHelper(Context context) {
        super(context, getDBFilePath(context), (SQLiteDatabase.CursorFactory) null, 26);
        this.mContext = context;
    }

    private static String getDBFilePath(Context context) {
        String str = getDBDirectoryPath(context, false) + getDBFileName();
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_CORE, "directory", str);
        return str;
    }

    public static String getDBFileAbsolutePath(Context context) {
        return getDBDirectoryPath(context, true) + getDBFileName();
    }

    private static String getDBFileName() {
        if (isSDCardWritable()) {
            return DATABASE_NAME;
        }
        return (StringUtils.isEmpty(UserManager.getInstance().getCurrentUserId()) ? "unknownUser" : UserManager.getInstance().getCurrentUserId()) + ".db";
    }

    public static String getDBDirectoryPath(Context context, boolean z) {
        if (isSDCardWritable()) {
            String str = StorageAdapter.getExternalStorageDirectory() + "/data/data/" + context.getPackageName() + File.separator + (StringUtils.isEmpty(UserManager.getInstance().getCurrentUserId()) ? "unknownUser" : UserManager.getInstance().getCurrentUserId()) + "/database/";
            if (prepareDirectory(str)) {
                return str;
            }
        }
        if (z) {
            String str2 = context.getCacheDir().getParentFile().getAbsolutePath() + "/databases/";
            prepareDirectory(str2);
            return str2;
        }
        return "";
    }

    public static boolean isSDCardWritable() {
        return isSDcardAvaiable() && PermissionManager.isExternalStoragePermissionsAvaiable();
    }

    public static String getHeadDirectoryPath(Context context) {
        if (isSDCardWritable()) {
            String str = StorageAdapter.getExternalStorageDirectory() + "/data/data/" + context.getPackageName() + "/head/";
            if (prepareDirectory(str)) {
                return str;
            }
        }
        String str2 = context.getCacheDir().getAbsolutePath() + "/head/";
        prepareDirectory(str2);
        return str2;
    }

    public static boolean prepareDirectory(String str) {
        File file = new File(str);
        if (file.exists() && file.isDirectory()) {
            return true;
        }
        return file.mkdirs();
    }

    public static File getPrepareDirectory(String str) {
        File file = new File(str);
        if (!file.exists() || !file.isDirectory()) {
            file.mkdirs();
        }
        return file;
    }

    public boolean rmDirectory() {
        String dBFileAbsolutePath = getDBFileAbsolutePath(ChatServiceController.hostActivity);
        if (StringUtils.isNotEmpty(dBFileAbsolutePath)) {
            File file = new File(dBFileAbsolutePath);
            if (file.exists()) {
                return file.delete();
            }
        }
        return false;
    }

    @Override // android.database.sqlite.SQLiteOpenHelper
    public void onCreate(SQLiteDatabase sQLiteDatabase) {
        createBasicTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.CREATE_TABEL_USER);
        createBasicTable(sQLiteDatabase, DBDefinition.TABEL_CHANNEL, DBDefinition.CREATE_TABEL_CHANNEL);
        createBasicTable(sQLiteDatabase, DBDefinition.TABEL_MAIL, DBDefinition.CREATE_TABEL_MAIL);
    }

    private void createBasicTable(SQLiteDatabase sQLiteDatabase, String str, String str2) {
        try {
            if (isTableExists(sQLiteDatabase, str)) {
                return;
            }
            sQLiteDatabase.execSQL(str2);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    @Override // android.database.sqlite.SQLiteOpenHelper
    public void onUpgrade(SQLiteDatabase sQLiteDatabase, int i, int i2) {
        sQLiteDatabase.beginTransaction();
        switch (i) {
            case 1:
                try {
                    try {
                        if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_CROSS_FIGHT_SRC_SERVER_ID)) {
                            sQLiteDatabase.execSQL("ALTER TABLE User ADD CrossFightSrcServerId INTEGER DEFAULT -2");
                        }
                        upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_USER, 2);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                    break;
                } catch (Throwable th) {
                    sQLiteDatabase.endTransaction();
                    throw th;
                }
            case 2:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_CHANNEL, DBDefinition.CHANNEL_UNREAD_COUNT)) {
                    sQLiteDatabase.execSQL("ALTER TABLE Channel ADD UnreadCount INTEGER DEFAULT 0");
                    sQLiteDatabase.execSQL("ALTER TABLE Channel ADD LatestId TEXT");
                    sQLiteDatabase.execSQL("ALTER TABLE Channel ADD LatestTime INTEGER DEFAULT -1");
                    sQLiteDatabase.execSQL("ALTER TABLE Channel ADD LatestModifyTime INTEGER DEFAULT -1");
                    sQLiteDatabase.execSQL("ALTER TABLE Channel ADD Settings TEXT");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_CHANNEL, 3);
                createBasicTable(sQLiteDatabase, DBDefinition.TABEL_MAIL, DBDefinition.CREATE_TABEL_MAIL);
                recreateAllChatTables(sQLiteDatabase);
            case 3:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_MAIL, DBDefinition.MAIL_TITLE_TEXT)) {
                    sQLiteDatabase.execSQL("ALTER TABLE Mail ADD TitleText TEXT");
                    sQLiteDatabase.execSQL("ALTER TABLE Mail ADD Summary TEXT");
                    sQLiteDatabase.execSQL("ALTER TABLE Mail ADD Language TEXT");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_MAIL, 4);
            case 4:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_MAIL, DBDefinition.PARSE_VERSION)) {
                    sQLiteDatabase.execSQL("ALTER TABLE Mail ADD ParseVersion INTEGER DEFAULT -1");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_MAIL, 5);
            case 5:
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_MAIL, 6);
            case 6:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_MAIL, DBDefinition.MAIL_REWARD_LEVEL)) {
                    sQLiteDatabase.execSQL("ALTER TABLE Mail ADD MailRewardLevel INTEGER DEFAULT 0");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_MAIL, 6);
            case 7:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_LANG)) {
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD Lang TEXT");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_USER, 7);
            case 8:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_SVIP_LEVEL)) {
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD SvipLevel INTEGER DEFAULT -1");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_USER, 8);
            case 9:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_CHANNEL, DBDefinition.CHANNEL_CHAT_DRAFT)) {
                    sQLiteDatabase.execSQL("ALTER TABLE Channel ADD Draft TEXT");
                    sQLiteDatabase.execSQL("ALTER TABLE Channel ADD DraftTime INTEGER DEFAULT -1");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_CHANNEL, 9);
            case 10:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_MAIL, DBDefinition.RECYCLE_TIME)) {
                    sQLiteDatabase.execSQL("ALTER TABLE Mail ADD RecycleTime INTEGER DEFAULT -1");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_MAIL, 10);
            case 11:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_CHAT_BG_ID)) {
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD ChatBgId INTEGER DEFAULT 0");
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD ChatBgEndTime INTEGER DEFAULT 0");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_USER, 11);
            case 12:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_CHAT_BG_TEXT_COLOR)) {
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD ChatBgTextColor TEXT ");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_USER, 12);
            case 13:
                upgradeAllChatTablesAddAtContent(sQLiteDatabase);
            case 14:
            case 15:
                reCreateMailTable(sQLiteDatabase);
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_MAIL, 15);
            case 16:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_OFFICER)) {
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD Officer TEXT ");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_USER, 16);
            case 17:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_FLAGCOUNTRY)) {
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD FlagCountry TEXT ");
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD ShowBanner INTEGER DEFAULT 0");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_USER, 17);
            case 18:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_PICFRAID)) {
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD PicfraId INTEGER DEFAULT -1");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_USER, 18);
            case 19:
                if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_FRAME_PIC_NAME)) {
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD FramePicName TEXT ");
                    sQLiteDatabase.execSQL("ALTER TABLE User ADD FrameCount INTEGER DEFAULT 0");
                }
                upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_USER, 19);
            default:
                if (i <= 19 && i2 >= 20) {
                    upgradeAllChatTablesMedia(sQLiteDatabase);
                }
                if (i <= 20 && i2 >= 21) {
                    upgradeAllChatTablesMessageState(sQLiteDatabase);
                }
                if (i <= 21 && i2 >= 22) {
                    upgradeAllChatTablesMessageOriginal(sQLiteDatabase);
                }
                if (i <= 22 && i2 >= 23) {
                    upgradeAllChatTablesChannelCreateScences(sQLiteDatabase);
                }
                if ((i <= 23 && i2 >= 24) || (i <= 24 && i2 >= 25)) {
                    upgradeUserTableAddKnightLevel(sQLiteDatabase);
                }
                if (i <= 25 && i2 >= 26) {
                    upgradeUserTableAddBattleOfficial(sQLiteDatabase);
                }
                sQLiteDatabase.setTransactionSuccessful();
                sQLiteDatabase.endTransaction();
                return;
        }
    }

    private void upgradeUserTableAddKnightLevel(SQLiteDatabase sQLiteDatabase) {
        if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_KNIGHTLEVEL)) {
            sQLiteDatabase.execSQL("ALTER TABLE User ADD KnightLevel INTEGER DEFAULT -1");
        }
        if (existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_KNIGHTSUBLEVEL)) {
            return;
        }
        sQLiteDatabase.execSQL("ALTER TABLE User ADD KnightSubLevel INTEGER DEFAULT -1");
    }

    private void upgradeUserTableAddBattleOfficial(SQLiteDatabase sQLiteDatabase) {
        if (!existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_USER, DBDefinition.USER_COLUMN_BATTLE_OFFICIAL)) {
            sQLiteDatabase.execSQL("ALTER TABLE User ADD BattleOfficial INTEGER DEFAULT -1");
        }
        upgradeTableVersion(sQLiteDatabase, DBDefinition.TABEL_USER, 26);
    }

    public void upgradeTableVersion(SQLiteDatabase sQLiteDatabase, String str, int i) {
        ContentValues contentValues = new ContentValues();
        contentValues.put(DBDefinition.COLUMN_TABLE_VER, Integer.valueOf(i));
        sQLiteDatabase.update(str, contentValues, null, null);
    }

    private void recreateAllChatTables(SQLiteDatabase sQLiteDatabase) {
        Cursor cursorRawQuery = null;
        try {
            cursorRawQuery = sQLiteDatabase.rawQuery(String.format("SELECT * FROM %s WHERE type = '%s' AND name LIKE '%s%%'", DBDefinition.TABLE_SQLITE_MASTER, "table", DBDefinition.TABEL_CHAT), null);
            while (cursorRawQuery != null) {
                if (!cursorRawQuery.moveToNext()) {
                    break;
                } else {
                    recreateChatTable(sQLiteDatabase, cursorRawQuery.getString(cursorRawQuery.getColumnIndex("name")));
                }
            }
            if (cursorRawQuery == null) {
                return;
            }
        } catch (Exception unused) {
            if (cursorRawQuery == null) {
                return;
            }
        } catch (Throwable th) {
            if (cursorRawQuery != null) {
                cursorRawQuery.close();
            }
            throw th;
        }
        cursorRawQuery.close();
    }

    private void upgradeAllChatTablesAddAtContent(SQLiteDatabase sQLiteDatabase) {
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = sQLiteDatabase.rawQuery(String.format("SELECT * FROM %s WHERE type = '%s' AND name LIKE '%s%%'", DBDefinition.TABLE_SQLITE_MASTER, "table", DBDefinition.TABEL_CHAT), null);
                while (cursorRawQuery != null) {
                    if (!cursorRawQuery.moveToNext()) {
                        break;
                    }
                    String string = cursorRawQuery.getString(cursorRawQuery.getColumnIndex("name"));
                    if (!existsColumnInTable(sQLiteDatabase, string, DBDefinition.CHAT_COLUMN_AT_UIDS)) {
                        sQLiteDatabase.execSQL("ALTER TABLE " + string + " ADD " + DBDefinition.CHAT_COLUMN_AT_UIDS + " TEXT ");
                        sQLiteDatabase.execSQL("ALTER TABLE " + string + " ADD " + DBDefinition.CHAT_COLUMN_AT_READ_STATUS + " INTEGER DEFAULT 0");
                    }
                    upgradeTableVersion(sQLiteDatabase, string, 13);
                }
                if (cursorRawQuery == null) {
                    return;
                }
            } catch (SQLException e) {
                e.printStackTrace();
                if (cursorRawQuery == null) {
                    return;
                }
            }
            cursorRawQuery.close();
        } catch (Throwable th) {
            if (cursorRawQuery != null) {
                cursorRawQuery.close();
            }
            throw th;
        }
    }

    private void upgradeAllChatTablesMedia(SQLiteDatabase sQLiteDatabase) {
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = sQLiteDatabase.rawQuery(String.format("SELECT * FROM %s WHERE type = '%s' AND name LIKE '%s%%'", DBDefinition.TABLE_SQLITE_MASTER, "table", DBDefinition.TABEL_CHAT), null);
                while (cursorRawQuery != null) {
                    if (!cursorRawQuery.moveToNext()) {
                        break;
                    }
                    String string = cursorRawQuery.getString(cursorRawQuery.getColumnIndex("name"));
                    if (!existsColumnInTable(sQLiteDatabase, string, DBDefinition.CHAT_COLUMN_LOCAL_UUID)) {
                        sQLiteDatabase.execSQL("ALTER TABLE " + string + " ADD " + DBDefinition.CHAT_COLUMN_LOCAL_UUID + " TEXT ");
                    }
                    if (!existsColumnInTable(sQLiteDatabase, string, DBDefinition.CHAT_COLUMN_LOCAL_FILE_PATH)) {
                        sQLiteDatabase.execSQL("ALTER TABLE " + string + " ADD " + DBDefinition.CHAT_COLUMN_LOCAL_FILE_PATH + " TEXT ");
                    }
                    if (!existsColumnInTable(sQLiteDatabase, string, DBDefinition.CHAT_COLUMN_MEDIA_MD5)) {
                        sQLiteDatabase.execSQL("ALTER TABLE " + string + " ADD " + DBDefinition.CHAT_COLUMN_MEDIA_MD5 + " TEXT ");
                    }
                    if (!existsColumnInTable(sQLiteDatabase, string, DBDefinition.CHAT_COLUMN_MEDIA_URL)) {
                        sQLiteDatabase.execSQL("ALTER TABLE " + string + " ADD " + DBDefinition.CHAT_COLUMN_MEDIA_URL + " TEXT ");
                    }
                    if (!existsColumnInTable(sQLiteDatabase, string, DBDefinition.CHAT_COLUMN_MEDIA_DURATION)) {
                        sQLiteDatabase.execSQL("ALTER TABLE " + string + " ADD " + DBDefinition.CHAT_COLUMN_MEDIA_DURATION + " INTEGER DEFAULT 0 ");
                    }
                    if (!existsColumnInTable(sQLiteDatabase, string, DBDefinition.CHAT_COLUMN_IS_CLICKED)) {
                        sQLiteDatabase.execSQL("ALTER TABLE " + string + " ADD " + DBDefinition.CHAT_COLUMN_IS_CLICKED + " INTEGER DEFAULT 0 ");
                    }
                    upgradeTableVersion(sQLiteDatabase, string, 20);
                }
                if (cursorRawQuery == null) {
                    return;
                }
            } catch (SQLException e) {
                e.printStackTrace();
                if (cursorRawQuery == null) {
                    return;
                }
            }
            cursorRawQuery.close();
        } catch (Throwable th) {
            if (cursorRawQuery != null) {
                cursorRawQuery.close();
            }
            throw th;
        }
    }

    private void upgradeAllChatTablesMessageState(SQLiteDatabase sQLiteDatabase) {
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = sQLiteDatabase.rawQuery(String.format("SELECT * FROM %s WHERE type = '%s' AND name LIKE '%s%%'", DBDefinition.TABLE_SQLITE_MASTER, "table", DBDefinition.TABEL_CHAT), null);
                while (cursorRawQuery != null) {
                    if (!cursorRawQuery.moveToNext()) {
                        break;
                    }
                    String string = cursorRawQuery.getString(cursorRawQuery.getColumnIndex("name"));
                    if (!existsColumnInTable(sQLiteDatabase, string, DBDefinition.CHAT_COLUMN_MESSAGE_STATE)) {
                        sQLiteDatabase.execSQL("ALTER TABLE " + string + " ADD " + DBDefinition.CHAT_COLUMN_MESSAGE_STATE + " INTEGER DEFAULT 0 ");
                        sQLiteDatabase.execSQL("UPDATE " + string + " SET " + DBDefinition.CHAT_COLUMN_MESSAGE_STATE + " = Status");
                    }
                    upgradeTableVersion(sQLiteDatabase, string, 21);
                }
                if (cursorRawQuery == null) {
                    return;
                }
            } catch (SQLException e) {
                e.printStackTrace();
                if (cursorRawQuery == null) {
                    return;
                }
            }
            cursorRawQuery.close();
        } catch (Throwable th) {
            if (cursorRawQuery != null) {
                cursorRawQuery.close();
            }
            throw th;
        }
    }

    private void upgradeAllChatTablesMessageOriginal(SQLiteDatabase sQLiteDatabase) {
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = sQLiteDatabase.rawQuery(String.format("SELECT * FROM %s WHERE type = '%s' AND name LIKE '%s%%'", DBDefinition.TABLE_SQLITE_MASTER, "table", DBDefinition.TABEL_CHAT), null);
                while (cursorRawQuery != null) {
                    if (!cursorRawQuery.moveToNext()) {
                        break;
                    }
                    String string = cursorRawQuery.getString(cursorRawQuery.getColumnIndex("name"));
                    if (!existsColumnInTable(sQLiteDatabase, string, DBDefinition.CHAT_COLUMN_ORIGINAL_MSG)) {
                        sQLiteDatabase.execSQL("ALTER TABLE " + string + " ADD " + DBDefinition.CHAT_COLUMN_ORIGINAL_MSG + " TEXT ");
                        sQLiteDatabase.execSQL("UPDATE " + string + " SET " + DBDefinition.CHAT_COLUMN_ORIGINAL_MSG + " = " + DBDefinition.CHAT_COLUMN_MSG);
                    }
                    upgradeTableVersion(sQLiteDatabase, string, 22);
                }
                if (cursorRawQuery == null) {
                    return;
                }
            } catch (SQLException e) {
                e.printStackTrace();
                if (cursorRawQuery == null) {
                    return;
                }
            }
            cursorRawQuery.close();
        } catch (Throwable th) {
            if (cursorRawQuery != null) {
                cursorRawQuery.close();
            }
            throw th;
        }
    }

    private void upgradeAllChatTablesChannelCreateScences(SQLiteDatabase sQLiteDatabase) {
        if (existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_CHANNEL, DBDefinition.CHANNEL_CREATE_SCENCES)) {
            return;
        }
        sQLiteDatabase.execSQL("ALTER TABLE Channel ADD createScenes INTEGER DEFAULT 0");
    }

    private void upgradeAllChatTablesChannelCreateKnightLevels(SQLiteDatabase sQLiteDatabase) {
        if (existsColumnInTable(sQLiteDatabase, DBDefinition.TABEL_CHANNEL, DBDefinition.CHANNEL_CREATE_SCENCES)) {
            return;
        }
        sQLiteDatabase.execSQL("ALTER TABLE Channel ADD createScenes INTEGER DEFAULT 0");
    }

    private void recreateChatTable(SQLiteDatabase sQLiteDatabase, String str) {
        sQLiteDatabase.execSQL("ALTER TABLE " + str + " RENAME TO TempOldTable");
        sQLiteDatabase.execSQL(DBDefinition.CREATE_TABLE_CHAT.replace(DBDefinition.CHAT_TABLE_NAME_PLACEHOLDER, str));
        sQLiteDatabase.execSQL("INSERT INTO " + str + "(SequenceID,UserID,ChannelType,CreateTime,LocalSendTime,Type,Msg,OriginalMsg,Translation,OriginalLanguage,TranslatedLanguage,Status,AttachmentId,Media,AtUids,AtReadStatus) SELECT SequenceID,UserID,ChannelType,CreateTime,LocalSendTime,Type,Msg,OriginalMsg,Translation,OriginalLanguage,TranslatedLanguage,Status,AttachmentId,Media,AtUids,AtReadStatus FROM TempOldTable");
        sQLiteDatabase.execSQL("DROP TABLE TempOldTable");
    }

    private void reCreateMailTable(SQLiteDatabase sQLiteDatabase) {
        try {
            if (isTableExists(sQLiteDatabase, DBDefinition.TABEL_MAIL)) {
                sQLiteDatabase.execSQL("DROP TABLE MAIL");
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
        createBasicTable(sQLiteDatabase, DBDefinition.TABEL_MAIL, DBDefinition.CREATE_TABEL_MAIL);
    }

    public boolean isTableExists(SQLiteDatabase sQLiteDatabase, String str) {
        int i;
        if (StringUtils.isEmpty(str) || sQLiteDatabase == null || !sQLiteDatabase.isOpen()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = sQLiteDatabase.rawQuery("SELECT COUNT(*) FROM sqlite_master WHERE type = ? AND name = ?", new String[]{"table", str});
            } catch (Exception e) {
                LogUtil.printException(e);
                if (cursorRawQuery != null) {
                    cursorRawQuery.close();
                }
                i = 0;
            }
            if (!cursorRawQuery.moveToFirst()) {
                if (cursorRawQuery != null) {
                    cursorRawQuery.close();
                }
                return false;
            }
            i = cursorRawQuery.getInt(0);
            if (cursorRawQuery != null) {
                cursorRawQuery.close();
            }
            return i > 0;
        } catch (Throwable th) {
            if (cursorRawQuery != null) {
                cursorRawQuery.close();
            }
            throw th;
        }
    }

    private boolean existsColumnInTable(SQLiteDatabase sQLiteDatabase, String str, String str2) {
        boolean z = false;
        if (StringUtils.isEmpty(str) || StringUtils.isEmpty(str2) || sQLiteDatabase == null || !sQLiteDatabase.isOpen()) {
            return false;
        }
        Cursor cursorRawQuery = null;
        try {
            try {
                cursorRawQuery = sQLiteDatabase.rawQuery("SELECT * FROM " + str + " LIMIT 0", null);
                if (cursorRawQuery != null) {
                    if (cursorRawQuery.getColumnIndex(str2) != -1) {
                        z = true;
                    }
                }
            } catch (Exception e) {
                LogUtil.printException(e);
                if (cursorRawQuery != null) {
                }
            }
            return z;
        } finally {
            if (cursorRawQuery != null) {
                cursorRawQuery.close();
            }
        }
    }

    public static boolean isSDcardAvaiable() {
        return Environment.getExternalStorageState().equals("mounted");
    }

    public static String getLocalDirectoryPath(Context context, String str) {
        if (isSDCardWritable()) {
            String str2 = StorageAdapter.getExternalStorageDirectory() + "/data/data/" + context.getPackageName() + "/" + str + "/";
            if (prepareDirectory(str2)) {
                return str2;
            }
        }
        String str3 = context.getCacheDir().getAbsolutePath() + "/" + str + "/";
        prepareDirectory(str3);
        return str3;
    }

    public static File getLocalDirectory(Context context, String str) {
        if (isSDCardWritable()) {
            return getPrepareDirectory(StorageAdapter.getExternalStorageDirectory() + "/data/data/" + context.getPackageName() + "/" + str + "/");
        }
        return getPrepareDirectory(context.getCacheDir().getAbsolutePath() + "/" + str + "/");
    }

    public static File getLocalDirectoryFile(Context context, String str) {
        if (isSDCardWritable()) {
            File file = new File(StorageAdapter.getExternalStorageDirectory() + "/data/data/" + context.getPackageName() + "/" + str + "/");
            if (!file.exists() || !file.isDirectory()) {
                file.mkdirs();
            }
            return file;
        }
        File file2 = new File(context.getCacheDir().getAbsolutePath() + "/" + str + "/");
        if (!file2.exists() || !file2.isDirectory()) {
            file2.mkdirs();
        }
        return file2;
    }

    public static String getLocalXiaoMiDirectoryPath(Context context) {
        if (isSDCardWritable()) {
            String str = StorageAdapter.getExternalStorageDirectory() + "/mivtalk/images/";
            if (prepareDirectory(str)) {
                return str;
            }
        }
        String str2 = context.getCacheDir().getAbsolutePath() + "/";
        prepareDirectory(str2);
        return str2;
    }

    public static String getLocalDirectoryPathWithOutSDCard(Context context, String str) {
        String str2 = context.getFilesDir().getAbsolutePath() + "/" + str + "/";
        prepareDirectory(str2);
        return str2;
    }

    @Override // android.database.sqlite.SQLiteOpenHelper
    public SQLiteDatabase getReadableDatabase() {
        if (!mainTmpDirSet) {
            if (this.mContext != null) {
                String str = getDBDirectoryPath(this.mContext, false) + "temp";
                try {
                    File file = new File(str);
                    if (!file.exists()) {
                        file.mkdir();
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
                mainTmpDirSet = true;
                super.getReadableDatabase().execSQL("PRAGMA temp_store_directory " + str);
            }
            return super.getReadableDatabase();
        }
        return super.getReadableDatabase();
    }
}
