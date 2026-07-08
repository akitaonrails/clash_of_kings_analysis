package com.elex.chatservice.chatui.message;

import android.text.Spannable;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class TitleInfo {
    private static final String TAG = "TitleInfo";
    private String mContent;
    protected int mContentType;
    protected String mTextColor;
    protected String mTextGrayColor;

    public String getTitle() {
        return MessageSpan.getText(this.mContent, this.mContentType, null);
    }

    public Spannable getSpan(String str, boolean z) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(str);
        MessageSpan.appendTextColorSpan(spannableStringBuilder, 0, str.length(), z ? this.mTextGrayColor : this.mTextColor);
        return spannableStringBuilder;
    }

    public JSONObject toJson() {
        JSONObject jSONObject = new JSONObject();
        try {
            String str = this.mContent;
            if (str != null) {
                jSONObject.putOpt("content", str);
            }
            jSONObject.putOpt("contentType", Integer.valueOf(this.mContentType));
            String str2 = this.mTextColor;
            if (str2 != null) {
                jSONObject.putOpt("textColor", str2);
            }
            String str3 = this.mTextGrayColor;
            if (str3 != null) {
                jSONObject.putOpt("textGrayColor", str3);
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "toJson err:", e);
        }
        return jSONObject;
    }

    public static TitleInfo parse(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Json is null!");
            }
            return parse(new JSONObject(str));
        } catch (Exception e) {
            SDKLog.e(TAG, "parse title info err:", e);
            return null;
        }
    }

    public static TitleInfo parse(JSONObject jSONObject) {
        try {
            if (jSONObject == null) {
                throw new IllegalArgumentException("Special Word is null!");
            }
            TitleInfo titleInfo = new TitleInfo();
            titleInfo.mContent = jSONObject.optString("content");
            titleInfo.mContentType = jSONObject.optInt("contentType");
            titleInfo.mTextColor = jSONObject.optString("textColor");
            titleInfo.mTextGrayColor = jSONObject.optString("textGrayColor");
            return titleInfo;
        } catch (Exception e) {
            SDKLog.e(TAG, "parse title info err:", e);
            return null;
        }
    }
}
