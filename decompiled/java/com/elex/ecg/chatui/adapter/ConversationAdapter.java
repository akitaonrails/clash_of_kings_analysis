package com.elex.ecg.chatui.adapter;

import android.text.Spannable;
import android.text.TextUtils;
import android.widget.TextView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IRecipient;
import com.elex.ecg.chatui.data.model.impl.conversation.AllianceSystemConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.CountrySystemConversation;
import com.elex.ecg.chatui.helper.TextMessageHelper;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.view.swipe.SkinCompatSwipeLayout;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.impl.conversation.BlockConversationItem;
import com.elex.ecg.chatui.viewmodel.impl.conversation.ModConversationItem;
import com.elex.ecg.chatui.widget.AvatarView;
import com.elex.ecg.chatui.widget.NameView;

/* JADX INFO: loaded from: classes3.dex */
public class ConversationAdapter extends BaseQuickAdapter<IConversationView, BaseViewHolder> {
    private static final String TAG = "ConversationAdapter";

    /* JADX WARN: Illegal instructions before constructor call */
    public ConversationAdapter() {
        int i;
        if (SwitchManager.isEnable(Constant.CHAT_MESSAGE_DELETE)) {
            i = R.layout.ecg_chatui_fragment_messages_swipe_item;
        } else {
            i = R.layout.ecg_chatui_fragment_messages_item;
        }
        super(i);
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // com.chad.library.adapter.base.BaseQuickAdapter
    public void convert(BaseViewHolder baseViewHolder, IConversationView iConversationView) {
        if (iConversationView == null) {
            return;
        }
        if (SwitchManager.isEnable(Constant.CHAT_MESSAGE_DELETE)) {
            ((SkinCompatSwipeLayout) baseViewHolder.getView(R.id.ecg_chatui_fragment_messages_swipe_item)).setLeftSwipe(true);
            baseViewHolder.setText(R.id.ecg_chatui_fragment_messages_item_delete, LanguageManager.getLangKey("115890"));
            baseViewHolder.setGone(R.id.ecg_chatui_fragment_messages_item_delete, iConversationView.deleteEnable());
            baseViewHolder.addOnClickListener(R.id.ecg_chatui_fragment_messages_item);
            baseViewHolder.addOnClickListener(R.id.ecg_chatui_fragment_messages_item_delete);
        }
        IRecipient recipient = iConversationView.getConversation() == null ? null : iConversationView.getConversation().getRecipient();
        if (recipient != null && (recipient.getRecipient() instanceof IFriend)) {
            IFriend iFriend = (IFriend) recipient.getRecipient();
            ((NameView) baseViewHolder.getView(R.id.ecg_chatui_name_container)).setName(iConversationView.getTitle(), iFriend.getVip(), iFriend.isSVip());
        } else {
            ((NameView) baseViewHolder.getView(R.id.ecg_chatui_name_container)).setName(iConversationView.getTitle(), null, false);
        }
        Spannable conversationText = TextMessageHelper.getConversationText(iConversationView.getConversation(), (TextView) baseViewHolder.getView(R.id.ecg_chatui_fragment_messages_item_content));
        baseViewHolder.setGone(R.id.ecg_chatui_fragment_messages_item_content, true ^ TextUtils.isEmpty(conversationText));
        baseViewHolder.setText(R.id.ecg_chatui_fragment_messages_item_content, conversationText);
        baseViewHolder.setText(R.id.ecg_chatui_fragment_messages_item_time, iConversationView.getTime());
        baseViewHolder.setGone(R.id.ecg_chatui_fragment_messages_item_divider, iConversationView.dividerEnable());
        iConversationView.setAvatar((AvatarView) baseViewHolder.getView(R.id.ecg_chatui_avater_container));
        setUnreadUI(baseViewHolder, iConversationView);
    }

    private void setUnreadUI(BaseViewHolder baseViewHolder, IConversationView iConversationView) {
        int unreadType = getUnreadType(iConversationView);
        boolean zHasUnread = iConversationView.hasUnread();
        int unreadCount = iConversationView.getUnreadCount();
        SDKLog.d(TAG, "unreadType:" + unreadType + ", hasUnread:" + zHasUnread + ", unreadCount:" + unreadCount);
        setUnreadCountView(baseViewHolder, unreadType, zHasUnread, unreadCount);
    }

    private void setUnreadCountView(BaseViewHolder baseViewHolder, int i, boolean z, int i2) {
        if (i == 1) {
            baseViewHolder.setGone(R.id.ecg_chatui_fragment_messages_unread_indicate_container, z);
            baseViewHolder.setGone(R.id.ecg_chatui_fragment_messages_unread_indicate_text, false);
            baseViewHolder.setText(R.id.ecg_chatui_fragment_messages_unread_indicate_text, "");
        } else {
            if (i == 2) {
                baseViewHolder.setGone(R.id.ecg_chatui_fragment_messages_unread_indicate_container, z);
                baseViewHolder.setGone(R.id.ecg_chatui_fragment_messages_unread_indicate_text, true);
                baseViewHolder.setText(R.id.ecg_chatui_fragment_messages_unread_indicate_text, i2 + "");
                return;
            }
            baseViewHolder.setGone(R.id.ecg_chatui_fragment_messages_unread_indicate_container, false);
            baseViewHolder.setGone(R.id.ecg_chatui_fragment_messages_unread_indicate_text, false);
        }
    }

    private int getUnreadType(IConversationView iConversationView) {
        if (iConversationView instanceof ModConversationItem) {
            if (ConfigManager.getInstance().getChatSetting() == null) {
                return 0;
            }
            return ConfigManager.getInstance().getChatSetting().getModMessageTip();
        }
        if (iConversationView instanceof BlockConversationItem) {
            if (ConfigManager.getInstance().getChatSetting() == null) {
                return 0;
            }
            return ConfigManager.getInstance().getChatSetting().getStrangerMessageBoxTip();
        }
        IConversation conversation = iConversationView.getConversation();
        if (conversation == null) {
            return 0;
        }
        if (conversation instanceof CountrySystemConversation) {
            if (ConfigManager.getInstance().getChatSetting() == null) {
                return 0;
            }
            return ConfigManager.getInstance().getChatSetting().getCountrySystemTip();
        }
        if (conversation instanceof AllianceSystemConversation) {
            if (ConfigManager.getInstance().getChatSetting() == null) {
                return 0;
            }
            return ConfigManager.getInstance().getChatSetting().getCountrySystemTip();
        }
        int type = conversation.getType();
        if (type == 4 || type == 7) {
            if (ConfigManager.getInstance().getChatSetting() == null) {
                return 0;
            }
            return ConfigManager.getInstance().getChatSetting().getNormalGroupChatTip();
        }
        if (type == 3) {
            if (ConfigManager.getInstance().getChatSetting() == null) {
                return 0;
            }
            return ConfigManager.getInstance().getChatSetting().getSingleChatTip();
        }
        if (type == 1000) {
            if (ConfigManager.getInstance().getChatSetting() == null) {
                return 0;
            }
            return ConfigManager.getInstance().getChatSetting().getSaCampTip();
        }
        if (type == 1001) {
            if (ConfigManager.getInstance().getChatSetting() == null) {
                return 0;
            }
            return ConfigManager.getInstance().getChatSetting().getSectForceTip();
        }
        if (type == 1002) {
            if (ConfigManager.getInstance().getChatSetting() == null) {
                return 0;
            }
            return ConfigManager.getInstance().getChatSetting().getBattleChatTipByBattleType(ChatServiceController.battleType);
        }
        if (type != 1003 || ConfigManager.getInstance().getChatSetting() == null) {
            return 0;
        }
        return ConfigManager.getInstance().getChatSetting().getBattleCampChatTipByBattleType(ChatServiceController.battleType);
    }
}
