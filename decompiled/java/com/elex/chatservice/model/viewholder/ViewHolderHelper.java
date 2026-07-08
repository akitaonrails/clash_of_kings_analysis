package com.elex.chatservice.model.viewholder;

import android.view.View;

/* JADX INFO: loaded from: classes3.dex */
public class ViewHolderHelper {
    public static <T extends View> T get(View view, int i) {
        if (view == null) {
            return null;
        }
        SparseArrayViewHolder sparseArrayViewHolder = (SparseArrayViewHolder) view.getTag();
        if (sparseArrayViewHolder == null) {
            sparseArrayViewHolder = new SparseArrayViewHolder();
            view.setTag(sparseArrayViewHolder);
        }
        if (sparseArrayViewHolder != null) {
            return (T) sparseArrayViewHolder.findViewById(view, i);
        }
        return null;
    }

    public static MessageViewHolder getViewHolder(View view) {
        if (view == null) {
            return null;
        }
        return (MessageViewHolder) view.getTag();
    }
}
