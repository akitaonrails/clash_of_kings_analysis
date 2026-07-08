package com.elex.chatservice.chatui.debug;

import android.content.SharedPreferences;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.ChatFileManager;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.gswitch.impl.BaseSwitchImpl;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBHelper;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ChatDebugManager {
    private static final String DEBUG_DB_VERSION = "db_version";
    private static final String FILE_NAME = "chat_debug_file";
    private static final String TAG = "ChatDebugManager";
    private static int sDBUploadVersion;

    public static void setDBUploadVersion(int i) {
        sDBUploadVersion = i;
    }

    public static void debugDB() {
        try {
            if (isDBDebug() && isDBUploadEnable()) {
                String dBFileAbsolutePath = DBHelper.getDBFileAbsolutePath(UIManager.getContext());
                JSONObject params = BaseSwitchImpl.getParams();
                params.put("dbDebugVersion", sDBUploadVersion);
                ChatFileManager.getInstance().uploadDBFile(dBFileAbsolutePath, params.toString(), new ChatFileManager.FileUploadListener() { // from class: com.elex.chatservice.chatui.debug.ChatDebugManager.1
                    @Override // com.elex.chatservice.chatui.mamager.ChatFileManager.FileUploadListener
                    public void onUploadComplete(String str, String str2) {
                        SDKLog.d(ChatDebugManager.TAG, "onUploadComplete fileUrl:" + str);
                        ChatDebugManager.saveDBUploadVersion(ChatDebugManager.sDBUploadVersion);
                    }

                    @Override // com.elex.chatservice.chatui.mamager.ChatFileManager.FileUploadListener
                    public void onUploadError(String str, String str2) {
                        SDKLog.e(ChatDebugManager.TAG, "onUploadComplete message:" + str);
                    }
                });
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "debugDB err:", e);
        }
    }

    private static boolean isDBDebug() {
        return SwitchManager.isEnable(Constant.CHAT_DEBUG_DB);
    }

    private static boolean isDBUploadEnable() {
        try {
            if (sDBUploadVersion <= 0) {
                return false;
            }
            SharedPreferences sharedPreferences = UIManager.getContext().getSharedPreferences(FILE_NAME, 0);
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            StringBuilder sb = new StringBuilder();
            sb.append(currentUserId);
            sb.append(DEBUG_DB_VERSION);
            return sharedPreferences.getInt(sb.toString(), 0) < sDBUploadVersion;
        } catch (Exception e) {
            SDKLog.e(TAG, "isDBUploadEnable err:", e);
            return false;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void saveDBUploadVersion(int i) {
        try {
            SharedPreferences sharedPreferences = UIManager.getContext().getSharedPreferences(FILE_NAME, 0);
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            sharedPreferences.edit().putInt(currentUserId + DEBUG_DB_VERSION, i).apply();
        } catch (Exception e) {
            SDKLog.e(TAG, "saveDBUploadVersion err:", e);
        }
    }
}
