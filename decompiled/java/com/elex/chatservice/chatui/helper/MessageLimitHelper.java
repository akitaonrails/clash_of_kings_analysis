package com.elex.chatservice.chatui.helper;

import android.app.Activity;
import android.content.Context;
import android.text.TextUtils;
import android.view.View;
import com.elex.chatservice.chatui.dialog.CustomDialog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class MessageLimitHelper {
    private static int sLimit = -1;
    private static Map<String, Integer> sLimitMap = new HashMap();
    private static Map<String, Integer> sendMessageIntervalLimitConfigMap = new HashMap();

    public static void setLimit(int i) {
        sLimit = i;
    }

    public static void setLimitMap(String str, Integer num) {
        sLimitMap.put(str, num);
    }

    public static void setSendTimeIntervalLimit(String str, Integer num) {
        sendMessageIntervalLimitConfigMap.put(str, num);
    }

    public static boolean isLimit(String str) {
        return !TextUtils.isEmpty(str) && sLimit > 0 && str.trim().length() > sLimit;
    }

    public static boolean isLimit(String str, String str2) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        if (!SwitchManager.isEnable(Constant.CHAT_BASE_CONFIG_NEW)) {
            return isLimit(str2);
        }
        int iIntValue = (sLimitMap.get(str2) == null || sLimitMap.get(str2).intValue() == 0) ? 200 : sLimitMap.get(str2).intValue();
        return iIntValue > 0 && str.trim().length() > iIntValue;
    }

    public static int getLimitInterval(String str) {
        if (sendMessageIntervalLimitConfigMap.isEmpty() || !sendMessageIntervalLimitConfigMap.containsKey(str) || sendMessageIntervalLimitConfigMap.get(str) == null) {
            return 0;
        }
        return sendMessageIntervalLimitConfigMap.get(str).intValue();
    }

    public static void showIntervalLimitTip(Context context, String str) {
        if (checkActivity(context)) {
            CustomDialog customDialog = new CustomDialog(context);
            customDialog.setCancelable(false);
            customDialog.show();
            customDialog.setTitle(null, LanguageManager.getLangByKey(LanguageKeys.KEY_MESSAGE_INTERVAL_LIMIT, str));
            customDialog.setLeftButton(false);
            customDialog.setRightButton(LanguageManager.getLangByKey("confirm"), true, new View.OnClickListener() { // from class: com.elex.chatservice.chatui.helper.MessageLimitHelper.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                }
            });
        }
    }

    public static void showLimitTip(Context context) {
        if (checkActivity(context)) {
            CustomDialog customDialog = new CustomDialog(context);
            customDialog.setCancelable(false);
            customDialog.show();
            customDialog.setTitle(null, LanguageManager.getLangByKey(LanguageKeys.KEY_MESSAGE_LIMIT));
            customDialog.setLeftButton(false);
            customDialog.setRightButton(LanguageManager.getLangByKey("confirm"), true, new View.OnClickListener() { // from class: com.elex.chatservice.chatui.helper.MessageLimitHelper.2
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                }
            });
        }
    }

    private static boolean checkActivity(Context context) {
        Activity activity;
        if (context == null || !(context instanceof Activity) || (activity = (Activity) context) == null) {
            return false;
        }
        return !activity.isDestroyed();
    }
}
