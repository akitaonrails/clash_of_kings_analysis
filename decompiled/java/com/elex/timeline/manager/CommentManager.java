package com.elex.timeline.manager;

import android.content.Context;
import android.text.TextUtils;
import com.elex.chatservice.util.LogUtil;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.model.CommentVote;
import com.elex.timeline.utils.VoteUtils;
import com.google.firebase.database.DataSnapshot;
import com.google.firebase.database.DatabaseError;
import com.google.firebase.database.ValueEventListener;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;

/* JADX INFO: loaded from: classes3.dex */
public class CommentManager {
    private static final String QUERY_DOWNVOTE = "userDownvoteComment";
    private static final String QUERY_UPVOTE = "userUpvoteComment";
    private static final String TAG = "CommentManager";
    private static volatile CommentManager sInstance;
    private Context context;
    private ConcurrentHashMap<String, CommentVote> upVoteCache = new ConcurrentHashMap<>();
    private ConcurrentHashMap<String, CommentVote> downVoteCache = new ConcurrentHashMap<>();

    public static CommentManager getInstance(Context context) {
        if (sInstance == null) {
            synchronized (CommentManager.class) {
                if (sInstance == null) {
                    sInstance = new CommentManager(context);
                }
            }
        }
        return sInstance;
    }

    private CommentManager(Context context) {
        this.context = context.getApplicationContext();
    }

    public void initVoteCache() {
        queryUpVoteComment();
        queryDownVoteComment();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void cacheVote(ConcurrentHashMap<String, CommentVote> concurrentHashMap, List<CommentVote> list) {
        concurrentHashMap.clear();
        for (CommentVote commentVote : list) {
            concurrentHashMap.put(commentVote.getId(), commentVote);
        }
    }

    public void queryUpVoteComment() {
        FirebaseDatabaseMgr.getInstance(this.context).getCommonFree().child(QUERY_UPVOTE).child(UserManager.getInstance().user.getUid()).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.CommentManager.1
            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "queryUpVoteComment");
                List<CommentVote> listWrap = VoteUtils.wrap(dataSnapshot);
                CommentManager commentManager = CommentManager.this;
                commentManager.cacheVote(commentManager.upVoteCache, listWrap);
            }
        });
    }

    public void queryDownVoteComment() {
        FirebaseDatabaseMgr.getInstance(this.context).getCommonFree().child(QUERY_DOWNVOTE).child(UserManager.getInstance().user.getUid()).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.CommentManager.2
            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "queryDownVoteComment");
                List<CommentVote> listWrap = VoteUtils.wrap(dataSnapshot);
                CommentManager commentManager = CommentManager.this;
                commentManager.cacheVote(commentManager.downVoteCache, listWrap);
            }
        });
    }

    public void upVoteComment(CommentItem commentItem, boolean z) {
        upVoteComment(commentItem, z, false);
    }

    private void upVoteComment(CommentItem commentItem, boolean z, boolean z2) {
        if (commentItem == null || TextUtils.isEmpty(commentItem.getId())) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "Id:" + commentItem.getId(), "cancel:" + z);
        if (!z2) {
            downVoteComment(commentItem, true, true);
        }
        TimelineCallback timelineCallback = new TimelineCallback() { // from class: com.elex.timeline.manager.CommentManager.3
            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFinish() {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onSuccess(String str) {
                LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "bodyJson:" + str);
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFailed(int i, String str) {
                LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "code:" + i, "msgJson:" + str);
            }
        };
        String id = commentItem.getId();
        if (z) {
            if (this.upVoteCache.containsKey(id)) {
                this.upVoteCache.remove(id);
                if (commentItem.getUpvoteCount() > 0) {
                    commentItem.setUpvoteCount(commentItem.getUpvoteCount() - 1);
                }
            }
            HttpController.getInstance().cancelUpVote(commentItem, timelineCallback);
            return;
        }
        if (!this.upVoteCache.containsKey(id)) {
            this.upVoteCache.put(id, new CommentVote(id));
            commentItem.setUpvoteCount(commentItem.getUpvoteCount() + 1);
        }
        HttpController.getInstance().upVote(commentItem, timelineCallback);
    }

    public void downVoteComment(CommentItem commentItem, boolean z) {
        downVoteComment(commentItem, z, false);
    }

    private void downVoteComment(CommentItem commentItem, boolean z, boolean z2) {
        if (commentItem == null || TextUtils.isEmpty(commentItem.getId())) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "Id:" + commentItem.getId(), "cancel:" + z);
        if (!z2) {
            upVoteComment(commentItem, true, true);
        }
        TimelineCallback timelineCallback = new TimelineCallback() { // from class: com.elex.timeline.manager.CommentManager.4
            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFinish() {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onSuccess(String str) {
                LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "bodyJson:" + str);
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFailed(int i, String str) {
                LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "code:" + i, "msgJson:" + str);
            }
        };
        String id = commentItem.getId();
        if (z) {
            if (this.downVoteCache.containsKey(id)) {
                this.downVoteCache.remove(id);
                if (commentItem.getDownvoteCount() > 0) {
                    commentItem.setDownvoteCount(commentItem.getDownvoteCount() - 1);
                }
            }
            HttpController.getInstance().cancelDownVote(commentItem, timelineCallback);
            return;
        }
        if (!this.downVoteCache.containsKey(id)) {
            this.downVoteCache.put(id, new CommentVote(id));
            commentItem.setDownvoteCount(commentItem.getDownvoteCount() + 1);
        }
        HttpController.getInstance().downVote(commentItem, timelineCallback);
    }

    public static boolean isUpVote(Context context, String str) {
        return getInstance(context).upVoteCache.containsKey(str);
    }

    public static boolean isDownVote(Context context, String str) {
        return getInstance(context).downVoteCache.containsKey(str);
    }
}
