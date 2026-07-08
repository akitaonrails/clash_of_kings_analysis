package com.naver.glink.android.sdk.ui.home;

import android.content.Context;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import com.bumptech.glide.Glide;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.ui.home.AbsHomeBanner;
import com.naver.glink.android.sdk.ui.widget.SmallTouchView;
import okhttp3.internal.http.StatusLine;

/* JADX INFO: loaded from: classes5.dex */
public class HomeBannerSmallView extends AbsHomeBanner {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private View f356a;
    private ImageView b;

    public HomeBannerSmallView(Context context) {
        super(context);
    }

    public HomeBannerSmallView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public HomeBannerSmallView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // com.naver.glink.android.sdk.ui.home.AbsHomeBanner
    protected View b(LayoutInflater layoutInflater, Context context) {
        View viewInflate = layoutInflater.inflate(R.layout.item_home_banner, (ViewGroup) this, false);
        this.f356a = viewInflate;
        viewInflate.getLayoutParams().height = (c.h().i * 82) / StatusLine.HTTP_PERM_REDIRECT;
        this.b = (ImageView) this.f356a.findViewById(R.id.image);
        return this.f356a;
    }

    @Override // com.naver.glink.android.sdk.ui.home.AbsHomeBanner
    protected void b(final Responses.HomeResponse.HomeBanner homeBanner, Context context) {
        Glide.with(context).load(homeBanner.imageUrl).fitCenter().into(this.b);
        setSmallClickListener(new SmallTouchView.a() { // from class: com.naver.glink.android.sdk.ui.home.HomeBannerSmallView.1
            @Override // com.naver.glink.android.sdk.ui.widget.SmallTouchView.a
            public void a() {
                com.naver.glink.android.sdk.a.a.a().post(new AbsHomeBanner.a(homeBanner));
            }
        });
    }
}
