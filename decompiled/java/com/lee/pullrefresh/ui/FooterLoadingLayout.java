package com.lee.pullrefresh.ui;

import android.content.Context;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ProgressBar;
import android.widget.TextView;
import com.lee.pullrefresh.R;
import com.lee.pullrefresh.ui.ILoadingLayout;

/* JADX INFO: loaded from: classes5.dex */
public class FooterLoadingLayout extends LoadingLayout {
    private static String pull_to_refresh_hint_loading = "";
    private static int pull_to_refresh_hint_loading_color;
    private TextView mHintView;
    private ProgressBar mProgressBar;

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    public void setLastUpdatedLabel(CharSequence charSequence) {
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    public void setLoadingText(String str) {
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    public void setLoadingTextSizeRatio(double d) {
    }

    public FooterLoadingLayout(Context context) {
        super(context);
        init(context);
    }

    public FooterLoadingLayout(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        init(context);
    }

    private void init(Context context) {
        this.mProgressBar = (ProgressBar) findViewById(R.id.pull_to_load_footer_progressbar);
        this.mHintView = (TextView) findViewById(R.id.pull_to_load_footer_hint_textview);
        setState(ILoadingLayout.State.RESET);
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    protected View createLoadingView(Context context, AttributeSet attributeSet) {
        return LayoutInflater.from(context).inflate(R.layout.pull_to_load_footer, (ViewGroup) null);
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout, com.lee.pullrefresh.ui.ILoadingLayout
    public int getContentSize() {
        View viewFindViewById = findViewById(R.id.pull_to_load_footer_content);
        if (viewFindViewById != null) {
            return viewFindViewById.getHeight();
        }
        return (int) (getResources().getDisplayMetrics().density * 40.0f);
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    protected void onStateChanged(ILoadingLayout.State state, ILoadingLayout.State state2) {
        ProgressBar progressBar = this.mProgressBar;
        if (progressBar != null) {
            progressBar.setVisibility(8);
        }
        TextView textView = this.mHintView;
        if (textView != null) {
            textView.setVisibility(4);
        }
        super.onStateChanged(state, state2);
    }

    public static void setLanguage(String str) {
        pull_to_refresh_hint_loading = str;
    }

    public static void setLoadingColor(int i) {
        pull_to_refresh_hint_loading_color = i;
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    protected void setTextColor(int i) {
        this.mHintView.setTextColor(i);
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    protected void onReset() {
        TextView textView = this.mHintView;
        if (textView != null) {
            textView.setText(pull_to_refresh_hint_loading);
            int i = pull_to_refresh_hint_loading_color;
            if (i != 0) {
                this.mHintView.setTextColor(i);
            }
        }
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    protected void onPullToRefresh() {
        this.mHintView.setVisibility(0);
        this.mHintView.setText(R.string.pull_to_refresh_header_hint_normal2);
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    protected void onReleaseToRefresh() {
        this.mHintView.setVisibility(0);
        this.mHintView.setText(R.string.pull_to_refresh_header_hint_ready);
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    protected void onRefreshing() {
        ProgressBar progressBar = this.mProgressBar;
        if (progressBar != null) {
            progressBar.setVisibility(0);
        }
        TextView textView = this.mHintView;
        if (textView != null) {
            textView.setVisibility(0);
            this.mHintView.setText(pull_to_refresh_hint_loading);
            int i = pull_to_refresh_hint_loading_color;
            if (i != 0) {
                this.mHintView.setTextColor(i);
            }
        }
    }

    @Override // com.lee.pullrefresh.ui.LoadingLayout
    protected void onNoMoreData() {
        this.mHintView.setVisibility(0);
        this.mHintView.setText(R.string.pushmsg_center_no_more_msg);
    }
}
