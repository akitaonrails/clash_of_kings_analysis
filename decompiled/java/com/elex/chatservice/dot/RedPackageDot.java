package com.elex.chatservice.dot;

import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.model.RedPackagePayItem;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.google.firebase.analytics.FirebaseAnalytics;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageDot {
    private static final String DOT_TAG = "ECGSendRedEnvelope";
    private static String TAG = "RedPackageDot";

    public static void clickRedPackage() {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_SEND_RE_PACKAGE)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", "clickRedEnvelope");
            redEnvelopeDot(jSONObject);
        } catch (JSONException e) {
            SDKLog.e(TAG, "clickRedPackage err:", e);
        }
    }

    public static void bugRedPackage(RedPackagePayItem redPackagePayItem, int i, int i2, String str) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_BUY_RED_PACKAGE)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", "buyRedEnvelope");
            jSONObject.put("itemid", redPackagePayItem.getId());
            jSONObject.put("redPacketType", i);
            jSONObject.put("redPacketSize", i2);
            jSONObject.put("msg", str);
            redEnvelopeDot(jSONObject);
        } catch (JSONException e) {
            SDKLog.e(TAG, "bugRedPackage err:", e);
        }
    }

    public static void bugRedPackageResult(String str) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_BUY_RED_PACKAGE)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", "buyRedEnvelopeResult");
            jSONObject.put("param", str);
            redEnvelopeDot(jSONObject);
        } catch (JSONException e) {
            SDKLog.e(TAG, "bugRedPackageResult err:", e);
        }
    }

    public static void userCanBuyRedEnvelopeNum(int i) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_DETAIL)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", "sendRedEnvelopeDetail");
            jSONObject.put("userCanBuyRedEnvelopeNum", i);
            redEnvelopeDot(jSONObject);
        } catch (Exception e) {
            SDKLog.e(TAG, "userCanBuyRedEnvelopeNum err:", e);
        }
    }

    public static void sendRedEnvelopeSwitch(boolean z) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_DETAIL)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", "sendRedEnvelopeDetail");
            jSONObject.put("sendRedEnvelopeSwitch", z ? 1 : 0);
            redEnvelopeDot(jSONObject);
        } catch (Exception e) {
            SDKLog.e(TAG, "sendRedEnvelopeSwitch err:", e);
        }
    }

    public static void buyRedEnvelopeItemIdIsNull() {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_DETAIL)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", "sendRedEnvelopeDetail");
            jSONObject.put("buyRedEnvelopeItemIdIsNull", 1);
            redEnvelopeDot(jSONObject);
        } catch (Exception e) {
            SDKLog.e(TAG, "buyRedEnvelopeItemIdIsNull err:", e);
        }
    }

    public static void redEnvelopeBuyListIsNull(String str) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_DETAIL)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", "sendRedEnvelopeDetail");
            jSONObject.put("redEnvelopeBuyListIsNull", 1);
            jSONObject.put("getRedEnvelopePayData", str);
            redEnvelopeDot(jSONObject);
        } catch (Exception e) {
            SDKLog.e(TAG, "redEnvelopeBuyListIsNull err:", e);
        }
    }

    public static void buyRedEnvelopeResultIsNull(String str) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_DETAIL)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", "sendRedEnvelopeDetail");
            jSONObject.put("buyRedEnvelopeResultIsNull", 1);
            jSONObject.put("buyGoldPayCallBack", str);
            redEnvelopeDot(jSONObject);
        } catch (Exception e) {
            SDKLog.e(TAG, "buyRedEnvelopeResultIsNull err:", e);
        }
    }

    public static void clickRedEnvelopeGift() {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_SWITCH)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", "clickRedEnvelopeGift");
            redEnvelopeDot(jSONObject);
        } catch (Exception e) {
            SDKLog.e(TAG, "clickRedEnvelopeGift err:", e);
        }
    }

    public static void selectRedEnvelopeGift(RedPackagePayItem redPackagePayItem) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_SELECT)) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("event", "selectRedEnvelopeGift");
            jSONObject.put("dollar", redPackagePayItem.getDollar());
            jSONObject.put("gold_doller", redPackagePayItem.getGoldDollar());
            jSONObject.put("id", redPackagePayItem.getId());
            jSONObject.put("packetGold", redPackagePayItem.getPacketGold());
            jSONObject.put(FirebaseAnalytics.Param.PRICE, redPackagePayItem.getPrice());
            jSONObject.put("product_id", redPackagePayItem.getProductId());
            redEnvelopeDot(jSONObject);
        } catch (Exception e) {
            SDKLog.e(TAG, "clickRedEnvelopeGift err:", e);
        }
    }

    private static void redEnvelopeDot(JSONObject jSONObject) {
        String string = jSONObject.toString();
        SDKLog.d(TAG, "red package dot result:" + string);
        JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{DOT_TAG, string});
    }
}
