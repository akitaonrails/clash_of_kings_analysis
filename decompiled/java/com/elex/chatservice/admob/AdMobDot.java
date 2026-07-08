package com.elex.chatservice.admob;

import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class AdMobDot {
    private static final String DOT_TAG = "ECGGoogleAds";
    private static String TAG = "AdMobDot";

    public static void adMobInit(String str) {
        try {
            if (SwitchManager.isDisable(Constant.AD_MOB_DOT)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("googleAdsTag", "GoogleAdsRequestCostTime");
            jSONObject.put("unitId", str);
            jSONObject.put("requestResult", 0);
            adMobDot(jSONObject);
        } catch (JSONException e) {
            SDKLog.e(TAG, "adMobInit err:", e);
        }
    }

    public static void adMobIniResult(String str, boolean z, long j, int i) {
        try {
            if (SwitchManager.isDisable(Constant.AD_MOB_DOT)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("googleAdsTag", "GoogleAdsRequestCostTime");
            jSONObject.put("unitId", str);
            jSONObject.put("costTime", j);
            jSONObject.put("requestResult", z ? 1 : 2);
            jSONObject.put("errorCode", i);
            adMobDot(jSONObject);
        } catch (JSONException e) {
            SDKLog.e(TAG, "adMobIniResult err:", e);
        }
    }

    public static void adMobPlay(String str) {
        try {
            if (SwitchManager.isDisable(Constant.AD_MOB_DOT)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("googleAdsTag", "GoogleAdsPlay");
            jSONObject.put("unitId", str);
            jSONObject.put("playResult", 0);
            adMobDot(jSONObject);
        } catch (JSONException e) {
            SDKLog.e(TAG, "adMobPlay err:", e);
        }
    }

    public static void adMobPlayResult(String str, boolean z, int i) {
        try {
            if (SwitchManager.isDisable(Constant.AD_MOB_DOT)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("googleAdsTag", "GoogleAdsPlay");
            jSONObject.put("unitId", str);
            jSONObject.put("playResult", z ? 1 : i == -1 ? 2 : 3);
            jSONObject.put("error", i + "");
            adMobDot(jSONObject);
        } catch (JSONException e) {
            SDKLog.e(TAG, "adMobPlayResult err:", e);
        }
    }

    private static void adMobDot(JSONObject jSONObject) {
        String string = jSONObject.toString();
        SDKLog.d(TAG, "adMob dot result:" + string);
        JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{DOT_TAG, string});
    }
}
