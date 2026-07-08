package net.aihelp.ui.helper;

import android.os.Build;
import net.aihelp.BuildConfig;
import net.aihelp.common.API;
import net.aihelp.common.UserProfile;
import net.aihelp.config.AIHelpContext;
import net.aihelp.core.net.http.AIHelpRequest;
import net.aihelp.core.net.http.callback.ReqCallback;
import net.aihelp.core.util.logger.AIHelpLogger;
import net.aihelp.utils.AppInfoUtil;
import net.aihelp.utils.DeviceUuidFactory;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class MessageSyncHelper {
    public static void syncLogMessage() {
        try {
            JSONArray cachedLogs = AIHelpLogger.INSTANCE.getCachedLogs();
            if (cachedLogs.length() > 0) {
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("deviceModel", Build.MODEL);
                jSONObject.put("gameVersion", AppInfoUtil.getAppVersion(AIHelpContext.getInstance().getContext()));
                jSONObject.put("userId", UserProfile.USER_ID);
                jSONObject.put("deviceId", DeviceUuidFactory.id(AIHelpContext.getInstance().getContext()));
                jSONObject.put("sdkVersion", BuildConfig.SDK_VERSION);
                jSONObject.put("logs", cachedLogs);
                AIHelpRequest.getInstance().requestPostByJson(API.TRACK_EXCEPTION, jSONObject, new ReqCallback<String>() { // from class: net.aihelp.ui.helper.MessageSyncHelper.1
                    @Override // net.aihelp.core.net.http.callback.ReqCallback, net.aihelp.core.net.http.callback.BaseCallback
                    public void onAsyncReqSuccess(String str) {
                        AIHelpLogger.INSTANCE.deleteAllCachedLogs();
                    }
                });
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
