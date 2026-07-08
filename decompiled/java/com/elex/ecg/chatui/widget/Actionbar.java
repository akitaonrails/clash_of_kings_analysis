package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.util.AttributeSet;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;
import com.elex.ecg.chatui.developer.DeveloperClick;
import com.elex.ecg.chatui.lib.R;
import skin.support.widget.SkinCompatLinearLayout;

/* JADX INFO: loaded from: classes3.dex */
public class Actionbar extends SkinCompatLinearLayout {
    private ImageView mAddView;
    private ImageView mAllianceNoticeView;
    private ImageView mBackView;
    private CheckBoxImageView mChoiceView;
    private ImageView mCloseView;
    private ImageView mCountryNoticeView;
    private ImageView mDetailView;
    private TextView mTitleView;

    private void init() {
    }

    public Actionbar(Context context) {
        super(context);
    }

    public Actionbar(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public Actionbar(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
        init();
    }

    private void initView() {
        this.mBackView = (ImageView) findViewById(R.id.ecg_chatui_actionbar_back);
        this.mTitleView = (TextView) findViewById(R.id.ecg_chatui_actionbar_title);
        this.mChoiceView = (CheckBoxImageView) findViewById(R.id.ecg_chatui_actionbar_choice);
        this.mAddView = (ImageView) findViewById(R.id.ecg_chatui_actionbar_add);
        this.mDetailView = (ImageView) findViewById(R.id.ecg_chatui_actionbar_detail);
        this.mCloseView = (ImageView) findViewById(R.id.ecg_chatui_actionbar_close);
        this.mCountryNoticeView = (ImageView) findViewById(R.id.ecg_chatui_actionbar_country_notice);
        this.mAllianceNoticeView = (ImageView) findViewById(R.id.ecg_chatui_actionbar_alliance_notice);
    }

    public void setTitle(int i) {
        this.mTitleView.setText(i);
    }

    public void setTitle(CharSequence charSequence) {
        this.mTitleView.setText(charSequence);
    }

    public void setChoiceEnable(boolean z) {
        this.mChoiceView.setVisibility(z ? 0 : 8);
        this.mChoiceView.setChecked(false);
    }

    public boolean isChoiceChecked() {
        return this.mChoiceView.isChecked();
    }

    public void setAddEnable(boolean z) {
        this.mAddView.setVisibility(z ? 0 : 8);
    }

    public void setDetailEnable(boolean z) {
        this.mDetailView.setVisibility(z ? 0 : 8);
    }

    public void setCountryNoticeEnable(boolean z) {
        this.mCountryNoticeView.clearAnimation();
        this.mCountryNoticeView.setVisibility(z ? 0 : 8);
    }

    public void setAllianceNoticeEnable(boolean z) {
        this.mAllianceNoticeView.clearAnimation();
        this.mAllianceNoticeView.setVisibility(z ? 0 : 8);
    }

    @Override // android.view.View
    public void setOnClickListener(View.OnClickListener onClickListener) {
        this.mChoiceView.setOnClickListener(onClickListener);
        this.mAddView.setOnClickListener(onClickListener);
        this.mDetailView.setOnClickListener(onClickListener);
        this.mBackView.setOnClickListener(onClickListener);
        this.mCloseView.setOnClickListener(onClickListener);
        this.mCountryNoticeView.setOnClickListener(onClickListener);
        this.mAllianceNoticeView.setOnClickListener(onClickListener);
    }

    public void setOnDeveloperClick(DeveloperClick developerClick) {
        TextView textView = this.mTitleView;
        if (textView != null) {
            textView.setOnClickListener(developerClick);
        }
    }
}
