package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import android.widget.Filter;
import android.widget.Filterable;
import android.widget.TextView;
import androidx.appcompat.widget.SearchView;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import androidx.recyclerview.widget.SimpleItemAnimator;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.adapter.FriendAdapter;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.impl.friend.BaseFriend;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.FriendManager;
import com.elex.ecg.chatui.viewmodel.IFriendListView;
import com.elex.ecg.chatui.viewmodel.IFriendView;
import com.elex.ecg.chatui.viewmodel.impl.friend.FriendItem;
import com.elex.ecg.chatui.widget.CustomDividerItemDecoration;
import com.elex.ecg.chatui.widget.SearchView;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.Disposable;
import io.reactivex.schedulers.Schedulers;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class FriedChoiceActivity extends BaseActivity {
    private static final String EXTRA_IDS = "extra_ids";
    public static final String EXTRA_RESULT = "extra_result";
    private static final String EXTRA_TYPE = "extra_type";
    private static final String TAG = "FriedChoiceActivity";
    private static final int TYPE_CHOICE_MEMBER = 0;
    private static final int TYPE_CREATE_GROUP = 1;
    private FriendAdapter mAdapter;
    private TextView mChoiceButton;
    private TextView mEmptyView;
    private ArrayList<String> mIds;
    private RecyclerView mRecyclerView;
    private SearchView mSearchView;
    private int mType;

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onResume() {
        super.onResume();
        this.mSearchView.setQuery("", false);
        this.mSearchView.clearFocus();
        this.mSearchView.onActionViewCollapsed();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData(Bundle bundle) {
        if (bundle == null) {
            this.mType = getIntent().getIntExtra(EXTRA_TYPE, 0);
            this.mIds = getIntent().getStringArrayListExtra(EXTRA_IDS);
        } else {
            this.mType = bundle.getInt(EXTRA_TYPE, 0);
            this.mIds = bundle.getStringArrayList(EXTRA_IDS);
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void createView() {
        setContentView(R.layout.ecg_chatui_activity_friend_choice);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initActionbarView() {
        super.initActionbarView();
        if (this.mType == 0) {
            setActionbar(LanguageManager.getLangKey(LanguageKey.KEY_CHOICE_MEMBER));
        } else {
            setActionbar(LanguageManager.getLangKey("132510"));
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initView() {
        initSearchView();
        initRecyclerView();
        initButtonView();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData() {
        Log.d(TAG, "initData");
        FriendManager.getInstance().querySingleChoiceFriendList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribeWith(new SingleObserver<IFriendListView>() { // from class: com.elex.ecg.chatui.activity.FriedChoiceActivity.1
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                FriedChoiceActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IFriendListView iFriendListView) {
                FriedChoiceActivity.this.updateRecyclerView(iFriendListView);
            }
        });
    }

    private void initSearchView() {
        SearchView searchView = (SearchView) findViewById(R.id.ecg_chatui_friend_choice_search);
        this.mSearchView = searchView;
        searchView.setQueryHint(LanguageManager.getLangKey(LanguageKey.KEY_LORD_NAME));
        this.mSearchView.setOnCloseListener(new SearchView.OnCloseListener() { // from class: com.elex.ecg.chatui.activity.FriedChoiceActivity.2
            @Override // androidx.appcompat.widget.SearchView.OnCloseListener
            public boolean onClose() {
                return false;
            }
        });
        this.mSearchView.clearFocus();
        this.mSearchView.setOnQueryTextListener(new SearchView.OnQueryTextListener() { // from class: com.elex.ecg.chatui.activity.FriedChoiceActivity.3
            @Override // androidx.appcompat.widget.SearchView.OnQueryTextListener
            public boolean onQueryTextSubmit(String str) {
                Log.d(FriedChoiceActivity.TAG, "onQueryTextSubmit query:" + str);
                return false;
            }

            @Override // androidx.appcompat.widget.SearchView.OnQueryTextListener
            public boolean onQueryTextChange(String str) {
                Log.d(FriedChoiceActivity.TAG, "onQueryTextChange newText:" + str);
                if (!(FriedChoiceActivity.this.mAdapter instanceof Filterable)) {
                    return true;
                }
                Filter filter = FriedChoiceActivity.this.mAdapter.getFilter();
                if (TextUtils.isEmpty(str)) {
                    filter.filter(null);
                    return true;
                }
                filter.filter(str);
                return true;
            }
        });
    }

    private void initRecyclerView() {
        this.mRecyclerView = (RecyclerView) findViewById(R.id.ecg_chatui_friend_choice_list);
        TextView textView = (TextView) findViewById(R.id.ecg_chatuichat_friend_choice_empty);
        this.mEmptyView = textView;
        textView.setText(LanguageManager.getLangKey(LanguageKey.KEY_FRIEND_EMPTY_TOP));
        this.mRecyclerView.setLayoutManager(new LinearLayoutManager(this));
        FriendAdapter friendAdapter = new FriendAdapter(getIdsMap());
        this.mAdapter = friendAdapter;
        this.mRecyclerView.setAdapter(friendAdapter);
        if (this.mRecyclerView.getItemAnimator() instanceof SimpleItemAnimator) {
            ((SimpleItemAnimator) this.mRecyclerView.getItemAnimator()).setSupportsChangeAnimations(false);
        }
        this.mAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.FriedChoiceActivity.4
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view, int i) {
                Log.d(FriedChoiceActivity.TAG, "onItemClick");
                if (FriedChoiceActivity.this.mAdapter.isChoiceMode()) {
                    FriedChoiceActivity.this.mAdapter.choiceItem(i);
                }
            }
        });
        this.mRecyclerView.setItemAnimator(new DefaultItemAnimator());
        this.mRecyclerView.addItemDecoration(new CustomDividerItemDecoration(this, 1));
    }

    private void initButtonView() {
        TextView textView = (TextView) findViewById(R.id.ecg_chatuichat_friend_choice_button);
        this.mChoiceButton = textView;
        textView.setText(LanguageManager.getLangKey("confirm"));
        this.mChoiceButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.FriedChoiceActivity.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                FriedChoiceActivity.this.onChoiceResult();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onChoiceResult() {
        ArrayList<String> choiceList = this.mAdapter.getChoiceList();
        Intent intent = new Intent();
        intent.putStringArrayListExtra(EXTRA_RESULT, choiceList);
        setResult(-1, intent);
        finish();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateRecyclerView(IFriendListView iFriendListView) {
        IFriend friend;
        UserInfo user;
        if (iFriendListView == null) {
            return;
        }
        ArrayList<String> arrayList = this.mIds;
        if (arrayList == null || arrayList.isEmpty()) {
            setNewData(iFriendListView.getFriendList());
            return;
        }
        HashSet hashSet = new HashSet(this.mIds.size());
        for (String str : this.mIds) {
            if (!TextUtils.isEmpty(str)) {
                hashSet.add(str);
            }
        }
        List<IFriendView> arrayList2 = new ArrayList<>();
        ArrayList arrayList3 = new ArrayList();
        List<IFriendView> friendList = iFriendListView.getFriendList();
        if (friendList != null && !friendList.isEmpty()) {
            for (IFriendView iFriendView : friendList) {
                if (iFriendView != null && (friend = iFriendView.getFriend()) != null && !TextUtils.isEmpty(friend.getFriendId()) && ((user = UserManager.getInstance().getUser(friend.getFriendId())) == null || !user.isAccountDestroy())) {
                    if (hashSet.remove(friend.getFriendId())) {
                        arrayList2.add(iFriendView);
                    } else {
                        arrayList3.add(iFriendView);
                    }
                }
            }
        }
        Iterator it = hashSet.iterator();
        while (it.hasNext()) {
            arrayList2.add(new FriendItem(BaseFriend.wrap((UserInfo) FriendManager.getInstance().getFriend((String) it.next()).getFriend(), true)));
        }
        arrayList2.addAll(arrayList3);
        setNewData(arrayList2);
    }

    private void setNewData(List<IFriendView> list) {
        if (list == null || list.isEmpty()) {
            this.mEmptyView.setVisibility(0);
        } else {
            this.mEmptyView.setVisibility(8);
        }
        FriendAdapter friendAdapter = this.mAdapter;
        if (list == null) {
            list = new ArrayList<>();
        }
        friendAdapter.setNewData(list);
    }

    private Map<String, String> getIdsMap() {
        HashMap map = new HashMap();
        ArrayList<String> arrayList = this.mIds;
        if (arrayList != null && !arrayList.isEmpty()) {
            for (String str : this.mIds) {
                if (!TextUtils.isEmpty(str)) {
                    map.put(str, str);
                }
            }
        }
        return map;
    }

    public static void showActivityForResult(Activity activity, int i) {
        showActivityForResult(activity, i, null);
    }

    public static void showActivityForResult(Activity activity, int i, ArrayList<String> arrayList) {
        if (activity != null) {
            try {
                if (activity.isFinishing()) {
                    return;
                }
                Intent intent = new Intent(activity, (Class<?>) FriedChoiceActivity.class);
                if (arrayList != null && !arrayList.isEmpty()) {
                    intent.putStringArrayListExtra(EXTRA_IDS, arrayList);
                    intent.putExtra(EXTRA_TYPE, 0);
                } else {
                    intent.putExtra(EXTRA_TYPE, 1);
                }
                activity.startActivityForResult(intent, i);
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            } catch (Exception e) {
                Log.e(TAG, "showActivityForResult", e);
            }
        }
    }
}
