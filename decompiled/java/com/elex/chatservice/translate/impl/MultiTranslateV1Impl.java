package com.elex.chatservice.translate.impl;

import android.text.TextUtils;
import androidx.exifinterface.media.ExifInterface;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.AutoTranslateConfig;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.translate.MultiTranslate;
import com.elex.chatservice.translate.MultiTranslateEntry;
import com.elex.chatservice.translate.MultiTranslateResult;
import com.elex.chatservice.translate.TranslateData;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.chatservice.util.JsonUtils;
import com.google.gson.annotations.SerializedName;
import com.google.gson.reflect.TypeToken;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import okhttp3.Call;
import okhttp3.Callback;
import okhttp3.HttpUrl;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import sfs2x.client.requests.ChangeRoomCapacityRequest;

/* JADX INFO: loaded from: classes3.dex */
public class MultiTranslateV1Impl implements MultiTranslate {
    private static final String SECRET = "sNsE14QbcWOWFRX0";
    private static final String TAG = "MultiTranslateV1Impl";
    private final String url;

    public MultiTranslateV1Impl(String str) {
        this.url = str;
    }

    @Override // com.elex.chatservice.translate.MultiTranslate
    public void translate(final MultiTranslateEntry multiTranslateEntry, final MultiTranslate.Listener listener) {
        try {
            if (!checkArg(multiTranslateEntry)) {
                throw new IllegalArgumentException("Translate message is null!!");
            }
            if (TranslateHelper.isSameLang(multiTranslateEntry.srcLang, multiTranslateEntry.dstLang)) {
                if (listener != null) {
                    listener.onTranslateComplete(multiTranslateEntry, wrap(multiTranslateEntry));
                    return;
                }
                return;
            }
            String appId = getAppId();
            String str = System.currentTimeMillis() + "";
            String strSignature = signature(appId, str, SECRET);
            HttpUrl.Builder builderNewBuilder = HttpUrl.parse(this.url).newBuilder();
            builderNewBuilder.addQueryParameter("a", appId);
            builderNewBuilder.addQueryParameter("t", str);
            builderNewBuilder.addQueryParameter(ChangeRoomCapacityRequest.KEY_SPEC_SIZE, strSignature);
            UserInfo currentUser = UserManager.getInstance().getCurrentUser();
            if (currentUser == null) {
                throw new IllegalArgumentException("Translate user is null!!");
            }
            Request requestBuild = new Request.Builder().url(builderNewBuilder.build()).post(RequestBody.create(HttpManager.JSON, JsonUtils.toJson(new Param(appId, currentUser.uid, currentUser.allianceId, currentUser.serverId, multiTranslateEntry)))).build();
            AutoTranslateConfig autoTranslateConfig = ConfigManager.getInstance().getAutoTranslateConfig();
            OkHttpClient translateHttpClient = HttpManager.getInstance().getTranslateHttpClient();
            if (autoTranslateConfig != null && autoTranslateConfig.getMaxRequestCount() > 0) {
                translateHttpClient.dispatcher().setMaxRequestsPerHost(autoTranslateConfig.getMaxRequestCount());
            }
            translateHttpClient.newCall(requestBuild).enqueue(new Callback() { // from class: com.elex.chatservice.translate.impl.MultiTranslateV1Impl.1
                @Override // okhttp3.Callback
                public void onFailure(Call call, IOException iOException) {
                    MultiTranslate.Listener listener2 = listener;
                    if (listener2 != null) {
                        listener2.onTranslateError(multiTranslateEntry);
                    }
                }

                @Override // okhttp3.Callback
                public void onResponse(Call call, Response response) {
                    MultiTranslateResult result = MultiTranslateV1Impl.this.parseResult(multiTranslateEntry, response);
                    if (result != null) {
                        MultiTranslate.Listener listener2 = listener;
                        if (listener2 != null) {
                            listener2.onTranslateComplete(multiTranslateEntry, result);
                            return;
                        }
                        return;
                    }
                    MultiTranslate.Listener listener3 = listener;
                    if (listener3 != null) {
                        listener3.onTranslateError(multiTranslateEntry);
                    }
                }
            });
        } catch (Exception e) {
            SDKLog.e(TAG, "translate err:", e);
            if (listener != null) {
                listener.onTranslateError(multiTranslateEntry);
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public MultiTranslateResult parseResult(MultiTranslateEntry multiTranslateEntry, Response response) {
        if (response != null) {
            try {
                if (response.isSuccessful()) {
                    String strString = response.body().string();
                    SDKLog.d(TAG, "body:" + strString);
                    Result result = (Result) JsonUtils.fromJson(strString, new TypeToken<Result>() { // from class: com.elex.chatservice.translate.impl.MultiTranslateV1Impl.2
                    }.getType());
                    SDKLog.d(TAG, "result:" + result);
                    if (result.isSuccessful()) {
                        return wrap(multiTranslateEntry, result);
                    }
                    SDKLog.e(TAG, "parseResult err message:" + result.message);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "parseResult err:", e);
            }
        }
        return null;
    }

    private MultiTranslateResult wrap(MultiTranslateEntry multiTranslateEntry) {
        ArrayList arrayList = new ArrayList(multiTranslateEntry.messages.size());
        for (int i = 0; i < multiTranslateEntry.messages.size(); i++) {
            String str = multiTranslateEntry.messages.get(i);
            arrayList.add(new TranslateData(multiTranslateEntry.dstLang, str, str));
        }
        return new MultiTranslateResult(multiTranslateEntry.dstLang, arrayList);
    }

    private MultiTranslateResult wrap(MultiTranslateEntry multiTranslateEntry, Result result) {
        ArrayList arrayList = new ArrayList(multiTranslateEntry.messages.size());
        for (int i = 0; i < multiTranslateEntry.messages.size(); i++) {
            Data data = result.data.get(i);
            arrayList.add(new TranslateData(data.originalLang, multiTranslateEntry.messages.get(i), data.translateText));
        }
        return new MultiTranslateResult(multiTranslateEntry.dstLang, arrayList);
    }

    private boolean checkArg(MultiTranslateEntry multiTranslateEntry) {
        return (multiTranslateEntry == null || TextUtils.isEmpty(multiTranslateEntry.dstLang) || multiTranslateEntry.messages == null || multiTranslateEntry.messages.isEmpty()) ? false : true;
    }

    private String getAppId() {
        return WebSocketManager.getAppId();
    }

    private String signature(String str, String str2, String str3) {
        return TranslateHelper.MD5.getMD5Str(str + str2 + str3);
    }

    static class Param {
        final String allianceId;
        final String appId;
        final String channelId;
        final int channelType;
        final int isAuto;
        final int serverId;
        final String targetLanguage;
        final List<String> texts;
        final String userId;

        Param(String str, String str2, String str3, int i, MultiTranslateEntry multiTranslateEntry) {
            this.appId = str;
            this.userId = str2;
            this.allianceId = str3;
            this.serverId = i;
            this.channelType = multiTranslateEntry.channelType;
            this.channelId = multiTranslateEntry.channelId;
            this.targetLanguage = multiTranslateEntry.dstLang;
            this.isAuto = multiTranslateEntry.isAuto ? 1 : 0;
            this.texts = multiTranslateEntry.messages;
        }
    }

    static class Result {
        int code;
        List<Data> data;
        String message;

        Result() {
        }

        boolean isSuccessful() {
            return this.code == 1;
        }
    }

    static class Data {

        @SerializedName(ExifInterface.TAG_MODEL)
        String model;

        @SerializedName("Source")
        String originalLang;

        @SerializedName("Text")
        String translateText;

        Data() {
        }
    }
}
