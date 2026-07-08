package com.elex.chatservice.util;

import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBHelper;
import com.hcg.cok.StorageAdapter;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import org.apache.http.util.EncodingUtils;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class LoginShareDataUtil {
    private static final String fileDir = "/data/data/com.elex.im.cok.app/config/";
    private static final String fileName = "user_session";

    public static void saveLoginData() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_ALL, new Object[0]);
        String dBDirectoryPath = getDBDirectoryPath();
        if (dBDirectoryPath == null || !isLoginShareDataJsonValid()) {
            return;
        }
        File file = new File(dBDirectoryPath);
        File file2 = new File(dBDirectoryPath + fileName);
        try {
            if (!file.exists()) {
                file.mkdir();
            }
            if (!file2.exists()) {
                file2.createNewFile();
            }
            FileOutputStream fileOutputStream = new FileOutputStream(file2);
            fileOutputStream.write(getLoginShareDataJson().toString().getBytes());
            fileOutputStream.close();
        } catch (Exception e) {
            LogUtil.printException(e);
        }
        if (ChatServiceController.isValidateChat) {
            ChatServiceController.isValidateChat = false;
            LogUtil.tracker.exitToApp();
        }
    }

    public static LoginShareData getSavedLoginShareData() {
        JSONObject savedLoginDataJson = getSavedLoginDataJson();
        if (savedLoginDataJson != null) {
            return new LoginShareData(savedLoginDataJson);
        }
        return null;
    }

    public static JSONObject getSavedLoginDataJson() {
        String dBDirectoryPath = getDBDirectoryPath();
        if (dBDirectoryPath == null) {
            return null;
        }
        File file = new File(dBDirectoryPath);
        File file2 = new File(dBDirectoryPath + fileName);
        if (file.exists() && file2.exists()) {
            try {
                FileInputStream fileInputStream = new FileInputStream(file2);
                byte[] bArr = new byte[fileInputStream.available()];
                fileInputStream.read(bArr);
                String string = EncodingUtils.getString(bArr, "UTF-8");
                fileInputStream.close();
                return new JSONObject(string);
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
        return null;
    }

    private static boolean isLoginShareDataJsonValid() {
        return UserManager.getInstance().getCurrentUserId() != null;
    }

    private static JSONObject getLoginShareDataJson() {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("uid", UserManager.getInstance().getCurrentUserId());
            jSONObject.put("session", SharePreferenceUtil.getSharePreferenceString(ChatServiceController.hostActivity, SharePreferenceUtil.getChatSessionTokenKey(), ""));
            jSONObject.put("sessionExpire", SharePreferenceUtil.getSharePreferenceInt(ChatServiceController.hostActivity, SharePreferenceUtil.getChatSessionExpireKey(), 0));
            jSONObject.put(PurchaseData.PACKAGE_NAME, ChatServiceController.getPackageName());
            jSONObject.put("chatSessionEnable", SwitchUtils.chatSessionEnable);
            jSONObject.put("gameLang", ConfigManager.getInstance().gameLang);
            jSONObject.put("versionName", ChatServiceController.getApplicationVersionName());
            jSONObject.put("versionCode", ChatServiceController.getApplicationVersionCode());
            jSONObject.put("xmlVersion", ConfigManager.getInstance().xmlVersion);
            jSONObject.put("currentUser", UserManager.getInstance().getCurrentUser().getJson());
        } catch (JSONException e) {
            LogUtil.printException(e);
        }
        return jSONObject;
    }

    public static String getDBDirectoryPath() {
        if (!DBHelper.isSDCardWritable()) {
            return null;
        }
        String str = StorageAdapter.getExternalStorageDirectory() + fileDir;
        if (DBHelper.prepareDirectory(str)) {
            return str;
        }
        return null;
    }

    public static class LoginShareData {
        public boolean chatSessionEnable;
        public JSONObject currentUser;
        public String packageName;
        public String session;
        public int sessionExpire;
        public String uid;
        public JSONObject xiaomi;

        public LoginShareData(JSONObject jSONObject) {
            if (jSONObject != null) {
                this.uid = jSONObject.optString("uid");
                this.packageName = jSONObject.optString(PurchaseData.PACKAGE_NAME);
                this.session = jSONObject.optString("session");
                this.sessionExpire = jSONObject.optInt("sessionExpire");
                this.chatSessionEnable = jSONObject.optBoolean("chatSessionEnable");
                this.currentUser = jSONObject.optJSONObject("currentUser");
                this.xiaomi = jSONObject.optJSONObject(LogUtil.TAG_XM);
            }
        }
    }
}
