package com.elex.ecg.chatui.viewmodel;

import android.graphics.drawable.Drawable;
import android.text.Spannable;
import com.chad.library.adapter.base.entity.MultiItemEntity;
import com.elex.ecg.chatui.data.model.IMessage;

/* JADX INFO: loaded from: classes3.dex */
public interface IMessageView<T extends IMessage> extends IAvatarView, MultiItemEntity {
    Spannable getErrorTip();

    Drawable getKnightIcon();

    T getMessage();

    Spannable getName();

    Drawable getNationalFlag();

    int getState();

    CharSequence getTimeTip();

    Spannable getVip();

    boolean isLeft();

    boolean isNpc();

    boolean isReceive();

    boolean isRtl();

    boolean isSVip();

    void prepare();

    void setShowTimeTip(boolean z);

    boolean showTimeTip();
}
