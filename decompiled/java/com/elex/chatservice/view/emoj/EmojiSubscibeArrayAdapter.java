package com.elex.chatservice.view.emoj;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AbsListView;
import android.widget.BaseAdapter;
import android.widget.ImageView;
import com.bumptech.glide.Glide;
import com.elex.chatservice.R;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
final class EmojiSubscibeArrayAdapter extends BaseAdapter {
    private Context context;
    private List<EmojIcon> emojis;

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    EmojiSubscibeArrayAdapter(Context context, List<EmojIcon> list) {
        this.context = context;
        this.emojis = list;
    }

    @Override // android.widget.Adapter
    public int getCount() {
        return this.emojis.size();
    }

    @Override // android.widget.Adapter
    public EmojIcon getItem(int i) {
        return this.emojis.get(i);
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        ImageView imageView = (ImageView) view;
        if (imageView == null) {
            imageView = (ImageView) LayoutInflater.from(this.context).inflate(R.layout.emoji_subscribe_array_adapter_item, viewGroup, false);
        }
        EmojIcon item = getItem(i);
        if (item != null) {
            imageView.setContentDescription(item.getName());
            Glide.with(this.context).load(item.getBigCNDPath()).into(imageView);
            imageView.setLayoutParams((AbsListView.LayoutParams) imageView.getLayoutParams());
        }
        return imageView;
    }
}
