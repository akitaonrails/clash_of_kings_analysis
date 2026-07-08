package com.sobot.web;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import com.appcoins.sdk.billing.analytics.AnalyticsSuperLabels;
import com.sobot.web.activity.SobotWebViewActivity;
import com.sobot.web.callback.SobotResultBlock;
import com.sobot.web.callback.SobotResultCode;
import com.sobot.web.http.HttpClient;
import com.sobot.web.model.SobotConfigBuilder;
import com.sobot.web.model.SobotWebConfig;
import com.sobot.web.model.StringResultCallBack;
import com.sobot.web.service.SobotPollingService;
import com.sobot.web.utils.CommonUtils;
import com.sobot.web.utils.SharedPreferencesUtil;
import com.sobot.web.utils.StringUtils;
import com.sobot.web.utils.ZhiChiConstant;
import java.util.HashMap;
import java.util.Map;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
public class SobotWebApi {
    private static final String TAG = "SobotWebApi";
    private static final String VERSION = "1.0.0";
    private static boolean isPollingServiceRunning = false;

    public static void initWithApiKey(Context context, String str, String str2, String str3, SobotResultBlock sobotResultBlock) {
        if (!StringUtils.isNoEmpty(str)) {
            if (sobotResultBlock != null) {
                sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请输入公司id", null);
                return;
            }
            return;
        }
        ZhiChiConfig.SOBOT_COMPANYID = str;
        SharedPreferencesUtil.saveCompanyId(context, str);
        if (StringUtils.isNoEmpty(str2)) {
            ZhiChiConfig.SOBOT_DOMAIN = str2;
            SharedPreferencesUtil.saveStringData(context, ZhiChiConstant.SOBOT_HOST, str2);
        }
        if (StringUtils.isNoEmpty(str3)) {
            SharedPreferencesUtil.saveStringData(context, ZhiChiConstant.SOBOT_LANGUAGE, str3);
        }
        if (sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_SUCCEEDED, "初始化成功", null);
        }
    }

    public static void updateSDKLanguage(Context context, String str, SobotResultBlock sobotResultBlock) {
        if (!StringUtils.isNoEmpty(str)) {
            if (sobotResultBlock != null) {
                sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "未设置语言", null);
            }
        } else {
            SharedPreferencesUtil.saveStringData(context, ZhiChiConstant.SOBOT_LANGUAGE, str);
            if (sobotResultBlock != null) {
                sobotResultBlock.resultBolok(SobotResultCode.CODE_SUCCEEDED, "设置用户语言成功", null);
            }
        }
    }

    public static void showConversation(Activity activity, Map<String, Object> map, SobotWebConfig sobotWebConfig, SobotResultBlock sobotResultBlock) {
        Map map2 = map;
        if (map == null) {
            map2 = new HashMap();
        }
        if (!map2.containsKey("companyId")) {
            String companyId = SharedPreferencesUtil.getCompanyId(activity, "");
            if (StringUtils.isNoEmpty(companyId)) {
                map2.put("companyId", companyId);
            } else if (sobotResultBlock != null) {
                sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入companyId", null);
                return;
            }
        }
        map2.put("sysnum", SharedPreferencesUtil.getCompanyId(activity, ""));
        if (!map2.containsKey(AnalyticsSuperLabels.LANGUAGE)) {
            map2.put(AnalyticsSuperLabels.LANGUAGE, SharedPreferencesUtil.getStringData(activity, ZhiChiConstant.SOBOT_LANGUAGE, "zh"));
        }
        startWebView(activity, CommonUtils.appendParametersToUrl(ZhiChiConfig.SOBOT_DOMAIN + ZhiChiConstant.SOBOT_CHAT_URL, map2), sobotWebConfig);
        if (sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_SUCCEEDED, "打开聊天页面", null);
        }
    }

    public static void showAllFAQSections(Activity activity, Map<String, Object> map, SobotWebConfig sobotWebConfig, SobotResultBlock sobotResultBlock) {
        Map map2 = map;
        if (map == null) {
            map2 = new HashMap();
        }
        if (!map2.containsKey("kbId") && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入知识库id", null);
            return;
        }
        if (!map2.containsKey("companyId")) {
            String companyId = SharedPreferencesUtil.getCompanyId(activity, "");
            if (StringUtils.isNoEmpty(companyId)) {
                map2.put("companyId", companyId);
            } else if (sobotResultBlock != null) {
                sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入companyId", null);
                return;
            }
        }
        if (!map2.containsKey(AnalyticsSuperLabels.LANGUAGE)) {
            map2.put(AnalyticsSuperLabels.LANGUAGE, SharedPreferencesUtil.getStringData(activity, ZhiChiConstant.SOBOT_LANGUAGE, "zh"));
        }
        map2.put("searchFlag", 0);
        startWebView(activity, CommonUtils.appendParametersToUrl(ZhiChiConfig.SOBOT_DOMAIN + ZhiChiConstant.SOBOT_FAQ_URL, map2), sobotWebConfig);
        if (sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_SUCCEEDED, "打开FAQ成功", null);
        }
    }

    public static void showFAQSectionId(Activity activity, Map<String, Object> map, SobotWebConfig sobotWebConfig, SobotResultBlock sobotResultBlock) {
        Map map2 = map;
        if (map == null) {
            map2 = new HashMap();
        }
        if (!map2.containsKey("kbId") && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入知识库id", null);
            return;
        }
        if (!map2.containsKey("companyId")) {
            String companyId = SharedPreferencesUtil.getCompanyId(activity, "");
            if (StringUtils.isNoEmpty(companyId)) {
                map2.put("companyId", companyId);
            } else if (sobotResultBlock != null) {
                sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入companyId", null);
                return;
            }
        }
        if (!map2.containsKey("typeId") && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入分类id", null);
            return;
        }
        if (!map2.containsKey(AnalyticsSuperLabels.LANGUAGE)) {
            map2.put(AnalyticsSuperLabels.LANGUAGE, SharedPreferencesUtil.getStringData(activity, ZhiChiConstant.SOBOT_LANGUAGE, "zh"));
        }
        map2.put("searchFlag", 1);
        startWebView(activity, CommonUtils.appendParametersToUrl(ZhiChiConfig.SOBOT_DOMAIN + ZhiChiConstant.SOBOT_FAQ_URL, map2), sobotWebConfig);
        if (sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_SUCCEEDED, "打开FAQ成功", null);
        }
    }

    public static void showSingleFAQ(Activity activity, Map<String, Object> map, SobotWebConfig sobotWebConfig, SobotResultBlock sobotResultBlock) {
        Map map2 = map;
        if (map == null) {
            map2 = new HashMap();
        }
        if (!map2.containsKey("kbId") && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入知识库id", null);
            return;
        }
        if (!map2.containsKey("companyId")) {
            String companyId = SharedPreferencesUtil.getCompanyId(activity, "");
            if (StringUtils.isNoEmpty(companyId)) {
                map2.put("companyId", companyId);
            } else if (sobotResultBlock != null) {
                sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入companyId", null);
                return;
            }
        }
        if (!map2.containsKey("faqId") && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入faqId", null);
            return;
        }
        if (!map2.containsKey(AnalyticsSuperLabels.LANGUAGE)) {
            map2.put(AnalyticsSuperLabels.LANGUAGE, SharedPreferencesUtil.getStringData(activity, ZhiChiConstant.SOBOT_LANGUAGE, "zh"));
        }
        map2.put("searchFlag", 2);
        startWebView(activity, CommonUtils.appendParametersToUrl(ZhiChiConfig.SOBOT_DOMAIN + ZhiChiConstant.SOBOT_FAQ_URL, map2), sobotWebConfig);
        if (sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_SUCCEEDED, "打开FAQ成功", null);
        }
    }

    public static void showConversation(Activity activity, SobotConfigBuilder sobotConfigBuilder, SobotWebConfig sobotWebConfig) {
        String stringData = SharedPreferencesUtil.getStringData(activity, ZhiChiConstant.SOBOT_LANGUAGE, "zh");
        boolean zContains = (ZhiChiConfig.SOBOT_DOMAIN + ZhiChiConstant.SOBOT_CHAT_URL).contains("?");
        StringBuilder sb = new StringBuilder();
        sb.append(zContains ? "&" : "?");
        sb.append("language=");
        sb.append(stringData);
        String strAppendConfigParametersToUrl = ZhiChiConfig.SOBOT_DOMAIN + ZhiChiConstant.SOBOT_CHAT_URL + sb.toString();
        if (sobotConfigBuilder != null) {
            strAppendConfigParametersToUrl = CommonUtils.appendConfigParametersToUrl(strAppendConfigParametersToUrl, sobotConfigBuilder);
        }
        startWebView(activity, strAppendConfigParametersToUrl, sobotWebConfig);
    }

    public static void showFAQSectionId(Activity activity, String str, String str2, String str3, SobotConfigBuilder sobotConfigBuilder, SobotResultBlock sobotResultBlock) {
        if (StringUtils.isEmpty(str) && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入知识库id", null);
            return;
        }
        if (StringUtils.isEmpty(str2) && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入companyId", null);
            return;
        }
        if (StringUtils.isEmpty(str3) && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入分类id", null);
            return;
        }
        String stringData = SharedPreferencesUtil.getStringData(activity, ZhiChiConstant.SOBOT_LANGUAGE, "zh");
        boolean zContains = (ZhiChiConfig.SOBOT_DOMAIN + ZhiChiConstant.SOBOT_FAQ_URL).contains("?");
        StringBuilder sb = new StringBuilder();
        sb.append(zContains ? "&" : "?");
        sb.append("kbId=");
        sb.append(str);
        String str4 = (sb.toString() + "&typeId=" + str3) + "&companyId=" + str2;
        if (StringUtils.isNoEmpty(stringData)) {
            str4 = "&language=" + stringData;
        }
        startWebView(activity, CommonUtils.appendConfigParametersToUrl(ZhiChiConfig.SOBOT_DOMAIN + ZhiChiConstant.SOBOT_FAQ_URL + (str4 + "&searchFlag=1"), sobotConfigBuilder));
        if (sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_SUCCEEDED, "打开FAQ成功", null);
        }
    }

    public static void showSingleFAQ(Activity activity, String str, String str2, String str3, SobotConfigBuilder sobotConfigBuilder, SobotResultBlock sobotResultBlock) {
        if (StringUtils.isEmpty(str) && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入知识库id", null);
            return;
        }
        if (StringUtils.isEmpty(str2) && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入companyId", null);
            return;
        }
        if (StringUtils.isEmpty(str3) && sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_FAILED, "请传入faqId", null);
            return;
        }
        String stringData = SharedPreferencesUtil.getStringData(activity, ZhiChiConstant.SOBOT_LANGUAGE, "zh");
        boolean zContains = (ZhiChiConfig.SOBOT_DOMAIN + ZhiChiConstant.SOBOT_FAQ_URL).contains("?");
        StringBuilder sb = new StringBuilder();
        sb.append(zContains ? "&" : "?");
        sb.append("kbId=");
        sb.append(str);
        String str4 = (sb.toString() + "&faqId=" + str3) + "&companyId=" + str2;
        if (StringUtils.isNoEmpty(stringData)) {
            str4 = "&language=" + stringData;
        }
        startWebView(activity, CommonUtils.appendConfigParametersToUrl(ZhiChiConfig.SOBOT_DOMAIN + ZhiChiConstant.SOBOT_FAQ_URL + (str4 + "&searchFlag=2"), sobotConfigBuilder));
        if (sobotResultBlock != null) {
            sobotResultBlock.resultBolok(SobotResultCode.CODE_SUCCEEDED, "打开FAQ成功", null);
        }
    }

    public static void getUnreadMessageCount(Context context, String str, final StringResultCallBack<Integer> stringResultCallBack) {
        String stringData = SharedPreferencesUtil.getStringData(context, ZhiChiConstant.SOBOT_HOST, ZhiChiConfig.SOBOT_DOMAIN);
        String companyId = SharedPreferencesUtil.getCompanyId(context, "");
        String stringData2 = SharedPreferencesUtil.getStringData(context, ZhiChiConstant.SOBOT_LANGUAGE, "zh");
        if (StringUtils.isEmpty(str)) {
            stringResultCallBack.onFailure(new Exception(), "未设置partnerId");
            return;
        }
        if (StringUtils.isEmpty(companyId)) {
            companyId = SharedPreferencesUtil.getCompanyId(context, "");
        }
        String str2 = companyId;
        if (StringUtils.isEmpty(str2)) {
            stringResultCallBack.onFailure(new Exception(), "未设置appkey,请初始化appkey");
            return;
        }
        HashMap map = new HashMap();
        map.put("companyId", str2);
        map.put("partnerId", str);
        HttpClient.getInstance().post(stringData + ZhiChiConstant.SOBOT_OFFLINE_MSG_URL, map, str2, str, stringData2, new HttpClient.Callback() { // from class: com.sobot.web.SobotWebApi.1
            @Override // com.sobot.web.http.HttpClient.Callback
            public void onSuccess(String str3) {
                try {
                    stringResultCallBack.onSuccess(Integer.valueOf(new JSONObject(str3).optInt("size", 0)));
                } catch (JSONException unused) {
                    stringResultCallBack.onFailure(new Exception(), str3);
                }
            }

            @Override // com.sobot.web.http.HttpClient.Callback
            public void onFailure(String str3) {
                stringResultCallBack.onFailure(new Exception(), "请求失败");
            }
        });
    }

    public static void startPollUnreadCount(Context context, String str) {
        if (StringUtils.isEmpty(str) || isPollingServiceRunning) {
            return;
        }
        isPollingServiceRunning = true;
        Intent intent = new Intent(context, (Class<?>) SobotPollingService.class);
        intent.putExtra("partnerId", str);
        context.startService(intent);
    }

    public static void stopPollUnreadCount(Context context) {
        isPollingServiceRunning = false;
        context.stopService(new Intent(context, (Class<?>) SobotPollingService.class));
    }

    public static String getVersion() {
        return VERSION;
    }

    public static void startWebView(Activity activity, String str) {
        startWebView(activity, str, (SobotWebConfig) null);
    }

    public static void startWebView(Context context, String str) {
        startWebView(context, str, (SobotWebConfig) null);
    }

    public static void startWebView(Activity activity, String str, SobotWebConfig sobotWebConfig) {
        Intent intent = new Intent(activity, (Class<?>) SobotWebViewActivity.class);
        intent.putExtra("url", str);
        if (sobotWebConfig != null) {
            Bundle bundle = new Bundle();
            bundle.putBoolean("showNav", sobotWebConfig.isShowNav);
            bundle.putInt("navBgColor", sobotWebConfig.navBgColor);
            bundle.putInt("navTextColor", sobotWebConfig.navTextColor);
            bundle.putBoolean("showBottomBar", sobotWebConfig.isShowBottomBar);
            bundle.putInt("bottomBarBgColor", sobotWebConfig.bottomBarBgColor);
            bundle.putInt("bottomBarTextColor", sobotWebConfig.bottomBarTextColor);
            intent.putExtra("config", bundle);
        }
        activity.startActivity(intent);
    }

    public static void startWebView(Context context, String str, SobotWebConfig sobotWebConfig) {
        Intent intent = new Intent(context, (Class<?>) SobotWebViewActivity.class);
        intent.putExtra("url", str);
        if (sobotWebConfig != null) {
            Bundle bundle = new Bundle();
            bundle.putBoolean("showNav", sobotWebConfig.isShowNav);
            bundle.putInt("navBgColor", sobotWebConfig.navBgColor);
            bundle.putInt("navTextColor", sobotWebConfig.navTextColor);
            bundle.putBoolean("showBottomBar", sobotWebConfig.isShowBottomBar);
            bundle.putInt("bottomBarBgColor", sobotWebConfig.bottomBarBgColor);
            bundle.putInt("bottomBarTextColor", sobotWebConfig.bottomBarTextColor);
            intent.putExtra("config", bundle);
        }
        context.startActivity(intent);
    }
}
