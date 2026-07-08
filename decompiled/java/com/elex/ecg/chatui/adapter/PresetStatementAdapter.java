package com.elex.ecg.chatui.adapter;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.TextView;
import com.elex.chatservice.model.PresetStatement;
import com.elex.ecg.chatui.lib.R;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class PresetStatementAdapter extends BaseAdapter {
    private Context mContext;
    private List<PresetStatement> mPresetStatementList;

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    public PresetStatementAdapter(Context context, List<PresetStatement> list) {
        this.mContext = context;
        this.mPresetStatementList = list;
    }

    @Override // android.widget.Adapter
    public int getCount() {
        List<PresetStatement> list = this.mPresetStatementList;
        if (list == null) {
            return 0;
        }
        return list.size();
    }

    @Override // android.widget.Adapter
    public PresetStatement getItem(int i) {
        List<PresetStatement> list = this.mPresetStatementList;
        if (list == null) {
            return null;
        }
        return list.get(i);
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        ViewHolder viewHolder;
        if (view == null) {
            view = LayoutInflater.from(this.mContext).inflate(R.layout.ecg_chatui_preset_statement_item, (ViewGroup) null);
            viewHolder = new ViewHolder();
            viewHolder.presetStatementItemView = (TextView) view.findViewById(R.id.ecg_chatui_preset_statement_item_title);
            view.setTag(viewHolder);
        } else {
            viewHolder = (ViewHolder) view.getTag();
        }
        PresetStatement presetStatement = this.mPresetStatementList.get(i);
        if (presetStatement != null) {
            viewHolder.presetStatementItemView.setText(presetStatement.getContent());
        }
        return view;
    }

    public void setData(List<PresetStatement> list) {
        this.mPresetStatementList = list;
    }

    static class ViewHolder {
        TextView presetStatementItemView;

        ViewHolder() {
        }
    }
}
