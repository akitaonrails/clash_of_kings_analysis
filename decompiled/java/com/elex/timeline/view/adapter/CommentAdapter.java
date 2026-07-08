package com.elex.timeline.view.adapter;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import com.elex.timeline.R;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.view.viewholder.CommentTextViewHolder;

/* JADX INFO: loaded from: classes3.dex */
public class CommentAdapter extends BaseRecycleViewAdapter<CommentItem, CommentTextViewHolder> {
    private Context context;

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public CommentTextViewHolder onCreateViewHolder(ViewGroup viewGroup, int i) {
        return new CommentTextViewHolder(this.context, LayoutInflater.from(viewGroup.getContext()).inflate(R.layout.layout_timeline_comment, viewGroup, false), 1);
    }

    public CommentAdapter(Context context) {
        this.context = context;
    }

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public void onBindViewHolder(CommentTextViewHolder commentTextViewHolder, final int i) {
        commentTextViewHolder.update((CommentItem) this.datas.get(i));
        commentTextViewHolder.itemView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.adapter.CommentAdapter.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (CommentAdapter.this.itemListener != null) {
                    CommentAdapter.this.itemListener.onItemClick(i);
                }
            }
        });
        commentTextViewHolder.itemView.setOnLongClickListener(new View.OnLongClickListener() { // from class: com.elex.timeline.view.adapter.CommentAdapter.2
            @Override // android.view.View.OnLongClickListener
            public boolean onLongClick(View view) {
                if (CommentAdapter.this.itemListener == null) {
                    return false;
                }
                CommentAdapter.this.itemListener.onItemLongClick(i);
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
