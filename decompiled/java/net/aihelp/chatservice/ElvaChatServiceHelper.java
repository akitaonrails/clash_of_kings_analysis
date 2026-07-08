package net.aihelp.chatservice;

import android.app.Activity;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.text.TextUtils;
import android.util.Log;
import com.naver.glink.android.sdk.ChannelCodes;
import com.sobot.web.utils.StringUtils;
import java.lang.ref.WeakReference;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Objects;
import java.util.concurrent.CountDownLatch;
import net.aihelp.config.AIHelpContext;
import net.aihelp.config.ConversationConfig;
import net.aihelp.config.FaqConfig;
import net.aihelp.config.OperationConfig;
import net.aihelp.config.UserConfig;
import net.aihelp.config.enums.ConversationIntent;
import net.aihelp.config.enums.ShowConversationMoment;
import net.aihelp.init.AIHelpSupport;
import net.aihelp.ui.helper.LogoutMqttHelper;
import net.aihelp.ui.listener.OnAIHelpInitializedCallback;
import net.aihelp.ui.listener.OnAIHelpSessionCloseCallback;
import net.aihelp.ui.listener.OnAIHelpSessionOpenCallback;
import net.aihelp.ui.listener.OnMessageCountArrivedCallback;
import net.aihelp.ui.listener.OnNetworkCheckResultCallback;
import net.aihelp.ui.listener.OnSpecificFormSubmittedCallback;
import net.sobot.SobotHelper;
import net.util.LanguageMapperCompat;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class ElvaChatServiceHelper {
    private static final String TAG = "ElvaChatServiceHelper";
    private static WeakReference<Activity> activityInstance = null;
    private static String currentLanguage = null;
    private static volatile boolean isAiHelpInited = false;
    private static boolean isMessageCountCallbackRegistered = false;
    private static boolean useZhichi = true;
    private static final CountDownLatch downLatch = new CountDownLatch(1);
    private static boolean isTest = false;
    private static String IS_CN_USER_KEY = "isCNUser_key";
    private static String ELVA_PREF_NAME = "elva_params_key";
    private static BroadcastReceiver unreadCountReceiver = new BroadcastReceiver() { // from class: net.aihelp.chatservice.ElvaChatServiceHelper.1
        @Override // android.content.BroadcastReceiver
        public void onReceive(Context context, Intent intent) {
            String stringExtra = intent.getStringExtra("status");
            if ("success".equals(stringExtra)) {
                int intExtra = intent.getIntExtra("unreadCount", 0);
                Log.d(ElvaChatServiceHelper.TAG, "onReceive unreadMessage count:" + intExtra);
                ElvaChatServiceHelper.onNewMessageUnReadCount(intExtra);
                return;
            }
            if ("failure".equals(stringExtra)) {
                String stringExtra2 = intent.getStringExtra("error");
                if (StringUtils.isNoEmpty(stringExtra2)) {
                    Log.d(ElvaChatServiceHelper.TAG, "获取未读数失败：" + stringExtra2);
                }
            }
        }
    };

    public static native boolean isCNOutbound();

    /* JADX INFO: Access modifiers changed from: private */
    public static native void onActivityState(int i);

    public static native void onInitState(int i);

    /* JADX INFO: Access modifiers changed from: private */
    public static native int onNetCheckFinish(String str);

    /* JADX INFO: Access modifiers changed from: private */
    public static native int onNewMessageUnReadCount(int i);

    public static native void onUploadLogTriggered();

    @Deprecated
    public static void setAppId(String str) {
    }

    public static void setEvaluateStar(int i) {
    }

    public static void setName(String str) {
    }

    public static void showQACommunity(String str, String str2) {
    }

    public static void showStoreReview(Activity activity) {
    }

    public static void showVIPChat(String str, String str2) {
    }

    public static void useDevice() {
    }

    private static WeakReference<Activity> getActivityInstance() {
        WeakReference<Activity> weakReference = activityInstance;
        if (weakReference != null) {
            return weakReference;
        }
        try {
            return new WeakReference<>((Activity) Class.forName("org.hcg.util.GameContext").getMethod("getActivityInstance", null).invoke(null, null));
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public static void setHostActivity(Activity activity) {
        AIHelpContext.getInstance().setContext(activity);
    }

    public static void init(String str, String str2, String str3) {
        try {
            if (!isAiHelpInited) {
                AIHelpSupport.setOnAIHelpInitializedCallback(new OnAIHelpInitializedCallback() { // from class: net.aihelp.chatservice.ElvaChatServiceHelper.2
                    @Override // net.aihelp.ui.listener.OnAIHelpInitializedCallback
                    public void onAIHelpInitialized() {
                        Log.d("AiHelp", "onAIHelpInitialized");
                        boolean unused = ElvaChatServiceHelper.isAiHelpInited = true;
                        if (ElvaChatServiceHelper.downLatch.getCount() > 0) {
                            ElvaChatServiceHelper.downLatch.countDown();
                        }
                        ElvaChatServiceHelper.onInitState(0);
                    }
                });
            }
            AIHelpSupport.init(AIHelpContext.getInstance().getContext() == null ? (Context) ((WeakReference) Objects.requireNonNull(getActivityInstance())).get() : AIHelpContext.getInstance().getContext(), str, str2, str3);
            AIHelpSupport.setOnAIHelpSessionOpenCallback(new OnAIHelpSessionOpenCallback() { // from class: net.aihelp.chatservice.ElvaChatServiceHelper$$ExternalSyntheticLambda2
                @Override // net.aihelp.ui.listener.OnAIHelpSessionOpenCallback
                public final void onAIHelpSessionOpened() {
                    ElvaChatServiceHelper.onActivityState(0);
                }
            });
            AIHelpSupport.setOnAIHelpSessionCloseCallback(new OnAIHelpSessionCloseCallback() { // from class: net.aihelp.chatservice.ElvaChatServiceHelper$$ExternalSyntheticLambda3
                @Override // net.aihelp.ui.listener.OnAIHelpSessionCloseCallback
                public final void onAIHelpSessionClosed() {
                    ElvaChatServiceHelper.onActivityState(1);
                }
            });
        } catch (Exception unused) {
        }
    }

    public static void init(boolean z, Activity activity) {
        Log.d(TAG, "init customService isCN:" + z);
        saveKeyValueToSp(activity, IS_CN_USER_KEY, z);
        if (z) {
            if (TextUtils.isEmpty(currentLanguage)) {
                currentLanguage = LanguageMapperCompat.getServerLanguage(activity);
            }
            if (isTest) {
                SobotHelper.initSobotApi(activity, "46129d6571a0497eaea0ea4a97a97d9e", "https://elexcs-console-test.elex-tech.com/", currentLanguage, unreadCountReceiver);
            } else {
                SobotHelper.initSobotApi(activity, "189c247002af4556b7a6ef74cc17a3ec", "https://elexcs-console.elex-tech.net/", currentLanguage, unreadCountReceiver);
            }
            init(activity, "ELEX_app_cac6517064384b5e91d99d85909f1645", "elex.aihelpcn.net", "elex_platform_0de74c6f788d6badcfe6f2d9f7a1c069");
            return;
        }
        if (TextUtils.isEmpty(currentLanguage)) {
            currentLanguage = LanguageMapperCompat.getServerLanguage(activity);
        }
        if (isTest) {
            SobotHelper.initSobotApi(activity, "46129d6571a0497eaea0ea4a97a97d9e", "https://elexcs-console-test.elex-tech.com/", currentLanguage, unreadCountReceiver);
        } else {
            SobotHelper.initSobotApi(activity, "57d712493b974312a943bbf74d7c0dd3", "https://elexcs-console.elex-tech.com/", currentLanguage, unreadCountReceiver);
        }
        init(activity, "ELEX_app_3af35da7b0b94d5aba7e6f122346ec05", "elex.aihelp.net", "elex_platform_2ea6b8c3-3555-4d86-87fc-8a87ac60273a");
    }

    public static void init(Activity activity, String str, String str2, String str3) {
        if (!isAiHelpInited) {
            AIHelpSupport.setOnAIHelpInitializedCallback(new OnAIHelpInitializedCallback() { // from class: net.aihelp.chatservice.ElvaChatServiceHelper.3
                @Override // net.aihelp.ui.listener.OnAIHelpInitializedCallback
                public void onAIHelpInitialized() {
                    Log.d("AiHelp", "onAIHelpInitialized");
                    boolean unused = ElvaChatServiceHelper.isAiHelpInited = true;
                    if (ElvaChatServiceHelper.downLatch.getCount() > 0) {
                        ElvaChatServiceHelper.downLatch.countDown();
                    }
                    ElvaChatServiceHelper.onInitState(0);
                }
            });
        }
        AIHelpSupport.init(activity, str, str2, str3);
    }

    public static void showElvaChatServiceFrom2dx(String str, String str2, String str3, String str4, int i, String str5) {
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            if (isTest) {
                SobotHelper.showElvaChatServiceOPFrom2dx(activityInstance2.get(), str, str2, str3, str4, i, str5, null, Integer.parseInt("12"));
                return;
            } else {
                SobotHelper.showElvaChatServiceOPFrom2dx(activityInstance2.get(), str, str2, str3, str4, i, str5, null, Integer.parseInt(getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? LogoutMqttHelper.LOGOUT_TYPE_FORM_SUBMIT : LogoutMqttHelper.LOGOUT_TYPE_FORM_GOTO_PAGE));
                return;
            }
        }
        showElvaChatServiceFrom2dx(str, str2, str3, str4, i, str5, null);
    }

    public static void showElvaChatServiceFrom2dx(String str, String str2, String str3, String str4, int i, String str5, HashMap map) {
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            if (isTest) {
                SobotHelper.showElvaChatServiceOPFrom2dx(activityInstance2.get(), str, str2, str3, str4, i, str5, map, Integer.parseInt("12"));
                return;
            } else {
                SobotHelper.showElvaChatServiceOPFrom2dx(activityInstance2.get(), str, str2, str3, str4, i, str5, map, Integer.parseInt(getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? LogoutMqttHelper.LOGOUT_TYPE_FORM_SUBMIT : LogoutMqttHelper.LOGOUT_TYPE_FORM_GOTO_PAGE));
                return;
            }
        }
        setUserId(str3);
        setUserName(str2);
        setServerId(i);
        ConversationConfig.Builder builder = new ConversationConfig.Builder();
        builder.setAlwaysShowHumanSupportButtonInBotPage("1".equals(str5));
        builder.setConversationIntent(ConversationIntent.BOT_SUPPORT);
        AIHelpSupport.showConversation(builder.build());
    }

    public static void showElvaChatServiceOPFrom2dx(String str, String str2, String str3, String str4, int i, String str5, HashMap map) {
        showElvaChatServiceOPFrom2dx(str, str2, str3, str4, i, str5, map, 0);
    }

    public static void showElvaChatServiceOPFrom2dx(String str, String str2, String str3, String str4, int i, String str5, HashMap map, int i2) {
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            if (isTest) {
                SobotHelper.showElvaChatServiceOPFrom2dx(activityInstance2.get(), str, str2, str3, str4, i, str5, map, i2, Integer.parseInt("12"));
                return;
            } else {
                SobotHelper.showElvaChatServiceOPFrom2dx(activityInstance2.get(), str, str2, str3, str4, i, str5, map, i2, Integer.parseInt(getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? LogoutMqttHelper.LOGOUT_TYPE_FORM_SUBMIT : LogoutMqttHelper.LOGOUT_TYPE_FORM_GOTO_PAGE));
                return;
            }
        }
        setUserId(str3);
        setUserName(str2);
        setServerId(i);
        if (map != null && !map.isEmpty()) {
            upDateCustomData(new JSONObject(map), getUserTag(map));
        }
        OperationConfig.Builder builder = new OperationConfig.Builder();
        builder.setSelectIndex(i2);
        builder.setConversationConfig(new ConversationConfig.Builder().setAlwaysShowHumanSupportButtonInBotPage("1".equals(str5)).build());
        AIHelpSupport.showOperation(builder.build());
    }

    public static void showFAQ(String str) {
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            if (isTest) {
                SobotHelper.showFAQ(activityInstance2.get(), str, "39", "46129d6571a0497eaea0ea4a97a97d9e", currentLanguage);
                return;
            } else {
                SobotHelper.showFAQ(activityInstance2.get(), str, getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? "48" : "55", getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? "189c247002af4556b7a6ef74cc17a3ec" : "57d712493b974312a943bbf74d7c0dd3", currentLanguage);
                return;
            }
        }
        AIHelpSupport.showSingleFAQ(str);
    }

    public static void showFAQ(String str, HashMap map) {
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            if (isTest) {
                SobotHelper.showFAQ(activityInstance2.get(), str, "39", "46129d6571a0497eaea0ea4a97a97d9e", currentLanguage, map);
                return;
            } else {
                SobotHelper.showFAQ(activityInstance2.get(), str, getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? "48" : "55", getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? "189c247002af4556b7a6ef74cc17a3ec" : "57d712493b974312a943bbf74d7c0dd3", currentLanguage, map);
                return;
            }
        }
        upDateCustomData(new JSONObject(map), getUserTag(map));
        AIHelpSupport.showSingleFAQ(str);
    }

    public static void showFAQList() {
        showFAQList(null);
    }

    public static void showFAQList(HashMap map) {
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            if (isTest) {
                SobotHelper.showFAQList(activityInstance2.get(), "39", "46129d6571a0497eaea0ea4a97a97d9e", map);
                return;
            } else {
                SobotHelper.showFAQList(activityInstance2.get(), getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? "48" : "55", getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? "189c247002af4556b7a6ef74cc17a3ec" : "57d712493b974312a943bbf74d7c0dd3", map);
                return;
            }
        }
        if (map != null && !map.isEmpty()) {
            upDateCustomData(new JSONObject(map), getUserTag(map));
        }
        FaqConfig.Builder builder = new FaqConfig.Builder();
        ConversationConfig.Builder builder2 = new ConversationConfig.Builder();
        builder.setShowConversationMoment(ShowConversationMoment.NEVER);
        builder2.setConversationIntent(ConversationIntent.BOT_SUPPORT);
        builder.setConversationConfig(builder2.build());
        AIHelpSupport.showAllFAQSections(builder.build());
    }

    public static void showFAQList(String str, String str2) {
        showFAQList(str, str2, null);
    }

    public static void showFAQList(String str, String str2, HashMap map) {
        if (!TextUtils.isEmpty(str)) {
            setUserName(str);
        }
        if (!TextUtils.isEmpty(str2)) {
            setUserId(str2);
        }
        showFAQList(map);
    }

    public static void registerDeviceToken(String str, boolean z) {
        if (useZhichi) {
            SobotHelper.registerDeviceToken(str, z);
        } else {
            AIHelpSupport.updateUserInfo(new UserConfig.Builder().setSyncCrmInfo(z).setPushToken(str).build());
        }
    }

    public static void setUserId(String str) {
        AIHelpSupport.updateUserInfo(new UserConfig.Builder().setUserId(str).build());
    }

    public static void startUnreadMessageCountPolling(final String str) {
        Log.d(TAG, "startUnreadMessageCountPolling:uid:" + str);
        if (!useZhichi) {
            new Thread(new Runnable() { // from class: net.aihelp.chatservice.ElvaChatServiceHelper.4
                @Override // java.lang.Runnable
                public void run() {
                    if (!ElvaChatServiceHelper.isAiHelpInited) {
                        try {
                            Log.d("Aihelp", "Aihelp 还没有初始化，等待aihelp初始化完成");
                            ElvaChatServiceHelper.downLatch.await();
                        } catch (InterruptedException e) {
                            Log.d("Aihelp", e.getMessage());
                        }
                    }
                    if (!ElvaChatServiceHelper.isAiHelpInited || ElvaChatServiceHelper.isMessageCountCallbackRegistered) {
                        return;
                    }
                    ElvaChatServiceHelper.setUserId(str);
                    AIHelpSupport.startUnreadMessageCountPolling(new OnMessageCountArrivedCallback() { // from class: net.aihelp.chatservice.ElvaChatServiceHelper.4.1
                        @Override // net.aihelp.ui.listener.OnMessageCountArrivedCallback
                        public void onMessageCountArrived(int i) {
                            ElvaChatServiceHelper.onNewMessageUnReadCount(i);
                        }
                    });
                    boolean unused = ElvaChatServiceHelper.isMessageCountCallbackRegistered = true;
                }
            }).start();
            return;
        }
        WeakReference<Activity> activityInstance2 = getActivityInstance();
        if (activityInstance2 == null || activityInstance2.get() == null) {
            return;
        }
        SobotHelper.startPollUnreadCount(activityInstance2.get(), str);
    }

    private static String getUserTag(HashMap map) {
        if (map != null && !map.isEmpty() && map.containsKey("hs-custom-metadata") && (map.get("hs-custom-metadata") instanceof HashMap)) {
            HashMap map2 = (HashMap) map.get("hs-custom-metadata");
            if (map2.containsKey("hs-tags") && (map2.get("hs-tags") instanceof ArrayList)) {
                ArrayList arrayList = (ArrayList) map2.get("hs-tags");
                StringBuilder sb = new StringBuilder();
                int size = arrayList == null ? 0 : arrayList.size();
                if (size > 0) {
                    for (int i = 0; i < size; i++) {
                        sb.append(arrayList.get(i));
                        if (i == size - 1) {
                            return sb.toString();
                        }
                        sb.append(",");
                    }
                }
            }
        }
        return "";
    }

    private static void upDateCustomData(JSONObject jSONObject, String str) {
        if (jSONObject == null) {
            return;
        }
        AIHelpSupport.updateUserInfo(new UserConfig.Builder().setCustomData(jSONObject.toString()).setUserTags(str).build());
    }

    public static void setUserName(String str) {
        AIHelpSupport.updateUserInfo(new UserConfig.Builder().setUserName(str).build());
    }

    public static void setServerId(int i) {
        AIHelpSupport.updateUserInfo(new UserConfig.Builder().setServerId(String.valueOf(i)).build());
    }

    public static void showConversation(String str, int i) {
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            if (isTest) {
                SobotHelper.showConversation(activityInstance2.get(), str, i, Integer.parseInt("12"));
                return;
            } else {
                SobotHelper.showConversation(activityInstance2.get(), str, i, Integer.parseInt(getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? LogoutMqttHelper.LOGOUT_TYPE_FORM_SUBMIT : LogoutMqttHelper.LOGOUT_TYPE_FORM_GOTO_PAGE));
                return;
            }
        }
        setUserId(str);
        setServerId(i);
        ConversationConfig.Builder builder = new ConversationConfig.Builder();
        builder.setConversationIntent(ConversationIntent.HUMAN_SUPPORT).setWelcomeMessage("How can we help you ?");
        AIHelpSupport.showConversation(builder.build());
    }

    public static void showConversation(String str, int i, HashMap map) {
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            if (isTest) {
                SobotHelper.showConversation(activityInstance2.get(), str, i, Integer.parseInt("12"), map);
                return;
            } else {
                SobotHelper.showConversation(activityInstance2.get(), str, i, Integer.parseInt(getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? LogoutMqttHelper.LOGOUT_TYPE_FORM_SUBMIT : LogoutMqttHelper.LOGOUT_TYPE_FORM_GOTO_PAGE), map);
                return;
            }
        }
        setUserId(str);
        setServerId(i);
        upDateCustomData(new JSONObject(map), getUserTag(map));
        ConversationConfig.Builder builder = new ConversationConfig.Builder();
        builder.setConversationIntent(ConversationIntent.HUMAN_SUPPORT).setWelcomeMessage("How can we help you ?");
        AIHelpSupport.showConversation(builder.build());
    }

    public static void showFAQSection(String str) {
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            if (isTest) {
                SobotHelper.showFAQSection(activityInstance2.get(), "39", "46129d6571a0497eaea0ea4a97a97d9e", str);
                return;
            } else {
                SobotHelper.showFAQSection(activityInstance2.get(), getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? "48" : "55", getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? "189c247002af4556b7a6ef74cc17a3ec" : "57d712493b974312a943bbf74d7c0dd3", str);
                return;
            }
        }
        AIHelpSupport.showFAQSection(str);
    }

    public static void showFAQSection(String str, HashMap map) {
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            if (isTest) {
                SobotHelper.showFAQSection(activityInstance2.get(), "39", "46129d6571a0497eaea0ea4a97a97d9e", str, map);
                return;
            } else {
                SobotHelper.showFAQSection(activityInstance2.get(), getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? "48" : "55", getElvaSwitch(activityInstance2.get(), IS_CN_USER_KEY) ? "189c247002af4556b7a6ef74cc17a3ec" : "57d712493b974312a943bbf74d7c0dd3", str, map);
                return;
            }
        }
        upDateCustomData(new JSONObject(map), getUserTag(map));
        AIHelpSupport.showFAQSection(str);
    }

    public static void setSobotEnabled(boolean z) {
        Log.d(TAG, "setSobotEnabled :" + z);
        useZhichi = z;
    }

    public static void setSDKLanguage(String str) {
        Log.d(TAG, "setSDKLanguage language:" + str);
        if (ChannelCodes.CHINESE_SIMPLIFIED.equals(str)) {
            str = "zh-Hans";
        }
        if (ChannelCodes.CHINESE_TRADITIONAL.equals(str)) {
            str = "zh-Hant";
        }
        if (str.contains("english") || str.startsWith("en-") || str.startsWith("en_")) {
            str = "en";
        }
        currentLanguage = str;
        if (useZhichi) {
            WeakReference<Activity> activityInstance2 = getActivityInstance();
            if (activityInstance2 == null || activityInstance2.get() == null) {
                return;
            }
            SobotHelper.updateSobotSDKLanguage(activityInstance2.get(), str);
            return;
        }
        AIHelpSupport.updateSDKLanguage(str);
    }

    public static void showURL(String str) {
        if (useZhichi) {
            SobotHelper.showURL(str);
        } else {
            AIHelpSupport.showUrl(str);
        }
    }

    public static void setVIP(String str, String str2, HashMap map) {
        AIHelpSupport.updateUserInfo(new UserConfig.Builder().setUserId(str2).setUserName(str).setSyncCrmInfo(true).setCustomData(new JSONObject(map).toString()).build());
    }

    public static void setNetCheckTarget(String str) {
        AIHelpSupport.setNetworkCheckHostAddress(str, new OnNetworkCheckResultCallback() { // from class: net.aihelp.chatservice.ElvaChatServiceHelper$$ExternalSyntheticLambda1
            @Override // net.aihelp.ui.listener.OnNetworkCheckResultCallback
            public final void onNetworkCheckResult(String str2) {
                ElvaChatServiceHelper.onNetCheckFinish(str2);
            }
        });
    }

    public static void registerUploadLogTriggeredCallback() {
        if (useZhichi) {
            return;
        }
        AIHelpSupport.setOnSpecificFormSubmittedCallback(new OnSpecificFormSubmittedCallback() { // from class: net.aihelp.chatservice.ElvaChatServiceHelper$$ExternalSyntheticLambda0
            @Override // net.aihelp.ui.listener.OnSpecificFormSubmittedCallback
            public final void onFormSubmitted() {
                ElvaChatServiceHelper.onUploadLogTriggered();
            }
        });
    }

    public static void uploadLogFromPath(String str) {
        AIHelpSupport.setUploadLogPath(str);
    }

    private static void saveKeyValueToSp(Context context, String str, boolean z) {
        SharedPreferences.Editor editorEdit = context.getApplicationContext().getSharedPreferences(ELVA_PREF_NAME, 0).edit();
        editorEdit.putBoolean(str, z);
        editorEdit.apply();
    }

    private static boolean getElvaSwitch(Context context, String str) {
        return context.getApplicationContext().getSharedPreferences(ELVA_PREF_NAME, 0).getBoolean(str, false);
    }
}
