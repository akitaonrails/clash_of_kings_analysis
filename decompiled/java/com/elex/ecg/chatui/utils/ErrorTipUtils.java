package com.elex.ecg.chatui.utils;

import android.graphics.Color;
import android.text.Spannable;
import android.text.SpannableString;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.style.ClickableSpan;
import android.text.style.ForegroundColorSpan;
import android.text.style.UnderlineSpan;
import android.view.View;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.TimeManager;
import com.elex.ecg.chatui.data.model.IMessage;

/* JADX INFO: loaded from: classes3.dex */
public class ErrorTipUtils {
    private static final String TAG = "ErrorTipUtils";

    private static class ErrorTipClick extends ClickableSpan {
        private ErrorTipClick() {
        }

        @Override // android.text.style.ClickableSpan
        public void onClick(View view) {
            SDKLog.d(ErrorTipUtils.TAG, "ErrorTipClick onClick");
            ChatServiceController.doHostAction("changeNickName", "", "", "", false);
        }
    }

    private static class ErrorTipClick2 extends ClickableSpan {
        private ErrorTipClick2() {
        }

        @Override // android.text.style.ClickableSpan
        public void onClick(View view) {
            SDKLog.d(ErrorTipUtils.TAG, "ErrorTipClick2 onClick");
            ChatServiceController.doHostAction("showHelpShift", "", "", "", false);
        }
    }

    public static Spannable getErrorTip(IMessage iMessage) {
        if (iMessage == null || iMessage.isReceive() || 1 != iMessage.getState()) {
            return null;
        }
        String errorCode = iMessage.getErrorCode();
        if (TextUtils.isEmpty(errorCode)) {
            return null;
        }
        long errorTime = iMessage.getErrorTime();
        if (errorCode.equals("105201")) {
            long jCurrentTimeMillis = errorTime - System.currentTimeMillis();
            if (jCurrentTimeMillis <= 0) {
                return null;
            }
            SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_105201, TimeManager.getBannerTime((int) (jCurrentTimeMillis / 1000))));
            int length = spannableStringBuilder.length();
            spannableStringBuilder.append((CharSequence) LanguageManager.getLangByKey(LanguageKeys.LINK_CHAT_ERROR_CODE_105201));
            spannableStringBuilder.setSpan(new ForegroundColorSpan(Color.rgb(0, 0, 240)), length, spannableStringBuilder.length(), 33);
            spannableStringBuilder.setSpan(new UnderlineSpan(), length, spannableStringBuilder.length(), 33);
            spannableStringBuilder.setSpan(new ErrorTipClick2(), length, spannableStringBuilder.length(), 33);
            return spannableStringBuilder;
        }
        if (errorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_114104)) {
            return new SpannableString(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_114104));
        }
        if (errorCode.equals("E100195")) {
            SpannableStringBuilder spannableStringBuilder2 = new SpannableStringBuilder(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_E100195));
            int length2 = spannableStringBuilder2.length();
            spannableStringBuilder2.append((CharSequence) LanguageManager.getLangByKey(LanguageKeys.LINK_CHAT_ERROR_CODE_E100195));
            spannableStringBuilder2.setSpan(new ForegroundColorSpan(Color.rgb(0, 0, 240)), length2, spannableStringBuilder2.length(), 33);
            spannableStringBuilder2.setSpan(new UnderlineSpan(), length2, spannableStringBuilder2.length(), 33);
            spannableStringBuilder2.setSpan(new ErrorTipClick(), length2, spannableStringBuilder2.length(), 33);
            return spannableStringBuilder2;
        }
        if (errorCode.equals("E100196")) {
            return new SpannableString(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_E100196, "" + ChatServiceController.getChatRestrictLevel()));
        }
        if (errorCode.equals("132408")) {
            return new SpannableString(LanguageManager.getLangByKey(errorCode));
        }
        if (errorCode.equals(LanguageKeys.USER_MAIL_ERROR_TIP)) {
            return new SpannableString(LanguageManager.getLangByKey(errorCode));
        }
        if (errorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_132501)) {
            return new SpannableString(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_132501));
        }
        if (errorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_E100335)) {
            if (SwitchUtils.messageLimitDisable) {
                return null;
            }
            return new SpannableString(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_E100335));
        }
        return new SpannableString(LanguageManager.getLangByKey(errorCode));
    }
}
