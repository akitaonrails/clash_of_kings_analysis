package com.elex.timeline.view;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import androidx.core.content.res.ResourcesCompat;
import com.elex.chatservice.util.VibratorHelper;
import com.elex.timeline.R;
import com.elex.timeline.manager.CommentManager;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.utils.DensityUtil;

/* JADX INFO: loaded from: classes3.dex */
public class VoteLayout extends LinearLayout {
    private boolean mDownVoteState;
    private TextView mDownVoteView;
    private CommentItem mItem;
    private Listener mListener;
    private boolean mUpVoteState;
    private TextView mUpVoteView;

    public interface Listener {
        void onDownVoteClick(boolean z);

        void onUpVoteClick(boolean z);
    }

    public VoteLayout(Context context) {
        super(context);
        init(context);
    }

    public VoteLayout(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        init(context);
    }

    public VoteLayout(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        init(context);
    }

    private void init(Context context) {
        setGravity(1);
        FrameLayout frameLayout = new FrameLayout(context);
        LinearLayout.LayoutParams layoutParams = new LinearLayout.LayoutParams(-2, -2);
        layoutParams.weight = 1.0f;
        addView(frameLayout, layoutParams);
        FrameLayout frameLayout2 = new FrameLayout(context);
        LinearLayout.LayoutParams layoutParams2 = new LinearLayout.LayoutParams(-2, -2);
        layoutParams2.weight = 1.0f;
        addView(frameLayout2, layoutParams2);
        int iDip2px = DensityUtil.dip2px(context, 8.0f);
        Drawable drawable = ResourcesCompat.getDrawable(getContext().getResources(), R.drawable.like, null);
        Drawable drawable2 = ResourcesCompat.getDrawable(getContext().getResources(), R.drawable.unvote, null);
        FrameLayout.LayoutParams layoutParams3 = new FrameLayout.LayoutParams(-2, -2);
        TextView textView = new TextView(context);
        this.mUpVoteView = textView;
        textView.setCompoundDrawablesWithIntrinsicBounds(drawable, (Drawable) null, (Drawable) null, (Drawable) null);
        this.mUpVoteView.setCompoundDrawablePadding(iDip2px);
        this.mUpVoteView.setText("0");
        frameLayout.addView(this.mUpVoteView, layoutParams3);
        this.mUpVoteView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.VoteLayout.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (VoteLayout.this.mListener != null) {
                    VibratorHelper.feedbackWithType();
                    VoteLayout.this.mListener.onUpVoteClick(VoteLayout.this.mUpVoteState);
                }
                VoteLayout.this.update();
            }
        });
        TextView textView2 = new TextView(context);
        this.mDownVoteView = textView2;
        textView2.setCompoundDrawablesWithIntrinsicBounds(drawable2, (Drawable) null, (Drawable) null, (Drawable) null);
        this.mDownVoteView.setCompoundDrawablePadding(iDip2px);
        this.mDownVoteView.setText("0");
        frameLayout2.addView(this.mDownVoteView, layoutParams3);
        this.mDownVoteView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.VoteLayout.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (VoteLayout.this.mListener != null) {
                    VibratorHelper.feedbackWithType();
                    VoteLayout.this.mListener.onDownVoteClick(VoteLayout.this.mDownVoteState);
                }
                VoteLayout.this.update();
            }
        });
    }

    private void updateState() {
        CommentItem commentItem = this.mItem;
        if (commentItem == null || TextUtils.isEmpty(commentItem.getId())) {
            return;
        }
        this.mUpVoteState = CommentManager.isUpVote(getContext(), this.mItem.getId());
        this.mDownVoteState = CommentManager.isDownVote(getContext(), this.mItem.getId());
        this.mUpVoteView.setCompoundDrawablesWithIntrinsicBounds(ResourcesCompat.getDrawable(getResources(), getUpVoteId(), null), (Drawable) null, (Drawable) null, (Drawable) null);
        this.mDownVoteView.setCompoundDrawablesWithIntrinsicBounds(ResourcesCompat.getDrawable(getResources(), getDownVoteId(), null), (Drawable) null, (Drawable) null, (Drawable) null);
    }

    private void updateText() {
        this.mUpVoteView.setText(String.valueOf(this.mItem.getUpvoteCount()));
        this.mDownVoteView.setText(String.valueOf(this.mItem.getDownvoteCount()));
    }

    private int getUpVoteId() {
        return this.mUpVoteState ? R.drawable.haslike : R.drawable.like;
    }

    private int getDownVoteId() {
        return this.mDownVoteState ? R.drawable.hasunvote : R.drawable.unvote;
    }

    public void update(CommentItem commentItem) {
        if (commentItem == null) {
            return;
        }
        this.mItem = commentItem;
        update();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void update() {
        updateState();
        updateText();
    }

    public void setListener(Listener listener) {
        this.mListener = listener;
    }
}
