package net.sobot;

import android.app.Activity;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.IntentFilter;
import android.content.pm.PackageManager;
import android.content.res.Resources;
import android.os.Build;
import android.text.TextUtils;
import android.util.Log;
import android.widget.Toast;
import com.appcoins.sdk.billing.analytics.AnalyticsSuperLabels;
import com.facebook.internal.NativeProtocol;
import com.naver.glink.android.sdk.ChannelCodes;
import com.sobot.web.SobotWebApi;
import com.sobot.web.callback.SobotResultBlock;
import com.sobot.web.callback.SobotResultCode;
import com.sobot.web.model.SobotConfigBuilder;
import com.sobot.web.model.SobotWebConfig;
import com.sobot.web.utils.StringUtils;
import com.sobot.web.utils.ZhiChiConstant;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import net.aihelp.chatservice.Constants;
import net.aihelp.chatservice.ElvaChatServiceHelper;
import org.hcg.stac.empire.publish.IPublishChannel;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class SobotHelper {
    private static final String TAG = "SobotHelper";
    private static SobotWebConfig config = null;
    private static SobotConfigBuilder configBuilder = null;
    private static String currentLanguage = "";
    private static List<String> supportLanguages;

    public static void onDestroy() {
    }

    public static void setEvaluateStar(int i) {
    }

    public static void showQACommunity(String str, String str2) {
    }

    public static void showURL(String str) {
    }

    public static void showVIPChat(String str, String str2) {
    }

    public static void useDevice() {
    }

    static {
        ArrayList arrayList = new ArrayList();
        supportLanguages = arrayList;
        arrayList.add("zh-Hans");
        supportLanguages.add("zh-Hant");
        supportLanguages.add("en");
        supportLanguages.add("ar");
        supportLanguages.add(ChannelCodes.KOREAN);
        supportLanguages.add(ChannelCodes.JAPANESE);
        supportLanguages.add(ChannelCodes.THAI);
        supportLanguages.add(ChannelCodes.RUSSIAN);
        supportLanguages.add(ChannelCodes.GERMAN);
        supportLanguages.add("fr");
        supportLanguages.add(ChannelCodes.TURKISH);
        supportLanguages.add(ChannelCodes.ITALIAN);
        supportLanguages.add("id");
        supportLanguages.add(ChannelCodes.PORTUGUESE);
        supportLanguages.add(ChannelCodes.SPANISH);
        supportLanguages.add("ms");
        supportLanguages.add("pl");
        supportLanguages.add(ChannelCodes.VIETNAMESE);
        supportLanguages.add("nl");
        config = new SobotWebConfig().setShowNav(false).setShowBottomBar(false).setNavBgColor(-14575885).setNavTextColor(-1).setBottomBarBgColor(-2039584).setBottomBarTextColor(-12434878);
        configBuilder = new SobotConfigBuilder();
    }

    public static void initSobotApi(Activity activity, String str, String str2, String str3, BroadcastReceiver broadcastReceiver) {
        Log.d(TAG, "initSobotApi:companyId" + str + "\n domain:" + str2 + "\n language:" + str3);
        if (isBeta(activity)) {
            config.setShowBottomBar(true);
        } else {
            config.setShowBottomBar(false);
        }
        currentLanguage = str3;
        if (activity != null) {
            SobotWebApi.initWithApiKey(activity, str, str2, str3, new SobotResultBlock() { // from class: net.sobot.SobotHelper.1
                @Override // com.sobot.web.callback.SobotResultBlock
                public void resultBolok(SobotResultCode sobotResultCode, String str4, Object obj) {
                    Log.d(SobotHelper.TAG, "onSobotInitialized code:" + sobotResultCode + " msg:" + str4);
                    ElvaChatServiceHelper.onInitState(0);
                }
            });
            if (Build.VERSION.SDK_INT >= 26) {
                activity.registerReceiver(broadcastReceiver, new IntentFilter(ZhiChiConstant.SOBOT_ACTION_UNREAD_COUNT), 2);
            } else {
                activity.registerReceiver(broadcastReceiver, new IntentFilter(ZhiChiConstant.SOBOT_ACTION_UNREAD_COUNT));
            }
        }
    }

    public static void showSobotChatServiceFrom2dx(Activity activity, String str, String str2, String str3, String str4, int i, String str5, int i2) {
        Log.d(TAG, "showSobotChatServiceFrom2dx:npcName" + str + "\n userName:" + str2 + "\n uid:" + str3 + "\n parseId:" + str4 + "\n serverId:" + i + "\n showConversationFlag:" + str5);
        showSobotChatServiceFrom2dx(activity, str, str2, str3, str4, i, str5, i2, null);
    }

    public static void showSobotChatServiceFrom2dx(Activity activity, String str, String str2, String str3, String str4, int i, String str5, int i2, HashMap map) {
        Log.d(TAG, "showSobotChatServiceFrom2dx:npcName" + str + "\n userName:" + str2 + "\n uid:" + str3 + "\n parseId:" + str4 + "\n serverId:" + i + "\n showConversationFlag:" + str5 + "\n customData:" + map);
        setUserId(str3);
        setUserName(str2);
        setServerId(i);
        if (map != null && !map.isEmpty()) {
            upDateCustomData(new JSONObject(map), getUserTag(map));
        }
        showConversation(activity, str3, i, i2, map);
    }

    public static void showSobotChatServiceOPFrom2dx(Activity activity, String str, String str2, String str3, String str4, int i, String str5, HashMap map, int i2, int i3) {
        Log.d(TAG, "showSobotChatServiceFrom2dx:npcName" + str + "\n userName:" + str2 + "\n uid:" + str3 + "\n parseId:" + str4 + "\n serverId:" + i + "\n showConversationFlag:" + str5 + "\n customData:" + map + " \n defaultTabIndex:" + i2 + " \n channelId:" + i3);
        setUserId(str3);
        setUserName(str2);
        showSobotChatServiceFrom2dx(activity, str, str2, str3, str4, i, str5, i3, map);
    }

    public static void showFAQ(Activity activity, String str, String str2, String str3, String str4) {
        Log.d(TAG, "showFAQ:faqId" + str);
        if (activity != null) {
            HashMap map = new HashMap();
            map.put("kbId", str2);
            map.put("companyId", str3);
            map.put("faqId", str);
            if (ChannelCodes.CHINESE_SIMPLIFIED.equals(str4)) {
                str4 = "zh-Hans";
            }
            if (ChannelCodes.CHINESE_TRADITIONAL.equals(str4)) {
                str4 = "zh-Hant";
            }
            if (str4.contains("english") || str4.startsWith("en-") || str4.startsWith("en_")) {
                str4 = "en";
            }
            if (isSupportLanguage(str4)) {
                map.put(AnalyticsSuperLabels.LANGUAGE, str4);
            }
            SobotWebApi.showSingleFAQ(activity, map, config, null);
        }
    }

    public static void showFAQ(Activity activity, String str, String str2, String str3, String str4, HashMap map) {
        Log.d(TAG, "showFAQ:faqId" + str + "\n customData:" + map);
        upDateCustomData(new JSONObject(map), getUserTag(map));
        showFAQ(activity, str, str2, str3, str4);
    }

    public static void showFAQList(Activity activity, String str, String str2) {
        Log.d(TAG, "showFAQList:kbId" + str + "\n companyId:" + str2);
        if (activity != null) {
            HashMap map = new HashMap();
            if (StringUtils.isNoEmpty(str)) {
                map.put("kbId", str);
                map.put("companyId", str2);
                map.put("top_bar_flag", 1);
                SobotWebApi.showAllFAQSections(activity, map, config, null);
                return;
            }
            Toast.makeText(activity, "kbId不能为空", 0).show();
        }
    }

    public static void showFAQList(Activity activity, String str, String str2, HashMap map) {
        Log.d(TAG, "showFAQList:kbId" + str + "\n companyId:" + str2 + "\n customData:" + map);
        if (activity != null) {
            if (map != null && !map.isEmpty()) {
                upDateCustomData(new JSONObject(map), getUserTag(map));
            }
            showFAQList(activity, str, str2);
        }
    }

    public static void showFAQList(Activity activity, String str, String str2, String str3, String str4) {
        Log.d(TAG, "showFAQList:kbId" + str + "\n companyId:" + str2 + "\n userName:" + str3 + "\n uid:" + str4);
        if (activity != null) {
            setUserName(str3);
            setUserId(str4);
            showFAQList(activity, str, str2);
        }
    }

    private static void upDateCustomData(JSONObject jSONObject, String str) {
        if (jSONObject == null) {
            return;
        }
        HashMap map = new HashMap();
        map.put("userTag", str);
        map.put("customData", jSONObject.toString());
        String strOptString = jSONObject.optString("showVIPChatFlag");
        String strOptString2 = jSONObject.optString("vipTags");
        if ("1".equals(strOptString)) {
            configBuilder.setIs_vip("1");
            configBuilder.setVip_level(getPaidLevel(jSONObject));
        } else {
            configBuilder.setIs_vip("0");
            configBuilder.setVip_level(strOptString2);
        }
        configBuilder.setParams(map);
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

    public static void setUserId(String str) {
        configBuilder.setPartnerid(str);
    }

    public static void setUserName(String str) {
        configBuilder.setUname(str);
    }

    public static void showConversation(Activity activity, String str, int i, int i2) {
        Log.d(TAG, "showConversation:partnerId" + str + "\n serverId:" + i + "\n channelid:" + i2);
        if (activity != null) {
            setUserId(str);
            setServerId(i);
            HashMap map = new HashMap();
            map.put("partnerId", str);
            map.put("uname", configBuilder.getUname());
            map.put("serverid", Integer.valueOf(i));
            SobotConfigBuilder sobotConfigBuilder = configBuilder;
            map.put("is_vip", Integer.valueOf(sobotConfigBuilder == null ? 0 : Integer.parseInt(sobotConfigBuilder.getIs_vip())));
            SobotConfigBuilder sobotConfigBuilder2 = configBuilder;
            String vip_level = "";
            map.put("vip_level", sobotConfigBuilder2 == null ? "" : sobotConfigBuilder2.getVip_level());
            map.put("channelid", Integer.valueOf(i2));
            map.put("locale", currentLanguage);
            map.put("type", 3);
            JSONObject jSONObject = new JSONObject();
            try {
                String packageName = activity.getPackageName();
                jSONObject.put(Constants.APP_SOBOT_PACKAGE_NAME_TOKEN, packageName);
                jSONObject.put(Constants.APP_SOBOT_DEVICE_MODEL_TOKEN, Build.MODEL);
                jSONObject.put(Constants.APP_SOBOT_LOCALE_TOKEN, getSystemCountry());
                jSONObject.put(Constants.APP_SOBOT_APP_SERVER_ID_TOKEN, i);
                jSONObject.put(Constants.APP_SOBOT_APP_VERSION_NAME_TOKEN, getVersionName(activity, packageName));
                jSONObject.put(Constants.APP_SOBOT_PLATFORM_TOKEN, "Android");
                SobotConfigBuilder sobotConfigBuilder3 = configBuilder;
                if (sobotConfigBuilder3 != null && TextUtils.isEmpty(sobotConfigBuilder3.getVip_level())) {
                    vip_level = configBuilder.getVip_level();
                }
                jSONObject.put(Constants.APP_SOBOT_FIELD_PAID_LEVEL_TOKEN, vip_level);
            } catch (Exception e) {
                Log.d(TAG, "showConversation :set params Exception:" + e.getMessage());
            }
            try {
                map.put("customer_fields", URLEncoder.encode(jSONObject.toString(), "UTF-8"));
            } catch (UnsupportedEncodingException unused) {
            }
            SobotWebApi.showConversation(activity, map, config, new SobotResultBlock() { // from class: net.sobot.SobotHelper.2
                @Override // com.sobot.web.callback.SobotResultBlock
                public void resultBolok(SobotResultCode sobotResultCode, String str2, Object obj) {
                }
            });
        }
    }

    public static void showConversation(Activity activity, String str, int i, int i2, HashMap map) {
        String strEncode;
        String strEncode2 = "";
        if (activity != null) {
            setUserId(str);
            setServerId(i);
            upDateCustomData(new JSONObject(map), getUserTag(map));
            HashMap map2 = new HashMap();
            map2.put("partnerid", str);
            try {
                SobotConfigBuilder sobotConfigBuilder = configBuilder;
                map2.put("uname", URLEncoder.encode(sobotConfigBuilder == null ? "" : sobotConfigBuilder.getUname(), "UTF-8"));
            } catch (UnsupportedEncodingException unused) {
            }
            map2.put("channelid", Integer.valueOf(i2));
            map2.put("locale", currentLanguage);
            map2.put("serverid", Integer.valueOf(i));
            SobotConfigBuilder sobotConfigBuilder2 = configBuilder;
            map2.put("is_vip", Integer.valueOf(sobotConfigBuilder2 == null ? 0 : Integer.parseInt(sobotConfigBuilder2.getIs_vip())));
            SobotConfigBuilder sobotConfigBuilder3 = configBuilder;
            map2.put("vip_level", sobotConfigBuilder3 == null ? "" : sobotConfigBuilder3.getVip_level());
            map2.put("remark", getUserTag(map));
            map2.put("type", 3);
            JSONObject jSONObject = new JSONObject();
            try {
                String packageName = activity.getPackageName();
                jSONObject.put(Constants.APP_SOBOT_PACKAGE_NAME_TOKEN, packageName);
                jSONObject.put(Constants.APP_SOBOT_DEVICE_MODEL_TOKEN, Build.MODEL);
                jSONObject.put(Constants.APP_SOBOT_LOCALE_TOKEN, getSystemCountry());
                jSONObject.put(Constants.APP_SOBOT_APP_SERVER_ID_TOKEN, i);
                jSONObject.put(Constants.APP_SOBOT_APP_VERSION_NAME_TOKEN, getVersionName(activity, packageName));
                jSONObject.put(Constants.APP_SOBOT_PLATFORM_TOKEN, "Android");
                SobotConfigBuilder sobotConfigBuilder4 = configBuilder;
                jSONObject.put(Constants.APP_SOBOT_FIELD_PAID_LEVEL_TOKEN, (sobotConfigBuilder4 == null || TextUtils.isEmpty(sobotConfigBuilder4.getVip_level())) ? getPaidLevel(map) : configBuilder.getVip_level());
            } catch (Exception e) {
                Log.d(TAG, "showConversation :set params Exception:" + e.getMessage());
            }
            String string = new JSONObject(map).toString();
            try {
                strEncode = URLEncoder.encode(jSONObject.toString(), "UTF-8");
            } catch (UnsupportedEncodingException e2) {
                e = e2;
                strEncode = "";
            }
            try {
                strEncode2 = URLEncoder.encode(string, "UTF-8");
            } catch (UnsupportedEncodingException e3) {
                e = e3;
                Log.d(TAG, "showConversation failed", e);
            }
            map2.put("customer_fields", strEncode);
            map2.put("elexdata", strEncode2);
            JSONObject jSONObject2 = new JSONObject();
            try {
                jSONObject2.put("elexdata", string);
                try {
                    map2.put(NativeProtocol.WEB_DIALOG_PARAMS, URLEncoder.encode(jSONObject2.toString(), "UTF-8"));
                    SobotWebApi.showConversation(activity, map2, config, new SobotResultBlock() { // from class: net.sobot.SobotHelper.3
                        @Override // com.sobot.web.callback.SobotResultBlock
                        public void resultBolok(SobotResultCode sobotResultCode, String str2, Object obj) {
                        }
                    });
                } catch (UnsupportedEncodingException e4) {
                    throw new RuntimeException(e4);
                }
            } catch (JSONException e5) {
                throw new RuntimeException(e5);
            }
        }
    }

    public static void updateSobotSDKLanguage(Activity activity, String str) {
        Log.d(TAG, "updateSobotSDKLanguage:language" + str);
        if (activity != null) {
            SobotWebApi.updateSDKLanguage(activity, str, null);
        }
    }

    public static void startPollUnreadCount(Activity activity, String str) {
        Log.d(TAG, "startPollUnreadCount:partnerId" + str);
        if (activity != null) {
            SobotWebApi.startPollUnreadCount(activity, str);
        }
    }

    public static void showFAQSection(Activity activity, String str, String str2, String str3) {
        Log.d(TAG, "showFAQSection:kbId" + str + "\n companyId:" + str2 + "\n typeId:" + str3);
        if (activity != null) {
            HashMap map = new HashMap();
            if (StringUtils.isNoEmpty(str)) {
                map.put("kbId", str);
                map.put("companyId", str2);
                map.put("top_bar_flag", 1);
                map.put("typeId", str3);
                SobotWebApi.showFAQSectionId(activity, map, config, null);
                return;
            }
            Toast.makeText(activity, "kbId不能为空", 0).show();
        }
    }

    public static void showFAQSection(Activity activity, String str, String str2, String str3, HashMap map) {
        Log.d(TAG, "showFAQSection:kbId" + str + "\n companyId:" + str2 + "\n typeId:" + str3 + "\n customData:" + map);
        upDateCustomData(new JSONObject(map), getUserTag(map));
        showFAQSection(activity, str, str2, str3);
    }

    public static void setVIP(String str, String str2, HashMap map) {
        Log.d(TAG, "setVIP:name" + str + "\n uid:" + str2 + "\n customData:" + map);
        configBuilder.setUname(str);
        configBuilder.setPartnerid(str2);
        if (configBuilder.getParams() != null) {
            configBuilder.getParams().putAll(map);
        } else {
            configBuilder.setParams(map);
        }
    }

    public static void setServerId(int i) {
        if (configBuilder.getParams() != null) {
            configBuilder.getParams().put("serverId", String.valueOf(i));
            return;
        }
        HashMap map = new HashMap();
        map.put("serverId", String.valueOf(i));
        configBuilder.setParams(map);
    }

    public static void registerDeviceToken(String str, boolean z) {
        Log.d(TAG, "registerDeviceToken:deviceToken" + str + "\n isVip:" + z);
        configBuilder.setIs_vip(z ? "1" : "0");
    }

    public static void showElvaChatServiceOPFrom2dx(Activity activity, String str, String str2, String str3, String str4, int i, String str5, HashMap map, int i2) {
        showElvaChatServiceOPFrom2dx(activity, str, str2, str3, str4, i, str5, map, 0, i2);
    }

    public static void showElvaChatServiceOPFrom2dx(Activity activity, String str, String str2, String str3, String str4, int i, String str5, HashMap map, int i2, int i3) {
        setUserId(str3);
        setUserName(str2);
        setServerId(i);
        if (map != null && !map.isEmpty()) {
            upDateCustomData(new JSONObject(map), getUserTag(map));
        }
        showConversation(activity, str3, i, i3, map);
    }

    private static boolean isSupportLanguage(String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        return supportLanguages.contains(str);
    }

    private static String getSystemCountry() {
        Locale locale;
        if (Build.VERSION.SDK_INT >= 24) {
            locale = Locale.getDefault();
            if (locale == null || TextUtils.isEmpty(locale.getCountry())) {
                locale = Resources.getSystem().getConfiguration().getLocales().get(0);
            }
        } else {
            locale = Locale.getDefault();
        }
        return locale == null ? "" : locale.getCountry();
    }

    private static String getVersionName(Context context, String str) {
        if (TextUtils.isEmpty(str)) {
            return "";
        }
        try {
            return context.getPackageManager().getPackageInfo(str, 16384).versionName;
        } catch (PackageManager.NameNotFoundException e) {
            e.printStackTrace();
            return "";
        }
    }

    private static String getPaidLevel(HashMap map) {
        if (map != null && map.containsKey("vipTags")) {
            return String.valueOf(map.get("vipTags"));
        }
        JSONObject jSONObject = new JSONObject(map);
        if (jSONObject.has("hs-tags")) {
            return getPaidLevelFromHsTag(jSONObject.optJSONArray("hs-tags"));
        }
        return "";
    }

    private static String getPaidLevel(JSONObject jSONObject) {
        if (jSONObject != null && jSONObject.has("vipTags")) {
            return jSONObject.optString("vipTags");
        }
        if (jSONObject.has("hs-tags")) {
            return getPaidLevelFromHsTag(jSONObject.optJSONArray("hs-tags"));
        }
        return "";
    }

    private static boolean isBeta(Context context) {
        return (context == null || TextUtils.isEmpty(context.getPackageName()) || !context.getPackageName().endsWith(IPublishChannel.PUBLISH_BETA)) ? false : true;
    }

    private static String getPaidLevelFromHsTag(JSONArray jSONArray) {
        if (jSONArray == null) {
            return "";
        }
        for (int i = 0; i < jSONArray.length(); i++) {
            String strOptString = jSONArray.optString(i, "");
            if (strOptString != null && (strOptString.startsWith("paid") || "whale".equalsIgnoreCase(strOptString))) {
                return strOptString;
            }
        }
        return "";
    }
}
