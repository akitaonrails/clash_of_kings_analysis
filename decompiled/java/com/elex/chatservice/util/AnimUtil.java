package com.elex.chatservice.util;

import android.content.Context;
import android.view.View;
import android.view.animation.Animation;
import android.view.animation.AnimationUtils;
import com.elex.chatservice.R;

/* JADX INFO: loaded from: classes3.dex */
public class AnimUtil {
    public static void animVisibility(View view, int i, Context context) {
        view.setVisibility(i);
        Animation animationLoadAnimation = AnimationUtils.loadAnimation(context, getAnimByVisibility(i));
        if (i == 0) {
            view.startAnimation(animationLoadAnimation);
        }
    }

    private static int getAnimByVisibility(int i) {
        if (i == 0) {
            return R.anim.scale_in;
        }
        return R.anim.scale_out;
    }
}
