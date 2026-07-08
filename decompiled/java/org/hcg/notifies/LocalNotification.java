package org.hcg.notifies;

import android.content.SharedPreferences;
import android.util.Log;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import java.util.Date;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes7.dex */
public class LocalNotification {
    String activityClassName;
    public String code = "";
    public String tickerText = "";
    public String title = "";
    public String body = "";
    public int messageType = -1;
    public boolean playSound = false;
    public boolean vibrate = false;
    public int iconResourceId = 0;
    public int numberAnnotation = 0;
    public boolean cancelOnSelect = false;
    public boolean repeatAlertUntilAcknowledged = false;
    public boolean ongoing = false;
    public String alertPolicy = "";
    public String soundKey = "";
    public String soundName = "";
    public String pushType = "0";
    public boolean hasAction = true;
    public byte[] actionData = new byte[0];
    public Date fireDate = new Date();
    public int repeatInterval = 0;
    public int notifyId = 0;

    public LocalNotification(String str) {
        this.activityClassName = str;
    }

    public void serialize(SharedPreferences sharedPreferences) {
        SharedPreferences.Editor editorEdit = sharedPreferences.edit();
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.putOpt("notifyId", Integer.valueOf(this.notifyId));
            jSONObject.putOpt(AuthorizationResponseParser.CODE, this.code);
            jSONObject.putOpt("tickerText", this.tickerText);
            jSONObject.putOpt("title", this.title);
            jSONObject.putOpt(SDKConstants.PARAM_A2U_BODY, this.body);
            jSONObject.putOpt("messageType", Integer.valueOf(this.messageType));
            jSONObject.putOpt("playSound", Boolean.valueOf(this.playSound));
            jSONObject.putOpt("vibrate", Boolean.valueOf(this.vibrate));
            jSONObject.putOpt("iconResourceId", Integer.valueOf(this.iconResourceId));
            jSONObject.putOpt("numberAnnotation", Integer.valueOf(this.numberAnnotation));
            jSONObject.putOpt("cancelOnSelect", Boolean.valueOf(this.cancelOnSelect));
            jSONObject.putOpt("repeatAlertUntilAcknowledged", Boolean.valueOf(this.repeatAlertUntilAcknowledged));
            jSONObject.putOpt("ongoing", Boolean.valueOf(this.ongoing));
            jSONObject.putOpt("alertPolicy", this.alertPolicy);
            jSONObject.putOpt("hasAction", Boolean.valueOf(this.hasAction));
            jSONObject.putOpt("soundName", this.soundName);
            jSONObject.putOpt("fireDate", this.fireDate);
            jSONObject.putOpt("repeatInterval", Integer.valueOf(this.repeatInterval));
            jSONObject.putOpt("activityClassName", this.activityClassName);
            int i = 0;
            while (true) {
                byte[] bArr = this.actionData;
                if (i >= bArr.length) {
                    break;
                }
                jSONObject.accumulate("actionData", Integer.valueOf(bArr[i]));
                i++;
            }
        } catch (Exception unused) {
            Log.d("LocalNotification::serialize", "Exception");
        }
        editorEdit.putString(this.code, jSONObject.toString());
        editorEdit.commit();
    }

    public void deserialize(SharedPreferences sharedPreferences) {
        JSONObject jSONObject;
        try {
            jSONObject = new JSONObject(sharedPreferences.getString(this.code, ""));
        } catch (Exception unused) {
            Log.d("LocalNotification::deserialize", "No valid JSON string Exception");
            jSONObject = null;
        }
        if (jSONObject != null) {
            this.code = jSONObject.optString(AuthorizationResponseParser.CODE, this.code);
            this.tickerText = jSONObject.optString("tickerText", this.tickerText);
            this.title = jSONObject.optString("title", this.title);
            this.body = jSONObject.optString(SDKConstants.PARAM_A2U_BODY, this.body);
            this.messageType = jSONObject.optInt("messageType", this.messageType);
            this.playSound = jSONObject.optBoolean("playSound", this.playSound);
            this.vibrate = jSONObject.optBoolean("vibrate", this.vibrate);
            this.iconResourceId = jSONObject.optInt("iconResourceId", this.iconResourceId);
            this.numberAnnotation = jSONObject.optInt("numberAnnotation", this.numberAnnotation);
            this.cancelOnSelect = jSONObject.optBoolean("cancelOnSelect", this.cancelOnSelect);
            this.repeatAlertUntilAcknowledged = jSONObject.optBoolean("repeatAlertUntilAcknowledged", this.repeatAlertUntilAcknowledged);
            this.ongoing = jSONObject.optBoolean("ongoing", this.ongoing);
            this.alertPolicy = jSONObject.optString("alertPolicy", this.alertPolicy);
            this.hasAction = jSONObject.optBoolean("hasAction", this.hasAction);
            this.soundName = jSONObject.optString("soundName", this.soundName);
            this.activityClassName = jSONObject.optString("activityClassName", this.activityClassName);
            this.fireDate = new Date(jSONObject.optLong("fireDate", this.fireDate.getTime()));
            this.repeatInterval = jSONObject.optInt("repeatInterval", this.repeatInterval);
            try {
                JSONArray jSONArray = jSONObject.getJSONArray("actionData");
                int length = jSONArray.length();
                this.actionData = new byte[length];
                for (int i = 0; i < length; i++) {
                    this.actionData[i] = (byte) jSONArray.getInt(i);
                }
            } catch (Exception unused2) {
                Log.d("LocalNotification::deserialize", "Exception while reading actionData");
            }
        }
    }
}
