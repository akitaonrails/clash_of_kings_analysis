package com.elex.ecg.chatui.helper;

import android.content.Context;
import com.elex.chatservice.model.MsgItem;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.manager.ChatManager;

/* JADX INFO: loaded from: classes3.dex */
public class ImageMessageHelper {
    /* JADX WARN: Removed duplicated region for block: B:21:0x0089  */
    /* JADX WARN: Removed duplicated region for block: B:29:0x00ab  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static void setImageMessage(android.widget.ImageView r9, com.elex.ecg.chatui.viewmodel.IMessageView r10) {
        /*
            Method dump skipped, instruction units count: 301
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.ecg.chatui.helper.ImageMessageHelper.setImageMessage(android.widget.ImageView, com.elex.ecg.chatui.viewmodel.IMessageView):void");
    }

    private static double getScreenCorrectionFactor() {
        return ChatManager.getContext().getResources().getDisplayMetrics().densityDpi >= 480 ? 0.8d : 1.0d;
    }

    private static Context getContext() {
        return ChatManager.getContext();
    }

    private static boolean checkMessage(IMessage iMessage) {
        return (iMessage == null || iMessage.getMessage() == null || !(iMessage.getMessage() instanceof MsgItem)) ? false : true;
    }
}
