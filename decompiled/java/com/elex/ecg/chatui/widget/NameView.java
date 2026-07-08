package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.ecg.chatui.lib.R;
import skin.support.widget.SkinCompatLinearLayout;

/* JADX INFO: loaded from: classes3.dex */
public class NameView extends SkinCompatLinearLayout {
    private ImageView mKnightIconView;
    private TextView mNameView;
    private ImageView mNationalFlagView;
    private ImageView mVipIconView;
    private View mVipLayout;
    private TextView mVipTextView;

    public NameView(Context context) {
        super(context);
    }

    public NameView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public NameView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        this.mNationalFlagView = (ImageView) findViewById(R.id.ecg_chatui_name_national_flag);
        this.mVipLayout = findViewById(R.id.ecg_chatui_name_vip_layout);
        this.mVipIconView = (ImageView) findViewById(R.id.ecg_chatui_name_vip_icon);
        this.mVipTextView = (TextView) findViewById(R.id.ecg_chatui_name_vip_text);
        this.mNameView = (TextView) findViewById(R.id.ecg_chatui_name_text);
        this.mKnightIconView = (ImageView) findViewById(R.id.ecg_chatui_name_knight_icon);
    }

    public void setName(CharSequence charSequence, CharSequence charSequence2, boolean z) {
        setName(charSequence, charSequence2, z, null, null);
    }

    public void setName(CharSequence charSequence, CharSequence charSequence2, boolean z, Drawable drawable) {
        setName(charSequence, charSequence2, z, drawable, null);
    }

    public void setName(CharSequence charSequence, CharSequence charSequence2, boolean z, Drawable drawable, Drawable drawable2) {
        int i;
        this.mNameView.setText(charSequence);
        if (TextUtils.isEmpty(charSequence2)) {
            this.mVipLayout.setVisibility(8);
        } else {
            this.mVipTextView.setText(charSequence2);
            ImageView imageView = this.mVipIconView;
            if (z) {
                i = com.elex.ecg.chatui.skin.R.drawable.ecg_chatui_name_svip_icon_id;
            } else {
                i = com.elex.ecg.chatui.skin.R.drawable.ecg_chatui_name_vip_icon_id;
            }
            imageView.setImageResource(i);
            this.mVipLayout.setVisibility(0);
        }
        if (SwitchManager.isDisable(Constant.CHAT_SHOW_USER_FLAGS) || drawable == null) {
            this.mNationalFlagView.setVisibility(8);
            this.mNationalFlagView.setImageDrawable(null);
        } else {
            this.mNationalFlagView.setVisibility(0);
            this.mNationalFlagView.setImageDrawable(drawable);
        }
        if (!SwitchManager.isEnable(Constant.CHAT_KNIGHT_ICON_SHOW) || !SwitchManager.isEnable(Constant.CHAT_KNIGHT_ICON_SHOW_GAME) || drawable2 == null) {
            this.mKnightIconView.setVisibility(8);
            this.mKnightIconView.setImageDrawable(null);
        } else {
            this.mKnightIconView.setVisibility(0);
            this.mKnightIconView.setImageDrawable(drawable2);
        }
    }
}
