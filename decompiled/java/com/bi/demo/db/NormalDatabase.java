package com.bi.demo.db;

import android.content.Context;
import androidx.room.Room;
import androidx.room.RoomDatabase;
import androidx.room.migration.Migration;
import androidx.sqlite.db.SupportSQLiteDatabase;
import com.bi.demo.bean.NormalDataDao;

/* JADX INFO: loaded from: classes.dex */
public abstract class NormalDatabase extends RoomDatabase {
    private static final String DB_NAME = "NormalDatabase.db";
    private static final Migration MIGRATION_1_2 = new Migration(1, 2) { // from class: com.bi.demo.db.NormalDatabase.1
        @Override // androidx.room.migration.Migration
        public void migrate(SupportSQLiteDatabase database) {
        }
    };
    private static volatile NormalDatabase instance;

    public abstract NormalDataDao getNormalDataDao();

    public static NormalDatabase getDatabase(final Context context) {
        if (instance == null) {
            synchronized (CacheDatabase.class) {
                if (instance == null) {
                    instance = (NormalDatabase) Room.databaseBuilder(context, NormalDatabase.class, DB_NAME).addMigrations(MIGRATION_1_2).build();
                }
            }
        }
        return instance;
    }
}
