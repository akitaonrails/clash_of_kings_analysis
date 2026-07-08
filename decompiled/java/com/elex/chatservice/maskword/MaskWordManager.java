package com.elex.chatservice.maskword;

import android.app.Activity;
import android.content.Context;
import android.text.TextUtils;
import android.view.View;
import com.elex.chatservice.chatui.dialog.CustomDialog;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.time.TimeHelper;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import java.util.ArrayList;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes3.dex */
public class MaskWordManager {
    private static final int EVERY_DAY = 1;
    private static final int EVERY_IN_CHAT = 2;
    private static final int EVERY_IN_GAME = -1;
    private static final String MASK_WORD_FILE = "mask_word_file";
    private static final int NOT_TIP = 100;
    private static final String PREVIOUS_SHOW_TIME = "previous_show_time";
    private static final String TAG = "MaskWordManager";
    private static boolean sDialogShowInChat = false;
    private static boolean sDialogShowInGame = false;
    private static String sEnterChatViewTip = null;
    private static int sFrequency = -1;
    private static final Map<String, String> sMaskWordLanguages = new ConcurrentHashMap();
    private static final Map<Integer, Integer> sMaskWordChannelTypes = new ConcurrentHashMap();

    public static void initMaskWord(Map<String, String> map, Map<Integer, Integer> map2) {
        Map<String, String> map3 = sMaskWordLanguages;
        map3.clear();
        map3.putAll(map);
        Map<Integer, Integer> map4 = sMaskWordChannelTypes;
        map4.clear();
        map4.putAll(map2);
    }

    public static boolean isMaskWord(MsgItem msgItem) {
        if (!isEnable() || msgItem == null || msgItem.isSelfMsg) {
            return false;
        }
        if ((msgItem.post == 0 || msgItem.isHornMessage()) && isChannelFile(msgItem)) {
            return isMaskWord(msgItem.originalLang);
        }
        return false;
    }

    public static boolean isMaskWord(String str) {
        if (!isEnable()) {
            return false;
        }
        if (TextUtils.isEmpty(str)) {
            return true;
        }
        return !sMaskWordLanguages.containsKey(str);
    }

    private static boolean isChannelFile(MsgItem msgItem) {
        int i;
        if (msgItem == null) {
            return false;
        }
        if (msgItem.channelType < 0) {
            i = msgItem.chatChannel == null ? -1 : msgItem.chatChannel.channelType;
        } else {
            i = msgItem.channelType;
        }
        if (i < 0) {
            return false;
        }
        return sMaskWordChannelTypes.containsKey(Integer.valueOf(i));
    }

    public static boolean isCountryFilter(MsgItem msgItem) {
        if (!isCountryFileEnable() || msgItem == null || msgItem.isSelfMsg()) {
            return false;
        }
        if (msgItem.channelType == 0 || msgItem.channelType == 7 || msgItem.channelType == 11) {
            return msgItem.isHornMessage() || msgItem.post == 0;
        }
        return false;
    }

    public static String getLanguageFilterWhereSql() {
        String languageFilterSql = getLanguageFilterSql();
        if (TextUtils.isEmpty(languageFilterSql)) {
            return "";
        }
        return " WHERE " + languageFilterSql;
    }

    public static String getLanguageFilterSql() {
        if (!isEnable()) {
            return "";
        }
        Set<String> setKeySet = sMaskWordLanguages.keySet();
        ArrayList arrayList = new ArrayList(setKeySet.size());
        for (String str : setKeySet) {
            if (!TextUtils.isEmpty(str)) {
                arrayList.add(str);
            }
        }
        StringBuffer stringBuffer = new StringBuffer("Type != 0  OR ");
        if (arrayList.isEmpty()) {
            stringBuffer.append("OriginalLanguage != '' ");
        } else {
            for (int i = 0; i < arrayList.size(); i++) {
                stringBuffer.append("OriginalLanguage = '").append((String) arrayList.get(i)).append(JSONUtils.SINGLE_QUOTE);
                if (i != arrayList.size() - 1) {
                    stringBuffer.append(" OR ");
                }
            }
        }
        return stringBuffer.toString();
    }

    private static boolean isEnable() {
        return SwitchManager.isEnable(Constant.MASK_WORD_LANGUAGE);
    }

    private static boolean isCountryFileEnable() {
        return SwitchManager.isEnable(Constant.CHAT_COUNTRY_HIDE_OTHER);
    }

    public static boolean isShowGroupEnable() {
        return SwitchManager.isEnable(Constant.CHAT_SHOW_NORMAL_GROUP);
    }

    public static boolean isShowGroupEnable(ChatChannel chatChannel) {
        if (isShowGroupEnable()) {
            return true;
        }
        return (chatChannel == null || chatChannel.channelType == 3) ? false : true;
    }

    public static void setDialogConfig(String str, int i) {
        StringBuilder sb = new StringBuilder("setDialogConfig enterChatViewTip:");
        sb.append(str == null ? "" : str);
        sb.append(", frequency:");
        sb.append(i);
        SDKLog.d(TAG, sb.toString());
        sEnterChatViewTip = str;
        sFrequency = i;
    }

    public static void enterChatForGame() {
        sDialogShowInChat = true;
    }

    public static void showDialog(Activity activity) {
        if (activity != null) {
            try {
                if (activity.isFinishing()) {
                    return;
                }
                if (!isDialogShowEnable(activity)) {
                    SDKLog.d(TAG, "Dialog is disable.");
                    return;
                }
                CustomDialog customDialog = new CustomDialog(activity);
                customDialog.setCancelable(false);
                customDialog.show();
                String langByKey = LanguageManager.getLangByKey(TextUtils.isEmpty(sEnterChatViewTip) ? LanguageKeys.KEY_MESSAGE_TIP : sEnterChatViewTip);
                if (langByKey.equals("加载中...")) {
                    langByKey = "请您不要在游戏内聊天时出现恶意辱骂他人；宣扬淫秽、低俗、赌博、暴力或教唆犯罪；危害国家统一、煽动民族仇恨、民族歧视；危害国家安全或其他领主等不文明行为。";
                }
                customDialog.setTitle(null, langByKey);
                customDialog.setLeftButton(false);
                customDialog.setRightButton(LanguageManager.getLangByKey("confirm"), true, new View.OnClickListener() { // from class: com.elex.chatservice.maskword.MaskWordManager.1
                    @Override // android.view.View.OnClickListener
                    public void onClick(View view) {
                        SDKLog.d(MaskWordManager.TAG, "right click");
                    }
                });
                onDialogShow(activity);
            } catch (Exception e) {
                SDKLog.e(TAG, "showDialog err:", e);
            } catch (Throwable unused) {
                SDKLog.e(TAG, "showDialog throwable");
            }
        }
    }

    public static void showDialogLimitTip(Activity activity, String str) {
        if (activity != null) {
            try {
                if (activity.isFinishing()) {
                    return;
                }
                CustomDialog customDialog = new CustomDialog(activity);
                customDialog.setCancelable(false);
                customDialog.show();
                customDialog.setTitle(null, LanguageManager.getLangByKey(str));
                customDialog.setLeftButton(false);
                customDialog.setRightButton(LanguageManager.getLangByKey("confirm"), true, new View.OnClickListener() { // from class: com.elex.chatservice.maskword.MaskWordManager.2
                    @Override // android.view.View.OnClickListener
                    public void onClick(View view) {
                        SDKLog.d(MaskWordManager.TAG, "right click");
                    }
                });
                onDialogShow(activity);
            } catch (Exception e) {
                SDKLog.e(TAG, "showDialog err:", e);
            } catch (Throwable unused) {
                SDKLog.e(TAG, "showDialog throwable");
            }
        }
    }

    private static boolean isDialogShowEnable(Context context) {
        int i = sFrequency;
        if (i == 1) {
            return isShowDialogEveryDay(context);
        }
        if (i == 2) {
            return isShowDialogInChat();
        }
        if (i == 100) {
            return false;
        }
        return isShowDialogInGame();
    }

    private static void onDialogShow(Activity activity) {
        sDialogShowInGame = true;
        sDialogShowInChat = false;
        saveDialogShowTime(activity);
    }

    private static boolean isShowDialogInGame() {
        return !sDialogShowInGame;
    }

    private static boolean isShowDialogInChat() {
        return sDialogShowInChat;
    }

    private static boolean isShowDialogEveryDay(Context context) {
        return !TimeHelper.isSameDay(context.getSharedPreferences(MASK_WORD_FILE, 0).getLong(PREVIOUS_SHOW_TIME, -1L), (long) TimeManager.getInstance().getCurrentTime());
    }

    private static void saveDialogShowTime(Context context) {
        if (context == null) {
            return;
        }
        context.getSharedPreferences(MASK_WORD_FILE, 0).edit().putLong(PREVIOUS_SHOW_TIME, sFrequency == 1 ? TimeManager.getInstance().getCurrentTime() : -1L).apply();
    }

    public static boolean isSupportCustomHead(UserInfo userInfo) {
        if (userInfo == null || TextUtils.isEmpty(userInfo.uid)) {
            return false;
        }
        String currentUserId = UserManager.getInstance().getCurrentUserId();
        if (TextUtils.isEmpty(currentUserId) || !currentUserId.equals(userInfo.uid)) {
            return SwitchManager.isEnable(Constant.CHAT_SHOW_CUSTOM_HEAD_PIC);
        }
        return true;
    }
}
