package com.elex.ecg.chatui.adapter;

import android.content.Context;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.TextView;
import com.elex.chatservice.chatui.mamager.model.RedPackagePayItem;
import com.elex.ecg.chatui.lib.R;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackagePayItemAdapter extends BaseAdapter {
    private static final String TAG = "RedPackagePayItemAdapter";
    private Context mContext;
    private List<RedPackagePayItem> mPayItems;

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    public RedPackagePayItemAdapter(Context context, List<RedPackagePayItem> list) {
        this.mContext = context;
        this.mPayItems = list;
    }

    @Override // android.widget.Adapter
    public int getCount() {
        List<RedPackagePayItem> list = this.mPayItems;
        if (list == null) {
            return 0;
        }
        return list.size();
    }

    @Override // android.widget.Adapter
    public RedPackagePayItem getItem(int i) {
        List<RedPackagePayItem> list = this.mPayItems;
        if (list == null) {
            return null;
        }
        return list.get(i);
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        ViewHolder viewHolder;
        if (view == null) {
            view = View.inflate(this.mContext, R.layout.ecg_chatui_red_package_pay_item, null);
            viewHolder = new ViewHolder();
            viewHolder.payItemView = (TextView) view.findViewById(R.id.ecg_chatui_red_package_pay_item);
            view.setTag(viewHolder);
        } else {
            viewHolder = (ViewHolder) view.getTag();
        }
        RedPackagePayItem redPackagePayItem = this.mPayItems.get(i);
        if (redPackagePayItem != null) {
            viewHolder.payItemView.setText(redPackagePayItem.getPrice());
        }
        return view;
    }

    static class ViewHolder {
        TextView payItemView;

        ViewHolder() {
        }
    }
}
