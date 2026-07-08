package net.aihelp.core.ui.adapter;

import java.util.List;

/* JADX INFO: loaded from: classes6.dex */
public interface ItemViewDelegate<T> {
    void convert(ViewHolder viewHolder, T t, int i);

    int getItemViewLayoutId();

    boolean isForViewType(T t, int i);

    void onDataSourceUpdated(List<T> list);
}
