package com.elex.timeline.view.adapter;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import com.elex.timeline.R;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.view.viewholder.CommentListViewHolder;

/* JADX INFO: loaded from: classes3.dex */
public class CommentListAdapter extends BaseRecycleViewAdapter<CommentItem, CommentListViewHolder> {
    private Context context;

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public CommentListViewHolder onCreateViewHolder(ViewGroup viewGroup, int i) {
        return new CommentListViewHolder(this.context, LayoutInflater.from(viewGroup.getContext()).inflate(R.layout.layout_timeline_comment, viewGroup, false));
    }

    public CommentListAdapter(Context context) {
        this.context = context;
    }

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public void onBindViewHolder(CommentListViewHolder commentListViewHolder, final int i) {
        commentListViewHolder.update((CommentItem) this.datas.get(i));
        commentListViewHolder.itemView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.adapter.CommentListAdapter.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (CommentListAdapter.this.itemListener != null) {
                    CommentListAdapter.this.itemListener.onItemClick(i);
                }
            }
        });
        commentListViewHolder.itemView.setOnLongClickListener(new View.OnLongClickListener() { // from class: com.elex.timeline.view.adapter.CommentListAdapter.2
            @Override // android.view.View.OnLongClickListener
            public boolean onLongClick(View view) {
                if (CommentListAdapter.this.itemListener == null) {
                    return false;
                }
                CommentListAdapter.this.itemListener.onItemLongClick(i);
                return false;
            }
        });
    }

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public int getItemCount() {
        if (this.datas == null) {
            return 0;
        }
        return this.datas.size();
    }
}
