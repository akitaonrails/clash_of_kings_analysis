package com.elex.ecg.chatui.helper;

import android.app.Activity;
import android.view.View;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.view.dialog.DialogHelper;
import com.elex.ecg.chatui.data.model.IMessage;
import net.londatiga.android.ActionItem;
import net.londatiga.android.QuickAction;

/* JADX INFO: loaded from: classes3.dex */
public class MessageFloatClick implements View.OnClickListener {
    private static final String TAG = "MessageClick";
    private BaseQuickAdapter adapter;
    private BaseViewHolder holder;
    private View itemView;
    private IMessage message;
    private QuickAction quickAction;

    public MessageFloatClick(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, View view, IMessage iMessage) {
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
        try {
            if (!ChatArgHelper.checkMessage(iMessage)) {
                throw new IllegalArgumentException("UnSupport message arg!!!");
            }
            MsgItem msgItem = (MsgItem) iMessage.getMessage();
            Activity activity = DialogHelper.getActivity(view.getContext());
            if (activity != null && !activity.isFinishing()) {
                QuickAction quickAction = this.quickAction;
                if (quickAction != null) {
                    quickAction.setOnActionItemClickListener(null);
                }
                this.quickAction = new QuickAction(activity, 0);
                this.quickAction.addActionItem(new ActionItem(2, LanguageManager.getLangByKey(LanguageKeys.MENU_COPY)));
                this.quickAction.setOnActionItemClickListener(new MessageActionClick(this.itemView, msgItem));
                this.quickAction.currentTextView = view;
                this.quickAction.show(view);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "onMessageClick", e);
        }
    }
}
