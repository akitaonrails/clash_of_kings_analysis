package com.elex.ecg.chatui.adapter;

import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import android.widget.Filter;
import android.widget.Filterable;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.viewmodel.IFriendView;
import com.elex.ecg.chatui.viewmodel.impl.friend.NewFriendItem;
import com.elex.ecg.chatui.viewmodel.impl.friend.ShieldFriendItem;
import com.elex.ecg.chatui.widget.AvatarView;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class FriendAdapter extends BaseQuickAdapter<IFriendView, BaseViewHolder> implements Filterable {
    private static final String TAG = "FriendAdapter";
    private final Map<String, Boolean> mChoiceMap;
    private boolean mChoiceMode;
    private Filter mFilter;
    private List<IFriendView> mOriginValue;
    private final Map<String, String> mStableMap;

    public FriendAdapter() {
        this(null, false);
    }

    public FriendAdapter(Map<String, String> map) {
        this(map, true);
    }

    public FriendAdapter(Map<String, String> map, boolean z) {
        super(R.layout.ecg_chatui_friend_item);
        this.mOriginValue = null;
        this.mStableMap = map;
        this.mChoiceMap = new HashMap();
        this.mChoiceMode = z;
    }

    @Override // com.chad.library.adapter.base.BaseQuickAdapter, androidx.recyclerview.widget.RecyclerView.Adapter
    public int getItemCount() {
        if (this.mData == null) {
            return 0;
        }
        return this.mData.size();
    }

    @Override // com.chad.library.adapter.base.BaseQuickAdapter
    public void setNewData(List<IFriendView> list) {
        setOriginValue(list);
        super.setNewData(list);
    }

    @Override // android.widget.Filterable
    public Filter getFilter() {
        if (this.mFilter == null) {
            this.mFilter = new FriendNameFilter();
        }
        return this.mFilter;
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // com.chad.library.adapter.base.BaseQuickAdapter
    public void convert(BaseViewHolder baseViewHolder, IFriendView iFriendView) {
        if (iFriendView == null) {
            return;
        }
        setContentView(baseViewHolder, iFriendView);
        setButtonView(baseViewHolder, iFriendView);
        setChoiceView(baseViewHolder, iFriendView);
        setDividerView(baseViewHolder, iFriendView);
    }

    private void setContentView(BaseViewHolder baseViewHolder, IFriendView iFriendView) {
        baseViewHolder.setText(R.id.ecg_chatui_friends_item_title, iFriendView.getTitle());
        baseViewHolder.setText(R.id.ecg_chatui_friends_item_content, iFriendView.getContent());
        baseViewHolder.setGone(R.id.ecg_chatui_friends_item_content, iFriendView.hasContent());
        iFriendView.setAvatar((AvatarView) baseViewHolder.getView(R.id.ecg_chatui_avater_container));
    }

    private void setButtonView(BaseViewHolder baseViewHolder, final IFriendView iFriendView) {
        if (iFriendView.hasButton()) {
            baseViewHolder.setText(R.id.ecg_chatui_friends_item_button, iFriendView.getButtonName());
            baseViewHolder.setBackgroundRes(R.id.ecg_chatui_friends_item_button, iFriendView.getButtonBackground());
            baseViewHolder.setOnClickListener(R.id.ecg_chatui_friends_item_button, new View.OnClickListener() { // from class: com.elex.ecg.chatui.adapter.FriendAdapter.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    FriendAdapter.this.onButtonClick(iFriendView);
                }
            });
            baseViewHolder.setGone(R.id.ecg_chatui_friends_item_button, true);
            return;
        }
        baseViewHolder.setGone(R.id.ecg_chatui_friends_item_button, false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onButtonClick(IFriendView iFriendView) {
        if (iFriendView == null) {
            return;
        }
        if (iFriendView instanceof ShieldFriendItem) {
            if (iFriendView.isShield()) {
                iFriendView.unShieldFriend();
                return;
            } else {
                iFriendView.shieldFriend();
                return;
            }
        }
        if (iFriendView instanceof NewFriendItem) {
            if (iFriendView.isAccept()) {
                iFriendView.refuseFriend();
            } else {
                iFriendView.acceptFriend();
            }
        }
    }

    private void setChoiceView(BaseViewHolder baseViewHolder, IFriendView iFriendView) {
        if (this.mChoiceMode) {
            baseViewHolder.setChecked(R.id.ecg_chatui_friends_item_choice, isStable(iFriendView) || isChoice(iFriendView));
            baseViewHolder.setGone(R.id.ecg_chatui_friends_item_choice_container, true);
        } else {
            baseViewHolder.setGone(R.id.ecg_chatui_friends_item_choice_container, false);
        }
    }

    private void setDividerView(BaseViewHolder baseViewHolder, IFriendView iFriendView) {
        baseViewHolder.setGone(R.id.ecg_chatui_friends_item_divider, iFriendView.dividerEnable());
    }

    public boolean isChoiceMode() {
        return this.mChoiceMode;
    }

    public void choiceItem(int i) {
        Log.d(TAG, "choiceItem position:" + i);
        IFriendView item = getItem(i);
        if (isChoiceMode() && checkFriend(item) && !isStable(item)) {
            setChoice(item, !isChoice(item));
            notifyItemChanged(i);
        }
    }

    private void setChoice(IFriendView iFriendView, boolean z) {
        if (checkFriend(iFriendView)) {
            Log.d(TAG, "choiceItem friendId:" + iFriendView.getFriend().getFriendId() + ", choice:" + z);
            this.mChoiceMap.put(iFriendView.getFriend().getFriendId(), Boolean.valueOf(z));
        }
    }

    private boolean isChoice(IFriendView iFriendView) {
        if (checkFriend(iFriendView) && this.mChoiceMap != null) {
            String friendId = iFriendView.getFriend().getFriendId();
            if (this.mChoiceMap.containsKey(friendId)) {
                return this.mChoiceMap.get(friendId).booleanValue();
            }
        }
        return false;
    }

    private boolean isStable(IFriendView iFriendView) {
        if (!checkFriend(iFriendView) || this.mStableMap == null) {
            return false;
        }
        return this.mStableMap.containsKey(iFriendView.getFriend().getFriendId());
    }

    private boolean checkFriend(IFriendView iFriendView) {
        return (iFriendView == null || iFriendView.getFriend() == null || TextUtils.isEmpty(iFriendView.getFriend().getFriendId())) ? false : true;
    }

    private void setOriginValue(List<IFriendView> list) {
        if (isChoiceMode()) {
            List<IFriendView> list2 = this.mOriginValue;
            if (list2 != null) {
                list2.clear();
            }
            if (list == null) {
                this.mOriginValue = null;
            } else {
                this.mOriginValue = new ArrayList(list);
            }
        }
    }

    public ArrayList<String> getChoiceList() {
        ArrayList<String> arrayList = new ArrayList<>();
        Map<String, Boolean> map = this.mChoiceMap;
        if (map != null && !map.isEmpty()) {
            for (Map.Entry<String, Boolean> entry : this.mChoiceMap.entrySet()) {
                if (entry.getValue() != null && entry.getValue().booleanValue()) {
                    arrayList.add(entry.getKey());
                }
            }
        }
        return arrayList;
    }

    class FriendNameFilter extends Filter {
        FriendNameFilter() {
        }

        @Override // android.widget.Filter
        protected Filter.FilterResults performFiltering(CharSequence charSequence) {
            Log.d(FriendAdapter.TAG, "performFiltering constraint:" + ((Object) charSequence));
            if (charSequence == null || charSequence.toString().trim().length() <= 0) {
                return null;
            }
            ArrayList arrayList = new ArrayList();
            for (IFriendView iFriendView : FriendAdapter.this.mOriginValue) {
                if (iFriendView != null && iFriendView.getFriend() != null) {
                    IFriend friend = iFriendView.getFriend();
                    if (!TextUtils.isEmpty(friend.getName()) && friend.getName().toLowerCase().contains(charSequence.toString().toLowerCase())) {
                        arrayList.add(iFriendView);
                    }
                }
            }
            Filter.FilterResults filterResults = new Filter.FilterResults();
            filterResults.count = arrayList.size();
            filterResults.values = arrayList;
            return filterResults;
        }

        @Override // android.widget.Filter
        protected void publishResults(CharSequence charSequence, Filter.FilterResults filterResults) {
            Log.d(FriendAdapter.TAG, "publishResults constraint:" + ((Object) charSequence));
            if (filterResults == null) {
                if (FriendAdapter.this.mOriginValue == null) {
                    FriendAdapter.this.replaceData(new ArrayList());
                    return;
                } else {
                    FriendAdapter friendAdapter = FriendAdapter.this;
                    friendAdapter.replaceData(friendAdapter.mOriginValue);
                    return;
                }
            }
            FriendAdapter.this.replaceData((List) filterResults.values);
        }
    }
}
