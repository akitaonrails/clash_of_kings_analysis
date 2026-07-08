package com.vk.api.sdk.internal;

import android.os.Bundle;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.vk.api.sdk.exceptions.VKApiCodes;
import com.vk.api.sdk.exceptions.VKApiException;
import com.vk.api.sdk.exceptions.VKApiExecutionException;
import com.vk.api.sdk.exceptions.VKApiIllegalResponseException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.Set;
import kotlin.Metadata;
import kotlin.collections.ArraysKt;
import kotlin.jvm.internal.Intrinsics;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: compiled from: VKErrorUtils.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000B\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010#\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\u0015\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0000\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\u0016\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u0007H\u0002J\u0018\u0010\b\u001a\u00020\t2\u0006\u0010\n\u001a\u00020\u00072\b\u0010\u000b\u001a\u0004\u0018\u00010\fJ\u000e\u0010\r\u001a\u00020\t2\u0006\u0010\n\u001a\u00020\u0007J \u0010\u000e\u001a\u00020\u000f2\u0006\u0010\n\u001a\u00020\u00072\u0006\u0010\u0010\u001a\u00020\u00072\b\u0010\u0011\u001a\u0004\u0018\u00010\fJ\"\u0010\u000e\u001a\u00020\u000f2\u0006\u0010\u0012\u001a\u00020\u00132\u0006\u0010\u0010\u001a\u00020\u00072\b\u0010\u0011\u001a\u0004\u0018\u00010\fH\u0002J&\u0010\u0014\u001a\u00020\u000f2\u0006\u0010\u0015\u001a\u00020\u00072\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0007J&\u0010\u0014\u001a\u00020\u000f2\u0006\u0010\u0017\u001a\u00020\u00182\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0007¨\u0006\u0019"}, d2 = {"Lcom/vk/api/sdk/internal/VKErrorUtils;", "", "()V", "executeErrorsSet", "", "", "jsonString", "", "hasExecuteError", "", "response", "ignoreErrors", "", "hasSimpleError", "parseExecuteError", "Lcom/vk/api/sdk/exceptions/VKApiException;", FirebaseAnalytics.Param.METHOD, "ignoredErrors", "errorsJson", "Lorg/json/JSONArray;", "parseSimpleError", "errorStr", SDKConstants.PARAM_ACCESS_TOKEN, "errorJson", "Lorg/json/JSONObject;", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class VKErrorUtils {
    public static final VKErrorUtils INSTANCE = new VKErrorUtils();

    private VKErrorUtils() {
    }

    public final boolean hasSimpleError(String response) {
        Intrinsics.checkNotNullParameter(response, "response");
        return JsonUtils.INSTANCE.containsElement(response, "error");
    }

    public final boolean hasExecuteError(String response, int[] ignoreErrors) throws JSONException {
        Intrinsics.checkNotNullParameter(response, "response");
        if (!JsonUtils.INSTANCE.containsElement(response, VKApiCodes.PARAM_EXECUTE_ERRORS)) {
            return false;
        }
        if (ignoreErrors != null) {
            Set<Integer> setExecuteErrorsSet = executeErrorsSet(response);
            for (int i : ignoreErrors) {
                setExecuteErrorsSet.remove(Integer.valueOf(i));
            }
            if (setExecuteErrorsSet.isEmpty()) {
                return false;
            }
        }
        return true;
    }

    private final Set<Integer> executeErrorsSet(String jsonString) throws JSONException {
        HashSet hashSet = new HashSet();
        JSONArray jSONArray = new JSONObject(jsonString).getJSONArray(VKApiCodes.PARAM_EXECUTE_ERRORS);
        int length = jSONArray.length();
        for (int i = 0; i < length; i++) {
            hashSet.add(Integer.valueOf(jSONArray.getJSONObject(i).getInt("error_code")));
        }
        return hashSet;
    }

    public static /* synthetic */ VKApiException parseSimpleError$default(VKErrorUtils vKErrorUtils, String str, String str2, String str3, int i, Object obj) {
        if ((i & 2) != 0) {
            str2 = null;
        }
        if ((i & 4) != 0) {
            str3 = null;
        }
        return vKErrorUtils.parseSimpleError(str, str2, str3);
    }

    public final VKApiException parseSimpleError(String errorStr, String method, String accessToken) {
        Intrinsics.checkNotNullParameter(errorStr, "errorStr");
        JSONObject jSONObjectOptJSONObject = new JSONObject(errorStr).optJSONObject("error");
        if (jSONObjectOptJSONObject == null) {
            jSONObjectOptJSONObject = new JSONObject(errorStr);
        }
        return parseSimpleError(jSONObjectOptJSONObject, method, accessToken);
    }

    public static /* synthetic */ VKApiException parseSimpleError$default(VKErrorUtils vKErrorUtils, JSONObject jSONObject, String str, String str2, int i, Object obj) {
        if ((i & 2) != 0) {
            str = null;
        }
        if ((i & 4) != 0) {
            str2 = null;
        }
        return vKErrorUtils.parseSimpleError(jSONObject, str, str2);
    }

    public final VKApiException parseSimpleError(JSONObject errorJson, String method, String accessToken) {
        Intrinsics.checkNotNullParameter(errorJson, "errorJson");
        try {
            int iOptInt = errorJson.optInt("error_code");
            Bundle bundle = null;
            if (iOptInt == 5) {
                JSONObject jSONObjectOptJSONObject = errorJson.optJSONObject(VKApiCodes.PARAM_BAN_INFO);
                if (jSONObjectOptJSONObject != null) {
                    bundle = new Bundle();
                    bundle.putString(VKApiCodes.EXTRA_USER_BAN_INFO, jSONObjectOptJSONObject.toString());
                }
            } else if (iOptInt == 14) {
                bundle = new Bundle();
                bundle.putString(VKApiCodes.EXTRA_CAPTCHA_SID, errorJson.getString(VKApiCodes.EXTRA_CAPTCHA_SID));
                bundle.putString(VKApiCodes.EXTRA_CAPTCHA_IMG, errorJson.getString(VKApiCodes.EXTRA_CAPTCHA_IMG));
            } else if (iOptInt == 17) {
                bundle = new Bundle();
                bundle.putString(VKApiCodes.EXTRA_VALIDATION_URL, errorJson.getString("redirect_uri"));
            } else if (iOptInt == 24) {
                bundle = new Bundle();
                bundle.putString("confirmation_text", errorJson.getString("confirmation_text"));
            } else if (iOptInt == 3609) {
                Bundle bundle2 = new Bundle();
                bundle2.putString(VKApiCodes.EXTRA_EXTENSION_HASH, errorJson.optString(VKApiCodes.EXTRA_EXTENSION_HASH, null));
                bundle = bundle2;
            }
            if (accessToken != null) {
                if (bundle == null) {
                    bundle = new Bundle(1);
                }
                bundle.putString("access_token", accessToken);
            }
            return VKApiExecutionException.INSTANCE.parse(errorJson, method, bundle);
        } catch (Exception e) {
            String string = errorJson.toString();
            Intrinsics.checkNotNullExpressionValue(string, "errorJson.toString()");
            return new VKApiIllegalResponseException(string, e);
        }
    }

    public final VKApiException parseExecuteError(String response, String method, int[] ignoredErrors) throws JSONException {
        Intrinsics.checkNotNullParameter(response, "response");
        Intrinsics.checkNotNullParameter(method, "method");
        JSONArray jSONArray = new JSONObject(response).getJSONArray(VKApiCodes.PARAM_EXECUTE_ERRORS);
        Intrinsics.checkNotNullExpressionValue(jSONArray, "JSONObject(response).get…des.PARAM_EXECUTE_ERRORS)");
        return parseExecuteError(jSONArray, method, ignoredErrors);
    }

    private final VKApiException parseExecuteError(JSONArray errorsJson, String method, int[] ignoredErrors) {
        int code;
        try {
            ArrayList arrayList = new ArrayList();
            int length = errorsJson.length();
            for (int i = 0; i < length; i++) {
                JSONObject jSONObject = errorsJson.getJSONObject(i);
                Intrinsics.checkNotNullExpressionValue(jSONObject, "errorsJson.getJSONObject(i)");
                VKApiException simpleError$default = parseSimpleError$default(this, jSONObject, (String) null, (String) null, 6, (Object) null);
                if (!(simpleError$default instanceof VKApiExecutionException) || (code = ((VKApiExecutionException) simpleError$default).getCode()) == 1 || code == 14 || code == 17 || code == 4 || code == 5 || code == 6 || code == 9 || code == 10 || code == 24 || code == 25) {
                    return simpleError$default;
                }
                if (ignoredErrors == null || !ArraysKt.contains(ignoredErrors, ((VKApiExecutionException) simpleError$default).getCode())) {
                    arrayList.add(simpleError$default);
                }
            }
            return new VKApiExecutionException(Integer.MIN_VALUE, method, false, "", null, arrayList, null, null, 0, 448, null);
        } catch (JSONException e) {
            return new VKApiIllegalResponseException(e);
        }
    }
}
