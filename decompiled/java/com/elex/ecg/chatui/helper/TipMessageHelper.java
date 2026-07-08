package com.elex.ecg.chatui.helper;

import android.text.TextUtils;
import android.util.Log;
import android.widget.TextView;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TranslateManager;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.viewmodel.impl.message.TipMessageItem;

/* JADX INFO: loaded from: classes3.dex */
public class TipMessageHelper {
    private static final String TAG = "TipMessageHelper";

    public static void setTip(TextView textView, TipMessageItem tipMessageItem) {
        try {
            if (!check(textView, tipMessageItem)) {
                throw new IllegalArgumentException("Tip arg err!");
            }
            MsgItem msgItem = (MsgItem) tipMessageItem.getMessage().getMessage();
            if (msgItem.isNeedParseDialog()) {
                String extraDialogMsg = msgItem.parseExtraDialogMsg();
                if (TextUtils.isEmpty(extraDialogMsg)) {
                    return;
                }
                textView.setText(extraDialogMsg);
                return;
            }
            if (msgItem.canShowTranslateMsg()) {
                textView.setText(msgItem.translateMsg);
            } else {
                textView.setText(msgItem.msg);
            }
            if (SwitchManager.isEnable(Constant.CHAT_TRANSLATE_URL_SWITCH)) {
                TranslateHelper.translate(msgItem, null);
            } else {
                TranslateManager.getInstance().enterTranlateQueue(msgItem);
            }
        } catch (Exception e) {
            Log.e(TAG, "setTip", e);
        }
    }

    public static boolean isShowTimeTip(IMessage iMessage, IMessage iMessage2) {
        return iMessage == null || iMessage2 == null || iMessage.getTime() - iMessage2.getTime() > 300;
    }

    private static boolean check(TextView textView, TipMessageItem tipMessageItem) {
        return (textView == null || tipMessageItem == null || !ChatArgHelper.checkMessage(tipMessageItem.getMessage())) ? false : true;
    }
}
