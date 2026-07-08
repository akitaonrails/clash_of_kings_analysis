package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.drawable.AnimationDrawable;
import android.graphics.drawable.Drawable;
import android.util.AttributeSet;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.ImageView;
import com.elex.ecg.chatui.adapter.GroupMemberAdapter;
import com.elex.ecg.chatui.lib.R;
import skin.support.content.res.SkinCompatResources;
import skin.support.widget.SkinCompatFrameLayout;

/* JADX INFO: loaded from: classes3.dex */
public class AvatarView extends SkinCompatFrameLayout {
    private static final String TAG = "AvatarView";
    private String currentUserId;
    private GroupMemberAdapter.OnKickClickListener listener;
    private ImageView mAvatarView;
    private ImageView mBackgroundView;
    private View mContainerView;
    private ImageView mFrameView;
    private ImageView mKickUserView;
    private ImageView mKingView;
    private ImageView mPrivilegeView;

    public AvatarView(Context context) {
        super(context);
    }

    public AvatarView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public AvatarView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        this.mKingView = (ImageView) findViewById(R.id.ecg_chatui_avater_king);
        this.mPrivilegeView = (ImageView) findViewById(R.id.ecg_chatui_avater_privilege);
        this.mAvatarView = (ImageView) findViewById(R.id.ecg_chatui_avater);
        this.mFrameView = (ImageView) findViewById(R.id.ecg_chatui_avater_frame);
        this.mBackgroundView = (ImageView) findViewById(R.id.ecg_chatui_avater_bg);
        this.mContainerView = findViewById(R.id.ecg_chatui_avater_layout);
        ImageView imageView = (ImageView) findViewById(R.id.ecg_chatui_avater_kick_user);
        this.mKickUserView = imageView;
        imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.widget.AvatarView.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (AvatarView.this.listener != null) {
                    AvatarView.this.listener.onKickClick(AvatarView.this.currentUserId);
                }
            }
        });
    }

    public void setIconResource(int i) {
        this.mBackgroundView.setImageResource(i);
        resetPrivilege();
        resetAvatarFrame();
        setAvatarVisibility(false, true, true);
    }

    public void setAvatarBitmap(Bitmap bitmap) {
        if (bitmap == null) {
            this.mAvatarView.setImageResource(getDefaultAvatar());
        } else {
            this.mAvatarView.setImageBitmap(bitmap);
        }
        resetAvatarFrame();
        resetBackground();
        setAvatarVisibility(true, true, true);
    }

    public void setAvatarDrawable(Drawable drawable) {
        if (drawable == null) {
            this.mAvatarView.setImageResource(getDefaultAvatar());
        } else {
            this.mAvatarView.setImageDrawable(drawable);
        }
        resetAvatarFrame();
        resetBackground();
        setAvatarVisibility(true, true, true);
    }

    public void setCurrentUserId(String str) {
        this.currentUserId = str;
    }

    public void setAvatarResource(int i) {
        if (i > 0) {
            this.mAvatarView.setImageResource(i);
        } else {
            this.mAvatarView.setImageResource(getDefaultAvatar());
        }
        resetAvatarFrame();
        resetBackground();
        setAvatarVisibility(true, true, true);
    }

    public void setFrameDrawable(Drawable drawable) {
        resetAvatarFrame();
        this.mFrameView.setImageDrawable(drawable);
        resetBackground();
        setAvatarVisibility(true, true, true);
    }

    public void startFrameAnimation() {
        if (this.mFrameView.getDrawable() == null || !(this.mFrameView.getDrawable() instanceof AnimationDrawable)) {
            return;
        }
        ((AnimationDrawable) this.mFrameView.getDrawable()).start();
    }

    public void setKickUserView(boolean z) {
        this.mKickUserView.setVisibility(z ? 0 : 8);
    }

    public void setOnKickClickListener(GroupMemberAdapter.OnKickClickListener onKickClickListener) {
        this.listener = onKickClickListener;
    }

    public void setPrivilege(boolean z, int i) {
        if (i > 0) {
            this.mPrivilegeView.setImageResource(i);
        } else {
            this.mPrivilegeView.setImageDrawable(null);
        }
        setPrivilegeVisibility(z, i > 0);
    }

    public void resetPrivilege() {
        setPrivilegeVisibility(false, false);
    }

    private void adjustKingView() {
        float dimension = this.mFrameView.getDrawable() == null ? (SkinCompatResources.getDimension(getContext(), com.elex.ecg.chatui.skin.R.dimen.ecg_chatui_avater_container_size_id) - SkinCompatResources.getDimension(getContext(), com.elex.ecg.chatui.skin.R.dimen.ecg_chatui_avater_frame_size_id)) / 2.0f : 0.0f;
        FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) this.mKingView.getLayoutParams();
        layoutParams.bottomMargin = (int) dimension;
        this.mKingView.setLayoutParams(layoutParams);
    }

    public ImageView getAvatarView() {
        return this.mAvatarView;
    }

    public ImageView getFrameView() {
        return this.mFrameView;
    }

    public void setDefaultAvatar() {
        setAvatarResource(getDefaultAvatar());
    }

    public void resetDefaultAvatar() {
        resetPrivilege();
        setDefaultAvatar();
    }

    private void setAvatarVisibility(boolean z, boolean z2, boolean z3) {
        this.mAvatarView.setVisibility(z ? 0 : 8);
        this.mFrameView.setVisibility(z2 ? 0 : 8);
        this.mBackgroundView.setVisibility(z3 ? 0 : 8);
    }

    private void setPrivilegeVisibility(boolean z, boolean z2) {
        this.mKingView.setVisibility(z ? 0 : 8);
        this.mPrivilegeView.setVisibility(z2 ? 0 : 8);
    }

    private void resetBackground() {
        this.mBackgroundView.setImageResource(getDefaultBackground());
    }

    private void resetAvatarFrame() {
        if (this.mFrameView.getDrawable() != null && (this.mFrameView.getDrawable() instanceof AnimationDrawable)) {
            ((AnimationDrawable) this.mFrameView.getDrawable()).stop();
        }
        this.mFrameView.setImageDrawable(null);
    }

    private int getDefaultAvatar() {
        return com.elex.chatservice.R.drawable.g044;
    }

    private int getDefaultBackground() {
        return com.elex.ecg.chatui.skin.R.drawable.ecgnc_background_avatar;
    }
}
