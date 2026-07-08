package com.elex.chatservice.chatui.message;

import android.graphics.Color;
import android.text.SpannableStringBuilder;
import android.text.TextPaint;
import android.text.TextUtils;
import android.text.style.BackgroundColorSpan;
import android.text.style.ForegroundColorSpan;
import android.text.style.UnderlineSpan;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import java.util.regex.Pattern;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
abstract class MessageSpan {
    private static final String TAG = "MessageSpan";
    public static final int TYPE_DIALOG = 2;
    public static final int TYPE_TEXT = 1;
    public static final int TYPE_XML = 3;
    public static final int TYPE_XML_PRO = 4;
    protected static final Pattern sPattern = Pattern.compile("\\{\\d+\\}");
    protected String mBackgroundColor;
    protected ClickInfo mClickInfo;
    protected int mContentType;
    protected String mProName;

    public void appendSpan(MsgItem msgItem, String str, boolean z, SpannableStringBuilder spannableStringBuilder) {
    }

    protected void appendTextSpanExtension(MsgItem msgItem, String str, boolean z, SpannableStringBuilder spannableStringBuilder) {
    }

    MessageSpan() {
    }

    public void setContentType(int i) {
        this.mContentType = i;
    }

    protected void appendTextSpan(MsgItem msgItem, String str, SpannableStringBuilder spannableStringBuilder, String str2, String str3, String str4, String str5, ClickInfo clickInfo, boolean z) {
        int iIndexOf;
        int length;
        if (TextUtils.isEmpty(str) || spannableStringBuilder == null || TextUtils.isEmpty(str2) || (iIndexOf = str.indexOf(str2)) < 0 || iIndexOf > str.length() - 1 || (length = str2.length() + iIndexOf) < 0 || length > str.length()) {
            return;
        }
        if (!z) {
            appendTextColorSpan(spannableStringBuilder, iIndexOf, length, str3);
        }
        if (!TextUtils.isEmpty(str5)) {
            appendUnderlineColorSpan(spannableStringBuilder, iIndexOf, length, str5);
        }
        appendTextSpanExtension(msgItem, str, z, spannableStringBuilder);
        if (!SwitchManager.isEnable(Constant.CHAT_COMMON_MESSAGE_CLICK) || z) {
            return;
        }
        appendClickSpan(msgItem, spannableStringBuilder, iIndexOf, length, clickInfo);
    }

    protected static void appendTextColorSpan(SpannableStringBuilder spannableStringBuilder, int i, int i2, String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        try {
            spannableStringBuilder.setSpan(new ForegroundColorSpan(Color.parseColor(str)), i, i2, 33);
        } catch (Exception e) {
            SDKLog.e(TAG, "appendTextColorSpan err:", e);
        }
    }

    protected static void appendUnderlineColorSpan(SpannableStringBuilder spannableStringBuilder, int i, int i2, String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        try {
            spannableStringBuilder.setSpan(new UnderlineColorText(str), i, i2, 33);
        } catch (Exception e) {
            SDKLog.e(TAG, "appendTextColorSpan err:", e);
        }
    }

    protected static void appendBackgroundSpan(SpannableStringBuilder spannableStringBuilder, int i, int i2, String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        try {
            spannableStringBuilder.setSpan(new BackgroundColorSpan(Color.parseColor(str)), i, i2, 33);
        } catch (Exception e) {
            SDKLog.e(TAG, "appendBackgroundSpan err:", e);
        }
    }

    protected static void appendClickSpan(MsgItem msgItem, SpannableStringBuilder spannableStringBuilder, int i, int i2, ClickInfo clickInfo) {
        if (clickInfo != null) {
            spannableStringBuilder.setSpan(new MessageClickSpan(msgItem, clickInfo), i, i2, 33);
        }
    }

    protected JSONObject toJson() {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.putOpt("xmlPropertyName", this.mProName);
            jSONObject.putOpt("backGroundColor", this.mBackgroundColor);
            jSONObject.putOpt("contentType", Integer.valueOf(this.mContentType));
            ClickInfo clickInfo = this.mClickInfo;
            if (clickInfo != null) {
                jSONObject.putOpt("clickInfo", clickInfo.toJson());
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "toJson err:", e);
        }
        return jSONObject;
    }

    protected static String getText(String str, int i, String str2) {
        if (i == 2) {
            return getTextByDialog(str);
        }
        if (i == 3) {
            return getTextByXmlId(str);
        }
        return i == 4 ? getTextByXmlId(str, str2) : str;
    }

    protected static String getTextByDialog(String str) {
        return LanguageManager.getLangByKey(str);
    }

    protected static String getTextByXmlId(String str) {
        return (String) JniController.getInstance().excuteJNIMethod("getNameById", new Object[]{str});
    }

    protected static String getTextByXmlId(String str, String str2) {
        return (String) JniController.getInstance().excuteJNIMethod("getPropById", new Object[]{str, str2});
    }

    public static class UnderlineColorText extends UnderlineSpan {
        private String underlineColor;

        public UnderlineColorText(String str) {
            this.underlineColor = str;
        }

        @Override // android.text.style.UnderlineSpan, android.text.style.CharacterStyle
        public void updateDrawState(TextPaint textPaint) {
            int color;
            try {
                if (TextUtils.isEmpty(this.underlineColor)) {
                    color = textPaint.getColor();
                } else {
                    color = Color.parseColor(this.underlineColor);
                }
                TextPaint.class.getMethod("setUnderlineText", Integer.TYPE, Float.TYPE).invoke(textPaint, Integer.valueOf(color), Float.valueOf(1.0f));
            } catch (Exception unused) {
                textPaint.setUnderlineText(true);
            }
        }
    }

    public static void parse(MessageSpan messageSpan, JSONObject jSONObject) {
        messageSpan.mBackgroundColor = jSONObject.optString("backGroundColor");
        messageSpan.mContentType = jSONObject.optInt("contentType", -1);
        messageSpan.mProName = jSONObject.optString("xmlPropertyName");
        messageSpan.mClickInfo = ClickInfo.parse(jSONObject.optJSONObject("clickInfo"));
    }
}
