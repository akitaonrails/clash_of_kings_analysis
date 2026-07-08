package com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview;

import android.content.Context;
import android.graphics.drawable.ColorDrawable;
import android.view.ViewGroup;
import androidx.core.internal.view.SupportMenu;
import androidx.recyclerview.widget.RecyclerView;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerListView;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerView;

/* JADX INFO: loaded from: classes3.dex */
public class SwipeMenuRecyclerAdapter extends RecyclerView.Adapter<RecyclerView.ViewHolder> implements SwipeMenuRecyclerView.OnSwipeItemClickListener {
    private RecyclerView.Adapter<RecyclerView.ViewHolder> mAdapter;
    private Context mContext;
    private SwipeMenuHandle menuHandle;
    private SwipeMenuRecyclerListView.OnMenuItemClickListener onMenuItemClickListener;

    public SwipeMenuRecyclerAdapter(Context context, RecyclerView.Adapter<RecyclerView.ViewHolder> adapter) {
        this.mAdapter = adapter;
        this.mContext = context;
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerView.OnSwipeItemClickListener
    public void createMenu(RecyclerSwipeMenu recyclerSwipeMenu) {
        RecyclerSwipeMenuItem recyclerSwipeMenuItem = new RecyclerSwipeMenuItem(this.mContext);
        recyclerSwipeMenuItem.setTitle("Item 1");
        recyclerSwipeMenuItem.setBackground(new ColorDrawable(-7829368));
        recyclerSwipeMenuItem.setWidth(300);
        recyclerSwipeMenu.addMenuItem(recyclerSwipeMenuItem);
        RecyclerSwipeMenuItem recyclerSwipeMenuItem2 = new RecyclerSwipeMenuItem(this.mContext);
        recyclerSwipeMenuItem2.setTitle("Item 2");
        recyclerSwipeMenuItem2.setBackground(new ColorDrawable(SupportMenu.CATEGORY_MASK));
        recyclerSwipeMenuItem2.setWidth(300);
        recyclerSwipeMenu.addMenuItem(recyclerSwipeMenuItem2);
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerView.OnSwipeItemClickListener
    public void onItemClick(SwipeMenuRecyclerView swipeMenuRecyclerView, RecyclerSwipeMenu recyclerSwipeMenu, int i) {
        SwipeMenuRecyclerListView.OnMenuItemClickListener onMenuItemClickListener = this.onMenuItemClickListener;
        if (onMenuItemClickListener != null) {
            onMenuItemClickListener.onMenuItemClick(swipeMenuRecyclerView.getPosition(), recyclerSwipeMenu, i);
        }
    }

    public void setOnSwipeItemClickListener(SwipeMenuRecyclerListView.OnMenuItemClickListener onMenuItemClickListener) {
        this.onMenuItemClickListener = onMenuItemClickListener;
    }

    public void setSwipMenuHandle(SwipeMenuHandle swipeMenuHandle) {
        this.menuHandle = swipeMenuHandle;
    }

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public int getItemViewType(int i) {
        return this.mAdapter.getItemViewType(i);
    }

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public int getItemCount() {
        return this.mAdapter.getItemCount();
    }

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public void onBindViewHolder(RecyclerView.ViewHolder viewHolder, int i) {
        this.mAdapter.onBindViewHolder(viewHolder, i);
        SwipeMenuRecyclerLayout swipeMenuRecyclerLayout = (SwipeMenuRecyclerLayout) viewHolder.itemView;
        SwipeMenuHandle swipeMenuHandle = this.menuHandle;
        if (swipeMenuHandle != null) {
            swipeMenuRecyclerLayout.setVisibleMenu(swipeMenuHandle.getCurrentItemMenuTypeList(i));
        }
        swipeMenuRecyclerLayout.setPosition(i);
        swipeMenuRecyclerLayout.closeMenu();
    }

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public RecyclerView.ViewHolder onCreateViewHolder(ViewGroup viewGroup, int i) {
        RecyclerView.ViewHolder viewHolderOnCreateViewHolder = this.mAdapter.onCreateViewHolder(viewGroup, i);
        RecyclerSwipeMenu recyclerSwipeMenu = new RecyclerSwipeMenu(this.mContext);
        recyclerSwipeMenu.setViewType(i);
        createMenu(recyclerSwipeMenu);
        SwipeMenuRecyclerListView swipeMenuRecyclerListView = (SwipeMenuRecyclerListView) viewGroup;
        SwipeMenuRecyclerView swipeMenuRecyclerView = new SwipeMenuRecyclerView(recyclerSwipeMenu, swipeMenuRecyclerListView);
        swipeMenuRecyclerView.setOnSwipeItemClickListener(this);
        return new SwipeMenuLayoutHolder(new SwipeMenuRecyclerLayout(viewHolderOnCreateViewHolder.itemView, swipeMenuRecyclerView, swipeMenuRecyclerListView.getCloseInterpolator(), swipeMenuRecyclerListView.getOpenInterpolator()), viewHolderOnCreateViewHolder);
    }

    public void notifyDataSetChangedUI() {
        notifyDataSetChanged();
        RecyclerView.Adapter<RecyclerView.ViewHolder> adapter = this.mAdapter;
        if (adapter != null) {
            adapter.notifyDataSetChanged();
        }
    }

    public void notifyItemChangedUI(int i) {
        notifyItemChanged(i);
    }

    public void notifyItemRemovedUI(int i) {
        notifyItemRemoved(i);
        if (i != getItemCount()) {
            notifyItemRangeChanged(i, getItemCount() - i);
        }
    }
}
