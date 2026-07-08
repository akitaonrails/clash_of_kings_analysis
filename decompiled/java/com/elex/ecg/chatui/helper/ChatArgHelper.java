package com.elex.ecg.chatui.helper;

import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserInfo;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IGroup;
import com.elex.ecg.chatui.data.model.IMessage;

/* JADX INFO: loaded from: classes3.dex */
public class ChatArgHelper {
    public static boolean checkMessage(IMessage iMessage) {
        return (iMessage == null || iMessage.getMessage() == null || !(iMessage.getMessage() instanceof MsgItem)) ? false : true;
    }

    public static boolean checkConversation(IConversation iConversation) {
        return (iConversation == null || iConversation.getConversation() == null || !(iConversation.getConversation() instanceof ChatChannel)) ? false : true;
    }

    public static boolean checkFriend(IFriend iFriend) {
        return (iFriend == null || iFriend.getFriend() == null || !(iFriend.getFriend() instanceof UserInfo)) ? false : true;
    }

    public static boolean checkGroup(IGroup iGroup) {
        return (iGroup == null || iGroup.getGroup() == null || !(iGroup.getGroup() instanceof ChatChannel)) ? false : true;
    }
}
