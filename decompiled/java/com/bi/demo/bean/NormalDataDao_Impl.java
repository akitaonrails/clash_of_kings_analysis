package com.bi.demo.bean;

import android.database.Cursor;
import androidx.room.EntityDeletionOrUpdateAdapter;
import androidx.room.EntityInsertionAdapter;
import androidx.room.RoomDatabase;
import androidx.room.RoomSQLiteQuery;
import androidx.room.util.CursorUtil;
import androidx.room.util.DBUtil;
import androidx.sqlite.db.SupportSQLiteStatement;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class NormalDataDao_Impl implements NormalDataDao {
    private final RoomDatabase __db;
    private final EntityDeletionOrUpdateAdapter<NormalDataEntity> __deletionAdapterOfNormalDataEntity;
    private final EntityInsertionAdapter<NormalDataEntity> __insertionAdapterOfNormalDataEntity;
    private final EntityDeletionOrUpdateAdapter<NormalDataEntity> __updateAdapterOfNormalDataEntity;

    public NormalDataDao_Impl(RoomDatabase __db) {
        this.__db = __db;
        this.__insertionAdapterOfNormalDataEntity = new EntityInsertionAdapter<NormalDataEntity>(__db) { // from class: com.bi.demo.bean.NormalDataDao_Impl.1
            @Override // androidx.room.SharedSQLiteStatement
            public String createQuery() {
                return "INSERT OR IGNORE INTO `normal_data_table` (`recordTime`,`data`,`action`) VALUES (?,?,?)";
            }

            @Override // androidx.room.EntityInsertionAdapter
            public void bind(SupportSQLiteStatement stmt, NormalDataEntity value) {
                if (value.getRecordTime() == null) {
                    stmt.bindNull(1);
                } else {
                    stmt.bindString(1, value.getRecordTime());
                }
                if (value.getData() == null) {
                    stmt.bindNull(2);
                } else {
                    stmt.bindString(2, value.getData());
                }
                if (value.getAction() == null) {
                    stmt.bindNull(3);
                } else {
                    stmt.bindString(3, value.getAction());
                }
            }
        };
        this.__deletionAdapterOfNormalDataEntity = new EntityDeletionOrUpdateAdapter<NormalDataEntity>(__db) { // from class: com.bi.demo.bean.NormalDataDao_Impl.2
            @Override // androidx.room.EntityDeletionOrUpdateAdapter, androidx.room.SharedSQLiteStatement
            public String createQuery() {
                return "DELETE FROM `normal_data_table` WHERE `recordTime` = ?";
            }

            @Override // androidx.room.EntityDeletionOrUpdateAdapter
            public void bind(SupportSQLiteStatement stmt, NormalDataEntity value) {
                if (value.getRecordTime() == null) {
                    stmt.bindNull(1);
                } else {
                    stmt.bindString(1, value.getRecordTime());
                }
            }
        };
        this.__updateAdapterOfNormalDataEntity = new EntityDeletionOrUpdateAdapter<NormalDataEntity>(__db) { // from class: com.bi.demo.bean.NormalDataDao_Impl.3
            @Override // androidx.room.EntityDeletionOrUpdateAdapter, androidx.room.SharedSQLiteStatement
            public String createQuery() {
                return "UPDATE OR ABORT `normal_data_table` SET `recordTime` = ?,`data` = ?,`action` = ? WHERE `recordTime` = ?";
            }

            @Override // androidx.room.EntityDeletionOrUpdateAdapter
            public void bind(SupportSQLiteStatement stmt, NormalDataEntity value) {
                if (value.getRecordTime() == null) {
                    stmt.bindNull(1);
                } else {
                    stmt.bindString(1, value.getRecordTime());
                }
                if (value.getData() == null) {
                    stmt.bindNull(2);
                } else {
                    stmt.bindString(2, value.getData());
                }
                if (value.getAction() == null) {
                    stmt.bindNull(3);
                } else {
                    stmt.bindString(3, value.getAction());
                }
                if (value.getRecordTime() == null) {
                    stmt.bindNull(4);
                } else {
                    stmt.bindString(4, value.getRecordTime());
                }
            }
        };
    }

    @Override // com.bi.demo.bean.NormalDataDao
    public List<Long> putNormalDataEntity(final NormalDataEntity... entitys) {
        this.__db.assertNotSuspendingTransaction();
        this.__db.beginTransaction();
        try {
            List<Long> listInsertAndReturnIdsList = this.__insertionAdapterOfNormalDataEntity.insertAndReturnIdsList(entitys);
            this.__db.setTransactionSuccessful();
            return listInsertAndReturnIdsList;
        } finally {
            this.__db.endTransaction();
        }
    }

    @Override // com.bi.demo.bean.NormalDataDao
    public void delNormalDataEntity(final NormalDataEntity entity) {
        this.__db.assertNotSuspendingTransaction();
        this.__db.beginTransaction();
        try {
            this.__deletionAdapterOfNormalDataEntity.handle(entity);
            this.__db.setTransactionSuccessful();
        } finally {
            this.__db.endTransaction();
        }
    }

    @Override // com.bi.demo.bean.NormalDataDao
    public int updateNormalDataEntity(final NormalDataEntity entity) {
        this.__db.assertNotSuspendingTransaction();
        this.__db.beginTransaction();
        try {
            int iHandle = this.__updateAdapterOfNormalDataEntity.handle(entity);
            this.__db.setTransactionSuccessful();
            return iHandle;
        } finally {
            this.__db.endTransaction();
        }
    }

    @Override // com.bi.demo.bean.NormalDataDao
    public NormalDataEntity getNormalDataEntity(final String recordTime) {
        RoomSQLiteQuery roomSQLiteQueryAcquire = RoomSQLiteQuery.acquire("SELECT `normal_data_table`.`recordTime` AS `recordTime`, `normal_data_table`.`data` AS `data`, `normal_data_table`.`action` AS `action` FROM normal_data_table where recordTime=?", 1);
        if (recordTime == null) {
            roomSQLiteQueryAcquire.bindNull(1);
        } else {
            roomSQLiteQueryAcquire.bindString(1, recordTime);
        }
        this.__db.assertNotSuspendingTransaction();
        NormalDataEntity normalDataEntity = null;
        Cursor cursorQuery = DBUtil.query(this.__db, roomSQLiteQueryAcquire, false, null);
        try {
            int columnIndexOrThrow = CursorUtil.getColumnIndexOrThrow(cursorQuery, "recordTime");
            int columnIndexOrThrow2 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "data");
            int columnIndexOrThrow3 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "action");
            if (cursorQuery.moveToFirst()) {
                normalDataEntity = new NormalDataEntity();
                normalDataEntity.setRecordTime(cursorQuery.getString(columnIndexOrThrow));
                normalDataEntity.setData(cursorQuery.getString(columnIndexOrThrow2));
                normalDataEntity.setAction(cursorQuery.getString(columnIndexOrThrow3));
            }
            return normalDataEntity;
        } finally {
            cursorQuery.close();
            roomSQLiteQueryAcquire.release();
        }
    }

    @Override // com.bi.demo.bean.NormalDataDao
    public List<NormalDataEntity> getAllNormalDataEntity() {
        RoomSQLiteQuery roomSQLiteQueryAcquire = RoomSQLiteQuery.acquire("SELECT `normal_data_table`.`recordTime` AS `recordTime`, `normal_data_table`.`data` AS `data`, `normal_data_table`.`action` AS `action` FROM normal_data_table", 0);
        this.__db.assertNotSuspendingTransaction();
        Cursor cursorQuery = DBUtil.query(this.__db, roomSQLiteQueryAcquire, false, null);
        try {
            int columnIndexOrThrow = CursorUtil.getColumnIndexOrThrow(cursorQuery, "recordTime");
            int columnIndexOrThrow2 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "data");
            int columnIndexOrThrow3 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "action");
            ArrayList arrayList = new ArrayList(cursorQuery.getCount());
            while (cursorQuery.moveToNext()) {
                NormalDataEntity normalDataEntity = new NormalDataEntity();
                normalDataEntity.setRecordTime(cursorQuery.getString(columnIndexOrThrow));
                normalDataEntity.setData(cursorQuery.getString(columnIndexOrThrow2));
                normalDataEntity.setAction(cursorQuery.getString(columnIndexOrThrow3));
                arrayList.add(normalDataEntity);
            }
            return arrayList;
        } finally {
            cursorQuery.close();
            roomSQLiteQueryAcquire.release();
        }
    }

    @Override // com.bi.demo.bean.NormalDataDao
    public List<NormalDataEntity> getNormalDataEntitys(final int count) {
        RoomSQLiteQuery roomSQLiteQueryAcquire = RoomSQLiteQuery.acquire("SELECT `normal_data_table`.`recordTime` AS `recordTime`, `normal_data_table`.`data` AS `data`, `normal_data_table`.`action` AS `action` FROM normal_data_table LIMIT ?", 1);
        roomSQLiteQueryAcquire.bindLong(1, count);
        this.__db.assertNotSuspendingTransaction();
        Cursor cursorQuery = DBUtil.query(this.__db, roomSQLiteQueryAcquire, false, null);
        try {
            int columnIndexOrThrow = CursorUtil.getColumnIndexOrThrow(cursorQuery, "recordTime");
            int columnIndexOrThrow2 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "data");
            int columnIndexOrThrow3 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "action");
            ArrayList arrayList = new ArrayList(cursorQuery.getCount());
            while (cursorQuery.moveToNext()) {
                NormalDataEntity normalDataEntity = new NormalDataEntity();
                normalDataEntity.setRecordTime(cursorQuery.getString(columnIndexOrThrow));
                normalDataEntity.setData(cursorQuery.getString(columnIndexOrThrow2));
                normalDataEntity.setAction(cursorQuery.getString(columnIndexOrThrow3));
                arrayList.add(normalDataEntity);
            }
            return arrayList;
        } finally {
            cursorQuery.close();
            roomSQLiteQueryAcquire.release();
        }
    }
}
