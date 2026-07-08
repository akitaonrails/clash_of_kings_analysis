package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.util.AttributeSet;
import android.widget.FrameLayout;
import android.widget.TextView;
import com.elex.ecg.chatui.lib.R;
import skin.support.content.res.SkinCompatResources;
import skin.support.widget.SkinCompatRelativeLayout;

/* JADX INFO: loaded from: classes3.dex */
public class ChatTabItem extends SkinCompatRelativeLayout {
    private FrameLayout mIndicateIcon;
    private FrameLayout mIndicateLayout;
    private TextView mIndicateText;
    private TextView mTitleView;

    public ChatTabItem(Context context) {
        super(context);
    }

    public ChatTabItem(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public ChatTabItem(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mTitleView = (TextView) findViewById(R.id.ecg_chatui_chat_tab_item_title);
        this.mIndicateLayout = (FrameLayout) findViewById(R.id.ecg_chatui_chat_tab_item_indicate_text_layout);
        this.mIndicateText = (TextView) findViewById(R.id.ecg_chatui_chat_tab_item_indicate_text);
        this.mIndicateIcon = (FrameLayout) findViewById(R.id.ecg_chatui_chat_tab_item_indicate_icon);
    }

    public void setTitle(CharSequence charSequence) {
        this.mTitleView.setText(charSequence);
    }

    public void setTitleSelected(boolean z) {
        if (z) {
            this.mTitleView.setTextColor(SkinCompatResources.getColor(getContext(), com.elex.ecg.chatui.skin.R.color.ecgnc_text_tab_select_color));
        } else {
            this.mTitleView.setTextColor(SkinCompatResources.getColor(getContext(), com.elex.ecg.chatui.skin.R.color.ecg_chatui_chat_fragment_tab_text_color_id));
        }
    }

    public void setIndicate(boolean z) {
        this.mIndicateLayout.setVisibility(8);
        this.mIndicateIcon.setVisibility(z ? 0 : 8);
    }

    public void setIndicate(CharSequence charSequence, boolean z) {
        this.mIndicateIcon.setVisibility(8);
        this.mIndicateLayout.setVisibility(z ? 0 : 8);
        this.mIndicateText.setText(charSequence);
    }
}
