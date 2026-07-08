package com.elex.chatservice.chatui.mamager;

import android.content.Context;
import android.os.Environment;
import android.text.TextUtils;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.elex.chatservice.chatui.file.FileMD5;
import com.elex.chatservice.chatui.http.DownloadManager;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.webview.WebViewActivity;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.elex.chatservice.net.URLManager;
import com.elex.chatservice.net.WebSocketManager;
import com.facebook.share.internal.MessengerShareContentUtility;
import java.io.File;
import java.io.IOException;
import java.util.UUID;
import okhttp3.Call;
import okhttp3.Callback;
import okhttp3.HttpUrl;
import okhttp3.MediaType;
import okhttp3.MultipartBody;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import org.json.JSONObject;
import sfs2x.client.requests.ChangeRoomCapacityRequest;

/* JADX INFO: loaded from: classes.dex */
public class ChatFileManager {
    private static final String BOUNDARY = "WebAppBoundary";
    private static final String FILE_UPLOAD_URL = "https://cok-chat-cdn-service.elex-tech.net/assets/upload";
    private static final MediaType MEDIA_TYPE_AAC = MediaType.get("audio/aac");
    private static final String MEDIA_TYPE_DB = "db";
    private static final String MEDIA_TYPE_IMAGE = "image";
    private static final String MEDIA_TYPE_SOUND = "sound";
    private static final String MODULE_TYPE = "chat";
    private static final String TAG = "ChatFileManager";
    private static final String VOICE_DIR_NAME = "chat_voice";

    public interface FileDownloadListener {
        void onDownloadComplete(String str, String str2);

        void onDownloadError(String str, String str2);
    }

    public interface FileUploadListener {
        void onUploadComplete(String str, String str2);

        void onUploadError(String str, String str2);
    }

    private static class Instance {
        public static final ChatFileManager instance = new ChatFileManager();

        private Instance() {
        }
    }

    public static ChatFileManager getInstance() {
        return Instance.instance;
    }

    private ChatFileManager() {
    }

    public void uploadDBFile(String str, String str2, FileUploadListener fileUploadListener) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("DB file path is null!");
            }
            File file = new File(str);
            if (!file.exists() || !file.isFile()) {
                throw new IllegalArgumentException("DB file not found or not file!");
            }
            uploadInterval(queryFileUploadUrl(FileMD5.calculateMD5(new File(str)), "db"), str, str2, fileUploadListener);
        } catch (Exception e) {
            SDKLog.d(TAG, "uploadDBFile err:", e);
            if (fileUploadListener != null) {
                fileUploadListener.onUploadError(e.getMessage(), "");
            }
        }
    }

    public void uploadVoice(String str, String str2, String str3, FileUploadListener fileUploadListener) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Voice file path is null!");
            }
            File file = new File(str);
            if (!file.exists() || !file.isFile()) {
                throw new IllegalArgumentException("Voice file not found or not file!");
            }
            uploadInterval(queryFileUploadUrl(str2, MEDIA_TYPE_SOUND), str, str3, fileUploadListener);
        } catch (Exception e) {
            SDKLog.d(TAG, "uploadVoice err:", e);
            if (fileUploadListener != null) {
                fileUploadListener.onUploadError(e.getMessage(), str3);
            }
        }
    }

    public void downloadVoice(String str, final String str2, final String str3, final FileDownloadListener fileDownloadListener) {
        String voiceDir = getVoiceDir(UIManager.getContext());
        String voiceName = getVoiceName(str2);
        final String str4 = voiceDir + "/" + voiceName;
        DownloadManager.getInstance().download(str, voiceDir, voiceName, new DownloadManager.Listener() { // from class: com.elex.chatservice.chatui.mamager.ChatFileManager.1
            @Override // com.elex.chatservice.chatui.http.DownloadManager.Listener
            public void onDownloadComplete() {
                SDKLog.d(ChatFileManager.TAG, "onDownloadComplete voiceMd5:" + str2);
                if (FileMD5.checkMD5(str2, new File(str4))) {
                    FileDownloadListener fileDownloadListener2 = fileDownloadListener;
                    if (fileDownloadListener2 != null) {
                        fileDownloadListener2.onDownloadComplete(str4, str3);
                        return;
                    }
                    return;
                }
                FileDownloadListener fileDownloadListener3 = fileDownloadListener;
                if (fileDownloadListener3 != null) {
                    fileDownloadListener3.onDownloadError("Md5 not same", str3);
                }
            }

            @Override // com.elex.chatservice.chatui.http.DownloadManager.Listener
            public void onDownloadError() {
                FileDownloadListener fileDownloadListener2 = fileDownloadListener;
                if (fileDownloadListener2 != null) {
                    fileDownloadListener2.onDownloadError("Download err", str3);
                }
            }
        });
    }

    private HttpUrl queryFileUploadUrl(String str, String str2) {
        HttpUrl.Builder builderNewBuilder = HttpUrl.parse(URLManager.getInstance().getFuncURL(URLManager.ASSETS_UPLOAD_URL_PATH, FILE_UPLOAD_URL)).newBuilder();
        UserInfo currentUser = UserManager.getInstance().getCurrentUser();
        if (currentUser != null && !TextUtils.isEmpty(currentUser.uid)) {
            String strValueOf = String.valueOf(System.currentTimeMillis());
            String strSign = sign(WebSocketManager.getAppId(), str, strValueOf, currentUser.uid);
            builderNewBuilder.addQueryParameter("a", WebSocketManager.getAppId());
            builderNewBuilder.addQueryParameter(ChangeRoomCapacityRequest.KEY_SPEC_SIZE, strSign);
            builderNewBuilder.addQueryParameter("t", strValueOf);
            builderNewBuilder.addQueryParameter("u", currentUser.uid);
            builderNewBuilder.addQueryParameter("module_type", MODULE_TYPE);
            builderNewBuilder.addQueryParameter(MessengerShareContentUtility.MEDIA_TYPE, str2);
        }
        return builderNewBuilder.build();
    }

    private String sign(String str, String str2, String str3, String str4) {
        return ECGNativeJniAdapter.getAudioUploadParamMd5(str, str2, str3, str4);
    }

    private void uploadInterval(HttpUrl httpUrl, String str, final String str2, final FileUploadListener fileUploadListener) {
        try {
            if (httpUrl == null) {
                throw new IllegalArgumentException("Upload url is null!");
            }
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Upload file path is null!");
            }
            File file = new File(str);
            if (!file.exists() || !file.isFile() || file.length() == 0) {
                throw new IllegalArgumentException("Upload file not found or not file!");
            }
            HttpManager.getInstance().getUploadHttpClient().newCall(new Request.Builder().url(httpUrl).post(new MultipartBody.Builder(BOUNDARY).setType(MultipartBody.FORM).addFormDataPart(WebViewActivity.EXTRA_KEY, str2).addFormDataPart("file", file.getName(), RequestBody.create(MEDIA_TYPE_AAC, file)).build()).build()).enqueue(new Callback() { // from class: com.elex.chatservice.chatui.mamager.ChatFileManager.2
                @Override // okhttp3.Callback
                public void onFailure(Call call, IOException iOException) {
                    ChatFileManager.this.onRequestFailure(call, iOException, str2, fileUploadListener);
                }

                @Override // okhttp3.Callback
                public void onResponse(Call call, Response response) throws IOException {
                    ChatFileManager.this.onRequestResponse(call, response, str2, fileUploadListener);
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "upload err:", e);
            if (fileUploadListener != null) {
                fileUploadListener.onUploadError(e.getMessage(), str2);
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onRequestFailure(Call call, IOException iOException, String str, FileUploadListener fileUploadListener) {
        try {
            SDKLog.d(TAG, "upload onFailure:", iOException);
            if (fileUploadListener != null) {
                fileUploadListener.onUploadError(iOException.getMessage(), str);
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "onFailure:", e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onRequestResponse(Call call, Response response, String str, FileUploadListener fileUploadListener) {
        try {
            SDKLog.d(TAG, "upload onResponse");
            if (fileUploadListener != null) {
                if (response == null || response.body() == null) {
                    throw new IllegalArgumentException("Response or body is null!");
                }
                if (!response.isSuccessful()) {
                    throw new IllegalArgumentException("Response not success!");
                }
                String strString = response.body().string();
                if (TextUtils.isEmpty(strString)) {
                    throw new IllegalArgumentException("Response string is null!");
                }
                SDKLog.d(TAG, "onResponse bodyStr:" + strString);
                JSONObject jSONObject = new JSONObject(strString);
                if (jSONObject.optInt(AuthorizationResponseParser.CODE) != 1 || jSONObject.optJSONObject("data") == null) {
                    throw new IllegalArgumentException("Response code or data failed!");
                }
                JSONObject jSONObjectOptJSONObject = jSONObject.optJSONObject("data");
                String strOptString = jSONObjectOptJSONObject.optString("url");
                String strOptString2 = jSONObjectOptJSONObject.optString(WebViewActivity.EXTRA_KEY);
                SDKLog.d(TAG, "onResponse url:" + strOptString + ", extra:" + str + ", extraStr:" + strOptString2);
                fileUploadListener.onUploadComplete(strOptString, strOptString2);
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "onFailure:", e);
            if (fileUploadListener != null) {
                fileUploadListener.onUploadError(e.getMessage(), str);
            }
        }
    }

    public static String getVoiceOutPath(Context context) throws IOException {
        File file = new File(getVoiceDir(context), getVoiceName(UUID.randomUUID().toString()));
        if (!file.exists()) {
            file.createNewFile();
        }
        return file.getAbsolutePath();
    }

    private static String getVoiceName(String str) {
        return str + ".aac";
    }

    private static String getVoiceDir(Context context) {
        File file = new File(getCacheDir(context), VOICE_DIR_NAME);
        if (!file.exists()) {
            file.mkdirs();
        }
        return file.getAbsolutePath();
    }

    private static String getCacheDir(Context context) {
        File externalCacheDir;
        if (Environment.getExternalStorageState().equals("mounted") && (externalCacheDir = context.getExternalCacheDir()) != null && (externalCacheDir.exists() || externalCacheDir.mkdirs())) {
            return externalCacheDir.getAbsolutePath();
        }
        return context.getCacheDir().getAbsolutePath();
    }
}
