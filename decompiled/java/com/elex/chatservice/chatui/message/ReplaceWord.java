package com.elex.chatservice.chatui.message;

import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.MsgItem;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ReplaceWord extends MessageSpan {
    private static final String TAG = "ReplaceWord";
    protected String mContent;
    protected String mTextColor;
    protected String mUnderlineColor;

    @Override // com.elex.chatservice.chatui.message.MessageSpan
    public /* bridge */ /* synthetic */ void setContentType(int i) {
        super.setContentType(i);
    }

    @Override // com.elex.chatservice.chatui.message.MessageSpan
    public void appendSpan(MsgItem msgItem, String str, boolean z, SpannableStringBuilder spannableStringBuilder) {
        if (TextUtils.isEmpty(str) || spannableStringBuilder == null) {
            return;
        }
        String text = getText(this.mContent, this.mContentType, this.mProName);
        if (TextUtils.isEmpty(text)) {
            return;
        }
        appendTextSpan(msgItem, str, spannableStringBuilder, text, this.mTextColor, this.mBackgroundColor, this.mUnderlineColor, this.mClickInfo, z);
    }

    public String getContent() {
        return getText(this.mContent, this.mContentType, this.mProName);
    }

    @Override // com.elex.chatservice.chatui.message.MessageSpan
    public JSONObject toJson() {
        JSONObject json = super.toJson();
        try {
            json.putOpt("content", this.mContent);
            json.putOpt("color", this.mTextColor);
            json.putOpt("underlineColor", this.mUnderlineColor);
        } catch (Exception e) {
            SDKLog.d(TAG, "toJson err:", e);
        }
        return json;
    }

    public static ReplaceWord parse(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Json is null!");
            }
            return parse(new JSONObject(str));
        } catch (Exception e) {
            SDKLog.e(TAG, "parse replace word err:", e);
            return null;
        }
    }

    public static ReplaceWord parse(JSONObject jSONObject) {
        try {
            if (jSONObject == null) {
                throw new IllegalArgumentException("Replace Word is null!");
            }
            ReplaceWord replaceWord = new ReplaceWord();
            replaceWord.mContent = jSONObject.optString("content");
            replaceWord.mTextColor = jSONObject.optString("color");
            replaceWord.mUnderlineColor = jSONObject.optString("underlineColor");
            parse(replaceWord, jSONObject);
            return replaceWord;
        } catch (Exception e) {
            SDKLog.e(TAG, "parse replace word err:", e);
            return null;
        }
    }
}
