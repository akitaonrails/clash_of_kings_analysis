package com.hcg.catappultpaysdk.db.model;

import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
public interface OrderDao {
    int deleteOrders(LocalOrder... orders);

    LocalOrder getLocalOrder(String localOrderId);

    LocalOrder getLocalOrderByToken(String purchaseToken);

    List<LocalOrder> getUnFinishedOrders();

    void insertOneOrder(LocalOrder order);

    void insertOrders(LocalOrder... orders);

    int updateOrder(LocalOrder... orders);
}
