package com.elex.chatservice.model.viewholder;

import android.view.View;
import java.util.HashMap;

/* JADX INFO: loaded from: classes3.dex */
public class HashMapViewHolder extends MessageViewHolder {
    public HashMap<Integer, View> viewHolderHashMap;

    public HashMapViewHolder() {
        this.viewHolderHashMap = null;
        this.viewHolderHashMap = new HashMap<>();
    }

    @Override // com.elex.chatservice.model.viewholder.MessageViewHolder
    public View findViewById(View view, int i) {
        HashMap<Integer, View> map = this.viewHolderHashMap;
        if (map == null) {
            return null;
        }
        View view2 = map.get(Integer.valueOf(i));
        if (view2 != null) {
            return view2;
        }
        View viewFindViewById = view.findViewById(i);
        this.viewHolderHashMap.put(Integer.valueOf(i), viewFindViewById);
        return viewFindViewById;
    }
}
