package com.elex.timeline.widget.superrecyclerview.swipe;

import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.RecyclerView;

/* JADX INFO: loaded from: classes3.dex */
public class SparseItemRemoveAnimator extends DefaultItemAnimator {
    private boolean skipNext = false;

    public void setSkipNext(boolean z) {
        this.skipNext = z;
    }

    @Override // androidx.recyclerview.widget.DefaultItemAnimator, androidx.recyclerview.widget.SimpleItemAnimator
    public boolean animateRemove(RecyclerView.ViewHolder viewHolder) {
        if (!this.skipNext) {
            return super.animateRemove(viewHolder);
        }
        dispatchRemoveFinished(viewHolder);
        this.skipNext = false;
        return false;
    }
}
