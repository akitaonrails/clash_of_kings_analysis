package com.elex.timeline.manager;

import android.app.Activity;
import android.content.Context;
import android.net.Uri;
import android.widget.ImageView;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.elex.timeline.widget.GlideCircleTransform;

/* JADX INFO: loaded from: classes3.dex */
public class ImagerManager {
    private static ImagerManager mInstance;

    public static ImagerManager getInstance() {
        if (mInstance == null) {
            synchronized (ImagerManager.class) {
                if (mInstance == null) {
                    mInstance = new ImagerManager();
                }
            }
        }
        return mInstance;
    }

    public void load(Context context, int i, String str, ImageView imageView) {
        if (isDestroy(context)) {
            return;
        }
        if (i == 0) {
            Glide.with(context).load(getAwsBaseUrlHead(context) + str).into(imageView);
            return;
        }
        if (i == 1) {
            Glide.with(context).load(getAwsBaseUrlBg(context) + str).into(imageView);
            return;
        }
        if (i == 2) {
            Glide.with(context).load(getAwsBaseUrlTopic(context) + str).into(imageView);
        }
    }

    public void load(Context context, int i, String str, ImageView imageView, int i2) {
        if (isDestroy(context)) {
            return;
        }
        if (i == 0) {
            Glide.with(context).load(getAwsBaseUrlHead(context) + str).apply((BaseRequestOptions<?>) new RequestOptions().placeholder(i2)).into(imageView);
            return;
        }
        if (i == 1) {
            Glide.with(context).load(getAwsBaseUrlBg(context) + str).apply((BaseRequestOptions<?>) new RequestOptions().placeholder(i2)).into(imageView);
            return;
        }
        if (i == 2) {
            Glide.with(context).load(getAwsBaseUrlTopic(context) + str).apply((BaseRequestOptions<?>) new RequestOptions().placeholder(i2)).into(imageView);
        }
    }

    public static boolean isDestroy(Context context) {
        Activity activity;
        return !(context instanceof Activity) || (activity = (Activity) context) == null || activity.isFinishing() || activity.isDestroyed();
    }

    public void load(Context context, Uri uri, ImageView imageView, int i) {
        Glide.with(context).load(uri).apply((BaseRequestOptions<?>) new RequestOptions().placeholder(i)).into(imageView);
    }

    public void loadRound(Context context, Uri uri, ImageView imageView, int i) {
        Glide.with(context).load(uri).apply((BaseRequestOptions<?>) new RequestOptions().transform(new GlideCircleTransform(context)).placeholder(i)).into(imageView);
    }

    public void loadRound(Context context, String str, ImageView imageView, int i) {
        Glide.with(context).load(getAwsBaseUrlHead(context) + str).apply((BaseRequestOptions<?>) new RequestOptions().transform(new GlideCircleTransform(context)).placeholder(i)).into(imageView);
    }

    public String getAwsBaseUrlHead(Context context) {
        if (context.getPackageName().contains("inner")) {
            return "https://s3.amazonaws.com/forum111111/userhead/";
        }
        return "https://s3.amazonaws.com/forum100001/userhead/";
    }

    public String getAwsBaseUrlBg(Context context) {
        if (context.getPackageName().contains("inner")) {
            return "https://s3.amazonaws.com/forum111111/background/";
        }
        return "https://s3.amazonaws.com/forum100001/background/";
    }

    public String getAwsBaseUrlTopic(Context context) {
        if (context.getPackageName().contains("inner")) {
            return "https://s3.amazonaws.com/forum111111/";
        }
        return "https://s3.amazonaws.com/forum100001/";
    }
}
