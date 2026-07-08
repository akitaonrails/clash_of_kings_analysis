package com.naver.glink.android.sdk.a;

import android.graphics.drawable.Drawable;
import android.widget.ImageView;
import com.bumptech.glide.request.target.GlideDrawableImageViewTarget;

/* JADX INFO: compiled from: ScaleErrorImageViewTarget.java */
/* JADX INFO: loaded from: classes5.dex */
public class i extends GlideDrawableImageViewTarget {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    ImageView.ScaleType f105a;

    public i(ImageView imageView, ImageView.ScaleType scaleType) {
        super(imageView);
        this.f105a = scaleType;
    }

    public static i a(ImageView imageView) {
        return new i(imageView, ImageView.ScaleType.CENTER);
    }

    public void onLoadFailed(Exception exc, Drawable drawable) {
        ((ImageView) getView()).setScaleType(this.f105a);
        super.onLoadFailed(exc, drawable);
    }
}
