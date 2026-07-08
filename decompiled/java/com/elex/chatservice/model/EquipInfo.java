package com.elex.chatservice.model;

import android.util.Log;
import org.apache.commons.lang3.StringUtils;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class EquipInfo {
    private static final String TAG = "EquipInfo";
    private String dialogId;
    private String id;
    private String name;
    private int nameColor = -1;
    private String nameDialog;

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String getName() {
        return this.name;
    }

    public String getNameDialog() {
        return this.nameDialog;
    }

    public void setName(String str) {
        this.name = LanguageManager.getLangByKey(str);
        this.nameDialog = str;
    }

    public int getNameColor() {
        return this.nameColor;
    }

    public void setNameColor(int i) {
        this.nameColor = i;
    }

    public String getDialogId() {
        return this.dialogId;
    }

    public void setDialogId(String str) {
        this.dialogId = str;
    }

    public String getText() {
        return LanguageManager.getLangByKey(this.dialogId, this.name);
    }

    public static EquipInfo parse(String str) {
        Log.d(TAG, "extra:" + str);
        EquipInfo equipInfo = new EquipInfo();
        try {
            JSONObject jSONObject = new JSONObject(str);
            equipInfo.setId(jSONObject.getString("equipId"));
            parseAttachment(equipInfo, jSONObject.getString("attachmentId"));
            equipInfo.setDialogId(jSONObject.getString("dialog"));
        } catch (Exception unused) {
            parseAttachment(equipInfo, str);
            equipInfo.setDialogId(LanguageKeys.TIP_EQUIP_SHARE);
        }
        return equipInfo;
    }

    private static void parseAttachment(EquipInfo equipInfo, String str) {
        String[] strArrSplit = str.split("\\|");
        if (strArrSplit == null || strArrSplit.length < 2) {
            equipInfo.setName("");
            return;
        }
        equipInfo.setName(strArrSplit[1]);
        if (StringUtils.isNumeric(strArrSplit[0])) {
            equipInfo.setNameColor(Integer.parseInt(strArrSplit[0]));
        }
    }
}
