package com.elex.chatservice.chatui.helper;

import android.text.TextUtils;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;

/* JADX INFO: loaded from: classes.dex */
public class AtMessageHelper {
    public static boolean isAtMessage(MsgItem msgItem) {
        String currentUserId = UserManager.getInstance().getCurrentUserId();
        if (TextUtils.isEmpty(currentUserId)) {
            return false;
        }
        return isAtMessage(msgItem, currentUserId);
    }

    public static boolean isAtMessage(MsgItem msgItem, String str) {
        if (!MaskWordManager.isMaskWord(msgItem) && !MaskWordManager.isCountryFilter(msgItem) && msgItem != null && msgItem.inputAtList != null) {
            for (InputAtContent inputAtContent : msgItem.inputAtList) {
                if (inputAtContent != null && !TextUtils.isEmpty(inputAtContent.getUid()) && inputAtContent.getUid().equals(str)) {
                    return true;
                }
            }
        }
        return false;
    }
}
