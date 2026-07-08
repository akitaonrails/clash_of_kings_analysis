package com.amazon.identity.auth.device.datastore;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import com.amazon.identity.auth.device.dataobject.AbstractDataObject;
import com.amazon.identity.auth.map.device.utils.MAPLog;
import java.util.ArrayList;
import java.util.List;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes.dex */
public abstract class AbstractDataSource<K extends AbstractDataObject> {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private static final int DELETE_SUCCEEDED = 1;
    public static final int INSERT_FAILED = -1;
    private static final String LOG_TAG = "com.amazon.identity.auth.device.datastore.AbstractDataSource";
    private static final int UPDATE_SUCCEEDED = 1;
    protected SQLiteDatabase database;

    public abstract K cursorToObject(Cursor cursor);

    public abstract String[] getAllColumns();

    public abstract String getLogTag();

    public abstract String getTableName();

    public AbstractDataSource(SQLiteDatabase sQLiteDatabase) {
        if (sQLiteDatabase == null) {
            throw new IllegalArgumentException("database can't be null!");
        }
        this.database = sQLiteDatabase;
    }

    public K findByRowId(long j) {
        return (K) findOneRow(new String[]{"rowid"}, new String[]{"" + j});
    }

    /* JADX WARN: Removed duplicated region for block: B:22:0x004e  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public K findOneRow(java.lang.String[] r11, java.lang.String[] r12) throws java.lang.Throwable {
        /*
            r10 = this;
            java.lang.String r0 = ""
            r1 = 0
            java.lang.String r5 = getWhereClause(r11, r12)     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L2d
            android.database.sqlite.SQLiteDatabase r2 = r10.database     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L2d
            java.lang.String r3 = r10.getTableName()     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L2d
            java.lang.String[] r4 = r10.getAllColumns()     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L2d
            r8 = 0
            r9 = 0
            r6 = 0
            r7 = 0
            android.database.Cursor r11 = r2.query(r3, r4, r5, r6, r7, r8, r9)     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L2d
            if (r11 == 0) goto L25
            r11.moveToFirst()     // Catch: java.lang.Exception -> L23 java.lang.Throwable -> L4a
            com.amazon.identity.auth.device.dataobject.AbstractDataObject r1 = r10.cursorToObject(r11)     // Catch: java.lang.Exception -> L23 java.lang.Throwable -> L4a
            goto L25
        L23:
            r12 = move-exception
            goto L2f
        L25:
            if (r11 == 0) goto L49
        L27:
            r11.close()
            goto L49
        L2b:
            r12 = move-exception
            goto L4c
        L2d:
            r12 = move-exception
            r11 = r1
        L2f:
            java.lang.String r2 = r10.getLogTag()     // Catch: java.lang.Throwable -> L4a
            java.lang.StringBuilder r3 = new java.lang.StringBuilder     // Catch: java.lang.Throwable -> L4a
            r3.<init>(r0)     // Catch: java.lang.Throwable -> L4a
            java.lang.String r0 = r12.getMessage()     // Catch: java.lang.Throwable -> L4a
            r3.append(r0)     // Catch: java.lang.Throwable -> L4a
            java.lang.String r0 = r3.toString()     // Catch: java.lang.Throwable -> L4a
            com.amazon.identity.auth.map.device.utils.MAPLog.e(r2, r0, r12)     // Catch: java.lang.Throwable -> L4a
            if (r11 == 0) goto L49
            goto L27
        L49:
            return r1
        L4a:
            r12 = move-exception
            r1 = r11
        L4c:
            if (r1 == 0) goto L51
            r1.close()
        L51:
            throw r12
        */
        throw new UnsupportedOperationException("Method not decompiled: com.amazon.identity.auth.device.datastore.AbstractDataSource.findOneRow(java.lang.String[], java.lang.String[]):com.amazon.identity.auth.device.dataobject.AbstractDataObject");
    }

    protected K findOneRowBySingleColumn(String str, String str2) {
        return (K) findOneRow(new String[]{str}, new String[]{str2});
    }

    public List<K> findAllRows(String[] strArr, String[] strArr2) {
        ArrayList arrayList = new ArrayList();
        Cursor cursorQuery = null;
        try {
            try {
                cursorQuery = this.database.query(getTableName(), getAllColumns(), getWhereClause(strArr, strArr2), null, null, null, null);
                if (cursorQuery != null) {
                    cursorQuery.moveToFirst();
                    while (!cursorQuery.isAfterLast()) {
                        AbstractDataObject abstractDataObjectCursorToObject = cursorToObject(cursorQuery);
                        if (abstractDataObjectCursorToObject != null) {
                            arrayList.add(abstractDataObjectCursorToObject);
                            cursorQuery.moveToNext();
                        } else {
                            throw new IllegalArgumentException("cursor contains invalid object!");
                        }
                    }
                }
            } catch (Exception e) {
                MAPLog.e(getLogTag(), "" + e.getMessage(), e);
                arrayList.clear();
                if (cursorQuery != null) {
                }
            }
            return arrayList;
        } finally {
            if (cursorQuery != null) {
                cursorQuery.close();
            }
        }
    }

    protected List<K> findAllRowsBySingleColumn(String str, String str2) {
        return findAllRows(new String[]{str}, new String[]{str2});
    }

    public List<K> findAllRows() {
        return findAllRows(null, null);
    }

    public long insertRow(K k) {
        return insertRow(k, null);
    }

    public long insertRow(K k, Context context) {
        if (k == null) {
            return -1L;
        }
        try {
            MAPLog.pii(LOG_TAG, "Insert Row table=" + getTableName(), "vals=" + k.getValuesForInsert(context));
            long jInsert = this.database.insert(getTableName(), null, k.getValuesForInsert(context));
            k.setRowId(jInsert);
            return jInsert;
        } catch (EncryptionException e) {
            MAPLog.e(LOG_TAG, "insertRow failed", e);
            return -1L;
        }
    }

    public boolean deleteRow(long j) {
        SQLiteDatabase sQLiteDatabase = this.database;
        String tableName = getTableName();
        StringBuilder sb = new StringBuilder("rowid = ");
        sb.append(j);
        return sQLiteDatabase.delete(tableName, sb.toString(), null) == 1;
    }

    public int deleteRows(String[] strArr, String[] strArr2) {
        try {
            return this.database.delete(getTableName(), getWhereClause(strArr, strArr2), null);
        } catch (Exception e) {
            MAPLog.e(getLogTag(), "" + e.getMessage(), e);
            return 0;
        }
    }

    protected int deleteRowsBySingleColumn(String str, String str2) {
        return deleteRows(new String[]{str}, new String[]{str2});
    }

    public int deleteAllRows() {
        return deleteRows(null, null);
    }

    public boolean updateRow(long j, ContentValues contentValues) {
        if (contentValues == null) {
            return false;
        }
        SQLiteDatabase sQLiteDatabase = this.database;
        String tableName = getTableName();
        StringBuilder sb = new StringBuilder("rowid = ");
        sb.append(j);
        return sQLiteDatabase.update(tableName, contentValues, sb.toString(), null) == 1;
    }

    private static String getWhereClause(String[] strArr, String[] strArr2) throws IllegalArgumentException {
        String str;
        if (strArr == null && strArr2 == null) {
            return null;
        }
        if (strArr == null || strArr2 == null) {
            throw new IllegalArgumentException("Both arguments have to be either null or not null!");
        }
        if (strArr.length != strArr2.length) {
            throw new IllegalArgumentException("selectionFields and selectionValues differ in length!");
        }
        int i = 0;
        String string = "";
        while (i < strArr.length) {
            StringBuilder sb = new StringBuilder();
            sb.append(string);
            sb.append(strArr[i]);
            if (strArr2[i] == null) {
                str = " IS NULL";
            } else {
                str = " = '" + strArr2[i] + JSONUtils.SINGLE_QUOTE;
            }
            sb.append(str);
            String string2 = sb.toString();
            StringBuilder sb2 = new StringBuilder();
            sb2.append(string2);
            sb2.append(i != strArr.length + (-1) ? " AND " : "");
            string = sb2.toString();
            i++;
        }
        return string;
    }

    public int getColumnIndex(Cursor cursor, int i) throws IllegalArgumentException {
        if (i < 0 || i >= getAllColumns().length) {
            throw new IllegalArgumentException("colIndex is out of bound!");
        }
        return cursor.getColumnIndexOrThrow(getAllColumns()[i]);
    }
}
