package com.google.ads.conversiontracking;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteException;
import android.database.sqlite.SQLiteOpenHelper;
import android.net.Uri;
import android.util.Log;
import com.elex.chatservice.danmu.model.android.DanmakuFactory;
import java.util.LinkedList;
import java.util.List;
import java.util.Locale;

/* JADX INFO: loaded from: classes3.dex */
public class f {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f71a = String.format(Locale.US, "CREATE TABLE IF NOT EXISTS %s ( %s INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, %s TEXT NOT NULL, %s TEXT, %s INTEGER, %s INTEGER, %s TEXT, %s INTEGER, %s INTEGER,%s INTEGER);", "conversiontracking", "conversion_ping_id", "string_url", "preference_key", "is_repeatable", "parameter_is_null", "preference_name", "record_time", "retry_count", "last_retry_time");
    private final a b;
    private final Object c = new Object();

    public f(Context context) {
        this.b = new a(context, "google_conversion_tracking.db");
    }

    public void a(d dVar) {
        if (dVar == null) {
            return;
        }
        synchronized (this.c) {
            SQLiteDatabase sQLiteDatabaseA = a();
            if (sQLiteDatabaseA == null) {
                return;
            }
            sQLiteDatabaseA.delete("conversiontracking", String.format(Locale.US, "%s = %d", "conversion_ping_id", Long.valueOf(dVar.h)), null);
        }
    }

    public SQLiteDatabase a() {
        try {
            return this.b.getWritableDatabase();
        } catch (SQLiteException unused) {
            Log.w("GoogleConversionReporter", "Error opening writable conversion tracking database");
            return null;
        }
    }

    public List<d> a(long j) {
        synchronized (this.c) {
            LinkedList linkedList = new LinkedList();
            if (j <= 0) {
                return linkedList;
            }
            SQLiteDatabase sQLiteDatabaseA = a();
            if (sQLiteDatabaseA == null) {
                return linkedList;
            }
            Cursor cursorQuery = null;
            try {
                try {
                    cursorQuery = sQLiteDatabaseA.query("conversiontracking", null, null, null, null, null, "last_retry_time ASC", String.valueOf(j));
                    if (cursorQuery.moveToFirst()) {
                        do {
                            linkedList.add(a(cursorQuery));
                        } while (cursorQuery.moveToNext());
                    }
                } catch (SQLiteException e) {
                    String strValueOf = String.valueOf(e.getMessage());
                    Log.w("GoogleConversionReporter", strValueOf.length() != 0 ? "Error extracing ping Info: ".concat(strValueOf) : new String("Error extracing ping Info: "));
                    if (cursorQuery != null) {
                    }
                }
                return linkedList;
            } finally {
                if (cursorQuery != null) {
                    cursorQuery.close();
                }
            }
        }
    }

    public void b(d dVar) {
        if (dVar == null) {
            return;
        }
        synchronized (this.c) {
            SQLiteDatabase sQLiteDatabaseA = a();
            if (sQLiteDatabaseA == null) {
                return;
            }
            ContentValues contentValues = new ContentValues();
            contentValues.put("string_url", dVar.g);
            contentValues.put("preference_key", dVar.f);
            contentValues.put("is_repeatable", Integer.valueOf(dVar.b ? 1 : 0));
            contentValues.put("parameter_is_null", Integer.valueOf(dVar.f66a ? 1 : 0));
            contentValues.put("preference_name", dVar.e);
            contentValues.put("record_time", Long.valueOf(dVar.d));
            contentValues.put("retry_count", (Integer) 0);
            contentValues.put("last_retry_time", Long.valueOf(dVar.d));
            dVar.h = sQLiteDatabaseA.insert("conversiontracking", null, contentValues);
            b();
            if (c() > 20000) {
                d();
            }
        }
    }

    public void b() {
        synchronized (this.c) {
            SQLiteDatabase sQLiteDatabaseA = a();
            if (sQLiteDatabaseA == null) {
                return;
            }
            sQLiteDatabaseA.delete("conversiontracking", String.format(Locale.US, "(%s > %d) or (%s < %d and %s > 0)", "retry_count", Long.valueOf(DanmakuFactory.MAX_DANMAKU_DURATION_HIGH_DENSITY), "record_time", Long.valueOf(g.a() - 43200000), "retry_count"), null);
        }
    }

    public void c(d dVar) {
        if (dVar == null) {
            return;
        }
        synchronized (this.c) {
            SQLiteDatabase sQLiteDatabaseA = a();
            if (sQLiteDatabaseA == null) {
                return;
            }
            ContentValues contentValues = new ContentValues();
            contentValues.put("last_retry_time", Long.valueOf(g.a()));
            contentValues.put("retry_count", Integer.valueOf(dVar.c + 1));
            sQLiteDatabaseA.update("conversiontracking", contentValues, String.format(Locale.US, "%s = %d", "conversion_ping_id", Long.valueOf(dVar.h)), null);
            b();
        }
    }

    public int c() {
        synchronized (this.c) {
            SQLiteDatabase sQLiteDatabaseA = a();
            if (sQLiteDatabaseA == null) {
                return 0;
            }
            Cursor cursorRawQuery = null;
            try {
                try {
                    cursorRawQuery = sQLiteDatabaseA.rawQuery("select count(*) from conversiontracking", null);
                } catch (SQLiteException e) {
                    String strValueOf = String.valueOf(e.getMessage());
                    Log.w("GoogleConversionReporter", strValueOf.length() != 0 ? "Error getting record count".concat(strValueOf) : new String("Error getting record count"));
                    if (cursorRawQuery != null) {
                    }
                }
                if (cursorRawQuery.moveToFirst()) {
                    return cursorRawQuery.getInt(0);
                }
                if (cursorRawQuery != null) {
                    cursorRawQuery.close();
                }
                return 0;
            } finally {
                if (cursorRawQuery != null) {
                    cursorRawQuery.close();
                }
            }
        }
    }

    public void d() {
        synchronized (this.c) {
            SQLiteDatabase sQLiteDatabaseA = a();
            if (sQLiteDatabaseA == null) {
                return;
            }
            Cursor cursorQuery = null;
            try {
                try {
                    cursorQuery = sQLiteDatabaseA.query("conversiontracking", null, null, null, null, null, "record_time ASC", "1");
                    if (cursorQuery != null && cursorQuery.moveToFirst()) {
                        a(a(cursorQuery));
                    }
                } catch (SQLiteException e) {
                    String strValueOf = String.valueOf(e.getMessage());
                    Log.w("GoogleConversionReporter", strValueOf.length() != 0 ? "Error remove oldest record".concat(strValueOf) : new String("Error remove oldest record"));
                    if (cursorQuery != null) {
                    }
                }
            } finally {
                if (cursorQuery != null) {
                    cursorQuery.close();
                }
            }
        }
    }

    public d a(Cursor cursor) {
        if (cursor == null) {
            return null;
        }
        int i = cursor.getInt(7);
        String string = cursor.getString(1);
        if (i > 0) {
            string = Uri.parse(string).buildUpon().appendQueryParameter("retry", Integer.toString(i)).build().toString();
        }
        return new d(cursor.getLong(0), string, cursor.getString(2), cursor.getInt(3) > 0, cursor.getInt(4) > 0, cursor.getString(5), cursor.getLong(6), i);
    }

    public class a extends SQLiteOpenHelper {
        public a(Context context, String str) {
            super(context, str, (SQLiteDatabase.CursorFactory) null, 5);
        }

        @Override // android.database.sqlite.SQLiteOpenHelper
        public void onCreate(SQLiteDatabase sQLiteDatabase) {
            sQLiteDatabase.execSQL(f.f71a);
        }

        @Override // android.database.sqlite.SQLiteOpenHelper
        public void onUpgrade(SQLiteDatabase sQLiteDatabase, int i, int i2) {
            StringBuilder sb = new StringBuilder(64);
            sb.append("Database updated from version ");
            sb.append(i);
            sb.append(" to version ");
            sb.append(i2);
            Log.i("GoogleConversionReporter", sb.toString());
            sQLiteDatabase.execSQL("DROP TABLE IF EXISTS conversiontracking");
            onCreate(sQLiteDatabase);
        }
    }
}
