package com.elex.chatservice.view.allianceshare.adapter;

import android.content.Context;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.ImageView;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.view.allianceshare.controller.ImageDispalyManager;
import com.elex.chatservice.view.allianceshare.model.ImageBucket;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ImageBucketAdapter extends BaseAdapter {
    private Context mContext;
    private List<ImageBucket> mDataList;

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    public ImageBucketAdapter(Context context, List<ImageBucket> list) {
        this.mContext = context;
        this.mDataList = list;
    }

    @Override // android.widget.Adapter
    public int getCount() {
        return this.mDataList.size();
    }

    @Override // android.widget.Adapter
    public Object getItem(int i) {
        List<ImageBucket> list = this.mDataList;
        if (list == null || list.size() <= 0 || i < 0 || i >= this.mDataList.size()) {
            return null;
        }
        return this.mDataList.get(i);
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        ViewHolder viewHolder;
        if (view == null) {
            view = View.inflate(this.mContext, R.layout.item_bucket_list, null);
            viewHolder = new ViewHolder();
            viewHolder.coverImageView = (ImageView) view.findViewById(R.id.cover);
            viewHolder.titleTextView = (TextView) view.findViewById(R.id.title);
            viewHolder.countTextView = (TextView) view.findViewById(R.id.count);
            view.setTag(viewHolder);
        } else {
            viewHolder = (ViewHolder) view.getTag();
        }
        ImageBucket imageBucket = (ImageBucket) getItem(i);
        if (imageBucket != null) {
            if (imageBucket.imageList != null && imageBucket.imageList.size() > 0) {
                ImageDispalyManager.getInstance(this.mContext).displayBmp(viewHolder.coverImageView, imageBucket.imageList.get(0).thumbnailPath, imageBucket.imageList.get(0).sourcePath);
            } else {
                viewHolder.coverImageView.setImageBitmap(null);
            }
            viewHolder.titleTextView.setText(imageBucket.bucketName);
            viewHolder.countTextView.setText("" + imageBucket.count);
        }
        return view;
    }

    static class ViewHolder {
        private TextView countTextView;
        private ImageView coverImageView;
        private TextView titleTextView;

        ViewHolder() {
        }
    }
}
