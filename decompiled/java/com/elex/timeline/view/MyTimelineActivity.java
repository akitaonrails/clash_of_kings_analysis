package com.elex.timeline.view;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.R;
import com.elex.timeline.manager.TopicManager;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.TimelineItem;
import com.elex.timeline.model.TopicTheme;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.elex.timeline.view.adapter.BaseRecycleViewAdapter;
import com.elex.timeline.view.adapter.TimelineAdapter;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class MyTimelineActivity extends BaseListActivity {
    private static final String TOPIC_THEME = "TopicTheme";
    private static final String TYPE_FLAG = "type_flag";
    public static final int TYPE_MY_FAVO = 2;
    public static final int TYPE_MY_TIME = 0;
    public static final int TYPE_TOPIC_THEME = 1;
    private TopicTheme theme;
    private int type;

    @Override // com.elex.timeline.view.BaseListActivity, com.elex.timeline.widget.superrecyclerview.OnMoreListener
    public void onMoreAsked(int i, int i2, int i3) {
    }

    @Override // com.elex.timeline.view.BaseListActivity, com.elex.timeline.view.BaseActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        this.superRecyclerView.setLoadingMore(false);
        this.superRecyclerView.setupMoreListener(null, 0);
        int intExtra = getIntent() != null ? getIntent().getIntExtra(TYPE_FLAG, 0) : 0;
        this.type = intExtra;
        if (intExtra == 1) {
            TopicTheme topicTheme = getTopicTheme();
            this.theme = topicTheme;
            if (topicTheme != null) {
                this.myTitleBar.setTitle(this.theme.getText());
            }
        } else if (intExtra == 2) {
            this.myTitleBar.setTitle(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_FAVO));
        } else {
            this.myTitleBar.setTitle(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_MYTIMELINE));
        }
        this.mAdapter.setItemListener(new RecycleViewItemListener() { // from class: com.elex.timeline.view.MyTimelineActivity.1
            @Override // com.elex.timeline.view.RecycleViewItemListener
            public boolean onItemLongClick(int i) {
                return false;
            }

            @Override // com.elex.timeline.view.RecycleViewItemListener
            public void onItemClick(int i) {
                DetailActivity.showActivity(MyTimelineActivity.this, (TimelineItem) MyTimelineActivity.this.mAdapter.getDatas().get(i));
            }
        });
        onRefresh();
    }

    private TopicTheme getTopicTheme() {
        if (getIntent() == null || getIntent().getExtras() == null || getIntent().getExtras().getSerializable(TOPIC_THEME) == null) {
            return null;
        }
        return (TopicTheme) getIntent().getExtras().getSerializable(TOPIC_THEME);
    }

    @Override // com.elex.timeline.view.BaseListActivity
    protected BaseRecycleViewAdapter getListAdapter() {
        return new TimelineAdapter(this, "");
    }

    @Override // com.elex.timeline.view.BaseListActivity
    protected int getLayoutResID() {
        return R.layout.activity_list;
    }

    @Override // com.elex.timeline.view.BaseListActivity, androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
    public void onRefresh() {
        int i = this.type;
        if (i == 1) {
            if (this.theme != null) {
                TopicManager.queryThemeTopic(getApplicationContext(), this.theme.getId(), new IDataChange<List<TimelineItem>>() { // from class: com.elex.timeline.view.MyTimelineActivity.2
                    @Override // com.elex.timeline.view.IDataChange
                    public void OnFailed() {
                    }

                    @Override // com.elex.timeline.view.IDataChange
                    public void OnSuccess(List<TimelineItem> list) {
                        if (list != null) {
                            MyTimelineActivity.this.mAdapter.setDatas(list);
                            MyTimelineActivity.this.mAdapter.notifyDataSetChanged();
                        }
                    }
                });
            }
        } else if (i == 2) {
            TopicManager.queryFavoTopic(getApplicationContext(), new IDataChange<List<TimelineItem>>() { // from class: com.elex.timeline.view.MyTimelineActivity.3
                @Override // com.elex.timeline.view.IDataChange
                public void OnFailed() {
                }

                @Override // com.elex.timeline.view.IDataChange
                public void OnSuccess(List<TimelineItem> list) {
                    if (list != null) {
                        MyTimelineActivity.this.mAdapter.setDatas(list);
                        MyTimelineActivity.this.mAdapter.notifyDataSetChanged();
                    }
                }
            });
        } else {
            TopicManager.queryUserTopic(getApplicationContext(), UserManager.getInstance().user.getUid(), new IDataChange<List<TimelineItem>>() { // from class: com.elex.timeline.view.MyTimelineActivity.4
                @Override // com.elex.timeline.view.IDataChange
                public void OnFailed() {
                }

                @Override // com.elex.timeline.view.IDataChange
                public void OnSuccess(List<TimelineItem> list) {
                    if (list != null) {
                        MyTimelineActivity.this.mAdapter.setDatas(list);
                        MyTimelineActivity.this.mAdapter.notifyDataSetChanged();
                    }
                }
            });
        }
    }

    public static void showActivity(Context context) {
        Intent intent = new Intent(context, (Class<?>) MyTimelineActivity.class);
        intent.putExtra(TYPE_FLAG, 0);
        context.startActivity(intent);
    }

    public static void showActivity(Context context, TopicTheme topicTheme) {
        Intent intent = new Intent(context, (Class<?>) MyTimelineActivity.class);
        intent.putExtra(TYPE_FLAG, 1);
        Bundle bundle = new Bundle();
        bundle.putSerializable(TOPIC_THEME, topicTheme);
        intent.putExtras(bundle);
        context.startActivity(intent);
    }

    public static void showFavoActivity(Context context) {
        Intent intent = new Intent(context, (Class<?>) MyTimelineActivity.class);
        intent.putExtra(TYPE_FLAG, 2);
        context.startActivity(intent);
    }
}
