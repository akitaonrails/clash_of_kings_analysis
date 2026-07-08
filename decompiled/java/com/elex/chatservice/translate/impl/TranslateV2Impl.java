package com.elex.chatservice.translate.impl;

import android.text.TextUtils;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.translate.Translate;
import com.elex.chatservice.translate.TranslateEntry;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.chatservice.translate.TranslateResult;
import java.io.IOException;
import kotlinx.coroutines.DebugKt;
import okhttp3.Call;
import okhttp3.Callback;
import okhttp3.FormBody;
import okhttp3.Request;
import okhttp3.Response;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class TranslateV2Impl implements Translate {
    private static final String CH = "04bfa7";
    private static final String SECRET = "CF1131A01A";
    private static final String TAG = "TranslateV2Impl";
    private String url;

    public TranslateV2Impl(String str) {
        this.url = str;
    }

    @Override // com.elex.chatservice.translate.Translate
    public void translate(final TranslateEntry translateEntry, final Translate.Listener listener) {
        if (translateEntry != null) {
            try {
                if (!TextUtils.isEmpty(translateEntry.message) && !TextUtils.isEmpty(translateEntry.dstLang)) {
                    if (TranslateHelper.isSameLang(translateEntry.srcLang, translateEntry.dstLang)) {
                        if (listener != null) {
                            listener.onTranslateComplete(translateEntry, new TranslateResult(translateEntry.srcLang, translateEntry.dstLang, translateEntry.message));
                            return;
                        }
                        return;
                    } else {
                        String string = Long.toString(System.currentTimeMillis());
                        HttpManager.getInstance().getTranslateHttpClient().newCall(new Request.Builder().url(this.url).post(new FormBody.Builder().add("ch", CH).add("sc", translateEntry.message).add("sf", DebugKt.DEBUG_PROPERTY_VALUE_AUTO).add("sig", signature(translateEntry, CH, string, SECRET)).add("t", string).add("tf", translateEntry.dstLang).build()).build()).enqueue(new Callback() { // from class: com.elex.chatservice.translate.impl.TranslateV2Impl.1
                            @Override // okhttp3.Callback
                            public void onFailure(Call call, IOException iOException) {
                                Translate.Listener listener2 = listener;
                                if (listener2 != null) {
                                    listener2.onTranslateError(translateEntry);
                                }
                            }

                            @Override // okhttp3.Callback
                            public void onResponse(Call call, Response response) {
                                TranslateResult result = TranslateV2Impl.this.parseResult(response);
                                if (result != null && !TextUtils.isEmpty(result.getMessage())) {
                                    Translate.Listener listener2 = listener;
                                    if (listener2 != null) {
                                        listener2.onTranslateComplete(translateEntry, result);
                                        return;
                                    }
                                    return;
                                }
                                Translate.Listener listener3 = listener;
                                if (listener3 != null) {
                                    listener3.onTranslateError(translateEntry);
                                }
                            }
                        });
                        return;
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "translate err:", e);
                if (listener != null) {
                    listener.onTranslateError(translateEntry);
                    return;
                }
                return;
            }
        }
        throw new IllegalArgumentException("Translate message is null!!");
    }

    private String signature(TranslateEntry translateEntry, String str, String str2, String str3) {
        if (translateEntry == null) {
            return "";
        }
        return TranslateHelper.MD5.getMD5Str(translateEntry.message + translateEntry.dstLang + str + str2 + str3);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public TranslateResult parseResult(Response response) {
        if (response != null) {
            try {
                if (response.isSuccessful()) {
                    String strString = response.body().string();
                    SDKLog.d(TAG, "body:" + strString);
                    JSONObject jSONObject = new JSONObject(strString);
                    TranslateResult translateResult = new TranslateResult(jSONObject.getString("originalLang"), jSONObject.getString("targetLang"), jSONObject.getString("translateMsg"));
                    SDKLog.d(TAG, "result:" + translateResult);
                    return translateResult;
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "parseResult err:", e);
            }
        }
        return null;
    }
}
