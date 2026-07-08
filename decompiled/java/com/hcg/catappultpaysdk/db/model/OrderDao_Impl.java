package com.hcg.catappultpaysdk.db.model;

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

/* JADX INFO: loaded from: classes5.dex */
public final class OrderDao_Impl implements OrderDao {
    private final RoomDatabase __db;
    private final EntityDeletionOrUpdateAdapter<LocalOrder> __deletionAdapterOfLocalOrder;
    private final EntityInsertionAdapter<LocalOrder> __insertionAdapterOfLocalOrder;
    private final EntityDeletionOrUpdateAdapter<LocalOrder> __updateAdapterOfLocalOrder;

    public OrderDao_Impl(RoomDatabase __db) {
        this.__db = __db;
        this.__insertionAdapterOfLocalOrder = new EntityInsertionAdapter<LocalOrder>(__db) { // from class: com.hcg.catappultpaysdk.db.model.OrderDao_Impl.1
            @Override // androidx.room.SharedSQLiteStatement
            public String createQuery() {
                return "INSERT OR REPLACE INTO `orders` (`id`,`local_OrderId`,`order_state`,`purchase_orderId`,`purchase_state`,`purchase_token`,`itemType`,`developerPayload`,`sku`) VALUES (nullif(?, 0),?,?,?,?,?,?,?,?)";
            }

            @Override // androidx.room.EntityInsertionAdapter
            public void bind(SupportSQLiteStatement stmt, LocalOrder value) {
                stmt.bindLong(1, value.getId());
                if (value.getLocalOrderId() == null) {
                    stmt.bindNull(2);
                } else {
                    stmt.bindString(2, value.getLocalOrderId());
                }
                stmt.bindLong(3, value.getOrderState());
                if (value.getPurchaseOrderId() == null) {
                    stmt.bindNull(4);
                } else {
                    stmt.bindString(4, value.getPurchaseOrderId());
                }
                if (value.getPurchaseState() == null) {
                    stmt.bindNull(5);
                } else {
                    stmt.bindString(5, value.getPurchaseState());
                }
                if (value.getPurchaseToken() == null) {
                    stmt.bindNull(6);
                } else {
                    stmt.bindString(6, value.getPurchaseToken());
                }
                if (value.getItemType() == null) {
                    stmt.bindNull(7);
                } else {
                    stmt.bindString(7, value.getItemType());
                }
                if (value.getDeveloperPayload() == null) {
                    stmt.bindNull(8);
                } else {
                    stmt.bindString(8, value.getDeveloperPayload());
                }
                if (value.getSku() == null) {
                    stmt.bindNull(9);
                } else {
                    stmt.bindString(9, value.getSku());
                }
            }
        };
        this.__deletionAdapterOfLocalOrder = new EntityDeletionOrUpdateAdapter<LocalOrder>(__db) { // from class: com.hcg.catappultpaysdk.db.model.OrderDao_Impl.2
            @Override // androidx.room.EntityDeletionOrUpdateAdapter, androidx.room.SharedSQLiteStatement
            public String createQuery() {
                return "DELETE FROM `orders` WHERE `id` = ?";
            }

            @Override // androidx.room.EntityDeletionOrUpdateAdapter
            public void bind(SupportSQLiteStatement stmt, LocalOrder value) {
                stmt.bindLong(1, value.getId());
            }
        };
        this.__updateAdapterOfLocalOrder = new EntityDeletionOrUpdateAdapter<LocalOrder>(__db) { // from class: com.hcg.catappultpaysdk.db.model.OrderDao_Impl.3
            @Override // androidx.room.EntityDeletionOrUpdateAdapter, androidx.room.SharedSQLiteStatement
            public String createQuery() {
                return "UPDATE OR ABORT `orders` SET `id` = ?,`local_OrderId` = ?,`order_state` = ?,`purchase_orderId` = ?,`purchase_state` = ?,`purchase_token` = ?,`itemType` = ?,`developerPayload` = ?,`sku` = ? WHERE `id` = ?";
            }

            @Override // androidx.room.EntityDeletionOrUpdateAdapter
            public void bind(SupportSQLiteStatement stmt, LocalOrder value) {
                stmt.bindLong(1, value.getId());
                if (value.getLocalOrderId() == null) {
                    stmt.bindNull(2);
                } else {
                    stmt.bindString(2, value.getLocalOrderId());
                }
                stmt.bindLong(3, value.getOrderState());
                if (value.getPurchaseOrderId() == null) {
                    stmt.bindNull(4);
                } else {
                    stmt.bindString(4, value.getPurchaseOrderId());
                }
                if (value.getPurchaseState() == null) {
                    stmt.bindNull(5);
                } else {
                    stmt.bindString(5, value.getPurchaseState());
                }
                if (value.getPurchaseToken() == null) {
                    stmt.bindNull(6);
                } else {
                    stmt.bindString(6, value.getPurchaseToken());
                }
                if (value.getItemType() == null) {
                    stmt.bindNull(7);
                } else {
                    stmt.bindString(7, value.getItemType());
                }
                if (value.getDeveloperPayload() == null) {
                    stmt.bindNull(8);
                } else {
                    stmt.bindString(8, value.getDeveloperPayload());
                }
                if (value.getSku() == null) {
                    stmt.bindNull(9);
                } else {
                    stmt.bindString(9, value.getSku());
                }
                stmt.bindLong(10, value.getId());
            }
        };
    }

    @Override // com.hcg.catappultpaysdk.db.model.OrderDao
    public void insertOneOrder(final LocalOrder order) {
        this.__db.assertNotSuspendingTransaction();
        this.__db.beginTransaction();
        try {
            this.__insertionAdapterOfLocalOrder.insert(order);
            this.__db.setTransactionSuccessful();
        } finally {
            this.__db.endTransaction();
        }
    }

    @Override // com.hcg.catappultpaysdk.db.model.OrderDao
    public void insertOrders(final LocalOrder... orders) {
        this.__db.assertNotSuspendingTransaction();
        this.__db.beginTransaction();
        try {
            this.__insertionAdapterOfLocalOrder.insert(orders);
            this.__db.setTransactionSuccessful();
        } finally {
            this.__db.endTransaction();
        }
    }

    @Override // com.hcg.catappultpaysdk.db.model.OrderDao
    public int deleteOrders(final LocalOrder... orders) {
        this.__db.assertNotSuspendingTransaction();
        this.__db.beginTransaction();
        try {
            int iHandleMultiple = this.__deletionAdapterOfLocalOrder.handleMultiple(orders);
            this.__db.setTransactionSuccessful();
            return iHandleMultiple;
        } finally {
            this.__db.endTransaction();
        }
    }

    @Override // com.hcg.catappultpaysdk.db.model.OrderDao
    public int updateOrder(final LocalOrder... orders) {
        this.__db.assertNotSuspendingTransaction();
        this.__db.beginTransaction();
        try {
            int iHandleMultiple = this.__updateAdapterOfLocalOrder.handleMultiple(orders);
            this.__db.setTransactionSuccessful();
            return iHandleMultiple;
        } finally {
            this.__db.endTransaction();
        }
    }

    @Override // com.hcg.catappultpaysdk.db.model.OrderDao
    public List<LocalOrder> getUnFinishedOrders() {
        RoomSQLiteQuery roomSQLiteQueryAcquire = RoomSQLiteQuery.acquire("select * from orders where order_state > 0 and order_state < 3", 0);
        this.__db.assertNotSuspendingTransaction();
        Cursor cursorQuery = DBUtil.query(this.__db, roomSQLiteQueryAcquire, false, null);
        try {
            int columnIndexOrThrow = CursorUtil.getColumnIndexOrThrow(cursorQuery, "id");
            int columnIndexOrThrow2 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "local_OrderId");
            int columnIndexOrThrow3 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "order_state");
            int columnIndexOrThrow4 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "purchase_orderId");
            int columnIndexOrThrow5 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "purchase_state");
            int columnIndexOrThrow6 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "purchase_token");
            int columnIndexOrThrow7 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "itemType");
            int columnIndexOrThrow8 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "developerPayload");
            int columnIndexOrThrow9 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "sku");
            ArrayList arrayList = new ArrayList(cursorQuery.getCount());
            while (cursorQuery.moveToNext()) {
                LocalOrder localOrder = new LocalOrder(cursorQuery.getString(columnIndexOrThrow2), cursorQuery.getInt(columnIndexOrThrow3), cursorQuery.getString(columnIndexOrThrow4), cursorQuery.getString(columnIndexOrThrow5), cursorQuery.getString(columnIndexOrThrow6), cursorQuery.getString(columnIndexOrThrow7), cursorQuery.getString(columnIndexOrThrow8), cursorQuery.getString(columnIndexOrThrow9));
                localOrder.setId(cursorQuery.getInt(columnIndexOrThrow));
                arrayList.add(localOrder);
            }
            return arrayList;
        } finally {
            cursorQuery.close();
            roomSQLiteQueryAcquire.release();
        }
    }

    @Override // com.hcg.catappultpaysdk.db.model.OrderDao
    public LocalOrder getLocalOrder(final String localOrderId) {
        RoomSQLiteQuery roomSQLiteQueryAcquire = RoomSQLiteQuery.acquire("select * from orders where local_OrderId = ?", 1);
        if (localOrderId == null) {
            roomSQLiteQueryAcquire.bindNull(1);
        } else {
            roomSQLiteQueryAcquire.bindString(1, localOrderId);
        }
        this.__db.assertNotSuspendingTransaction();
        LocalOrder localOrder = null;
        Cursor cursorQuery = DBUtil.query(this.__db, roomSQLiteQueryAcquire, false, null);
        try {
            int columnIndexOrThrow = CursorUtil.getColumnIndexOrThrow(cursorQuery, "id");
            int columnIndexOrThrow2 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "local_OrderId");
            int columnIndexOrThrow3 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "order_state");
            int columnIndexOrThrow4 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "purchase_orderId");
            int columnIndexOrThrow5 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "purchase_state");
            int columnIndexOrThrow6 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "purchase_token");
            int columnIndexOrThrow7 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "itemType");
            int columnIndexOrThrow8 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "developerPayload");
            int columnIndexOrThrow9 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "sku");
            if (cursorQuery.moveToFirst()) {
                localOrder = new LocalOrder(cursorQuery.getString(columnIndexOrThrow2), cursorQuery.getInt(columnIndexOrThrow3), cursorQuery.getString(columnIndexOrThrow4), cursorQuery.getString(columnIndexOrThrow5), cursorQuery.getString(columnIndexOrThrow6), cursorQuery.getString(columnIndexOrThrow7), cursorQuery.getString(columnIndexOrThrow8), cursorQuery.getString(columnIndexOrThrow9));
                localOrder.setId(cursorQuery.getInt(columnIndexOrThrow));
            }
            return localOrder;
        } finally {
            cursorQuery.close();
            roomSQLiteQueryAcquire.release();
        }
    }

    @Override // com.hcg.catappultpaysdk.db.model.OrderDao
    public LocalOrder getLocalOrderByToken(final String purchaseToken) {
        RoomSQLiteQuery roomSQLiteQueryAcquire = RoomSQLiteQuery.acquire("select * from orders where purchase_token = ?", 1);
        if (purchaseToken == null) {
            roomSQLiteQueryAcquire.bindNull(1);
        } else {
            roomSQLiteQueryAcquire.bindString(1, purchaseToken);
        }
        this.__db.assertNotSuspendingTransaction();
        LocalOrder localOrder = null;
        Cursor cursorQuery = DBUtil.query(this.__db, roomSQLiteQueryAcquire, false, null);
        try {
            int columnIndexOrThrow = CursorUtil.getColumnIndexOrThrow(cursorQuery, "id");
            int columnIndexOrThrow2 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "local_OrderId");
            int columnIndexOrThrow3 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "order_state");
            int columnIndexOrThrow4 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "purchase_orderId");
            int columnIndexOrThrow5 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "purchase_state");
            int columnIndexOrThrow6 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "purchase_token");
            int columnIndexOrThrow7 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "itemType");
            int columnIndexOrThrow8 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "developerPayload");
            int columnIndexOrThrow9 = CursorUtil.getColumnIndexOrThrow(cursorQuery, "sku");
            if (cursorQuery.moveToFirst()) {
                localOrder = new LocalOrder(cursorQuery.getString(columnIndexOrThrow2), cursorQuery.getInt(columnIndexOrThrow3), cursorQuery.getString(columnIndexOrThrow4), cursorQuery.getString(columnIndexOrThrow5), cursorQuery.getString(columnIndexOrThrow6), cursorQuery.getString(columnIndexOrThrow7), cursorQuery.getString(columnIndexOrThrow8), cursorQuery.getString(columnIndexOrThrow9));
                localOrder.setId(cursorQuery.getInt(columnIndexOrThrow));
            }
            return localOrder;
        } finally {
            cursorQuery.close();
            roomSQLiteQueryAcquire.release();
        }
    }
}
