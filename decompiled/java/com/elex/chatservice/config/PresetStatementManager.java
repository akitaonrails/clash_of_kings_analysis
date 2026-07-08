package com.elex.chatservice.config;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.PresetStatement;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class PresetStatementManager {
    private static final String TAG = "PresetStatementManager";
    private static List<PresetStatement> sPresetStatement = new ArrayList();

    public static void setPresetStatement(JSONObject jSONObject) {
        JSONObject jSONObjectOptJSONObject;
        JSONArray jSONArrayOptJSONArray;
        try {
            if (!jSONObject.has("presetText") || (jSONObjectOptJSONObject = jSONObject.optJSONObject("presetText")) == null || !jSONObjectOptJSONObject.has("knightTeam") || (jSONArrayOptJSONArray = jSONObjectOptJSONObject.optJSONArray("knightTeam")) == null) {
                return;
            }
            ArrayList arrayList = new ArrayList(jSONArrayOptJSONArray.length());
            for (int i = 0; i < jSONArrayOptJSONArray.length(); i++) {
                arrayList.add(jSONArrayOptJSONArray.optString(i, ""));
            }
            setPresetStatement(arrayList);
        } catch (Exception e) {
            SDKLog.e(TAG, "setPresetStatement err:", e);
        }
    }

    public static void setPresetStatement(List<String> list) {
        ArrayList arrayList = new ArrayList(list.size());
        for (String str : list) {
            if (!TextUtils.isEmpty(str)) {
                String langByKey = LanguageManager.getLangByKey(str);
                if (!TextUtils.isEmpty(langByKey)) {
                    arrayList.add(new PresetStatement(str, langByKey));
                }
            }
        }
        sPresetStatement.clear();
        sPresetStatement.addAll(arrayList);
    }

    public static List<PresetStatement> getPresetStatement() {
        return sPresetStatement;
    }
}
