package com.bi.demo.db;

import android.content.Context;
import androidx.room.Room;
import androidx.room.RoomDatabase;
import androidx.room.migration.Migration;
import androidx.sqlite.db.SupportSQLiteDatabase;
import com.bi.demo.bean.CacheDataDao;

/* JADX INFO: loaded from: classes.dex */
public abstract class CacheDatabase extends RoomDatabase {
    private static final String DB_NAME = "CacheDataDatabase.db";
    private static final Migration MIGRATION_1_2 = new Migration(1, 2) { // from class: com.bi.demo.db.CacheDatabase.1
        @Override // androidx.room.migration.Migration
        public void migrate(SupportSQLiteDatabase database) {
        }
    };
    private static final int NUMBER_OF_THREADs = 4;
    private static volatile CacheDatabase instance;

    public abstract CacheDataDao getCacheDataDao();

    public static CacheDatabase getDatabase(final Context context) {
        if (instance == null) {
            synchronized (CacheDatabase.class) {
                if (instance == null) {
                    instance = (CacheDatabase) Room.databaseBuilder(context, CacheDatabase.class, DB_NAME).addMigrations(MIGRATION_1_2).build();
                }
            }
        }
        return instance;
    }
}
