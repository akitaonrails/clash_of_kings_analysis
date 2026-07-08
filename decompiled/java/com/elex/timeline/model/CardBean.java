package com.elex.timeline.model;

import com.contrarywind.interfaces.IPickerViewData;

/* JADX INFO: loaded from: classes3.dex */
public class CardBean implements IPickerViewData {
    String cardNo;
    int id;

    public CardBean(int i, String str) {
        this.id = i;
        this.cardNo = str;
    }

    public int getId() {
        return this.id;
    }

    public void setId(int i) {
        this.id = i;
    }

    public String getCardNo() {
        return this.cardNo;
    }

    public void setCardNo(String str) {
        this.cardNo = str;
    }

    @Override // com.contrarywind.interfaces.IPickerViewData
    public String getPickerViewText() {
        return this.cardNo;
    }
}
