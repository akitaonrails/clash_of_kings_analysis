package org.cocos2dx.lib;

import android.content.Context;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteOpenHelper;
import android.util.Log;

/* JADX INFO: loaded from: classes7.dex */
public class Cocos2dxLocalStorage {
    private static String DATABASE_NAME = "jsb.sqlite";
    private static final int DATABASE_VERSION = 1;
    private static String TABLE_NAME = "data";
    private static final String TAG = "Cocos2dxLocalStorage";
    private static SQLiteDatabase mDatabase;

    public static boolean init(String str, String str2) {
        if (Cocos2dxActivity.getContext() == null) {
            return false;
        }
        DATABASE_NAME = str;
        TABLE_NAME = str2;
        mDatabase = new DBOpenHelper(Cocos2dxActivity.getContext()).getWritableDatabase();
        return true;
    }

    public static void destory() {
        SQLiteDatabase sQLiteDatabase = mDatabase;
        if (sQLiteDatabase != null) {
            sQLiteDatabase.close();
        }
    }

    public static void setItem(String str, String str2) {
        try {
            mDatabase.execSQL(String.format("replace into %s (key,value)values(?,?)", TABLE_NAME), new Object[]{str, str2});
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /* JADX WARN: Code restructure failed: missing block: B:10:0x0021, code lost:
    
        android.util.Log.e(org.cocos2dx.lib.Cocos2dxLocalStorage.TAG, "The key contains more than one value.");
     */
    /* JADX WARN: Removed duplicated region for block: B:35:0x0063 A[ORIG_RETURN, RETURN] */
    /* JADX WARN: Removed duplicated region for block: B:51:? A[RETURN, SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String getItem(java.lang.String r6) throws java.lang.Throwable {
        /*
            r0 = 0
            java.lang.String r1 = "select value from %s where key=?"
            r2 = 1
            java.lang.Object[] r2 = new java.lang.Object[r2]     // Catch: java.lang.Exception -> L49 java.lang.Throwable -> L4b
            java.lang.String r3 = org.cocos2dx.lib.Cocos2dxLocalStorage.TABLE_NAME     // Catch: java.lang.Exception -> L49 java.lang.Throwable -> L4b
            r4 = 0
            r2[r4] = r3     // Catch: java.lang.Exception -> L49 java.lang.Throwable -> L4b
            java.lang.String r1 = java.lang.String.format(r1, r2)     // Catch: java.lang.Throwable -> L4b java.lang.Exception -> L50
            android.database.sqlite.SQLiteDatabase r2 = org.cocos2dx.lib.Cocos2dxLocalStorage.mDatabase     // Catch: java.lang.Throwable -> L4b java.lang.Exception -> L50
            java.lang.String[] r6 = new java.lang.String[]{r6}     // Catch: java.lang.Throwable -> L4b java.lang.Exception -> L50
            android.database.Cursor r6 = r2.rawQuery(r1, r6)     // Catch: java.lang.Throwable -> L4b java.lang.Exception -> L50
        L19:
            boolean r1 = r6.moveToNext()     // Catch: java.lang.Throwable -> L40 java.lang.Exception -> L42
            if (r1 == 0) goto L34
            if (r0 == 0) goto L29
            java.lang.String r1 = "Cocos2dxLocalStorage"
            java.lang.String r2 = "The key contains more than one value."
            android.util.Log.e(r1, r2)     // Catch: java.lang.Throwable -> L40 java.lang.Exception -> L42
            goto L34
        L29:
            java.lang.String r1 = "value"
            int r1 = r6.getColumnIndex(r1)     // Catch: java.lang.Throwable -> L40 java.lang.Exception -> L42
            java.lang.String r0 = r6.getString(r1)     // Catch: java.lang.Throwable -> L40 java.lang.Exception -> L42
            goto L19
        L34:
            if (r6 == 0) goto L61
            boolean r1 = r6.isClosed()
            if (r1 != 0) goto L61
            r6.close()
            goto L61
        L40:
            r0 = move-exception
            goto L66
        L42:
            r1 = move-exception
            r5 = r0
            r0 = r6
            r6 = r5
            goto L52
        L47:
            r1 = r6
            goto L51
        L49:
            r6 = move-exception
            goto L47
        L4b:
            r6 = move-exception
            r5 = r0
            r0 = r6
            r6 = r5
            goto L66
        L50:
            r1 = move-exception
        L51:
            r6 = r0
        L52:
            r1.printStackTrace()     // Catch: java.lang.Throwable -> L4b
            if (r0 == 0) goto L60
            boolean r1 = r0.isClosed()
            if (r1 != 0) goto L60
            r0.close()
        L60:
            r0 = r6
        L61:
            if (r0 != 0) goto L65
            java.lang.String r0 = ""
        L65:
            return r0
        L66:
            if (r6 == 0) goto L71
            boolean r1 = r6.isClosed()
            if (r1 != 0) goto L71
            r6.close()
        L71:
            throw r0
        */
        throw new UnsupportedOperationException("Method not decompiled: org.cocos2dx.lib.Cocos2dxLocalStorage.getItem(java.lang.String):java.lang.String");
    }

    public static void removeItem(String str) {
        try {
            mDatabase.execSQL(String.format("delete from %s where key=?", TABLE_NAME), new Object[]{str});
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static void clear() {
        try {
            mDatabase.execSQL("delete from " + TABLE_NAME);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private static class DBOpenHelper extends SQLiteOpenHelper {
        DBOpenHelper(Context context) {
            super(context, Cocos2dxLocalStorage.DATABASE_NAME, (SQLiteDatabase.CursorFactory) null, 1);
        }

        @Override // android.database.sqlite.SQLiteOpenHelper
        public void onCreate(SQLiteDatabase sQLiteDatabase) {
            sQLiteDatabase.execSQL("CREATE TABLE IF NOT EXISTS " + Cocos2dxLocalStorage.TABLE_NAME + "('key' TEXT PRIMARY KEY,value TEXT);");
        }

        @Override // android.database.sqlite.SQLiteOpenHelper
        public void onUpgrade(SQLiteDatabase sQLiteDatabase, int i, int i2) {
            Log.w(Cocos2dxLocalStorage.TAG, "Upgrading database from version " + i + " to " + i2 + ", which will destroy all old data");
        }
    }
}
