package com.elex.chatservice.chatui.message;

import android.text.Spannable;
import android.text.SpannableString;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.webview.WebViewActivity;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class CommonMessage {
    private static final String TAG = "CommonMessage";
    public static final int TYPE_ALL = 100;
    public static final int TYPE_ALLIANCE = 1;
    public static final int TYPE_COUNTRY = 0;
    public static final int TYPE_GROUP = 3;
    public static final int TYPE_USER = 2;
    protected String channelId;
    protected int channelType;
    protected String content;
    protected MessageExtra extra;
    protected int post;

    public int getChannelType() {
        return this.channelType;
    }

    public String getChannelId() {
        return this.channelId;
    }

    public int getPost() {
        return this.post;
    }

    public String getContent() {
        return this.content;
    }

    public MessageExtra getExtra() {
        return this.extra;
    }

    public void setChannelType(int i) {
        this.channelType = i;
    }

    public void setChannelId(String str) {
        this.channelId = str;
    }

    public void setPost(int i) {
        this.post = i;
    }

    public void setContent(String str) {
        this.content = str;
    }

    public void setExtra(MessageExtra messageExtra) {
        this.extra = messageExtra;
    }

    public Spannable getMessage() {
        if (TextUtils.isEmpty(this.content)) {
            return new SpannableString("");
        }
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(this.content);
        MessageExtra messageExtra = this.extra;
        if (messageExtra != null) {
            messageExtra.appendSpan(this.content, false, spannableStringBuilder);
        }
        return spannableStringBuilder;
    }

    public static CommonMessage parse(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Json is null!");
            }
            CommonMessage commonMessage = new CommonMessage();
            JSONObject jSONObject = new JSONObject(str);
            commonMessage.channelType = jSONObject.optInt("channelType", -1);
            commonMessage.channelId = jSONObject.optString("channelId");
            commonMessage.content = jSONObject.optString("content");
            commonMessage.post = jSONObject.optInt("post", -1);
            MessageExtra messageExtra = MessageExtra.parse(jSONObject.optJSONObject(WebViewActivity.EXTRA_KEY));
            commonMessage.extra = messageExtra;
            messageExtra.mPost = commonMessage.post;
            return commonMessage;
        } catch (Exception e) {
            SDKLog.e(TAG, "parse common message err:", e);
            return null;
        }
    }
}
