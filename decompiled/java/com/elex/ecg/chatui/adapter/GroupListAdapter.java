package com.elex.ecg.chatui.adapter;

import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.viewmodel.IGroupView;
import com.elex.ecg.chatui.widget.AvatarView;

/* JADX INFO: loaded from: classes3.dex */
public class GroupListAdapter extends BaseQuickAdapter<IGroupView, BaseViewHolder> {
    public GroupListAdapter() {
        super(R.layout.ecg_chatui_group_item);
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
    public void convert(BaseViewHolder baseViewHolder, IGroupView iGroupView) {
        if (iGroupView == null) {
            return;
        }
        baseViewHolder.setText(R.id.ecg_chatui_group_item_title, iGroupView.getTitle());
        baseViewHolder.setGone(R.id.ecg_chatui_group_item_divider, iGroupView.dividerEnable());
        iGroupView.setAvatar((AvatarView) baseViewHolder.getView(R.id.ecg_chatui_avater_container));
    }
}
