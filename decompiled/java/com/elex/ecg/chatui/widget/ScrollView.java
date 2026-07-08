package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.util.AttributeSet;
import android.view.View;
import android.widget.ImageView;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.view.autoscroll.ScrollText;
import com.elex.chatservice.view.autoscroll.ScrollTextManager;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.lib.R;
import skin.support.widget.SkinCompatFrameLayout;

/* JADX INFO: loaded from: classes3.dex */
public class ScrollView extends SkinCompatFrameLayout {
    private ImageView mBattleScrollCloseView;
    private ScrollText mBattleScrollContentView;
    private boolean mBattleScrollHide;
    private RelativeLayout mBattleScrollLayout;
    private TextView mBattleScrollTitleView;
    private ImageView mScrollCloseView;
    private ScrollText mScrollContentView;
    private boolean mScrollHide;
    private RelativeLayout mScrollLayout;
    private TextView mScrollTitleView;

    public ScrollView(Context context) {
        super(context);
        this.mScrollHide = false;
        this.mBattleScrollHide = false;
    }

    public ScrollView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mScrollHide = false;
        this.mBattleScrollHide = false;
    }

    public ScrollView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mScrollHide = false;
        this.mBattleScrollHide = false;
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mScrollLayout = (RelativeLayout) findViewById(R.id.horn_scroll_layout);
        this.mScrollCloseView = (ImageView) findViewById(R.id.horn_close_btn);
        this.mScrollTitleView = (TextView) findViewById(R.id.horn_name);
        ScrollText scrollText = (ScrollText) findViewById(R.id.horn_scroll_text);
        this.mScrollContentView = scrollText;
        scrollText.setChannelType(0);
        this.mScrollCloseView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.widget.ScrollView.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ScrollView.this.hideCountryScrollText();
                ScrollView.this.mScrollHide = true;
            }
        });
        this.mBattleScrollLayout = (RelativeLayout) findViewById(R.id.battle_horn_scroll_layout);
        this.mBattleScrollCloseView = (ImageView) findViewById(R.id.battle_horn_close_btn);
        this.mBattleScrollTitleView = (TextView) findViewById(R.id.battle_horn_name);
        ScrollText scrollText2 = (ScrollText) findViewById(R.id.battle_horn_scroll_text);
        this.mBattleScrollContentView = scrollText2;
        scrollText2.setChannelType(7);
        this.mBattleScrollCloseView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.widget.ScrollView.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ScrollView.this.hideBattleScrollText();
                ScrollView.this.mBattleScrollHide = true;
            }
        });
    }

    public void init(int i) {
        int channelType = ConversationType.toChannelType(i);
        showScrollText(ScrollTextManager.getInstance().getNextText(channelType), channelType == 0, channelType == 7);
    }

    public void showHornScrollText(Object obj) {
        if (obj == null || !(obj instanceof MsgItem)) {
            return;
        }
        showHornScrollTextInner((MsgItem) obj);
    }

    private void showHornScrollTextInner(MsgItem msgItem) {
        int i = msgItem.channelType;
        showScrollText(msgItem, i == 0, i == 7);
    }

    private void showScrollText(MsgItem msgItem, boolean z, boolean z2) {
        if (!z && !z2) {
            this.mScrollLayout.setVisibility(8);
            this.mBattleScrollLayout.setVisibility(8);
        } else if (msgItem != null) {
            if (msgItem.isHornMessage() || msgItem.isStealFailedMessage() || CommonMessageHelper.isCommonHorn(msgItem)) {
                if (z) {
                    showCountryScrollText(msgItem);
                } else {
                    showBattleScrollText(msgItem);
                }
            }
        }
    }

    private void showCountryScrollText(MsgItem msgItem) {
        this.mScrollLayout.setVisibility(this.mScrollHide ? 8 : 0);
        this.mBattleScrollLayout.setVisibility(8);
        ScrollTextManager.getInstance().showScrollText(msgItem, this.mScrollContentView, this.mScrollTitleView, this.mScrollLayout, 0);
    }

    private void showBattleScrollText(MsgItem msgItem) {
        this.mScrollLayout.setVisibility(8);
        this.mBattleScrollLayout.setVisibility(this.mBattleScrollHide ? 8 : 0);
        ScrollTextManager.getInstance().showScrollText(msgItem, this.mBattleScrollContentView, this.mBattleScrollTitleView, this.mBattleScrollLayout, 7);
    }

    public void hideCountryScrollText() {
        ScrollTextManager.getInstance().shutDownScrollText(this.mScrollContentView, 0);
    }

    public void hideBattleScrollText() {
        ScrollTextManager.getInstance().shutDownScrollText(this.mBattleScrollContentView, 7);
    }

    public void onDestroy() {
        ScrollTextManager.getInstance().removeHornLayout();
    }
}
