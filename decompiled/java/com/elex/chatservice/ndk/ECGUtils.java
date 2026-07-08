package com.elex.chatservice.ndk;

import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;

/* JADX INFO: loaded from: classes3.dex */
public class ECGUtils {
    public static boolean chatWhiteEnable() {
        boolean zBooleanValue;
        try {
            zBooleanValue = ((Boolean) JniController.getInstance().excuteJNIMethod("getWhiteListSwitch", null)).booleanValue();
        } catch (Exception unused) {
            zBooleanValue = true;
        }
        return SwitchUtils.chatWhiteEnable && zBooleanValue;
    }

    public static boolean formatMessageEnable() {
        return !ECGNativeSwitch.sFormatMessageDisable;
    }

    public static boolean timeLineCropEnable() {
        return !ECGNativeSwitch.sTimeLineCropDisable;
    }

    public static boolean timeLineTranslateEnable() {
        return !ECGNativeSwitch.sTimeLineTranslateDisable;
    }

    public static boolean timeLineCommentOptEnable() {
        return !ECGNativeSwitch.sTimeLineCommentOptDisable;
    }

    public static boolean screenShotEnable() {
        return ECGNativeSwitch.sScreenShotEnable;
    }

    public static boolean envelopeMessageEnable() {
        return ECGNativeSwitch.sEnvelopeMessageEnable;
    }

    public static boolean timeLineEnable() {
        return SwitchManager.isEnable(Constant.FORUM_ANDROID);
    }

    public static boolean timeLineReviewEnable() {
        return SwitchManager.isEnable(Constant.FORUM_REVIEW);
    }

    public static boolean timeLineLogEnable() {
        return SwitchManager.isEnable(Constant.FORUM_LOG);
    }

    public static boolean timeLineRegulationEnable() {
        return SwitchManager.isEnable(Constant.FORUM_REGULATION);
    }

    public static boolean customWebSocketEnable() {
        return SwitchUtils.customWebsocketEnable || SwitchManager.isEnable(Constant.CUSTOM_WEBSOCKET);
    }
}
