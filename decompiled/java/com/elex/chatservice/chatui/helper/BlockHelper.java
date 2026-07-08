package com.elex.chatservice.chatui.helper;

import android.text.TextUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBDefinition;
import java.util.HashMap;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class BlockHelper {
    public static boolean isBlock(ChatChannel chatChannel) {
        if (!isSupport() || chatChannel == null || 2 != chatChannel.channelType) {
            return false;
        }
        String strReplace = chatChannel.channelID;
        if (strReplace.startsWith(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG)) {
            strReplace = strReplace.replace(DBDefinition.CHANNEL_ID_PREFIX_STANDALONG, "");
        }
        return isBlock(strReplace);
    }

    public static boolean isBlock(String str) {
        if (!isSupport() || TextUtils.isEmpty(str)) {
            return false;
        }
        List<String> blockList = UserManager.getInstance().getBlockList();
        if (blockList != null && blockList.contains(str)) {
            return true;
        }
        HashMap<String, UserInfo> friendMember = UserManager.getInstance().getFriendMember();
        if (friendMember != null && friendMember.containsKey(str)) {
            return false;
        }
        if (UserManager.getInstance().allianceMemberInfoMap == null) {
            return true;
        }
        return !UserManager.getInstance().allianceMemberInfoMap.containsKey(str);
    }

    public static boolean isSupport() {
        return SwitchManager.isEnable(Constant.CHAT_TITLE_DIALOG);
    }
}
