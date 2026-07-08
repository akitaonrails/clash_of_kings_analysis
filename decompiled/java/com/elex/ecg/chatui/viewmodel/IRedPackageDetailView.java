package com.elex.ecg.chatui.viewmodel;

import android.graphics.drawable.Drawable;
import com.elex.ecg.chatui.data.model.IRedPackageDetail;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface IRedPackageDetailView<T extends IRedPackageDetail> {
    Drawable getIconDrawable();

    String getReceiveCount();

    String getReceiveStatus();

    String getReceiveTip();

    List<IRedPackageFriendView> getReceiverList();

    T getRedPackageDetail();

    IRedPackageFriendView getSender();

    String getStatusTip();

    boolean hasReceive();

    boolean isValid();
}
