package net.aihelp.db.bot.controller;

import android.text.TextUtils;
import net.aihelp.common.UserProfile;
import net.aihelp.db.bot.ConversationSQLiteHelper;
import net.aihelp.db.bot.tables.ElvaBotTable;
import net.aihelp.db.util.ContentValuesUtil;

/* JADX INFO: loaded from: classes6.dex */
public class ElvaDBController {
    private final ConversationSQLiteHelper dbHelper;

    private ElvaDBController() {
        this.dbHelper = ConversationSQLiteHelper.getInstance();
    }

    public void storeElvaBotMsg(long j, String str) {
        try {
            this.dbHelper.getWritableDatabase().insert(ElvaBotTable.TABLE_NAME, null, ContentValuesUtil.getElvaBotContentValues(j, str));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public synchronized void clearElvaMsg() {
        if (!TextUtils.isEmpty(UserProfile.USER_ID)) {
            try {
                this.dbHelper.getWritableDatabase().delete(ElvaBotTable.TABLE_NAME, "uid=?", new String[]{UserProfile.USER_ID});
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:20:0x0057 A[PHI: r1
      0x0057: PHI (r1v3 android.database.Cursor) = (r1v2 android.database.Cursor), (r1v4 android.database.Cursor) binds: [B:19:0x0055, B:13:0x004c] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public org.json.JSONArray getElvaMsgArray() {
        /*
            r11 = this;
            org.json.JSONArray r0 = new org.json.JSONArray
            r0.<init>()
            r1 = 0
            net.aihelp.db.bot.ConversationSQLiteHelper r2 = r11.dbHelper     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            android.database.sqlite.SQLiteDatabase r3 = r2.getReadableDatabase()     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            java.lang.String r6 = "uid = ? AND app_id = ? AND app_server = ?"
            java.lang.String r2 = net.aihelp.common.UserProfile.USER_ID     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            java.lang.String r4 = net.aihelp.common.Const.APP_ID     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            java.lang.String r5 = net.aihelp.common.API.HOST_URL     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            java.lang.String[] r7 = new java.lang.String[]{r2, r4, r5}     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            java.lang.String r4 = "elva_bot"
            r9 = 0
            r10 = 0
            r5 = 0
            r8 = 0
            android.database.Cursor r1 = r3.query(r4, r5, r6, r7, r8, r9, r10)     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            if (r1 == 0) goto L4c
            int r2 = r1.getCount()     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            if (r2 <= 0) goto L4c
            boolean r2 = r1.moveToFirst()     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            if (r2 == 0) goto L4c
        L30:
            boolean r2 = r1.isAfterLast()     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            if (r2 != 0) goto L4c
            java.lang.String r2 = "raw_response"
            int r2 = r1.getColumnIndex(r2)     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            java.lang.String r2 = r1.getString(r2)     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            org.json.JSONObject r3 = new org.json.JSONObject     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            r3.<init>(r2)     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            r0.put(r3)     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            r1.moveToNext()     // Catch: java.lang.Throwable -> L4f java.lang.Exception -> L51
            goto L30
        L4c:
            if (r1 == 0) goto L5a
            goto L57
        L4f:
            r0 = move-exception
            goto L5b
        L51:
            r2 = move-exception
            r2.printStackTrace()     // Catch: java.lang.Throwable -> L4f
            if (r1 == 0) goto L5a
        L57:
            r1.close()
        L5a:
            return r0
        L5b:
            if (r1 == 0) goto L60
            r1.close()
        L60:
            throw r0
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.db.bot.controller.ElvaDBController.getElvaMsgArray():org.json.JSONArray");
    }

    private static final class LazyHolder {
        static final ElvaDBController INSTANCE = new ElvaDBController();

        private LazyHolder() {
        }
    }

    public static ElvaDBController getInstance() {
        return LazyHolder.INSTANCE;
    }
}
