package com.naver.glink.android.sdk.ui.home;

import android.content.Context;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.ui.widget.SmallTouchView;

/* JADX INFO: loaded from: classes5.dex */
public abstract class AbsHomeBanner extends SmallTouchView {
    protected abstract View b(LayoutInflater layoutInflater, Context context);

    protected abstract void b(Responses.HomeResponse.HomeBanner homeBanner, Context context);

    public AbsHomeBanner(Context context) {
        super(context);
    }

    public AbsHomeBanner(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public AbsHomeBanner(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    public void a(LayoutInflater layoutInflater, Context context) {
        addView(b(layoutInflater, context));
    }

    public void a(Responses.HomeResponse.HomeBanner homeBanner, Context context) {
        b(homeBanner, context);
    }

    public static class a {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final Responses.HomeResponse.HomeBanner f351a;

        a(Responses.HomeResponse.HomeBanner homeBanner) {
            this.f351a = homeBanner;
        }
    }
}
