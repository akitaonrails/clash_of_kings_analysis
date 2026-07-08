package com.clash.of.pay;

import com.hcg.catappultpaysdk.CatappultPayApplication;
import org.cocos2dx.ext.Native;
import org.hcg.IF.IF;
import org.hcg.IF.Payment;
import org.hcg.stac.empire.pay.PayItemData;

/* JADX INFO: loaded from: classes.dex */
public class PayCatappultNative extends Payment {
    @Override // org.hcg.IF.Payment
    public void buyGold(String str, String str2, String str3) {
        PayItemData payItemData = new PayItemData();
        payItemData.setUserId(Native.nativeGetUID());
        payItemData.setItemId(str2);
        payItemData.setPriceWithGoldType(str);
        CatappultPayApplication.startPurchase(IF.getInstance(), str, payItemData.getOrderId());
    }
}
