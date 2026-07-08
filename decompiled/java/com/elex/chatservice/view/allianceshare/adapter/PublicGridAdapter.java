package com.elex.chatservice.view.allianceshare.adapter;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.ImageView;
import android.widget.LinearLayout;
import com.elex.chatservice.R;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import com.elex.chatservice.view.allianceshare.model.ImageItem;
import com.elex.chatservice.view.allianceshare.util.AllianceShareManager;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class PublicGridAdapter extends BaseAdapter {
    private static final int ITEM_TYPE_ADD = 1;
    private static final int ITEM_TYPE_NORMAL = 0;
    private MyActionBarActivity activity;
    private Drawable addImageIcon;
    private LayoutInflater inflater;
    private List<ImageItem> mDataList = new ArrayList();

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    @Override // android.widget.BaseAdapter, android.widget.Adapter
    public int getViewTypeCount() {
        return 2;
    }

    public PublicGridAdapter(MyActionBarActivity myActionBarActivity) {
        this.activity = myActionBarActivity;
        this.inflater = (LayoutInflater) myActionBarActivity.getSystemService("layout_inflater");
        refreshAdapter();
    }

    public void refreshAdapter() {
        List<ImageItem> selctedImageArray = AllianceShareManager.getInstance().getSelctedImageArray();
        this.mDataList = selctedImageArray;
        if (selctedImageArray.size() < 9) {
            ImageItem imageItem = new ImageItem();
            imageItem.isAddBtn = true;
            this.mDataList.add(imageItem);
        }
        notifyDataSetChanged();
    }

    @Override // android.widget.Adapter
    public int getCount() {
        List<ImageItem> list = this.mDataList;
        if (list != null) {
            return list.size();
        }
        return 0;
    }

    @Override // android.widget.Adapter
    public Object getItem(int i) {
        List<ImageItem> list = this.mDataList;
        if (list == null || i < 0 || i >= list.size()) {
            return null;
        }
        return this.mDataList.get(i);
    }

    @Override // android.widget.BaseAdapter, android.widget.Adapter
    public int getItemViewType(int i) {
        ImageItem imageItem;
        if (i < 0 || i >= this.mDataList.size() || (imageItem = this.mDataList.get(i)) == null) {
            return -1;
        }
        return imageItem.isAddBtn ? 1 : 0;
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        ImageView imageView;
        if (view == null) {
            view = this.inflater.inflate(R.layout.item_share_grid, viewGroup, false);
            imageView = (ImageView) view.findViewById(R.id.item_grid_image);
            adjustImageSize(imageView);
            view.setTag(imageView);
        } else {
            imageView = (ImageView) view.getTag();
        }
        int itemViewType = getItemViewType(i);
        if (itemViewType == 1) {
            if (this.addImageIcon == null) {
                this.addImageIcon = this.activity.getResources().getDrawable(R.drawable.share_grid_add_pic);
            }
            imageView.setImageDrawable(this.addImageIcon);
        } else if (itemViewType == 0) {
            ImageItem imageItem = (ImageItem) getItem(i);
            if (imageItem != null) {
                ImageUtil.loadAllianeShareImage((Context) this.activity, imageView, imageItem.sourcePath, true);
            }
        } else {
            imageView.setVisibility(8);
        }
        return view;
    }

    private void adjustImageSize(ImageView imageView) {
        int iDip2px;
        if (imageView != null) {
            int screenWidth = ScaleUtil.getScreenWidth();
            System.out.println("screenWidth:" + screenWidth);
            ScaleUtil.dip2px(70.0f);
            int i = screenWidth <= 1080 ? screenWidth : 1080;
            if (!ScaleUtil.isPad()) {
                iDip2px = (((screenWidth - ScaleUtil.dip2px(10.0f)) - ScaleUtil.dip2px(15.0f)) - (ScaleUtil.dip2px(10.0f) * 3)) / 4;
            } else {
                iDip2px = (((i - ScaleUtil.dip2px(10.0f)) - ScaleUtil.dip2px(15.0f)) - (ScaleUtil.dip2px(10.0f) * 3)) / 4;
            }
            LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) imageView.getLayoutParams();
            layoutParams.width = iDip2px;
            layoutParams.height = iDip2px;
            imageView.setLayoutParams(layoutParams);
        }
    }
}
