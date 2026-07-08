package com.elex.ecg.chatui.viewmodel.impl.redpackage;

import android.graphics.drawable.Drawable;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.LanguageManager;
import com.elex.ecg.chatui.data.model.IRedPackageDetail;
import com.elex.ecg.chatui.data.model.impl.redpackage.CommonRedPackegeDetail;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.viewmodel.IRedPackageDetailView;
import com.elex.ecg.chatui.viewmodel.IRedPackageFriendView;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageDetailView implements IRedPackageDetailView {
    private static final String PREFIX = "ecgnc_icon_redpacket_detail_props_";
    private IRedPackageDetail mRedPackage;

    public RedPackageDetailView(IRedPackageDetail iRedPackageDetail) {
        this.mRedPackage = iRedPackageDetail;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageDetailView
    public boolean hasReceive() {
        return this.mRedPackage.hasReceive();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageDetailView
    public String getReceiveCount() {
        return this.mRedPackage.getReceiveCount() + "";
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageDetailView
    public String getReceiveTip() {
        if ((1 == this.mRedPackage.getType() || 3 == this.mRedPackage.getType() || 5 == this.mRedPackage.getType()) && hasReceive()) {
            return LanguageManager.getLangByKey(LanguageKey.KEY_RED_PACKAGE_RECEIVE_STATUS_TIP);
        }
        return null;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageDetailView
    public String getReceiveStatus() {
        switch (this.mRedPackage.getType()) {
            case 1:
            case 3:
            case 5:
                return LanguageManager.getLangByKey(LanguageKey.KEY_RED_PACKAGE_RECEIVE_TIP_GLOD, this.mRedPackage.getReceivedCount() + "", this.mRedPackage.getReceiveMaxCount() + "", this.mRedPackage.getItemReceivedCount() + "", this.mRedPackage.getItemMaxCount() + "");
            case 2:
            case 4:
                String textByXmlId = getTextByXmlId(this.mRedPackage.getItemId());
                return LanguageManager.getLangByKey(LanguageKey.KEY_RED_PACKAGE_RECEIVE_TIP_PROPS, this.mRedPackage.getReceivedCount() + "", this.mRedPackage.getReceiveMaxCount() + "", this.mRedPackage.getItemReceivedCount() + "", this.mRedPackage.getItemMaxCount() + "", textByXmlId);
            case 6:
                IRedPackageDetail iRedPackageDetail = this.mRedPackage;
                if (iRedPackageDetail instanceof CommonRedPackegeDetail) {
                    CommonRedPackegeDetail commonRedPackegeDetail = (CommonRedPackegeDetail) iRedPackageDetail;
                    if (commonRedPackegeDetail.getItemType() == 1) {
                        return LanguageManager.getLangByKey(LanguageKey.KEY_RED_PACKAGE_RECEIVE_TIP_GLOD, this.mRedPackage.getReceivedCount() + "", this.mRedPackage.getReceiveMaxCount() + "", this.mRedPackage.getItemReceivedCount() + "", this.mRedPackage.getItemMaxCount() + "");
                    }
                    if (commonRedPackegeDetail.getItemType() == 2) {
                        String textByXmlId2 = getTextByXmlId(this.mRedPackage.getItemId());
                        return LanguageManager.getLangByKey(LanguageKey.KEY_RED_PACKAGE_RECEIVE_TIP_PROPS, this.mRedPackage.getReceivedCount() + "", this.mRedPackage.getReceiveMaxCount() + "", this.mRedPackage.getItemReceivedCount() + "", this.mRedPackage.getItemMaxCount() + "", textByXmlId2);
                    }
                }
            default:
                return "";
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageDetailView
    public Drawable getIconDrawable() {
        switch (this.mRedPackage.getType()) {
            case 1:
            case 3:
            case 5:
                return SkinCompatResources.getDrawable(UIManager.getContext(), R.drawable.ecgnc_icon_redpacket_detail_gold);
            case 2:
            case 4:
                return SkinCompatResources.getDrawable(UIManager.getContext(), PREFIX + this.mRedPackage.getItemId());
            case 6:
                IRedPackageDetail iRedPackageDetail = this.mRedPackage;
                if (!(iRedPackageDetail instanceof CommonRedPackegeDetail)) {
                    return null;
                }
                CommonRedPackegeDetail commonRedPackegeDetail = (CommonRedPackegeDetail) iRedPackageDetail;
                if (commonRedPackegeDetail.getItemType() == 1) {
                    return SkinCompatResources.getDrawable(UIManager.getContext(), R.drawable.ecgnc_icon_redpacket_detail_gold);
                }
                if (commonRedPackegeDetail.getItemType() != 2) {
                    return null;
                }
                return SkinCompatResources.getDrawable(UIManager.getContext(), PREFIX + this.mRedPackage.getItemId());
            default:
                return null;
        }
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageDetailView
    public String getStatusTip() {
        int status = this.mRedPackage.getStatus();
        if (status == 0) {
            return LanguageManager.getLangByKey(LanguageKey.KEY_CLAIMED);
        }
        if (status == 1) {
            return LanguageManager.getLangByKey("104974");
        }
        if (status == 2) {
            return LanguageManager.getLangByKey(LanguageKey.KEY_HAS_CLAIMED);
        }
        if (status == 4) {
            return LanguageManager.getLangByKey("180013");
        }
        return LanguageManager.getLangByKey(LanguageKey.KEY_HAS_EXPIRED);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageDetailView
    public IRedPackageDetail getRedPackageDetail() {
        return this.mRedPackage;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageDetailView
    public boolean isValid() {
        return this.mRedPackage.isValid();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageDetailView
    public IRedPackageFriendView getSender() {
        return new RedPackageFriendView(this.mRedPackage.getSender(), this);
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageDetailView
    public List<IRedPackageFriendView> getReceiverList() {
        ArrayList arrayList = new ArrayList();
        List<IRedPackageDetail.IRedPackageFriend> receiverList = this.mRedPackage.getReceiverList();
        if (receiverList != null) {
            Iterator<IRedPackageDetail.IRedPackageFriend> it = receiverList.iterator();
            while (it.hasNext()) {
                arrayList.add(new RedPackageFriendView(it.next(), this));
            }
        }
        return arrayList;
    }

    protected static String getTextByXmlId(String str) {
        return (String) JniController.getInstance().excuteJNIMethod("getNameById", new Object[]{str});
    }
}
