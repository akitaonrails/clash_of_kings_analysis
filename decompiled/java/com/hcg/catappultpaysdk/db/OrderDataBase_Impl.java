package com.hcg.catappultpaysdk.db;

import androidx.room.DatabaseConfiguration;
import androidx.room.InvalidationTracker;
import androidx.room.RoomDatabase;
import androidx.room.RoomMasterTable;
import androidx.room.RoomOpenHelper;
import androidx.room.util.DBUtil;
import androidx.room.util.TableInfo;
import androidx.sqlite.db.SupportSQLiteDatabase;
import androidx.sqlite.db.SupportSQLiteOpenHelper;
import com.hcg.catappultpaysdk.db.model.OrderDao;
import com.hcg.catappultpaysdk.db.model.OrderDao_Impl;
import java.util.HashMap;
import java.util.HashSet;

/* JADX INFO: loaded from: classes5.dex */
public final class OrderDataBase_Impl extends OrderDataBase {
    private volatile OrderDao _orderDao;

    @Override // androidx.room.RoomDatabase
    protected SupportSQLiteOpenHelper createOpenHelper(DatabaseConfiguration configuration) {
        return configuration.sqliteOpenHelperFactory.create(SupportSQLiteOpenHelper.Configuration.builder(configuration.context).name(configuration.name).callback(new RoomOpenHelper(configuration, new RoomOpenHelper.Delegate(1) { // from class: com.hcg.catappultpaysdk.db.OrderDataBase_Impl.1
            @Override // androidx.room.RoomOpenHelper.Delegate
            public void onPostMigrate(SupportSQLiteDatabase _db) {
            }

            @Override // androidx.room.RoomOpenHelper.Delegate
            public void createAllTables(SupportSQLiteDatabase _db) {
                _db.execSQL("CREATE TABLE IF NOT EXISTS `orders` (`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, `local_OrderId` TEXT, `order_state` INTEGER NOT NULL, `purchase_orderId` TEXT, `purchase_state` TEXT, `purchase_token` TEXT, `itemType` TEXT, `developerPayload` TEXT, `sku` TEXT)");
                _db.execSQL(RoomMasterTable.CREATE_QUERY);
                _db.execSQL("INSERT OR REPLACE INTO room_master_table (id,identity_hash) VALUES(42, '2d1d8b42d069d38547e4cbefb0162860')");
            }

            @Override // androidx.room.RoomOpenHelper.Delegate
            public void dropAllTables(SupportSQLiteDatabase _db) {
                _db.execSQL("DROP TABLE IF EXISTS `orders`");
                if (OrderDataBase_Impl.this.mCallbacks != null) {
                    int size = OrderDataBase_Impl.this.mCallbacks.size();
                    for (int i = 0; i < size; i++) {
                        ((RoomDatabase.Callback) OrderDataBase_Impl.this.mCallbacks.get(i)).onDestructiveMigration(_db);
                    }
                }
            }

            @Override // androidx.room.RoomOpenHelper.Delegate
            protected void onCreate(SupportSQLiteDatabase _db) {
                if (OrderDataBase_Impl.this.mCallbacks != null) {
                    int size = OrderDataBase_Impl.this.mCallbacks.size();
                    for (int i = 0; i < size; i++) {
                        ((RoomDatabase.Callback) OrderDataBase_Impl.this.mCallbacks.get(i)).onCreate(_db);
                    }
                }
            }

            @Override // androidx.room.RoomOpenHelper.Delegate
            public void onOpen(SupportSQLiteDatabase _db) {
                OrderDataBase_Impl.this.mDatabase = _db;
                OrderDataBase_Impl.this.internalInitInvalidationTracker(_db);
                if (OrderDataBase_Impl.this.mCallbacks != null) {
                    int size = OrderDataBase_Impl.this.mCallbacks.size();
                    for (int i = 0; i < size; i++) {
                        ((RoomDatabase.Callback) OrderDataBase_Impl.this.mCallbacks.get(i)).onOpen(_db);
                    }
                }
            }

            @Override // androidx.room.RoomOpenHelper.Delegate
            public void onPreMigrate(SupportSQLiteDatabase _db) {
                DBUtil.dropFtsSyncTriggers(_db);
            }

            @Override // androidx.room.RoomOpenHelper.Delegate
            protected RoomOpenHelper.ValidationResult onValidateSchema(SupportSQLiteDatabase _db) {
                HashMap map = new HashMap(9);
                map.put("id", new TableInfo.Column("id", "INTEGER", true, 1, null, 1));
                map.put("local_OrderId", new TableInfo.Column("local_OrderId", "TEXT", false, 0, null, 1));
                map.put("order_state", new TableInfo.Column("order_state", "INTEGER", true, 0, null, 1));
                map.put("purchase_orderId", new TableInfo.Column("purchase_orderId", "TEXT", false, 0, null, 1));
                map.put("purchase_state", new TableInfo.Column("purchase_state", "TEXT", false, 0, null, 1));
                map.put("purchase_token", new TableInfo.Column("purchase_token", "TEXT", false, 0, null, 1));
                map.put("itemType", new TableInfo.Column("itemType", "TEXT", false, 0, null, 1));
                map.put("developerPayload", new TableInfo.Column("developerPayload", "TEXT", false, 0, null, 1));
                map.put("sku", new TableInfo.Column("sku", "TEXT", false, 0, null, 1));
                TableInfo tableInfo = new TableInfo("orders", map, new HashSet(0), new HashSet(0));
                TableInfo tableInfo2 = TableInfo.read(_db, "orders");
                if (!tableInfo.equals(tableInfo2)) {
                    return new RoomOpenHelper.ValidationResult(false, "orders(com.hcg.catappultpaysdk.db.model.LocalOrder).\n Expected:\n" + tableInfo + "\n Found:\n" + tableInfo2);
                }
                return new RoomOpenHelper.ValidationResult(true, null);
            }
        }, "2d1d8b42d069d38547e4cbefb0162860", "bffdbf8883fcf284d90908d9101ee8cc")).build());
    }

    @Override // androidx.room.RoomDatabase
    protected InvalidationTracker createInvalidationTracker() {
        return new InvalidationTracker(this, new HashMap(0), new HashMap(0), "orders");
    }

    @Override // androidx.room.RoomDatabase
    public void clearAllTables() {
        super.assertNotMainThread();
        SupportSQLiteDatabase writableDatabase = super.getOpenHelper().getWritableDatabase();
        try {
            super.beginTransaction();
            writableDatabase.execSQL("DELETE FROM `orders`");
            super.setTransactionSuccessful();
        } finally {
            super.endTransaction();
            writableDatabase.query("PRAGMA wal_checkpoint(FULL)").close();
            if (!writableDatabase.inTransaction()) {
                writableDatabase.execSQL("VACUUM");
            }
        }
    }

    @Override // com.hcg.catappultpaysdk.db.OrderDataBase
    public OrderDao orderDao() {
        OrderDao orderDao;
        if (this._orderDao != null) {
            return this._orderDao;
        }
        synchronized (this) {
            if (this._orderDao == null) {
                this._orderDao = new OrderDao_Impl(this);
            }
            orderDao = this._orderDao;
        }
        return orderDao;
    }
}
