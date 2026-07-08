package com.elex.chatservice.model.viewholder;

import android.util.SparseArray;
import android.view.View;

/* JADX INFO: loaded from: classes3.dex */
public class SparseArrayViewHolder extends MessageViewHolder {
    public SparseArray<View> viewHolderSparseArray;

    public SparseArrayViewHolder() {
        this.viewHolderSparseArray = null;
        this.viewHolderSparseArray = new SparseArray<>();
    }

    @Override // com.elex.chatservice.model.viewholder.MessageViewHolder
    public View findViewById(View view, int i) {
        SparseArray<View> sparseArray = this.viewHolderSparseArray;
        if (sparseArray == null) {
            return null;
        }
        View view2 = sparseArray.get(i);
        if (view2 != null) {
            return view2;
        }
        View viewFindViewById = view.findViewById(i);
        this.viewHolderSparseArray.put(i, viewFindViewById);
        return viewFindViewById;
    }
}
