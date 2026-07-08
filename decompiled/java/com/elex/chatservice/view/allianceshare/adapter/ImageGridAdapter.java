package com.elex.chatservice.view.allianceshare.adapter;

import android.content.Context;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.ImageView;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.view.allianceshare.controller.ImageDispalyManager;
import com.elex.chatservice.view.allianceshare.model.ImageItem;
import com.elex.chatservice.view.allianceshare.util.AllianceShareManager;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ImageGridAdapter extends BaseAdapter {
    private Context mContext;
    private List<ImageItem> mDataList;

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    public ImageGridAdapter(Context context, List<ImageItem> list) {
        this.mContext = context;
        this.mDataList = list;
    }

    @Override // android.widget.Adapter
    public int getCount() {
        List<ImageItem> list = this.mDataList;
        if (list == null) {
            return 0;
        }
        return list.size();
    }

    @Override // android.widget.Adapter
    public Object getItem(int i) {
        List<ImageItem> list = this.mDataList;
        if (list == null || list.size() <= 0 || i < 0 || i >= this.mDataList.size()) {
            return null;
        }
        return this.mDataList.get(i);
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        ViewHolder viewHolder;
        if (view == null) {
            view = View.inflate(this.mContext, R.layout.item_image_list, null);
            viewHolder = new ViewHolder();
            viewHolder.imageIv = (ImageView) view.findViewById(R.id.image);
            viewHolder.selectedImageView = (ImageView) view.findViewById(R.id.selected_tag);
            viewHolder.selectedBgTextView = (TextView) view.findViewById(R.id.image_selected_bg);
            view.setTag(viewHolder);
        } else {
            viewHolder = (ViewHolder) view.getTag();
        }
        ImageItem imageItem = (ImageItem) getItem(i);
        if (imageItem != null) {
            ImageDispalyManager.getInstance(this.mContext).displayBmp(viewHolder.imageIv, imageItem.thumbnailPath, imageItem.sourcePath);
            if (AllianceShareManager.getInstance().containsSelelctedImageKey(imageItem.sourcePath)) {
                viewHolder.selectedImageView.setImageDrawable(this.mContext.getResources().getDrawable(R.drawable.mail_checked));
                viewHolder.selectedImageView.setVisibility(0);
            } else {
                viewHolder.selectedImageView.setImageDrawable(null);
                viewHolder.selectedImageView.setVisibility(8);
            }
        }
        return view;
    }

    static class ViewHolder {
        private ImageView imageIv;
        private TextView selectedBgTextView;
        private ImageView selectedImageView;

        ViewHolder() {
        }
    }
}
