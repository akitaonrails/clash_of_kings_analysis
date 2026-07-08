package com.elex.chatservice.chatui.listener;

import android.app.Activity;
import com.elex.chatservice.model.MsgItem;

/* JADX INFO: loaded from: classes.dex */
public interface RedPackageListener {
    void onReceiveRedPackageInfo(int i, String str);

    void onReceiveRedPackageStatus(String str, int i);

    void showRedPackageDetail(Activity activity, MsgItem msgItem, String str);
}
