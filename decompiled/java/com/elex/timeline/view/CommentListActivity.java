package com.elex.timeline.view;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.timeline.R;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.manager.HttpController;
import com.elex.timeline.manager.TimelineCallback;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.CommentConfig;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.elex.timeline.view.adapter.BaseRecycleViewAdapter;
import com.elex.timeline.view.adapter.CommentListAdapter;
import com.elex.timeline.widget.CommentEditTextView;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes3.dex */
public class CommentListActivity extends BaseListActivity {
    private static final String KEY_COMMENTID = "COMMENT_ID";
    private CommentEditTextView commentEditTextView;
    private CommentItem commentItem;
    private boolean init = false;

    @Override // com.elex.timeline.view.BaseListActivity, com.elex.timeline.widget.superrecyclerview.OnMoreListener
    public void onMoreAsked(int i, int i2, int i3) {
    }

    @Override // com.elex.timeline.view.BaseListActivity, com.elex.timeline.view.BaseActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        this.superRecyclerView.setupMoreListener(null, 1);
        CommentEditTextView commentEditTextView = (CommentEditTextView) findViewById(R.id.edit);
        this.commentEditTextView = commentEditTextView;
        commentEditTextView.setOnEditTextViewClick(new AnonymousClass1());
        this.myTitleBar.setTitle(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_COMMENT));
        this.commentItem = (CommentItem) getIntent().getSerializableExtra(KEY_COMMENTID);
        this.mAdapter.setItemListener(new RecycleViewItemListener() { // from class: com.elex.timeline.view.CommentListActivity.2
            @Override // com.elex.timeline.view.RecycleViewItemListener
            public boolean onItemLongClick(int i) {
                return false;
            }

            @Override // com.elex.timeline.view.RecycleViewItemListener
            public void onItemClick(int i) {
                CommentItem commentItem = (CommentItem) CommentListActivity.this.mAdapter.getDatas().get(i);
                CommentConfig commentConfig = new CommentConfig();
                commentConfig.topicId = commentItem.getTopicId();
                commentConfig.circlePosition = i;
                commentConfig.commentType = CommentConfig.Type.PUBLIC;
                if (!commentItem.getCreateUid().equalsIgnoreCase(UserManager.getInstance().user.getUid())) {
                    commentConfig.replyUser = commentItem.getCreateUid();
                    commentConfig.replyUserNickname = commentItem.getCreateUsername();
                    commentConfig.replyCommentId = commentItem.getId();
                }
                commentConfig.parentCommentId = CommentListActivity.this.commentItem.getId();
                CommentListActivity.this.commentEditTextView.commentConfig = commentConfig;
                CommentListActivity.this.commentEditTextView.updateEditTextBodyVisible(0, commentConfig);
            }
        });
        this.init = false;
        onRefresh();
    }

    /* JADX INFO: renamed from: com.elex.timeline.view.CommentListActivity$1, reason: invalid class name */
    class AnonymousClass1 implements CommentEditTextView.OnEditTextViewClick {
        AnonymousClass1() {
        }

        @Override // com.elex.timeline.widget.CommentEditTextView.OnEditTextViewClick
        public void onSendClick(String str) {
            CommentItem commentItem = new CommentItem();
            commentItem.setTopicId(CommentListActivity.this.commentItem.getTopicId());
            commentItem.setCreateUid(UserManager.getInstance().user.getUid());
            commentItem.setCreateTime(System.currentTimeMillis());
            commentItem.setParentCommentId(CommentListActivity.this.commentItem.getId());
            if (CommentListActivity.this.commentEditTextView.commentConfig != null) {
                commentItem.setReplyToCommentId(CommentListActivity.this.commentEditTextView.commentConfig.replyCommentId);
            }
            commentItem.setCommentContent(str);
            HttpController.getInstance().addComment(commentItem, new TimelineCallback() { // from class: com.elex.timeline.view.CommentListActivity.1.1
                @Override // com.elex.timeline.manager.TimelineCallback
                public void onFailed(int i, String str2) {
                }

                @Override // com.elex.timeline.manager.TimelineCallback
                public void onFinish() {
                }

                @Override // com.elex.timeline.manager.TimelineCallback
                public void onSuccess(String str2) {
                    CommentListActivity.this.runOnUiThread(new Runnable() { // from class: com.elex.timeline.view.CommentListActivity.1.1.1
                        @Override // java.lang.Runnable
                        public void run() {
                            CommentListActivity.this.onRefresh();
                        }
                    });
                }
            });
            CommentListActivity.this.commentEditTextView.editText.setText("");
            CommentListActivity.this.commentEditTextView.updateEditTextBodyVisible(8, null);
        }
    }

    @Override // androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        if (ECGUtils.timeLineCommentOptEnable()) {
            hideProgress();
        }
    }

    @Override // com.elex.timeline.view.BaseListActivity
    protected BaseRecycleViewAdapter getListAdapter() {
        return new CommentListAdapter(this);
    }

    @Override // com.elex.timeline.view.BaseListActivity
    protected int getLayoutResID() {
        return R.layout.activity_list_comment;
    }

    @Override // com.elex.timeline.view.BaseListActivity, androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
    public void onRefresh() {
        if (ECGUtils.timeLineCommentOptEnable() && !this.init) {
            showProgress();
        }
        FirebaseManager.getInstance(getApplicationContext()).getCommentChildrenList(this.commentItem.getId(), new IDataChangeList<CommentItem>() { // from class: com.elex.timeline.view.CommentListActivity.3
            @Override // com.elex.timeline.view.IDataChangeList
            public void OnSuccess(ArrayList<CommentItem> arrayList) {
                CommentListActivity.this.init = true;
                arrayList.add(0, CommentListActivity.this.commentItem);
                CommentListActivity.this.mAdapter.setDatas(arrayList);
                CommentListActivity.this.mAdapter.notifyDataSetChanged();
                if (ECGUtils.timeLineCommentOptEnable()) {
                    CommentListActivity.this.hideProgress();
                }
            }

            @Override // com.elex.timeline.view.IDataChangeList
            public void OnFailed() {
                CommentListActivity.this.init = true;
                if (ECGUtils.timeLineCommentOptEnable()) {
                    CommentListActivity.this.hideProgress();
                }
            }
        });
    }

    public static void showActivity(Context context, CommentItem commentItem) {
        Intent intent = new Intent(context, (Class<?>) CommentListActivity.class);
        intent.putExtra(KEY_COMMENTID, commentItem);
        context.startActivity(intent);
    }
}
