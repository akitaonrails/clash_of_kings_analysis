package com.elex.chatservice.view.adapter;

import android.content.Context;
import android.view.View;
import android.view.ViewGroup;
import android.widget.LinearLayout;
import android.widget.SimpleAdapter;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.util.emoji.EmojiUtils;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class EmojAdapter extends SimpleAdapter {
    public EmojAdapter(Context context, List<? extends Map<String, ?>> list, int i, String[] strArr, int[] iArr) {
        super(context, list, i, strArr, iArr);
    }

    @Override // android.widget.SimpleAdapter, android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        try {
            view = super.getView(i, view, viewGroup);
            if (view instanceof LinearLayout) {
                setEmojiFont((LinearLayout) view);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return view;
    }

    public void setEmojiFont(LinearLayout linearLayout) {
        EmojiUtils.setTypeface((TextView) linearLayout.findViewById(R.id.emoji_image));
    }
}
