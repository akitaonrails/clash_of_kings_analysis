package com.elex.ecg.chatui.helper;

import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.ecg.chatui.adapter.ChatAdapter;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class AutoTranslateHelper {
    private static final String TAG = "AutoTranslateHelper";

    public static void translate(int i, IConversationView iConversationView, RecyclerView recyclerView, ChatAdapter chatAdapter) {
        try {
            int channelType = ConversationType.toChannelType(i);
            String channelId = getChannelId(iConversationView);
            if (!TranslateHelper.isSupportAutoTranslate(channelType)) {
                SDKLog.d(TAG, "translate is not support multi");
            } else {
                TranslateHelper.autoTranslate(channelType, channelId, getAutoTranslateList(recyclerView, chatAdapter));
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "translate err:", e);
        }
    }

    private static List<MsgItem> getAutoTranslateList(RecyclerView recyclerView, ChatAdapter chatAdapter) {
        int maxChatTranslateCount = TranslateHelper.getMaxChatTranslateCount();
        ArrayList arrayList = new ArrayList(maxChatTranslateCount);
        try {
            if (!(recyclerView.getLayoutManager() instanceof LinearLayoutManager)) {
                return arrayList;
            }
            int itemCount = chatAdapter.getItemCount();
            int i = 0;
            for (int iFindFirstVisibleItemPosition = ((LinearLayoutManager) recyclerView.getLayoutManager()).findFirstVisibleItemPosition(); iFindFirstVisibleItemPosition < itemCount; iFindFirstVisibleItemPosition++) {
                IMessageView iMessageView = (IMessageView) chatAdapter.getItem(iFindFirstVisibleItemPosition);
                if (iMessageView != null && (iMessageView.getMessage() instanceof IMessage)) {
                    IMessage message = iMessageView.getMessage();
                    if (message.isAutoTranslateEnable() && !message.hasTranslated()) {
                        arrayList.add((MsgItem) message.getMessage());
                        int i2 = i + 1;
                        if (i > maxChatTranslateCount) {
                            break;
                        }
                        i = i2;
                    }
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "getAutoTranslateList err:", e);
        }
        return arrayList;
    }

    private static String getChannelId(IConversationView iConversationView) {
        ChatChannel chatChannel;
        if (iConversationView == null || iConversationView.getConversation() == null) {
            return "";
        }
        IConversation conversation = iConversationView.getConversation();
        if (!(conversation.getConversation() instanceof ChatChannel) || (chatChannel = (ChatChannel) conversation.getConversation()) == null) {
            return "";
        }
        return chatChannel.channelID;
    }
}
