package com.elex.chatservice.chatui.message;

import android.text.Spannable;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.time.TimeHelper;
import com.elex.chatservice.model.TimeManager;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class EndTimeInfo {
    private static final String TAG = "EndTimeInfo";
    protected int mEndTime;
    protected String mTextColor;

    public int getExpireDuration() {
        return this.mEndTime - TimeManager.getInstance().getCurrentTime();
    }

    public Spannable getSpan() {
        String duration = TimeHelper.formatDuration(getExpireDuration() * 1000);
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(duration);
        MessageSpan.appendTextColorSpan(spannableStringBuilder, 0, duration.length(), this.mTextColor);
        return spannableStringBuilder;
    }

    public JSONObject toJson() {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.putOpt(SDKConstants.PARAM_END_TIME, Integer.valueOf(this.mEndTime));
            String str = this.mTextColor;
            if (str != null) {
                jSONObject.putOpt("textColor", str);
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "toJson err:", e);
        }
        return jSONObject;
    }

    public static EndTimeInfo parse(String str) {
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

    public static EndTimeInfo parse(JSONObject jSONObject) {
        try {
            if (jSONObject == null) {
                throw new IllegalArgumentException("Special Word is null!");
            }
            EndTimeInfo endTimeInfo = new EndTimeInfo();
            endTimeInfo.mEndTime = jSONObject.optInt(SDKConstants.PARAM_END_TIME);
            endTimeInfo.mTextColor = jSONObject.optString("textColor");
            return endTimeInfo;
        } catch (Exception e) {
            SDKLog.e(TAG, "parse endTime info err:", e);
            return null;
        }
    }
}
