package com.elex.timeline.view.fragment;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.elex.timeline.R;
import com.elex.timeline.manager.FirebaseDatabaseMgr;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.manager.TopicManager;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.CommentConfig;
import com.elex.timeline.model.TimelineItem;
import com.elex.timeline.view.DetailActivity;
import com.elex.timeline.view.DivItemDecoration;
import com.elex.timeline.view.IDataChange;
import com.elex.timeline.view.MainActivity;
import com.elex.timeline.view.OnCommentItemListener;
import com.elex.timeline.view.RecycleViewItemListener;
import com.elex.timeline.view.adapter.TimelineAdapter;
import com.elex.timeline.widget.superrecyclerview.OnMoreListener;
import com.elex.timeline.widget.superrecyclerview.SuperRecyclerView;
import com.google.firebase.database.DataSnapshot;
import com.google.firebase.database.DatabaseError;
import com.google.firebase.database.ValueEventListener;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class TimelineFragment extends BaseFragment implements SwipeRefreshLayout.OnRefreshListener, OnMoreListener {
    public static final String KEY_SORT = "KEY_SORT";
    public static final String SORT_TYPE_FOLLOW = "createUid";
    public static final String SORT_TYPE_HOT = "lastUpdateTime";
    public static final String SORT_TYPE_LATEST = "createTime";
    public LinearLayoutManager linearLayoutManager;
    public TimelineAdapter mAdapter;
    private String mSort;
    private SuperRecyclerView superRecyclerView;

    @Override // com.elex.timeline.view.fragment.BaseFragment, androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return View.inflate(getContext(), R.layout.fragment_timeline, null);
    }

    public static TimelineFragment newInstance(String str) {
        Bundle bundle = new Bundle();
        bundle.putString(KEY_SORT, str);
        TimelineFragment timelineFragment = new TimelineFragment();
        timelineFragment.setArguments(bundle);
        return timelineFragment;
    }

    @Override // androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        if (getArguments() != null) {
            this.mSort = getArguments().getString(KEY_SORT);
        }
        this.superRecyclerView = (SuperRecyclerView) view.findViewById(R.id.super_recyclerview);
        LinearLayoutManager linearLayoutManager = new LinearLayoutManager(getActivity());
        this.linearLayoutManager = linearLayoutManager;
        linearLayoutManager.setOrientation(1);
        this.superRecyclerView.setLayoutManager(this.linearLayoutManager);
        this.superRecyclerView.addItemDecoration(new DivItemDecoration(2, false));
        TimelineAdapter timelineAdapter = new TimelineAdapter(getContext(), this.mSort);
        this.mAdapter = timelineAdapter;
        this.superRecyclerView.setAdapter(timelineAdapter);
        this.superRecyclerView.setRefreshListener(this);
        this.superRecyclerView.setRefreshingColorResources(android.R.color.holo_orange_light, android.R.color.holo_blue_light, android.R.color.holo_green_light, android.R.color.holo_red_light);
        this.superRecyclerView.setupMoreListener(this, 1);
        this.superRecyclerView.getMoreProgressView().getLayoutParams().width = -1;
        this.mAdapter.setItemListener(new RecycleViewItemListener() { // from class: com.elex.timeline.view.fragment.TimelineFragment.1
            @Override // com.elex.timeline.view.RecycleViewItemListener
            public boolean onItemLongClick(int i) {
                return false;
            }

            @Override // com.elex.timeline.view.RecycleViewItemListener
            public void onItemClick(int i) {
                DetailActivity.showActivity(TimelineFragment.this.getActivity(), TimelineFragment.this.mAdapter.getDatas().get(i));
            }
        });
        this.mAdapter.setOnCommentItemListener(new OnCommentItemListener() { // from class: com.elex.timeline.view.fragment.TimelineFragment.2
            @Override // com.elex.timeline.view.OnCommentItemListener
            public void onItemClick(View view2, int i, TimelineItem timelineItem) {
                CommentConfig commentConfig = new CommentConfig();
                commentConfig.topicId = timelineItem.getId();
                commentConfig.circlePosition = i;
                commentConfig.commentType = CommentConfig.Type.PUBLIC;
                if (TimelineFragment.this.getActivity() instanceof MainActivity) {
                    ((MainActivity) TimelineFragment.this.getActivity()).updateEditTextBodyVisible(0, commentConfig);
                }
            }
        });
        this.superRecyclerView.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.timeline.view.fragment.TimelineFragment.3
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                if (!(TimelineFragment.this.getActivity() instanceof MainActivity) || ((MainActivity) TimelineFragment.this.getActivity()).edittextbody.getVisibility() != 0) {
                    return false;
                }
                ((MainActivity) TimelineFragment.this.getActivity()).updateEditTextBodyVisible(8, null);
                return true;
            }
        });
        onRefresh();
    }

    @Override // androidx.fragment.app.Fragment
    public void onActivityCreated(Bundle bundle) {
        super.onActivityCreated(bundle);
    }

    @Override // androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
    public void onRefresh() {
        if ("createUid".equalsIgnoreCase(this.mSort)) {
            FirebaseDatabaseMgr.getInstance(getActivity()).getCommon().child(FirebaseManager.FreeData).child("userTopicOfFollow").child(UserManager.getInstance().user.getUid()).orderByValue().limitToLast(5).addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.view.fragment.TimelineFragment.4
                @Override // com.google.firebase.database.ValueEventListener
                public void onCancelled(DatabaseError databaseError) {
                }

                @Override // com.google.firebase.database.ValueEventListener
                public void onDataChange(DataSnapshot dataSnapshot) {
                    final ArrayList arrayList = new ArrayList();
                    Iterator<DataSnapshot> it = dataSnapshot.getChildren().iterator();
                    while (it.hasNext()) {
                        arrayList.add(it.next().getKey());
                    }
                    final ArrayList arrayList2 = new ArrayList();
                    for (final int i = 0; i < arrayList.size(); i++) {
                        if (TimelineFragment.this.getActivity() != null) {
                            TopicManager.queryTopic(TimelineFragment.this.getActivity().getApplicationContext(), (String) arrayList.get(i), new IDataChange<TimelineItem>() { // from class: com.elex.timeline.view.fragment.TimelineFragment.4.1
                                @Override // com.elex.timeline.view.IDataChange
                                public void OnFailed() {
                                }

                                @Override // com.elex.timeline.view.IDataChange
                                public void OnSuccess(TimelineItem timelineItem) {
                                    if (timelineItem != null) {
                                        arrayList2.add(timelineItem);
                                    }
                                    if (i == arrayList.size() - 1) {
                                        Collections.reverse(arrayList2);
                                        TimelineFragment.this.mAdapter.setDatas(arrayList2);
                                        TimelineFragment.this.mAdapter.notifyDataSetChanged();
                                    }
                                }
                            });
                        }
                    }
                }
            });
            return;
        }
        if (SORT_TYPE_HOT.equalsIgnoreCase(this.mSort)) {
            if (getActivity() != null) {
                TopicManager.queryTopic(getActivity().getApplicationContext(), this.mSort, 5, new IDataChange<List<TimelineItem>>() { // from class: com.elex.timeline.view.fragment.TimelineFragment.5
                    @Override // com.elex.timeline.view.IDataChange
                    public void OnFailed() {
                    }

                    @Override // com.elex.timeline.view.IDataChange
                    public void OnSuccess(List<TimelineItem> list) {
                        if (list != null) {
                            Collections.reverse(list);
                            TimelineFragment.this.mAdapter.setDatas(list);
                            TimelineFragment.this.mAdapter.notifyDataSetChanged();
                        }
                    }
                });
            }
        } else {
            if (!SORT_TYPE_LATEST.equalsIgnoreCase(this.mSort) || getActivity() == null) {
                return;
            }
            TopicManager.queryTopic(getActivity().getApplicationContext(), this.mSort, 5, new IDataChange<List<TimelineItem>>() { // from class: com.elex.timeline.view.fragment.TimelineFragment.6
                @Override // com.elex.timeline.view.IDataChange
                public void OnFailed() {
                }

                @Override // com.elex.timeline.view.IDataChange
                public void OnSuccess(List<TimelineItem> list) {
                    if (list != null) {
                        Collections.reverse(list);
                        TimelineFragment.this.mAdapter.setDatas(list);
                        TimelineFragment.this.mAdapter.notifyDataSetChanged();
                    }
                }
            });
        }
    }

    @Override // com.elex.timeline.widget.superrecyclerview.OnMoreListener
    public void onMoreAsked(int i, int i2, int i3) {
        long lastUpdateTime = this.mAdapter.getDatas().get(this.mAdapter.getItemCount() - 1).getLastUpdateTime();
        if ("createUid".equalsIgnoreCase(this.mSort)) {
            FirebaseDatabaseMgr.getInstance(getActivity()).getCommon().child(FirebaseManager.FreeData).child("userTopicOfFollow").child(UserManager.getInstance().user.getUid()).orderByValue().endAt(lastUpdateTime).limitToLast(5).addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.view.fragment.TimelineFragment.7
                @Override // com.google.firebase.database.ValueEventListener
                public void onCancelled(DatabaseError databaseError) {
                }

                @Override // com.google.firebase.database.ValueEventListener
                public void onDataChange(DataSnapshot dataSnapshot) {
                    if (dataSnapshot.getChildrenCount() == 1) {
                        TimelineFragment.this.superRecyclerView.setLoadingMore(false);
                        TimelineFragment.this.mAdapter.notifyDataSetChanged();
                        return;
                    }
                    final ArrayList arrayList = new ArrayList();
                    Iterator<DataSnapshot> it = dataSnapshot.getChildren().iterator();
                    while (it.hasNext()) {
                        arrayList.add(it.next().getKey());
                    }
                    final ArrayList arrayList2 = new ArrayList();
                    for (final int i4 = 0; i4 < arrayList.size(); i4++) {
                        if (TimelineFragment.this.getActivity() != null) {
                            TopicManager.queryTopic(TimelineFragment.this.getActivity().getApplicationContext(), (String) arrayList.get(i4), new IDataChange<TimelineItem>() { // from class: com.elex.timeline.view.fragment.TimelineFragment.7.1
                                @Override // com.elex.timeline.view.IDataChange
                                public void OnFailed() {
                                }

                                @Override // com.elex.timeline.view.IDataChange
                                public void OnSuccess(TimelineItem timelineItem) {
                                    if (timelineItem != null) {
                                        arrayList2.add(timelineItem);
                                    }
                                    if (i4 == arrayList.size() - 1) {
                                        Collections.reverse(arrayList2);
                                        TimelineFragment.this.mAdapter.setDatas(arrayList2);
                                        TimelineFragment.this.mAdapter.notifyDataSetChanged();
                                    }
                                }
                            });
                        }
                    }
                }
            });
            return;
        }
        if (SORT_TYPE_HOT.equalsIgnoreCase(this.mSort)) {
            if (getActivity() != null) {
                TopicManager.queryTopic(getActivity().getApplicationContext(), this.mSort, 5, lastUpdateTime, new IDataChange<List<TimelineItem>>() { // from class: com.elex.timeline.view.fragment.TimelineFragment.8
                    @Override // com.elex.timeline.view.IDataChange
                    public void OnFailed() {
                    }

                    @Override // com.elex.timeline.view.IDataChange
                    public void OnSuccess(List<TimelineItem> list) {
                        if (list != null) {
                            if (list.size() == 1) {
                                TimelineFragment.this.superRecyclerView.setLoadingMore(false);
                                TimelineFragment.this.mAdapter.notifyDataSetChanged();
                            } else {
                                Collections.reverse(list);
                                list.remove(0);
                                TimelineFragment.this.mAdapter.getDatas().addAll(list);
                                TimelineFragment.this.mAdapter.notifyDataSetChanged();
                            }
                        }
                    }
                });
            }
        } else if (SORT_TYPE_LATEST.equalsIgnoreCase(this.mSort)) {
            final int itemCount = this.mAdapter.getItemCount();
            if (getActivity() != null) {
                TopicManager.queryTopic(getActivity().getApplicationContext(), this.mSort, itemCount + 5, new IDataChange<List<TimelineItem>>() { // from class: com.elex.timeline.view.fragment.TimelineFragment.9
                    @Override // com.elex.timeline.view.IDataChange
                    public void OnFailed() {
                    }

                    @Override // com.elex.timeline.view.IDataChange
                    public void OnSuccess(List<TimelineItem> list) {
                        if (list != null) {
                            Collections.reverse(list);
                            int i4 = itemCount;
                            if (i4 > 0) {
                                list.subList(0, i4).clear();
                            }
                            TimelineFragment.this.mAdapter.getDatas().addAll(list);
                            TimelineFragment.this.mAdapter.notifyDataSetChanged();
                        }
                    }
                });
            }
        }
    }
}
