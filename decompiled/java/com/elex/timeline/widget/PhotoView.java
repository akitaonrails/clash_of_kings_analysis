package com.elex.timeline.widget;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.util.AttributeSet;
import android.widget.FrameLayout;
import android.widget.ImageView;
import com.elex.chatservice.util.ScaleUtil;

/* JADX INFO: loaded from: classes3.dex */
public class PhotoView extends FrameLayout {
    private static final String TAG = "PhotoView";
    private ImageView mAvatarView;
    private ImageView mFrameView;

    public PhotoView(Context context) {
        super(context);
        init();
    }

    public PhotoView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        init();
    }

    public PhotoView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        init();
    }

    private void init() {
        ImageView imageView = new ImageView(getContext());
        this.mAvatarView = imageView;
        imageView.setScaleType(ImageView.ScaleType.FIT_CENTER);
        FrameLayout.LayoutParams layoutParams = new FrameLayout.LayoutParams(-1, -1);
        int iDip2px = ScaleUtil.dip2px(8.0f);
        this.mAvatarView.setPadding(iDip2px, iDip2px, iDip2px, iDip2px);
        addView(this.mAvatarView, layoutParams);
        ImageView imageView2 = new ImageView(getContext());
        this.mFrameView = imageView2;
        imageView2.setScaleType(ImageView.ScaleType.FIT_CENTER);
        addView(this.mFrameView, new FrameLayout.LayoutParams(-1, -1));
    }

    public void setAvatarDrawable(Drawable drawable) {
        this.mAvatarView.setImageDrawable(drawable);
    }

    public void setAvatarResource(int i) {
        this.mAvatarView.setImageResource(i);
    }

    public void setFrameResource(Drawable drawable) {
        this.mFrameView.setImageDrawable(drawable);
    }

    public void setFrameResource(int i) {
        this.mFrameView.setImageResource(i);
    }

    public ImageView getAvatarView() {
        return this.mAvatarView;
    }

    public ImageView getFrameView() {
        return this.mFrameView;
    }
}
