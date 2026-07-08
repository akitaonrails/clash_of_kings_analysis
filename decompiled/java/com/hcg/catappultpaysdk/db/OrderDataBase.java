package com.hcg.catappultpaysdk.db;

import androidx.room.RoomDatabase;
import com.hcg.catappultpaysdk.db.model.OrderDao;

/* JADX INFO: loaded from: classes5.dex */
public abstract class OrderDataBase extends RoomDatabase {
    public abstract OrderDao orderDao();
}
