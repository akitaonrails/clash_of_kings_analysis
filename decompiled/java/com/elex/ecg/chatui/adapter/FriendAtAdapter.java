package com.elex.ecg.chatui.adapter;

import android.content.Context;
import android.text.TextUtils;
import android.widget.Filter;
import com.elex.ecg.chatui.data.model.IFriend;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class FriendAtAdapter extends BaseFilterAdapter<IFriend> {
    public FriendAtAdapter(Context context, int i) {
        super(context, i);
    }

    public FriendAtAdapter(Context context, int i, int i2) {
        super(context, i, i2);
    }

    public FriendAtAdapter(Context context, int i, IFriend[] iFriendArr) {
        super(context, i, iFriendArr);
    }

    public FriendAtAdapter(Context context, int i, int i2, IFriend[] iFriendArr) {
        super(context, i, i2, iFriendArr);
    }

    public FriendAtAdapter(Context context, int i, List<IFriend> list) {
        super(context, i, list);
    }

    public FriendAtAdapter(Context context, int i, int i2, List<IFriend> list) {
        super(context, i, i2, list);
    }

    @Override // com.elex.ecg.chatui.adapter.BaseFilterAdapter, android.widget.Filterable
    public Filter getFilter() {
        if (this.mFilter == null) {
            this.mFilter = new FriendAtFilter();
        }
        return this.mFilter;
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // com.elex.ecg.chatui.adapter.BaseFilterAdapter
    public boolean isFilterCondition(IFriend iFriend, String str) {
        if (iFriend == null || TextUtils.isEmpty(iFriend.getName()) || !hasAtPrefix(str)) {
            return false;
        }
        String atPrefix = getAtPrefix(str);
        if (TextUtils.isEmpty(atPrefix)) {
            return true;
        }
        String lowerCase = iFriend.getName().toLowerCase();
        if (lowerCase.startsWith(atPrefix)) {
            return true;
        }
        for (String str2 : lowerCase.split(" ")) {
            if (str2.startsWith(atPrefix)) {
                return true;
            }
        }
        return false;
    }

    private boolean hasAtPrefix(CharSequence charSequence) {
        String string;
        int iLastIndexOf;
        return !TextUtils.isEmpty(charSequence) && (iLastIndexOf = (string = charSequence.toString()).lastIndexOf("@")) >= 0 && iLastIndexOf < string.length();
    }

    private String getAtPrefix(CharSequence charSequence) {
        String string;
        int iLastIndexOf;
        if (!TextUtils.isEmpty(charSequence) && (iLastIndexOf = (string = charSequence.toString()).lastIndexOf("@")) >= 0 && iLastIndexOf < string.length()) {
            return string.substring(iLastIndexOf + 1).toLowerCase();
        }
        return null;
    }

    private class FriendAtFilter extends BaseFilterAdapter<IFriend>.CustomFilter {
        private FriendAtFilter() {
            super();
        }

        @Override // com.elex.ecg.chatui.adapter.BaseFilterAdapter.CustomFilter, android.widget.Filter
        public CharSequence convertResultToString(Object obj) {
            if (obj == null) {
                return "";
            }
            StringBuffer stringBuffer = new StringBuffer();
            if (obj instanceof IFriend) {
                stringBuffer.append(((IFriend) obj).getName());
            } else {
                stringBuffer.append(obj);
            }
            return stringBuffer;
        }
    }
}
