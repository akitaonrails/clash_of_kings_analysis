package com.elex.timeline.view.viewholder;

import android.content.Context;
import android.text.TextUtils;
import android.view.View;
import android.widget.TextView;
import androidx.recyclerview.widget.RecyclerView;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.R;
import com.elex.timeline.manager.CommentManager;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.manager.ImagerManager;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.model.User;
import com.elex.timeline.utils.AvatarBoxUtils;
import com.elex.timeline.utils.CommentUtils;
import com.elex.timeline.utils.CommonUtils;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.elex.timeline.utils.TimeUtil;
import com.elex.timeline.utils.TranslateUtils;
import com.elex.timeline.view.CommentListActivity;
import com.elex.timeline.view.IDataChange;
import com.elex.timeline.view.VoteLayout;
import com.elex.timeline.widget.ActionTextView;
import com.elex.timeline.widget.PhotoView;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes3.dex */
public class CommentTextViewHolder extends RecyclerView.ViewHolder {
    public static final int TYPE_IMAGE = 2;
    public static final int TYPE_TEXT = 1;
    private TextView age;
    private ActionTextView contentTextView;
    protected Context context;
    private TextView createTimeTextView;
    private PhotoView headPhotoImageView;
    private User mUser;
    private TextView moreTextView;
    private TextView nation;
    private TextView nicknameTextView;
    public int viewType;
    private VoteLayout voteView;

    public CommentTextViewHolder(Context context, View view, int i) {
        super(view);
        this.viewType = i;
        this.context = context;
        this.headPhotoImageView = (PhotoView) view.findViewById(R.id.headphoto);
        this.nicknameTextView = (TextView) view.findViewById(R.id.nickname);
        this.contentTextView = (ActionTextView) view.findViewById(R.id.content);
        this.createTimeTextView = (TextView) view.findViewById(R.id.time_readcount);
        this.nation = (TextView) view.findViewById(R.id.nation);
        this.age = (TextView) view.findViewById(R.id.age);
        this.moreTextView = (TextView) view.findViewById(R.id.more_tv);
        this.voteView = (VoteLayout) view.findViewById(R.id.vote);
    }

    public void update(final CommentItem commentItem) {
        if (commentItem == null) {
            return;
        }
        if (!TextUtils.isEmpty(commentItem.getCommentContent())) {
            if (TranslateUtils.isActionQuickEnable()) {
                TranslateUtils.setActionQuick(this.context, this.contentTextView, commentItem);
            } else {
                this.contentTextView.setText(commentItem.getCommentContent());
            }
        }
        this.createTimeTextView.setText(TimeUtil.getTimeFormatText(commentItem.getCreateTime()));
        User user = this.mUser;
        if (user == null) {
            FirebaseManager.getInstance(this.context.getApplicationContext()).getUser(commentItem.getCreateUid(), new IDataChange<User>() { // from class: com.elex.timeline.view.viewholder.CommentTextViewHolder.1
                @Override // com.elex.timeline.view.IDataChange
                public void OnFailed() {
                }

                @Override // com.elex.timeline.view.IDataChange
                public void OnSuccess(User user2) {
                    CommentTextViewHolder.this.updateforUser(user2);
                    if (user2 != null) {
                        commentItem.setCreateUsername(user2.getNickName());
                    }
                }
            });
        } else {
            updateforUser(user);
            User user2 = this.mUser;
            if (user2 != null) {
                commentItem.setCreateUsername(user2.getNickName());
            }
        }
        refreshMoreView(commentItem.getChildList(), commentItem);
        this.voteView.update(commentItem);
        this.voteView.setListener(new VoteLayout.Listener() { // from class: com.elex.timeline.view.viewholder.CommentTextViewHolder.2
            @Override // com.elex.timeline.view.VoteLayout.Listener
            public void onUpVoteClick(boolean z) {
                CommentManager.getInstance(CommentTextViewHolder.this.context).upVoteComment(commentItem, z);
            }

            @Override // com.elex.timeline.view.VoteLayout.Listener
            public void onDownVoteClick(boolean z) {
                CommentManager.getInstance(CommentTextViewHolder.this.context).downVoteComment(commentItem, z);
            }
        });
    }

    private void refreshMoreView(ArrayList<CommentItem> arrayList, final CommentItem commentItem) {
        if (commentItem == null) {
            this.moreTextView.setVisibility(8);
            return;
        }
        if (CommentUtils.commentOptEnable()) {
            int commentCount = commentItem.getCommentCount();
            if (commentCount > 0) {
                this.moreTextView.setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_COMMENT_PRE) + commentCount + LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_COMMENT_LAST) + " >>");
                this.moreTextView.setVisibility(0);
            } else {
                this.moreTextView.setVisibility(8);
            }
        } else if (arrayList != null && arrayList.size() > 0) {
            this.moreTextView.setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_COMMENT_PRE) + arrayList.size() + LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_COMMENT_LAST) + " >>");
            this.moreTextView.setVisibility(0);
        } else {
            this.moreTextView.setVisibility(8);
        }
        this.moreTextView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.viewholder.CommentTextViewHolder.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                CommentListActivity.showActivity(view.getContext(), commentItem);
            }
        });
    }

    public void updateforUser(User user) {
        if (user == null) {
            return;
        }
        if (!TextUtils.isEmpty(user.getNickName())) {
            this.nicknameTextView.setText(user.getNickName());
        }
        if (!TextUtils.isEmpty(user.getNation())) {
            this.nation.setText(user.getNation());
        }
        if (user.getGender() == 2) {
            this.age.setBackgroundResource(R.drawable.man_background);
            this.age.setCompoundDrawablesWithIntrinsicBounds(R.drawable.man, 0, 0, 0);
        } else if (user.getGender() == 1) {
            this.age.setBackgroundResource(R.drawable.lady_background);
            this.age.setCompoundDrawablesWithIntrinsicBounds(R.drawable.lady, 0, 0, 0);
        } else {
            this.age.setVisibility(8);
        }
        this.age.setText(user.getAgeStr());
        ImagerManager.getInstance().load(this.context, 0, CommonUtils.getHeadPic(user), this.headPhotoImageView.getAvatarView(), R.drawable.default_headphoto);
        AvatarBoxUtils.load(this.context, this.headPhotoImageView.getFrameView(), user.getHeadBoxImagePath());
    }
}
