package com.elex.ecg.chatui.adapter;

import android.content.Context;
import android.os.Handler;
import android.text.TextUtils;
import com.chad.library.adapter.base.BaseMultiItemQuickAdapter;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.view.MemberAttributeItemView;
import com.elex.ecg.chatui.view.MessageBuildUpItemView;
import com.elex.ecg.chatui.view.MessageImageItemView;
import com.elex.ecg.chatui.view.MessageLordShowdownItemView;
import com.elex.ecg.chatui.view.MessageRedPackageItemView;
import com.elex.ecg.chatui.view.MessageTextItemView;
import com.elex.ecg.chatui.view.MessageTipItemView;
import com.elex.ecg.chatui.view.MessageVoiceItemView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/* JADX INFO: loaded from: classes3.dex */
public class ChatAdapter extends BaseMultiItemQuickAdapter<IMessageView, BaseViewHolder> {
    private static final String TAG = "com.elex.ecg.chatui.adapter.ChatAdapter";
    private Set<String> mChoice;
    private boolean mChoiceMode;
    private Handler mMainHandler;

    public ChatAdapter(Context context) {
        super(new ArrayList());
        this.mChoiceMode = false;
        this.mChoice = new HashSet();
        addItemType(0, R.layout.ecg_chatui_chat_message_text_receive_item_layout);
        addItemType(1, R.layout.ecg_chatui_chat_message_text_send_item_layout);
        addItemType(2, R.layout.ecg_chatui_chat_message_image_receive_item_layout);
        addItemType(3, R.layout.ecg_chatui_chat_message_image_send_item_layout);
        addItemType(4, R.layout.ecg_chatui_chat_message_red_package_receive_item_layout);
        addItemType(5, R.layout.ecg_chatui_chat_message_red_package_send_item_layout);
        addItemType(6, R.layout.ecg_chatui_chat_message_tip_item_layout);
        addItemType(7, R.layout.ecg_chatui_chat_message_member_attribute_item_layout);
        addItemType(8, R.layout.ecg_chatui_chat_message_voice_receive_item_layout);
        addItemType(9, R.layout.ecg_chatui_chat_message_voice_send_item_layout);
        addItemType(10, R.layout.ecg_chatui_chat_message_build_up_receive_item_layout);
        addItemType(11, R.layout.ecg_chatui_chat_message_build_up_send_item_layout);
        addItemType(12, R.layout.ecg_chatui_chat_message_lord_showdown_item_layout);
        this.mContext = context;
        this.mMainHandler = new Handler();
    }

    public void onDestroy() {
        this.mChoice.clear();
    }

    public boolean isChoiceMode() {
        return this.mChoiceMode;
    }

    public void setChoiceMode(boolean z) {
        if (this.mChoiceMode != z) {
            this.mChoice.clear();
            this.mChoiceMode = z;
            this.mMainHandler.post(new Runnable() { // from class: com.elex.ecg.chatui.adapter.ChatAdapter.1
                @Override // java.lang.Runnable
                public void run() {
                    ChatAdapter.this.notifyDataSetChanged();
                }
            });
        }
    }

    public List<String> getChoiceList() {
        return new ArrayList(this.mChoice);
    }

    public boolean isItemChecked(int i) {
        IFriend sender = getSender(i);
        if (sender == null) {
            return false;
        }
        String friendId = sender.getFriendId();
        if (TextUtils.isEmpty(sender.getFriendId())) {
            return false;
        }
        return this.mChoice.contains(friendId);
    }

    public void setItemChecked(int i, boolean z) {
        setItemChecked(i, z, true);
    }

    public void setItemChecked(int i, boolean z, final boolean z2) {
        IFriend sender = getSender(i);
        if (sender == null) {
            return;
        }
        String friendId = sender.getFriendId();
        if (TextUtils.isEmpty(sender.getFriendId())) {
            return;
        }
        if (z) {
            this.mChoice.add(friendId);
        } else {
            this.mChoice.remove(friendId);
        }
        this.mMainHandler.post(new Runnable() { // from class: com.elex.ecg.chatui.adapter.ChatAdapter$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m330lambda$setItemChecked$0$comelexecgchatuiadapterChatAdapter(z2);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$setItemChecked$0$com-elex-ecg-chatui-adapter-ChatAdapter, reason: not valid java name */
    /* synthetic */ void m330lambda$setItemChecked$0$comelexecgchatuiadapterChatAdapter(boolean z) {
        if (z) {
            notifyDataSetChanged();
        }
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // com.chad.library.adapter.base.BaseQuickAdapter
    public void convert(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "convert");
        if (iMessageView == null) {
        }
        switch (baseViewHolder.getItemViewType()) {
            case 0:
            case 1:
                bindTextMessage(baseViewHolder, iMessageView);
                break;
            case 2:
            case 3:
                bindImageMessage(baseViewHolder, iMessageView);
                break;
            case 4:
            case 5:
                bindRedPackageMessage(baseViewHolder, iMessageView);
                break;
            case 6:
                bindTipMessage(baseViewHolder, iMessageView);
                break;
            case 7:
                bindMemberAttributeMessage(baseViewHolder, iMessageView);
                break;
            case 8:
            case 9:
                bindVoiceMessage(baseViewHolder, iMessageView);
                break;
            case 10:
            case 11:
                bindBuildUpMessage(baseViewHolder, iMessageView);
                break;
            case 12:
                bindLordShowdownMessage(baseViewHolder, iMessageView);
                break;
        }
    }

    private void bindTextMessage(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "bindTextMessage");
        ((MessageTextItemView) baseViewHolder.itemView).setMessage(this, baseViewHolder, iMessageView);
    }

    private void bindImageMessage(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "bindImageMessage");
        ((MessageImageItemView) baseViewHolder.itemView).setMessage(this, baseViewHolder, iMessageView);
    }

    private void bindRedPackageMessage(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "bindRedPackageMessage");
        ((MessageRedPackageItemView) baseViewHolder.itemView).setMessage(this, baseViewHolder, iMessageView);
    }

    private void bindTipMessage(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "bindTipMessage");
        ((MessageTipItemView) baseViewHolder.itemView).setMessage(iMessageView);
    }

    private void bindMemberAttributeMessage(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "bindMemberAttributeMessage");
        ((MemberAttributeItemView) baseViewHolder.itemView).setMessage(iMessageView);
    }

    private void bindVoiceMessage(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "bindVoiceMessage");
        ((MessageVoiceItemView) baseViewHolder.itemView).setMessage(this, baseViewHolder, iMessageView);
    }

    private void bindBuildUpMessage(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "bindBuildUpMessage");
        ((MessageBuildUpItemView) baseViewHolder.itemView).setMessage(this, baseViewHolder, iMessageView);
    }

    private void bindLordShowdownMessage(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "bindLordShowdownMessage");
        ((MessageLordShowdownItemView) baseViewHolder.itemView).setMessage(this, baseViewHolder, iMessageView);
    }

    private IFriend getSender(int i) {
        IMessageView iMessageView = (IMessageView) getItem(i);
        if (iMessageView == null || iMessageView.getMessage() == null) {
            return null;
        }
        return iMessageView.getMessage().getSender();
    }

    public static boolean isChoiceMode(BaseQuickAdapter baseQuickAdapter) {
        return (baseQuickAdapter instanceof ChatAdapter) && ((ChatAdapter) baseQuickAdapter).isChoiceMode();
    }

    public static boolean isItemChecked(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder) {
        return isItemChecked(baseQuickAdapter, baseViewHolder.getAdapterPosition());
    }

    public static boolean isItemChecked(BaseQuickAdapter baseQuickAdapter, int i) {
        return (baseQuickAdapter instanceof ChatAdapter) && ((ChatAdapter) baseQuickAdapter).isItemChecked(i);
    }

    public static void setItemChecked(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder) {
        setItemChecked(baseQuickAdapter, baseViewHolder.getAdapterPosition());
    }

    public static void setItemChecked(BaseQuickAdapter baseQuickAdapter, int i) {
        boolean zIsItemChecked = isItemChecked(baseQuickAdapter, i);
        if (baseQuickAdapter instanceof ChatAdapter) {
            ((ChatAdapter) baseQuickAdapter).setItemChecked(i, !zIsItemChecked);
        }
    }
}
