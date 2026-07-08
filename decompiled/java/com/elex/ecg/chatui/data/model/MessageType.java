package com.elex.ecg.chatui.data.model;

import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.RallyMessageHelper;
import com.elex.chatservice.model.MsgItem;
import com.elex.ecg.chatui.manager.ChatManager;

/* JADX INFO: loaded from: classes3.dex */
public final class MessageType {
    public static final int TYPE_BUILD_UP = 6;
    public static final int TYPE_IMAGE = 1;
    public static final int TYPE_LORD_SHOWDOWN = 7;
    public static final int TYPE_MEMBER_ATTRIBUTE = 4;
    public static final int TYPE_RED_PACKAGE = 3;
    public static final int TYPE_TEXT = 0;
    public static final int TYPE_TIP = 2;
    public static final int TYPE_VOICE = 5;

    public static int wrapMessageType(MsgItem msgItem) {
        if (RallyMessageHelper.isSupportOp(msgItem) || CommonMessageHelper.isGameShare(msgItem)) {
            return 6;
        }
        if (msgItem != null && msgItem.isLordShowdownMessage()) {
            return 7;
        }
        int msgItemType = msgItem.getMsgItemType(ChatManager.getContext());
        if (msgItemType == 2) {
            return 1;
        }
        if (msgItemType == 3) {
            return 3;
        }
        if (msgItemType == 4) {
            return 2;
        }
        if (msgItemType != 6) {
            return msgItemType != 8 ? 0 : 4;
        }
        return 5;
    }
}
