package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.util.AttributeSet;
import android.view.View;
import android.widget.TextView;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.ecg.chatui.helper.MemberAttributeHelper;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import skin.support.widget.SkinCompatLinearLayout;

/* JADX INFO: loaded from: classes3.dex */
public class CrossGroupView extends SkinCompatLinearLayout {
    private TextView mSettingView;
    private TextView mTitleView;

    public CrossGroupView(Context context) {
        super(context);
    }

    public CrossGroupView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public CrossGroupView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mTitleView = (TextView) findViewById(R.id.ecg_chatui_cross_group_name);
        this.mSettingView = (TextView) findViewById(R.id.ecg_chatui_cross_group_setting);
    }

    public void setConversation(final IConversationView iConversationView) {
        this.mTitleView.setText(MemberAttributeHelper.getCrossGroupName(getContext(), iConversationView));
        this.mSettingView.getPaint().setFlags(8);
        this.mSettingView.getPaint().setAntiAlias(true);
        this.mSettingView.setText(LanguageManager.getLangByKey(LanguageKeys.CROSSER_SERVICE_DEAL));
        this.mSettingView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.widget.CrossGroupView.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                MemberAttributeHelper.showCrossServiceSetting(CrossGroupView.this.getContext(), iConversationView);
            }
        });
    }
}
