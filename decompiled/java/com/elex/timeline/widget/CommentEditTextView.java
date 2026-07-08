package com.elex.timeline.widget;

import android.content.Context;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.Toast;
import com.elex.timeline.R;
import com.elex.timeline.model.CommentConfig;
import com.elex.timeline.utils.CommonUtils;

/* JADX INFO: loaded from: classes3.dex */
public class CommentEditTextView extends LinearLayout {
    public CommentConfig commentConfig;
    public EditText editText;
    public LinearLayout edittextbody;
    private OnEditTextViewClick onEditTextViewClick;
    public ImageView sendIv;

    public interface OnEditTextViewClick {
        void onSendClick(String str);
    }

    public CommentEditTextView(Context context) {
        super(context);
    }

    public CommentEditTextView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public CommentEditTextView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        View viewInflate = LayoutInflater.from(getContext()).inflate(R.layout.layout_editview, (ViewGroup) this, true);
        LinearLayout linearLayout = (LinearLayout) findViewById(R.id.editTextBodyLl);
        this.edittextbody = linearLayout;
        linearLayout.setVisibility(0);
        this.editText = (EditText) viewInflate.findViewById(R.id.circleEt);
        ImageView imageView = (ImageView) viewInflate.findViewById(R.id.sendIv);
        this.sendIv = imageView;
        imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.widget.CommentEditTextView.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                String strTrim = CommentEditTextView.this.editText.getText().toString().trim();
                if (!TextUtils.isEmpty(strTrim)) {
                    if (CommentEditTextView.this.onEditTextViewClick != null) {
                        CommentEditTextView.this.onEditTextViewClick.onSendClick(strTrim);
                        return;
                    }
                    return;
                }
                Toast.makeText(CommentEditTextView.this.getContext(), "评论内容不能为空...", 0).show();
            }
        });
    }

    public void updateEditTextBodyVisible(int i, CommentConfig commentConfig) {
        this.commentConfig = commentConfig;
        if (i == 0) {
            this.editText.requestFocus();
            CommonUtils.showSoftInput(this.editText.getContext(), this.editText);
        } else if (8 == i) {
            CommonUtils.hideSoftInput(this.editText.getContext(), this.editText);
        }
        if (commentConfig == null || commentConfig.replyUserNickname == null) {
            return;
        }
        this.editText.setHint("回复" + commentConfig.replyUserNickname + "：");
    }

    public void setOnEditTextViewClick(OnEditTextViewClick onEditTextViewClick) {
        this.onEditTextViewClick = onEditTextViewClick;
    }
}
