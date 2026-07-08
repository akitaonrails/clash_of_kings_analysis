package com.elex.ecg.chatui.adapter;

import android.content.Context;
import com.chad.library.adapter.base.BaseMultiItemQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.view.FloatMessageTextItemView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes3.dex */
public class ChatFloatAdapter extends BaseMultiItemQuickAdapter<IMessageView, BaseViewHolder> {
    private static final String TAG = "com.elex.ecg.chatui.adapter.ChatFloatAdapter";

    public void onDestroy() {
    }

    public ChatFloatAdapter(Context context) {
        super(new ArrayList());
        addItemType(0, R.layout.ecg_chatui_chat_float_message_text_item_layout);
        addItemType(1, R.layout.ecg_chatui_chat_float_message_text_item_layout);
        this.mContext = context;
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // com.chad.library.adapter.base.BaseQuickAdapter
    public void convert(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "convert");
        if (iMessageView == null) {
            return;
        }
        baseViewHolder.getItemViewType();
        bindTextMessage(baseViewHolder, iMessageView);
    }

    private void bindTextMessage(BaseViewHolder baseViewHolder, IMessageView iMessageView) {
        SDKLog.d(TAG, "bindTextMessage");
        ((FloatMessageTextItemView) baseViewHolder.itemView).setMessage(this, baseViewHolder, iMessageView);
    }
}
