package com.elex.chatservice.view.recyclerrefreshview;

import android.view.View;
import android.widget.LinearLayout;
import androidx.recyclerview.widget.RecyclerView;
import com.elex.chatservice.R;

/* JADX INFO: loaded from: classes3.dex */
public class LoadMoreRecyclerViewHolder extends RecyclerView.ViewHolder {
    public LinearLayout loading_layout;

    public LoadMoreRecyclerViewHolder(View view) {
        super(view);
        this.loading_layout = (LinearLayout) view.findViewById(R.id.loading_layout);
    }
}
