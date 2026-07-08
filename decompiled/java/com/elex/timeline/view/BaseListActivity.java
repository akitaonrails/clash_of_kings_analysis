package com.elex.timeline.view;

import android.os.Bundle;
import android.view.View;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.elex.timeline.R;
import com.elex.timeline.view.adapter.BaseRecycleViewAdapter;
import com.elex.timeline.widget.superrecyclerview.OnMoreListener;
import com.elex.timeline.widget.superrecyclerview.SuperRecyclerView;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseListActivity extends BaseActivity implements SwipeRefreshLayout.OnRefreshListener, OnMoreListener {
    protected BaseRecycleViewAdapter mAdapter;
    protected MyTitleBar myTitleBar;
    protected SuperRecyclerView superRecyclerView;

    protected abstract BaseRecycleViewAdapter getListAdapter();

    @Override // com.elex.timeline.widget.superrecyclerview.OnMoreListener
    public abstract void onMoreAsked(int i, int i2, int i3);

    @Override // androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
    public abstract void onRefresh();

    @Override // com.elex.timeline.view.BaseActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(getLayoutResID());
        MyTitleBar myTitleBar = (MyTitleBar) findViewById(R.id.main_title_bar);
        this.myTitleBar = myTitleBar;
        myTitleBar.setLeftImageResource(R.drawable.back);
        this.myTitleBar.setLeftClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.BaseListActivity.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                BaseListActivity.this.finish();
            }
        });
        SuperRecyclerView superRecyclerView = (SuperRecyclerView) findViewById(R.id.super_recyclerview);
        this.superRecyclerView = superRecyclerView;
        superRecyclerView.setLayoutManager(new LinearLayoutManager(this));
        BaseRecycleViewAdapter listAdapter = getListAdapter();
        this.mAdapter = listAdapter;
        this.superRecyclerView.setAdapter(listAdapter);
        this.superRecyclerView.setRefreshListener(this);
        this.superRecyclerView.setRefreshingColorResources(android.R.color.holo_orange_light, android.R.color.holo_blue_light, android.R.color.holo_green_light, android.R.color.holo_red_light);
        this.superRecyclerView.setupMoreListener(this, 1);
        this.superRecyclerView.addItemDecoration(new DivItemDecoration(2, false));
        this.superRecyclerView.getMoreProgressView().getLayoutParams().width = -1;
    }

    protected void showProgress() {
        if (this.superRecyclerView.getProgressView() != null) {
            this.superRecyclerView.getProgressView().setVisibility(0);
        }
    }

    protected void hideProgress() {
        if (this.superRecyclerView.getProgressView() != null) {
            this.superRecyclerView.getProgressView().setVisibility(8);
        }
    }

    protected int getLayoutResID() {
        return R.layout.activity_list;
    }
}
