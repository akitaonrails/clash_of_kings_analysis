package com.elex.chatservice.chatui.helper;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TimeManager;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class RallyMessageHelper {
    private static final String TAG = "RallyMessageHelper";

    public static boolean isSupport() {
        return SwitchManager.isEnable(Constant.CHAT_EXPIRED_CONVERSATION);
    }

    public static boolean isSupportOp(MsgItem msgItem) {
        return isRallyMessage(msgItem) && SwitchManager.isEnable(Constant.CHAT_BUILD_UP_MESSAGE);
    }

    public static boolean isRallyMessage(MsgItem msgItem) {
        return msgItem != null && (msgItem.isRallyMessage() || msgItem.isNewRallyMsg());
    }

    public static String getTeamUuid(MsgItem msgItem) {
        if (msgItem != null) {
            try {
                if (!TextUtils.isEmpty(msgItem.attachmentId)) {
                    return new JSONObject(msgItem.attachmentId).optString("teamUuid");
                }
            } catch (JSONException unused) {
                return msgItem.attachmentId;
            } catch (Exception e) {
                SDKLog.e(TAG, "getTeamUuid err:", e);
                return null;
            }
        }
        return null;
    }

    public static boolean isExpire(MsgItem msgItem) {
        try {
            if (isSupport() && isRallyMessage(msgItem) && msgItem != null && !TextUtils.isEmpty(msgItem.attachmentId)) {
                JSONObject jSONObject = new JSONObject(msgItem.attachmentId);
                if (!jSONObject.has(SDKConstants.PARAM_END_TIME)) {
                    return false;
                }
                long j = jSONObject.getLong(SDKConstants.PARAM_END_TIME);
                long currentTime = TimeManager.getInstance().getCurrentTime();
                SDKLog.d(TAG, "isExpire expireTime:" + j + ", currentTime:" + currentTime);
                return j < currentTime;
            }
            return false;
        } catch (JSONException unused) {
            return false;
        } catch (Exception e) {
            SDKLog.e(TAG, "isExpire err:", e);
            return false;
        }
    }

    public static BuildUpExtra parseExtra(String str) {
        return BuildUpExtra.parse(str);
    }

    public static class BuildUpExtra {
        private String dialog;
        private int endTime;
        private List<String> nameList = new ArrayList();
        private int post;
        private String teamUuid;

        public String getDialog() {
            return this.dialog;
        }

        public int getEndTime() {
            return this.endTime;
        }

        public List<String> getNameList() {
            return this.nameList;
        }

        public int getPost() {
            return this.post;
        }

        public String getTeamUuid() {
            return this.teamUuid;
        }

        public static BuildUpExtra parse(String str) {
            BuildUpExtra buildUpExtra = new BuildUpExtra();
            try {
            } catch (Exception e) {
                SDKLog.e(RallyMessageHelper.TAG, "parse err:", e);
            }
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Json is null!");
            }
            JSONObject jSONObject = new JSONObject(str);
            buildUpExtra.dialog = jSONObject.optString("dialog");
            JSONArray jSONArrayOptJSONArray = jSONObject.optJSONArray("msgarr");
            if (jSONArrayOptJSONArray != null) {
                for (int i = 0; i < jSONArrayOptJSONArray.length(); i++) {
                    String strOptString = jSONArrayOptJSONArray.optString(i);
                    if (!TextUtils.isEmpty(strOptString)) {
                        buildUpExtra.nameList.add(strOptString);
                    }
                }
            }
            buildUpExtra.endTime = jSONObject.optInt(SDKConstants.PARAM_END_TIME);
            buildUpExtra.post = jSONObject.optInt("post");
            buildUpExtra.teamUuid = jSONObject.optString("teamUuid");
            return buildUpExtra;
        }
    }
}
