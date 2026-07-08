package com.elex.timeline.manager;

import android.util.Log;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.ndk.ECGUtils;
import com.google.gson.JsonObject;
import java.util.HashMap;
import java.util.Map;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class TimeLineDot {
    public static final String COMMENT_ID = "commentId";
    public static final String CREATE_UID = "createUid";
    public static final String DISAGREE_REGULATION = "DisagreeRegulation";
    public static final String ENTER_FORUM = "enterForum";
    public static final String ENTER_HEAD_BOX = "enterHeadBox";
    public static final String EVENT = "event";
    public static final String HEAD_BOX_ID = "headBoxId";
    public static final String REGULATION_VERSION = "regulationVersion";
    public static final String SELECT_HEAD_BOX = "selectHeadBox";
    public static final String STARY_TIME = "stayTime";
    private static final String TAG = "TimeLineDot";
    public static final String THEME_ID = "themeId";
    public static final String TOPIC_CREATE = "topic/create";
    public static final String TOPIC_ID = "topicId";
    public static final String URL_PATH = "urlPath";
    private static long sStartTime = -1;

    public static void dot(String str, long j) {
        dot(str, String.valueOf(j));
    }

    public static void dot(String str, String str2) {
        try {
            if (StringUtils.isEmpty(str) || StringUtils.isEmpty(str2)) {
                throw new NullPointerException("TimeLine Dot property or value is null!");
            }
            if (!ECGUtils.timeLineLogEnable()) {
                Log.d(TAG, "TimeLine Dot not support!");
                return;
            }
            JsonObject jsonObject = new JsonObject();
            jsonObject.addProperty(str, str2);
            String string = jsonObject.toString();
            Log.d(TAG, "TimeLine Dot result:" + string);
            JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{"CMYForum", string});
        } catch (Exception e) {
            Log.e(TAG, "TimeLine dot error:", e);
        }
    }

    public static void dot(Map<String, String> map) {
        if (map != null) {
            try {
                if (!map.isEmpty()) {
                    if (!ECGUtils.timeLineLogEnable()) {
                        Log.d(TAG, "TimeLine Dot not support!");
                        return;
                    }
                    JsonObject jsonObject = new JsonObject();
                    for (Map.Entry<String, String> entry : map.entrySet()) {
                        String key = entry.getKey();
                        String value = entry.getValue();
                        if (StringUtils.isEmpty(key) || StringUtils.isEmpty(value)) {
                            Log.e(TAG, "TimeLine Dot properties key or value is null, ignore!");
                        } else {
                            jsonObject.addProperty(key, value);
                        }
                    }
                    String string = jsonObject.toString();
                    Log.d(TAG, "TimeLine Dot result:" + string);
                    JniController.getInstance().excuteJNIVoidMethod("postEventlog", new Object[]{"CMYForum", string});
                    return;
                }
            } catch (Exception e) {
                Log.e(TAG, "TimeLine dot error:", e);
                return;
            }
        }
        throw new NullPointerException("TimeLine Dot properties is null!");
    }

    public static void dotStartTime() {
        dot("event", ENTER_FORUM);
        sStartTime = System.currentTimeMillis();
    }

    public static void dotEndTime() {
        long jCurrentTimeMillis = System.currentTimeMillis() - sStartTime;
        Log.d(TAG, "stayTime:" + jCurrentTimeMillis);
        if (jCurrentTimeMillis > 0) {
            dot(STARY_TIME, (jCurrentTimeMillis / 1000) + 1);
        } else {
            Log.e(TAG, "StayTime is error, ignore!");
        }
        sStartTime = -1L;
    }

    public static void dotEnterAvatarBoxActivity() {
        dot("event", ENTER_HEAD_BOX);
    }

    public static void doSelectAvatarBox(String str) {
        HashMap map = new HashMap();
        map.put("event", SELECT_HEAD_BOX);
        map.put(HEAD_BOX_ID, str);
        dot(map);
    }
}
