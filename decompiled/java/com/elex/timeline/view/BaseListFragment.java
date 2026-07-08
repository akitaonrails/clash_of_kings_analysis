package com.elex.timeline.view;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.elex.timeline.R;
import com.elex.timeline.view.adapter.BaseRecycleViewAdapter;
import com.elex.timeline.view.fragment.BaseFragment;
import com.elex.timeline.widget.superrecyclerview.OnMoreListener;
import com.elex.timeline.widget.superrecyclerview.SuperRecyclerView;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseListFragment extends BaseFragment implements SwipeRefreshLayout.OnRefreshListener, OnMoreListener {
    protected LinearLayoutManager linearLayoutManager;
    protected BaseRecycleViewAdapter mAdapter;
    protected SuperRecyclerView superRecyclerView;

    protected abstract BaseRecycleViewAdapter getListAdapter();

    @Override // com.elex.timeline.widget.superrecyclerview.OnMoreListener
    public void onMoreAsked(int i, int i2, int i3) {
    }

    @Override // androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
    public void onRefresh() {
    }

    @Override // com.elex.timeline.view.fragment.BaseFragment, androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        View viewInflate = layoutInflater.inflate(R.layout.fragment_timeline, (ViewGroup) null);
        this.superRecyclerView = (SuperRecyclerView) viewInflate.findViewById(R.id.super_recyclerview);
        return viewInflate;
    }

    @Override // androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        LinearLayoutManager linearLayoutManager = new LinearLayoutManager(getActivity());
        this.linearLayoutManager = linearLayoutManager;
        this.superRecyclerView.setLayoutManager(linearLayoutManager);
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
}
