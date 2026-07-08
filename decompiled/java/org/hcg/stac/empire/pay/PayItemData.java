package org.hcg.stac.empire.pay;

import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.Serializable;
import org.cocos2dx.ext.Native;
import org.hcg.stac.empire.publish.IPublishChannel;
import org.hcg.util.GameContext;

/* JADX INFO: loaded from: classes7.dex */
public class PayItemData implements Serializable {
    private static final long serialVersionUID = -598181875871093995L;
    private int coin;
    private String itemId;
    private float price;
    private String userId;
    private String toUserID = "";
    private String tran_id = "";
    private String signCode = "";
    private String productId = "";
    private int amount = 0;

    public enum Currency {
        USD,
        CNY,
        THB,
        JPY
    }

    public String getProductId() {
        return this.productId;
    }

    public void setProductId(String str) {
        this.productId = str;
    }

    public int getAmount() {
        return this.amount;
    }

    public void setAmount(int i) {
        this.amount = i;
    }

    public String getUserId() {
        return this.userId;
    }

    public void setUserId(String str) {
        this.userId = str;
    }

    public String getToUserID() {
        return this.toUserID;
    }

    public void setToUserID(String str) {
        this.toUserID = str;
    }

    public float getPrice() {
        return this.price;
    }

    public void setPrice(float f) {
        this.price = f;
    }

    public int getCoin() {
        return this.coin;
    }

    public void setCoin(int i) {
        this.coin = i;
    }

    public String getItemId() {
        return this.itemId;
    }

    public void setItemId(String str) {
        this.itemId = str;
    }

    public void setTranId(String str) {
        this.tran_id = str;
    }

    public String getTranId() {
        return this.tran_id;
    }

    public String getProductName() {
        return "9006".equals(getItemId()) ? "月卡" : String.format("%d金币礼包", Integer.valueOf(getCoin()));
    }

    public String getProductNameEn() {
        return "9006".equals(getItemId()) ? "MonthlyCard" : String.format("%dGoldPackage", Integer.valueOf(getCoin()));
    }

    public boolean isNewPayment() {
        return !"".equals(getTranId());
    }

    public String getOrderId() {
        if (isNewPayment()) {
            return getTranId();
        }
        return getUserId() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + Native.nativeGetServerId() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + getItemId() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + System.currentTimeMillis();
    }

    public void setPriceWithGoldType(String str) {
        int i = -1;
        for (int i2 = 0; i2 < PaymentPrice.PRODUCT_COMMON.length; i2++) {
            if (PaymentPrice.PRODUCT_COMMON[i2].equals(str)) {
                i = i2;
            }
        }
        if (-1 != i) {
            this.price = PaymentPrice.PRICE_USD[i];
        } else {
            this.price = 666666.0f;
        }
    }

    static class PaymentPrice {
        public static final float[] PRICE_USD = {4.99f, 9.99f, 19.99f, 49.99f, 99.99f, 24.99f, 999.99f, 0.99f};
        public static final float[] PRICE_CNY = {30.0f, 68.0f, 128.0f, 328.0f, 648.0f, 163.0f, 6498.0f, 6.0f};
        public static final float[] PRICE_THB = {160.0f, 330.0f, 650.0f, 1650.0f, 3250.0f, 830.0f, 32500.0f, 35.0f};
        public static final float[] PRICE_JPY = {600.0f, 1200.0f, 2400.0f, 6000.0f, 11800.0f, 3000.0f, 118000.0f, 120.0f};
        public static final String[] PRODUCT_COMMON = {"gold_1", "gold_2", "gold_3", "gold_4", "gold_5", "gold_6", "gold_7", "gold_8", "gold_11"};
        public static final String[] PRODUCT_NSTORE = {"gold_1", "gold_2", "gold_3", "gold_4", "gold_5", "gold_6", "gold_7", "gold_8"};
        public static final String[] PRODUCT_337 = {"gold_1", "gold_2", "gold_3", "gold_4", "gold_5", "gold_6", "gold_7", "gold_8"};

        PaymentPrice() {
        }
    }

    private int getProductIndex(float f) {
        int i = -1;
        for (int i2 = 0; i2 < PaymentPrice.PRICE_USD.length; i2++) {
            if (PaymentPrice.PRICE_USD[i2] == f) {
                i = i2;
            }
        }
        return i;
    }

    public float getPaidAmount(Currency currency) {
        float[] fArr = PaymentPrice.PRICE_USD;
        if (currency.equals(Currency.CNY)) {
            fArr = PaymentPrice.PRICE_CNY;
        }
        if (currency.equals(Currency.THB)) {
            fArr = PaymentPrice.PRICE_THB;
        }
        if (currency.equals(Currency.JPY)) {
            fArr = PaymentPrice.PRICE_JPY;
        }
        int productIndex = getProductIndex(this.price);
        if (productIndex != -1) {
            return fArr[productIndex];
        }
        return 0.0f;
    }

    public int getPaidAmountInCents(Currency currency) {
        return (int) Math.ceil(getPaidAmount(currency) * 100.0f);
    }

    public static float getPaidAmount(Currency currency, float f) {
        PayItemData payItemData = new PayItemData();
        payItemData.setPrice(f);
        return payItemData.getPaidAmount(currency);
    }

    public static int getPaidAmountInCents(Currency currency, float f) {
        PayItemData payItemData = new PayItemData();
        payItemData.setPrice(f);
        return payItemData.getPaidAmountInCents(currency);
    }

    public String getPaidProduct() {
        String[] strArr = PaymentPrice.PRODUCT_COMMON;
        if (GameContext.getGamePublisher().getPublishChannel().equals(IPublishChannel.PUBLISH_NSTORE)) {
            strArr = PaymentPrice.PRODUCT_NSTORE;
        }
        if (GameContext.getGamePublisher().getPublishChannel().equals(IPublishChannel.PUBLISH_337)) {
            strArr = PaymentPrice.PRODUCT_337;
        }
        int productIndex = getProductIndex(this.price);
        if (productIndex != -1 && productIndex < strArr.length) {
            return strArr[productIndex];
        }
        return "";
    }

    public String getSignCode() {
        return this.signCode;
    }

    public void setSignCode(String str) {
        this.signCode = str;
    }
}
