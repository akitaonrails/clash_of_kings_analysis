package com.naver.glink.android.sdk.api;

import android.content.Context;
import android.text.TextUtils;
import android.widget.Toast;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.api.GlinkError;
import com.naver.glink.android.sdk.model.BaseModel;

/* JADX INFO: loaded from: classes5.dex */
public class Response extends BaseModel {
    private Integer errorCode;
    private String errorMessage;
    private String error_code;
    protected String message;
    private String moreInfo;
    private Integer status;
    private Object tag;

    public GlinkError getError() {
        Integer num;
        if (!TextUtils.isEmpty(this.message) && !TextUtils.isEmpty(this.error_code)) {
            return new GlinkError(GlinkError.Status.OPEN_API_ERROR.code, Integer.valueOf(this.error_code).intValue(), this.message, null);
        }
        if (this.errorCode == null || (num = this.status) == null) {
            return null;
        }
        return new GlinkError(num.intValue(), this.errorCode.intValue(), this.errorMessage, this.moreInfo);
    }

    public boolean hasErrorMessage() {
        return !TextUtils.isEmpty(this.errorMessage);
    }

    public String getMessage() {
        return this.message;
    }

    public void setTag(Object obj) {
        this.tag = obj;
    }

    public Object getTag() {
        return this.tag;
    }

    public static String getErrorMessage(Context context, Response response) {
        if (response != null && response.hasErrorMessage()) {
            return response.getError().errorMessage;
        }
        if (context != null) {
            return context.getString(R.string.network_error);
        }
        return "";
    }

    public static void showErrorToast(Context context, Response response) {
        String errorMessage = getErrorMessage(context, response);
        if (TextUtils.isEmpty(errorMessage)) {
            return;
        }
        Toast.makeText(context, errorMessage, 1).show();
    }
}
