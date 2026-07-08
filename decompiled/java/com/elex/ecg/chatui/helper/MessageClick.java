package com.elex.ecg.chatui.helper;

import android.app.Activity;
import android.view.View;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.chatui.handler.HandlerManager;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.message.MessageExtra;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.view.ChatQuickActionFactory;
import com.elex.ecg.chatui.activity.ChatActivity;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.data.model.IMessage;
import net.londatiga.android.QuickAction;

/* JADX INFO: loaded from: classes3.dex */
public class MessageClick implements View.OnClickListener {
    private static final String TAG = "MessageClick";
    private BaseQuickAdapter adapter;
    private BaseViewHolder holder;
    private View itemView;
    private IMessage message;
    private QuickAction quickAction;

    public MessageClick(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, View view, IMessage iMessage) {
        this.adapter = baseQuickAdapter;
        this.holder = baseViewHolder;
        this.itemView = view;
        this.message = iMessage;
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        SDKLog.d(TAG, "onClick");
        onMessageClick(view, this.message);
    }

    private void onMessageClick(View view, IMessage iMessage) {
        BaseViewHolder baseViewHolder;
        try {
            if (!ChatArgHelper.checkMessage(iMessage)) {
                throw new IllegalArgumentException("UnSupport message arg!!!");
            }
            MsgItem msgItem = (MsgItem) iMessage.getMessage();
            if (msgItem.isRedPackageMessage()) {
                HandlerManager.getInstance().getRedPackageHandler().handleOnClick(view.getContext(), msgItem);
                return;
            }
            if (msgItem.isAudioMessage()) {
                return;
            }
            if (msgItem.isNewBattleReport()) {
                ServiceInterface.showForumActivity(2, ChatServiceController.hostActivity, msgItem.media);
                return;
            }
            if (msgItem.isGoldCoinFountain()) {
                if (MsgItem.isSupportGoldCoin()) {
                    GameAction.onGoldCoinFountain("showGameLink|" + msgItem.actionArgs, msgItem.post);
                    return;
                }
                return;
            }
            if (msgItem.isSingleChatCommon()) {
                if (MsgItem.isSupportSingleChatCommon()) {
                    GameAction.onSingleChatCommon("showGameLink|" + msgItem.actionArgs, msgItem.post);
                    return;
                }
                return;
            }
            if (msgItem.isCommonSys()) {
                if (MsgItem.isSupportCommon()) {
                    GameAction.onGoldCoinFountain("showGameLink|" + msgItem.actionArgs, msgItem.post);
                    return;
                }
                return;
            }
            if (!CommonMessageHelper.isCommonMessage(msgItem) && !CommonMessageHelper.isGameShare(msgItem)) {
                Activity currentActivity = ChatServiceController.getCurrentActivity();
                if (currentActivity == null || currentActivity.isFinishing() || isSoftKeyBoardShow(currentActivity)) {
                    return;
                }
                QuickAction quickAction = this.quickAction;
                if (quickAction != null) {
                    quickAction.setOnActionItemClickListener(null);
                }
                QuickAction quickActionCreateQuickAction = ChatQuickActionFactory.createQuickAction(currentActivity, msgItem);
                this.quickAction = quickActionCreateQuickAction;
                quickActionCreateQuickAction.setOnActionItemClickListener(new MessageActionClick(this.itemView, msgItem));
                this.quickAction.currentTextView = view;
                this.quickAction.show(view);
                return;
            }
            MessageExtra.gotoGame(view.getContext(), msgItem);
            if (this.adapter == null || (baseViewHolder = this.holder) == null) {
                return;
            }
            this.adapter.refreshNotifyItemChanged(baseViewHolder.getLayoutPosition());
        } catch (Exception e) {
            SDKLog.e(TAG, "onMessageClick", e);
        }
    }

    private boolean isSoftKeyBoardShow(Activity activity) {
        if (activity instanceof ChatActivity) {
            return ((ChatActivity) activity).isSoftKeyBoardShow();
        }
        if (activity instanceof ChatMainActivity) {
            return ((ChatMainActivity) activity).isSoftKeyBoardShow();
        }
        return false;
    }
}
