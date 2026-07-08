package com.elex.ecg.chatui.viewmodel;

import android.graphics.drawable.Drawable;
import com.elex.ecg.chatui.data.model.IRedPackageDetail;
import com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend;

/* JADX INFO: loaded from: classes3.dex */
public interface IRedPackageFriendView<T extends IRedPackageDetail.IRedPackageFriend> extends IAvatarView {
    String getContent();

    Drawable getIconDrawable();

    String getReceiveCount();

    T getRedPackageFriend();

    String getTitle();
}
