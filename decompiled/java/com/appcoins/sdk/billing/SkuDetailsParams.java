package com.appcoins.sdk.billing;

import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class SkuDetailsParams {
    private String itemType;
    private List<String> moreItemSkus;
    private List<String> moreSubsSkus;

    public List<String> getMoreSubsSkus() {
        return this.moreSubsSkus;
    }

    public void setMoreSubsSkus(List<String> moreSubsSkus) {
        this.moreSubsSkus = moreSubsSkus;
    }

    public String getItemType() {
        return this.itemType;
    }

    public void setItemType(String itemType) {
        this.itemType = itemType;
    }

    public List<String> getMoreItemSkus() {
        return this.moreItemSkus;
    }

    public void setMoreItemSkus(List<String> moreItemSkus) {
        this.moreItemSkus = moreItemSkus;
    }
}
