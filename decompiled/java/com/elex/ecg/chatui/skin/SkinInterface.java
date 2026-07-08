package com.elex.ecg.chatui.skin;

import android.content.Context;
import android.os.AsyncTask;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.util.LogUtil;
import java.io.Closeable;
import java.io.File;
import java.io.IOException;
import okhttp3.HttpUrl;
import okhttp3.Request;
import okhttp3.Response;
import okhttp3.internal.Util;
import okio.Buffer;
import okio.BufferedSink;
import okio.BufferedSource;
import okio.Okio;
import org.json.JSONObject;
import skin.support.utils.SkinFileUtils;

/* JADX INFO: loaded from: classes3.dex */
public interface SkinInterface {

    public interface Listener {
        void onResult(boolean z);
    }

    void checkUpdate(Context context, String str, String str2, Listener listener);

    public static class Factory {
        public static SkinInterface create(String str) {
            return new SkinV1Impl(str);
        }
    }

    public static class SkinV1Impl implements SkinInterface {
        private static final String CODE = "code";
        private static final String DATA = "data";
        private static final String MESSAGE = "message";
        private static final int RESULT_OK = 1;
        private static final String TAG = "SkinV1Impl";
        private String url;

        SkinV1Impl(String str) {
            this.url = str;
        }

        @Override // com.elex.ecg.chatui.skin.SkinInterface
        public void checkUpdate(Context context, String str, String str2, Listener listener) {
            checkUpdateOnBackgroundThread(context, str, str2, listener);
        }

        private void checkUpdateOnBackgroundThread(final Context context, final String str, final String str2, final Listener listener) {
            AsyncTask.execute(new Runnable() { // from class: com.elex.ecg.chatui.skin.SkinInterface.SkinV1Impl.1
                @Override // java.lang.Runnable
                public void run() throws Throwable {
                    SkinV1Impl.this.checkUpdateInner(context, str, str2, listener);
                }
            });
        }

        public void checkUpdateInner(Context context, String str, String str2, Listener listener) throws Throwable {
            boolean z;
            try {
                SkinInfo skinInfoQuerySkinInfo = querySkinInfo(str, str2);
                if (SkinHelper.checkSkin(context, skinInfoQuerySkinInfo)) {
                    z = false;
                } else {
                    downloadSkin(context, skinInfoQuerySkinInfo);
                    z = true;
                }
                if (listener != null) {
                    listener.onResult(z);
                }
            } catch (Exception e) {
                Log.e(TAG, "checkUpdate", e);
            }
        }

        private SkinInfo querySkinInfo(String str, String str2) {
            try {
                if (TextUtils.isEmpty(str) || TextUtils.isEmpty(str2)) {
                    throw new IllegalArgumentException("AppId or UserId is null!");
                }
                HttpUrl.Builder builderNewBuilder = HttpUrl.parse(this.url).newBuilder();
                builderNewBuilder.addQueryParameter("appId", str);
                builderNewBuilder.addQueryParameter("userId", str2);
                return parseSkinInfo(parseResult(HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().get().url(builderNewBuilder.build()).build()).execute()));
            } catch (Exception e) {
                Log.e(TAG, "querySkinInfoInner", e);
                return null;
            }
        }

        private JSONObject parseResult(Response response) throws Exception {
            if (response == null || !response.isSuccessful() || response.body() == null) {
                LogUtil.printVariablesWithFuctionName(3, TAG, "Response is null!!!");
                return null;
            }
            String strString = response.body().string();
            LogUtil.printVariablesWithFuctionName(3, TAG, "result:", strString);
            if (TextUtils.isEmpty(strString)) {
                return null;
            }
            JSONObject jSONObject = new JSONObject(strString);
            if (jSONObject.getInt("code") != 1) {
                LogUtil.printVariablesWithFuctionName(3, TAG, "body is null or err:", jSONObject.getString("message"));
                return null;
            }
            return jSONObject.getJSONObject("data");
        }

        private SkinInfo parseSkinInfo(JSONObject jSONObject) throws Exception {
            if (jSONObject == null) {
                return null;
            }
            SkinInfo skinInfo = new SkinInfo();
            if (jSONObject.has("uiVersion")) {
                skinInfo.setUiVersion(jSONObject.getString("uiVersion"));
            }
            if (jSONObject.has("url")) {
                skinInfo.setUrl(jSONObject.getString("url"));
            }
            if (jSONObject.has("md5")) {
                skinInfo.setMd5(jSONObject.getString("md5"));
            }
            return skinInfo;
        }

        private void downloadSkin(Context context, SkinInfo skinInfo) throws Throwable {
            BufferedSource bodySource;
            BufferedSink bufferedSinkBuffer = null;
            try {
                try {
                } catch (Throwable th) {
                    th = th;
                    Util.closeQuietly((Closeable) null);
                    Util.closeQuietly((Closeable) null);
                    throw th;
                }
            } catch (IOException e) {
                e = e;
                bodySource = null;
            } catch (Throwable th2) {
                th = th2;
                Util.closeQuietly((Closeable) null);
                Util.closeQuietly((Closeable) null);
                throw th;
            }
            if (skinInfo == null) {
                throw new IllegalArgumentException("SkinInfo is null!");
            }
            if (TextUtils.isEmpty(SkinFileUtils.getSkinDir(context))) {
                throw new IllegalArgumentException("Create skin dir error!");
            }
            File file = new File(SkinHelper.getSkinFile(context, skinInfo));
            bodySource = HttpManager.getInstance().getDownloadHttpClient().newCall(new Request.Builder().url(skinInfo.getUrl()).build()).execute().body().getBodySource();
            try {
                bufferedSinkBuffer = Okio.buffer(Okio.sink(file));
                Buffer bufferField = bufferedSinkBuffer.getBufferField();
                while (bodySource.read(bufferField, 8192) != -1) {
                    bufferedSinkBuffer.emit();
                }
                bufferedSinkBuffer.flush();
                SkinHelper.saveCurrentSkin(context, skinInfo);
            } catch (IOException e2) {
                e = e2;
                e.printStackTrace();
            }
            Util.closeQuietly(bufferedSinkBuffer);
            Util.closeQuietly(bodySource);
        }
    }
}
