package com.elex.ecg.chatui.adapter;

import android.text.TextUtils;
import android.widget.CompoundButton;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.viewmodel.IChatSettingView;

/* JADX INFO: loaded from: classes3.dex */
public class ChatSettingAdapter extends BaseQuickAdapter<IChatSettingView, BaseViewHolder> {
    public ChatSettingAdapter() {
        super(R.layout.ecg_chatui_chat_setting_item);
    }

    @Override // com.chad.library.adapter.base.BaseQuickAdapter, androidx.recyclerview.widget.RecyclerView.Adapter
    public int getItemCount() {
        if (this.mData == null) {
            return 0;
        }
        return this.mData.size();
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // com.chad.library.adapter.base.BaseQuickAdapter
    public void convert(BaseViewHolder baseViewHolder, final IChatSettingView iChatSettingView) {
        if (iChatSettingView == null) {
            return;
        }
        String content = iChatSettingView.getContent();
        baseViewHolder.setText(R.id.ecg_chatui_chat_setting_title, iChatSettingView.getTitle());
        baseViewHolder.setGone(R.id.ecg_chatui_chat_setting_content, !TextUtils.isEmpty(content));
        baseViewHolder.setText(R.id.ecg_chatui_chat_setting_content, content);
        baseViewHolder.setChecked(R.id.ecg_chatui_chat_setting_choice, iChatSettingView.isCheck());
        baseViewHolder.setOnCheckedChangeListener(R.id.ecg_chatui_chat_setting_choice, new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.ecg.chatui.adapter.ChatSettingAdapter.1
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                iChatSettingView.checkSetting(z);
            }
        });
    }
}
