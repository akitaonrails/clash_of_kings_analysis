package com.elex.timeline.view.viewholder;

import android.content.Context;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.view.View;
import android.widget.TextView;
import androidx.recyclerview.widget.RecyclerView;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.R;
import com.elex.timeline.manager.CommentManager;
import com.elex.timeline.manager.FirebaseDatabaseMgr;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.manager.ImagerManager;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.model.User;
import com.elex.timeline.utils.AvatarBoxUtils;
import com.elex.timeline.utils.CommentUtils;
import com.elex.timeline.utils.CommonUtils;
import com.elex.timeline.utils.GsonUtil;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.elex.timeline.utils.TimeUtil;
import com.elex.timeline.utils.TranslateUtils;
import com.elex.timeline.view.IDataChange;
import com.elex.timeline.view.VoteLayout;
import com.elex.timeline.widget.ActionTextView;
import com.elex.timeline.widget.PhotoView;
import com.google.firebase.database.DataSnapshot;
import com.google.firebase.database.DatabaseError;
import com.google.firebase.database.ValueEventListener;
import org.apache.http.cookie.ClientCookie;

/* JADX INFO: loaded from: classes3.dex */
public class CommentListViewHolder extends RecyclerView.ViewHolder {
    private TextView age;
    private ActionTextView contentTextView;
    protected Context context;
    private TextView createTimeTextView;
    private PhotoView headPhotoImageView;
    private User mUser;
    private TextView nation;
    private TextView nicknameTextView;
    private VoteLayout voteView;

    public CommentListViewHolder(Context context, View view) {
        super(view);
        this.context = context;
        this.headPhotoImageView = (PhotoView) view.findViewById(R.id.headphoto);
        this.nicknameTextView = (TextView) view.findViewById(R.id.nickname);
        this.contentTextView = (ActionTextView) view.findViewById(R.id.content);
        this.createTimeTextView = (TextView) view.findViewById(R.id.time_readcount);
        this.nation = (TextView) view.findViewById(R.id.nation);
        this.age = (TextView) view.findViewById(R.id.age);
        this.voteView = (VoteLayout) view.findViewById(R.id.vote);
    }

    public void update(final CommentItem commentItem) {
        if (commentItem == null) {
            return;
        }
        this.createTimeTextView.setText(TimeUtil.getTimeFormatText(commentItem.getCreateTime()));
        if (TranslateUtils.isActionQuickEnable()) {
            TranslateUtils.setActionQuick(this.context, this.contentTextView, commentItem, true);
        } else {
            SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
            if (!TextUtils.isEmpty(commentItem.getReplyToUsername())) {
                spannableStringBuilder.append((CharSequence) LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_REPLY));
                spannableStringBuilder.append((CharSequence) commentItem.getReplyToUsername()).append((CharSequence) "：");
            }
            if (!TextUtils.isEmpty(commentItem.getCommentContent())) {
                spannableStringBuilder.append((CharSequence) commentItem.getCommentContent());
            }
            this.contentTextView.setText(spannableStringBuilder);
        }
        User user = this.mUser;
        if (user == null) {
            FirebaseManager.getInstance(this.context.getApplicationContext()).getUser(commentItem.getCreateUid(), new IDataChange<User>() { // from class: com.elex.timeline.view.viewholder.CommentListViewHolder.1
                @Override // com.elex.timeline.view.IDataChange
                public void OnFailed() {
                }

                @Override // com.elex.timeline.view.IDataChange
                public void OnSuccess(User user2) {
                    CommentListViewHolder.this.updateforUser(user2);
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
        if (CommentUtils.commentOptEnable()) {
            if (!TextUtils.isEmpty(commentItem.getReplyToCommentId()) && !TextUtils.isEmpty(commentItem.getReplyToUserId()) && commentItem.getReplyToUsername() == null) {
                FirebaseManager.getInstance(this.context).getUserForSingle(commentItem.getReplyToUserId(), new IDataChange<User>() { // from class: com.elex.timeline.view.viewholder.CommentListViewHolder.2
                    @Override // com.elex.timeline.view.IDataChange
                    public void OnFailed() {
                    }

                    @Override // com.elex.timeline.view.IDataChange
                    public void OnSuccess(User user3) {
                        commentItem.setReplyToUsername(user3.getNickName());
                        CommentListViewHolder.this.update(commentItem);
                    }
                });
            }
        } else if (commentItem.getReplyToCommentId() != null && commentItem.getReplyToUserId() == null) {
            FirebaseDatabaseMgr.getInstance(this.context).getCommon().child(FirebaseManager.CoreData).child(ClientCookie.COMMENT_ATTR).child(commentItem.getId()).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.view.viewholder.CommentListViewHolder.3
                @Override // com.google.firebase.database.ValueEventListener
                public void onCancelled(DatabaseError databaseError) {
                }

                @Override // com.google.firebase.database.ValueEventListener
                public void onDataChange(DataSnapshot dataSnapshot) {
                    CommentItem commentItem2 = (CommentItem) GsonUtil.fromJson(dataSnapshot, CommentItem.class);
                    if (commentItem2 == null || commentItem2.getCreateUid() == null) {
                        return;
                    }
                    FirebaseManager.getInstance(CommentListViewHolder.this.context).getUser(commentItem2.getCreateUid(), new IDataChange<User>() { // from class: com.elex.timeline.view.viewholder.CommentListViewHolder.3.1
                        @Override // com.elex.timeline.view.IDataChange
                        public void OnFailed() {
                        }

                        @Override // com.elex.timeline.view.IDataChange
                        public void OnSuccess(User user3) {
                            commentItem.setReplyToUserId(user3.getUid());
                            commentItem.setReplyToUsername(user3.getNickName());
                            CommentListViewHolder.this.update(commentItem);
                        }
                    });
                }
            });
        }
        this.voteView.update(commentItem);
        this.voteView.setListener(new VoteLayout.Listener() { // from class: com.elex.timeline.view.viewholder.CommentListViewHolder.4
            @Override // com.elex.timeline.view.VoteLayout.Listener
            public void onUpVoteClick(boolean z) {
                CommentManager.getInstance(CommentListViewHolder.this.context).upVoteComment(commentItem, z);
            }

            @Override // com.elex.timeline.view.VoteLayout.Listener
            public void onDownVoteClick(boolean z) {
                CommentManager.getInstance(CommentListViewHolder.this.context).downVoteComment(commentItem, z);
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
