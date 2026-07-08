package com.elex.timeline.view;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.User;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.elex.timeline.view.adapter.BaseRecycleViewAdapter;
import com.elex.timeline.view.adapter.FansAdapter;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes3.dex */
public class FansListActivity extends BaseListActivity {
    private static final String KEY_Fans = "fans_id";
    public int type;

    @Override // com.elex.timeline.view.BaseListActivity, com.elex.timeline.widget.superrecyclerview.OnMoreListener
    public void onMoreAsked(int i, int i2, int i3) {
    }

    @Override // com.elex.timeline.view.BaseListActivity, com.elex.timeline.view.BaseActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        this.type = getIntent().getIntExtra("type", 3);
        super.onCreate(bundle);
        int i = this.type;
        if (i == 1) {
            this.myTitleBar.setTitle(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_FOLLOW));
        } else if (i == 2) {
            this.myTitleBar.setTitle(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_MYVISIT));
        } else if (i == 3) {
            this.myTitleBar.setTitle(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_MYFANS));
        } else if (i == 4) {
            this.myTitleBar.setTitle(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_PERSON_LIKE));
        }
        this.superRecyclerView.setupMoreListener(null, 1);
        onRefresh();
    }

    @Override // com.elex.timeline.view.BaseListActivity
    protected BaseRecycleViewAdapter getListAdapter() {
        return new FansAdapter(this, this.type);
    }

    @Override // com.elex.timeline.view.BaseListActivity, androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
    public void onRefresh() {
        int i = this.type;
        if (i == 1) {
            getuserfloows();
            return;
        }
        if (i == 2) {
            getWhoSeeMelist();
        } else if (i == 3) {
            getuserfans();
        } else if (i == 4) {
            getuserWholikemeList();
        }
    }

    public static void showActivity(Context context, int i) {
        Intent intent = new Intent(context, (Class<?>) FansListActivity.class);
        intent.putExtra("type", i);
        context.startActivity(intent);
    }

    private void getuserfans() {
        FirebaseManager.getInstance(getApplicationContext()).getUserFansList(UserManager.getInstance().user.getUid(), new IDataChangeList<User>() { // from class: com.elex.timeline.view.FansListActivity.1
            @Override // com.elex.timeline.view.IDataChangeList
            public void OnFailed() {
            }

            @Override // com.elex.timeline.view.IDataChangeList
            public void OnSuccess(ArrayList<User> arrayList) {
                FansListActivity.this.mAdapter.setDatas(arrayList);
                FansListActivity.this.mAdapter.notifyDataSetChanged();
            }
        });
    }

    private void getuserfloows() {
        FirebaseManager.getInstance(getApplicationContext()).getUserFlollwsList(UserManager.getInstance().user.getUid(), new IDataChangeList<User>() { // from class: com.elex.timeline.view.FansListActivity.2
            @Override // com.elex.timeline.view.IDataChangeList
            public void OnFailed() {
            }

            @Override // com.elex.timeline.view.IDataChangeList
            public void OnSuccess(ArrayList<User> arrayList) {
                FansListActivity.this.mAdapter.setDatas(arrayList);
                FansListActivity.this.mAdapter.notifyDataSetChanged();
            }
        });
    }

    private void getuserWholikemeList() {
        FirebaseManager.getInstance(getApplicationContext()).getUserlikemeList(UserManager.getInstance().user.getUid(), new IDataChangeList<User>() { // from class: com.elex.timeline.view.FansListActivity.3
            @Override // com.elex.timeline.view.IDataChangeList
            public void OnFailed() {
            }

            @Override // com.elex.timeline.view.IDataChangeList
            public void OnSuccess(ArrayList<User> arrayList) {
                FansListActivity.this.mAdapter.setDatas(arrayList);
                FansListActivity.this.mAdapter.notifyDataSetChanged();
            }
        });
    }

    private void getWhoSeeMelist() {
        FirebaseManager.getInstance(getApplicationContext()).getWhoSeeMeList(UserManager.getInstance().user.getUid(), new IDataChangeList<User>() { // from class: com.elex.timeline.view.FansListActivity.4
            @Override // com.elex.timeline.view.IDataChangeList
            public void OnFailed() {
            }

            @Override // com.elex.timeline.view.IDataChangeList
            public void OnSuccess(ArrayList<User> arrayList) {
                FansListActivity.this.mAdapter.setDatas(arrayList);
                FansListActivity.this.mAdapter.notifyDataSetChanged();
            }
        });
    }
}
