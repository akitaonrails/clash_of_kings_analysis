package com.elex.ecg.chatui.adapter;

import android.util.Log;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.viewmodel.IRedPackageFriendView;
import com.elex.ecg.chatui.widget.AvatarView;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageDetailAdapter extends BaseQuickAdapter<IRedPackageFriendView, BaseViewHolder> {
    private static final String TAG = "RedPackageDetailAdapter";

    public RedPackageDetailAdapter() {
        super(R.layout.ecg_chatui_red_package_detail_item);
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
    public void convert(BaseViewHolder baseViewHolder, IRedPackageFriendView iRedPackageFriendView) {
        Log.d(TAG, "convert");
        if (iRedPackageFriendView == null) {
            return;
        }
        baseViewHolder.setText(R.id.ecg_chatui_red_package_item_title, iRedPackageFriendView.getTitle());
        baseViewHolder.setText(R.id.ecg_chatui_red_package_item_content, iRedPackageFriendView.getContent());
        baseViewHolder.setText(R.id.ecg_chatui_red_package_item_count, iRedPackageFriendView.getReceiveCount());
        baseViewHolder.setImageDrawable(R.id.ecg_chatui_red_package_item_icon, iRedPackageFriendView.getIconDrawable());
        baseViewHolder.setBackgroundRes(R.id.ecg_chatui_red_package_item_container, getBackgroundResId(baseViewHolder));
        iRedPackageFriendView.setAvatar((AvatarView) baseViewHolder.getView(R.id.ecg_chatui_avater_container));
    }

    private int getBackgroundResId(BaseViewHolder baseViewHolder) {
        if (baseViewHolder.getAdapterPosition() % 2 == 0) {
            return com.elex.ecg.chatui.skin.R.color.ecg_chatui_red_package_detail_item_light_background_color;
        }
        return com.elex.ecg.chatui.skin.R.color.ecg_chatui_red_package_detail_item_dark_background_color;
    }
}
