package com.elex.chatservice.chatui.log;

import android.text.TextUtils;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.json.JSONArray;

/* JADX INFO: loaded from: classes.dex */
public class DotLog implements ILog {
    private static final String TAG = "DotLog";
    private int mLevel;
    private Map<String, String> mTag;

    private static class Instance {
        public static final DotLog instance = new DotLog();

        private Instance() {
        }
    }

    public static DotLog getInstance() {
        return Instance.instance;
    }

    private DotLog() {
        this.mLevel = 7;
        this.mTag = new ConcurrentHashMap();
    }

    public void setTag(JSONArray jSONArray) {
        if (jSONArray == null) {
            return;
        }
        for (int i = 0; i < jSONArray.length(); i++) {
            String strOptString = jSONArray.optString(i);
            if (!TextUtils.isEmpty(strOptString)) {
                this.mTag.put(strOptString, TAG);
            }
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public String getName() {
        return TAG;
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void setLevel(int i) {
        this.mLevel = i;
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public int getLevel() {
        return this.mLevel;
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void v(String str, String str2) {
        if (isEnableDot(2)) {
            dot(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void v(String str, String str2, Throwable th) {
        if (isEnableDot(2)) {
            dot(str, str2, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void d(String str, String str2) {
        if (isEnableDot(3)) {
            dot(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void d(String str, String str2, Throwable th) {
        if (isEnableDot(3)) {
            dot(str, str2, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void i(String str, String str2) {
        if (isEnableDot(4)) {
            dot(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void i(String str, String str2, Throwable th) {
        if (isEnableDot(4)) {
            dot(str, str2, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void w(String str, String str2) {
        if (isEnableDot(5)) {
            dot(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void w(String str, String str2, Throwable th) {
        if (isEnableDot(5)) {
            dot(str, str2, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void w(String str, Throwable th) {
        if (isEnableDot(5)) {
            dot(str, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void e(String str, String str2) {
        if (isEnableDot(6)) {
            dot(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void e(String str, String str2, Throwable th) {
        if (isEnableDot(6)) {
            dot(str, str2, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void wtf(String str, String str2) {
        if (isEnableDot(6)) {
            dot(str, str2);
        }
    }

    private boolean isEnableDot(int i) {
        return SwitchManager.isEnable(Constant.CHAT_LOG_DOT) && this.mLevel <= i;
    }

    private void dot(String str, String str2) {
        dot(str, str2, null);
    }

    public void dot(String str, Throwable th) {
        dot(str, "", th);
    }

    private void dot(String str, String str2, Throwable th) {
        Map<String, String> map = this.mTag;
        if (map == null || !map.containsKey(str)) {
            return;
        }
        ChatDot.dotCrashLog(str, str2, th);
    }
}
