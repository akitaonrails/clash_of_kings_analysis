package com.elex.chatservice.chatui.handler;

import android.content.Context;
import com.elex.chatservice.model.MsgItem;

/* JADX INFO: loaded from: classes.dex */
public interface RedPackageHandler extends Handler {
    boolean handleOnClick(Context context, MsgItem msgItem);

    boolean handleStatus(String str, int i);

    void onClear();
}
