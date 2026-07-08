package com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview;

import android.content.Context;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class RecyclerSwipeMenu {
    private Context mContext;
    private List<RecyclerSwipeMenuItem> mItems = new ArrayList();
    private int mViewType;

    public RecyclerSwipeMenu(Context context) {
        this.mContext = context;
    }

    public Context getContext() {
        return this.mContext;
    }

    public void addMenuItem(RecyclerSwipeMenuItem recyclerSwipeMenuItem) {
        this.mItems.add(recyclerSwipeMenuItem);
    }

    public void removeMenuItem(RecyclerSwipeMenuItem recyclerSwipeMenuItem) {
        this.mItems.remove(recyclerSwipeMenuItem);
    }

    public List<RecyclerSwipeMenuItem> getMenuItems() {
        return this.mItems;
    }

    public RecyclerSwipeMenuItem getMenuItem(int i) {
        return this.mItems.get(i);
    }

    public int getViewType() {
        return this.mViewType;
    }

    public void setViewType(int i) {
        this.mViewType = i;
    }
}
