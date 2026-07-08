package net.aihelp.core.util.logger.controller;

import android.content.ContentValues;
import android.database.Cursor;
import android.text.TextUtils;
import android.util.Log;
import com.google.android.gms.fitness.FitnessStatusCodes;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.regex.Pattern;
import net.aihelp.core.util.logger.LoggerDBHelper;
import net.aihelp.core.util.logger.table.LoggerTable;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class LoggerDBController {
    private static final int MAX_ROWS = 100;
    private static final String TAG = "LoggerDBController";
    private static final Object syncLock = new Object();
    private final LoggerDBHelper loggerDBHelper;

    /* JADX WARN: Removed duplicated region for block: B:60:0x00bc A[Catch: all -> 0x00b0, TryCatch #7 {, blocks: (B:20:0x006c, B:25:0x007a, B:49:0x00a7, B:23:0x0071, B:43:0x0098, B:46:0x009d, B:53:0x00ac, B:60:0x00bc, B:61:0x00bf, B:58:0x00b3), top: B:74:0x0006, inners: #0, #6, #9 }] */
    /* JADX WARN: Removed duplicated region for block: B:72:0x00ac A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:82:? A[Catch: all -> 0x00b0, SYNTHETIC, TryCatch #7 {, blocks: (B:20:0x006c, B:25:0x007a, B:49:0x00a7, B:23:0x0071, B:43:0x0098, B:46:0x009d, B:53:0x00ac, B:60:0x00bc, B:61:0x00bf, B:58:0x00b3), top: B:74:0x0006, inners: #0, #6, #9 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void insert(int r9, java.lang.String r10, java.lang.String r11, long r12) {
        /*
            r8 = this;
            java.lang.String r0 = "Error in rotation of logs + "
            java.lang.Object r1 = net.aihelp.core.util.logger.controller.LoggerDBController.syncLock
            monitor-enter(r1)
            r2 = 0
            net.aihelp.core.util.logger.LoggerDBHelper r3 = r8.loggerDBHelper     // Catch: java.lang.Throwable -> L8a java.lang.Exception -> L8d
            android.database.sqlite.SQLiteDatabase r3 = r3.getWritableDatabase()     // Catch: java.lang.Throwable -> L8a java.lang.Exception -> L8d
            r3.beginTransaction()     // Catch: java.lang.Throwable -> L82 java.lang.Exception -> L86
            java.lang.String r4 = "SELECT rowid FROM LOG_MESSAGES"
            android.database.Cursor r4 = r3.rawQuery(r4, r2)     // Catch: java.lang.Exception -> L39 java.lang.Throwable -> L82
            if (r4 == 0) goto L5b
            int r5 = r4.getCount()     // Catch: java.lang.Exception -> L37 java.lang.Throwable -> L7e
            r6 = 100
            if (r5 < r6) goto L5b
            r4.moveToFirst()     // Catch: java.lang.Exception -> L37 java.lang.Throwable -> L7e
            r5 = 0
            int r5 = r4.getInt(r5)     // Catch: java.lang.Exception -> L37 java.lang.Throwable -> L7e
            java.lang.String r6 = "LOG_MESSAGES"
            java.lang.String r7 = "rowid = ?"
            java.lang.String r5 = java.lang.String.valueOf(r5)     // Catch: java.lang.Exception -> L37 java.lang.Throwable -> L7e
            java.lang.String[] r5 = new java.lang.String[]{r5}     // Catch: java.lang.Exception -> L37 java.lang.Throwable -> L7e
            r3.delete(r6, r7, r5)     // Catch: java.lang.Exception -> L37 java.lang.Throwable -> L7e
            goto L5b
        L37:
            r5 = move-exception
            goto L3b
        L39:
            r5 = move-exception
            r4 = r2
        L3b:
            java.lang.String r6 = net.aihelp.core.util.logger.controller.LoggerDBController.TAG     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            java.lang.StringBuilder r7 = new java.lang.StringBuilder     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            r7.<init>(r0)     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            java.lang.String r0 = r5.getMessage()     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            r7.append(r0)     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            java.lang.String r0 = r7.toString()     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            android.util.Log.w(r6, r0)     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            java.lang.String r0 = "LOG_MESSAGES"
            r5 = r2
            java.lang.String r5 = (java.lang.String) r5     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            r5 = r2
            java.lang.String[] r5 = (java.lang.String[]) r5     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            r3.delete(r0, r2, r2)     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
        L5b:
            java.lang.String r0 = "LOG_MESSAGES"
            r5 = r2
            java.lang.String r5 = (java.lang.String) r5     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            android.content.ContentValues r9 = r8.toContentValues(r9, r10, r11, r12)     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            r3.insert(r0, r2, r9)     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            r3.setTransactionSuccessful()     // Catch: java.lang.Throwable -> L7e java.lang.Exception -> L80
            if (r3 == 0) goto L78
            r3.endTransaction()     // Catch: java.lang.Exception -> L70 java.lang.Throwable -> Lb0
            goto L78
        L70:
            r9 = move-exception
            java.lang.String r10 = net.aihelp.core.util.logger.controller.LoggerDBController.TAG     // Catch: java.lang.Throwable -> Lb0
            java.lang.String r11 = "Error inserting log inside finally block: "
            android.util.Log.e(r10, r11, r9)     // Catch: java.lang.Throwable -> Lb0
        L78:
            if (r4 == 0) goto La7
        L7a:
            r4.close()     // Catch: java.lang.Throwable -> Lb0
            goto La7
        L7e:
            r9 = move-exception
            goto L84
        L80:
            r9 = move-exception
            goto L88
        L82:
            r9 = move-exception
            r4 = r2
        L84:
            r2 = r3
            goto Laa
        L86:
            r9 = move-exception
            r4 = r2
        L88:
            r2 = r3
            goto L8f
        L8a:
            r9 = move-exception
            r4 = r2
            goto Laa
        L8d:
            r9 = move-exception
            r4 = r2
        L8f:
            java.lang.String r10 = net.aihelp.core.util.logger.controller.LoggerDBController.TAG     // Catch: java.lang.Throwable -> La9
            java.lang.String r11 = "Error inserting log : "
            android.util.Log.e(r10, r11, r9)     // Catch: java.lang.Throwable -> La9
            if (r2 == 0) goto La4
            r2.endTransaction()     // Catch: java.lang.Exception -> L9c java.lang.Throwable -> Lb0
            goto La4
        L9c:
            r9 = move-exception
            java.lang.String r10 = net.aihelp.core.util.logger.controller.LoggerDBController.TAG     // Catch: java.lang.Throwable -> Lb0
            java.lang.String r11 = "Error inserting log inside finally block: "
            android.util.Log.e(r10, r11, r9)     // Catch: java.lang.Throwable -> Lb0
        La4:
            if (r4 == 0) goto La7
            goto L7a
        La7:
            monitor-exit(r1)     // Catch: java.lang.Throwable -> Lb0
            return
        La9:
            r9 = move-exception
        Laa:
            if (r2 == 0) goto Lba
            r2.endTransaction()     // Catch: java.lang.Throwable -> Lb0 java.lang.Exception -> Lb2
            goto Lba
        Lb0:
            r9 = move-exception
            goto Lc0
        Lb2:
            r10 = move-exception
            java.lang.String r11 = net.aihelp.core.util.logger.controller.LoggerDBController.TAG     // Catch: java.lang.Throwable -> Lb0
            java.lang.String r12 = "Error inserting log inside finally block: "
            android.util.Log.e(r11, r12, r10)     // Catch: java.lang.Throwable -> Lb0
        Lba:
            if (r4 == 0) goto Lbf
            r4.close()     // Catch: java.lang.Throwable -> Lb0
        Lbf:
            throw r9     // Catch: java.lang.Throwable -> Lb0
        Lc0:
            monitor-exit(r1)     // Catch: java.lang.Throwable -> Lb0
            throw r9
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.core.util.logger.controller.LoggerDBController.insert(int, java.lang.String, java.lang.String, long):void");
    }

    public JSONArray getCachedLogs() {
        JSONArray jSONArrayFromCursor;
        synchronized (syncLock) {
            Cursor cursorRawQuery = null;
            try {
                try {
                    cursorRawQuery = this.loggerDBHelper.getReadableDatabase().rawQuery("SELECT * FROM LOG_MESSAGES", null);
                    jSONArrayFromCursor = fromCursor(cursorRawQuery);
                } catch (Exception e) {
                    Log.e(TAG, "Error getting all log messages : ", e);
                    if (cursorRawQuery != null) {
                        cursorRawQuery.close();
                    }
                    return new JSONArray();
                }
            } finally {
                if (cursorRawQuery != null) {
                    cursorRawQuery.close();
                }
            }
        }
        return jSONArrayFromCursor;
    }

    public void deleteAll() {
        synchronized (syncLock) {
            try {
                this.loggerDBHelper.getWritableDatabase().execSQL("DELETE FROM LOG_MESSAGES");
            } catch (Exception e) {
                Log.e(TAG, "Error deleting all logs from db", e);
            }
        }
    }

    private ContentValues toContentValues(int i, String str, String str2, long j) {
        ContentValues contentValues = new ContentValues();
        try {
            if (!TextUtils.isEmpty(str) && str.length() > 5000) {
                str = str.substring(0, FitnessStatusCodes.NEEDS_OAUTH_PERMISSIONS);
            }
            if (!TextUtils.isEmpty(str2) && str2.length() > 5000) {
                str2 = str2.substring(0, FitnessStatusCodes.NEEDS_OAUTH_PERMISSIONS);
            }
            contentValues.put(LoggerTable.Columns.LEVEL, Integer.valueOf(i));
            contentValues.put(LoggerTable.Columns.TIMESTAMP, Long.valueOf(j));
            contentValues.put(LoggerTable.Columns.MESSAGE, str);
            contentValues.put(LoggerTable.Columns.STACKTRACE, str2);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return contentValues;
    }

    private JSONArray fromCursor(Cursor cursor) {
        JSONArray jSONArray = new JSONArray();
        if (cursor != null) {
            try {
                if (cursor.moveToFirst()) {
                    while (!cursor.isAfterLast()) {
                        JSONObject jSONObject = new JSONObject();
                        String logLevel = getLogLevel(cursor.getInt(cursor.getColumnIndex(LoggerTable.Columns.LEVEL)));
                        String string = cursor.getString(cursor.getColumnIndex(LoggerTable.Columns.TIMESTAMP));
                        String string2 = cursor.getString(cursor.getColumnIndex(LoggerTable.Columns.MESSAGE));
                        String string3 = cursor.getString(cursor.getColumnIndex(LoggerTable.Columns.STACKTRACE));
                        jSONObject.put(FirebaseAnalytics.Param.LEVEL, logLevel);
                        jSONObject.put("timestamp", Pattern.matches("[1-9]*", string) ? Long.parseLong(string) : 0L);
                        jSONObject.put("message", string2);
                        jSONObject.put("stacktrace", string3);
                        jSONArray.put(jSONObject);
                        cursor.moveToNext();
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return jSONArray;
    }

    private static final class LazyHolder {
        static final LoggerDBController INSTANCE = new LoggerDBController();

        private LazyHolder() {
        }
    }

    public static LoggerDBController getInstance() {
        return LazyHolder.INSTANCE;
    }

    private String getLogLevel(int i) {
        if (i == 1) {
            return "fatal";
        }
        if (i == 2) {
            return "error";
        }
        return "warn";
    }

    private LoggerDBController() {
        this.loggerDBHelper = LoggerDBHelper.getInstance();
    }
}
