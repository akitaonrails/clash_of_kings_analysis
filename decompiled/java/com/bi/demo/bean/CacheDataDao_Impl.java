package com.bi.demo.bean;

import android.database.Cursor;
import androidx.room.EntityDeletionOrUpdateAdapter;
import androidx.room.EntityInsertionAdapter;
import androidx.room.RoomDatabase;
import androidx.room.RoomSQLiteQuery;
import androidx.room.util.CursorUtil;
import androidx.room.util.DBUtil;
import androidx.sqlite.db.SupportSQLiteStatement;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class CacheDataDao_Impl implements CacheDataDao {
    private final RoomDatabase __db;
    private final EntityDeletionOrUpdateAdapter<CacheDataEntity> __deletionAdapterOfCacheDataEntity;
    private final EntityInsertionAdapter<CacheDataEntity> __insertionAdapterOfCacheDataEntity;
    private final EntityDeletionOrUpdateAdapter<CacheDataEntity> __updateAdapterOfCacheDataEntity;

    public CacheDataDao_Impl(RoomDatabase __db) {
        this.__db = __db;
        this.__insertionAdapterOfCacheDataEntity = new EntityInsertionAdapter<CacheDataEntity>(__db) { // from class: com.bi.demo.bean.CacheDataDao_Impl.1
            @Override // androidx.room.SharedSQLiteStatement
            public String createQuery() {
                return "INSERT OR IGNORE INTO `cache_data_table` (`cacheId`,`data`) VALUES (?,?)";
            }

            @Override // androidx.room.EntityInsertionAdapter
            public void bind(SupportSQLiteStatement stmt, CacheDataEntity value) {
                if (value.getCacheId() == null) {
                    stmt.bindNull(1);
                } else {
                    stmt.bindString(1, value.getCacheId());
                }
                if (value.getData() == null) {
                    stmt.bindNull(2);
                } else {
                    stmt.bindString(2, value.getData());
                }
            }
        };
        this.__deletionAdapterOfCacheDataEntity = new EntityDeletionOrUpdateAdapter<CacheDataEntity>(__db) { // from class: com.bi.demo.bean.CacheDataDao_Impl.2
            @Override // androidx.room.EntityDeletionOrUpdateAdapter, androidx.room.SharedSQLiteStatement
            public String createQuery() {
                return "DELETE FROM `cache_data_table` WHERE `cacheId` = ?";
            }

            @Override // androidx.room.EntityDeletionOrUpdateAdapter
            public void bind(SupportSQLiteStatement stmt, CacheDataEntity value) {
                if (value.getCacheId() == null) {
                    stmt.bindNull(1);
                } else {
                    stmt.bindString(1, value.getCacheId());
                }
            }
        };
        this.__updateAdapterOfCacheDataEntity = new EntityDeletionOrUpdateAdapter<CacheDataEntity>(__db) { // from class: com.bi.demo.bean.CacheDataDao_Impl.3
            @Override // androidx.room.EntityDeletionOrUpdateAdapter, androidx.room.SharedSQLiteStatement
            public String createQuery() {
                return "UPDATE OR ABORT `cache_data_table` SET `cacheId` = ?,`data` = ? WHERE `cacheId` = ?";
            }

            @Override // androidx.room.EntityDeletionOrUpdateAdapter
            public void bind(SupportSQLiteStatement stmt, CacheDataEntity value) {
                if (value.getCacheId() == null) {
                    stmt.bindNull(1);
                } else {
                    stmt.bindString(1, value.getCacheId());
                }
                if (value.getData() == null) {
                    stmt.bindNull(2);
                } else {
                    stmt.bindString(2, value.getData());
                }
                if (value.getCacheId() == null) {
                    stmt.bindNull(3);
                } else {
                    stmt.bindString(3, value.getCacheId());
                }
            }
        };
    }

    @Override // com.bi.demo.bean.CacheDataDao
    public List<Long> putCacheDataEnity(final CacheDataEntity... entity) {
        this.__db.assertNotSuspendingTransaction();
        this.__db.beginTransaction();
        try {
            List<Long> listInsertAndReturnIdsList = this.__insertionAdapterOfCacheDataEntity.insertAndReturnIdsList(entity);
            this.__db.setTransactionSuccessful();
            return listInsertAndReturnIdsList;
        } finally {
            this.__db.endTransaction();
        }
    }

    @Override // com.bi.demo.bean.CacheDataDao
    public void delCacheDataEnity(final CacheDataEntity entity) {
        this.__db.assertNotSuspendingTransaction();
        this.__db.beginTransaction();
        try {
            this.__deletionAdapterOfCacheDataEntity.handle(entity);
            this.__db.setTransactionSuccessful();
        } finally {
            this.__db.endTransaction();
        }
    }

    @Override // com.bi.demo.bean.CacheDataDao
    public int updateCacheDataEnity(final CacheDataEntity entity) {
        this.__db.assertNotSuspendingTransaction();
        this.__db.beginTransaction();
        try {
            int iHandle = this.__updateAdapterOfCacheDataEntity.handle(entity);
            this.__db.setTransactionSuccessful();
            return iHandle;
        } finally {
            this.__db.endTransaction();
        }
    }

    @Override // com.bi.demo.bean.CacheDataDao
    public CacheDataEntity getCacheDataEnity(final String cacheId) {
        RoomSQLiteQuery roomSQLiteQueryAcquire = RoomSQLiteQuery.acquire("SELECT `cache_data_table`.`cacheId` AS `cacheId`, `cache_data_table`.`data` AS `data` FROM cache_data_table where cacheId=?", 1);
        if (cacheId == null) {
            roomSQLiteQueryAcquire.bindNull(1);
        } else {
            roomSQLiteQueryAcquire.bindString(1, cacheId);
        }
        this.__db.assertNotSuspendingTransaction();
        CacheDataEntity cacheDataEntity = null;
        Cursor cursorQuery = DBUtil.query(this.__db, roomSQLiteQueryAcquire, false, null);
        try {
            int columnIndexOrThrow = CursorUtil.getColumnIndexOrThrow(cursorQuery, "cacheId");
            int columnIndexOrThrow2 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "data");
            if (cursorQuery.moveToFirst()) {
                cacheDataEntity = new CacheDataEntity();
                cacheDataEntity.setCacheId(cursorQuery.getString(columnIndexOrThrow));
                cacheDataEntity.setData(cursorQuery.getString(columnIndexOrThrow2));
            }
            return cacheDataEntity;
        } finally {
            cursorQuery.close();
            roomSQLiteQueryAcquire.release();
        }
    }
}
