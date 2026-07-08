package com.naver.glink.android.sdk.ui.home;

import android.content.Context;
import android.net.Uri;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import com.bumptech.glide.Glide;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.ui.home.AbsHomeBanner;
import com.naver.glink.android.sdk.ui.widget.SmallTouchView;

/* JADX INFO: loaded from: classes5.dex */
public class HomeBannerFullView extends AbsHomeBanner {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private View f352a;
    private ImageView b;
    private View c;
    private ImageView d;

    public HomeBannerFullView(Context context) {
        super(context);
    }

    public HomeBannerFullView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public HomeBannerFullView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // com.naver.glink.android.sdk.ui.home.AbsHomeBanner
    protected View b(LayoutInflater layoutInflater, Context context) {
        View viewInflate = layoutInflater.inflate(R.layout.fragment_main_banner, (ViewGroup) this, false);
        this.f352a = viewInflate;
        this.b = (ImageView) viewInflate.findViewById(R.id.image_view);
        View viewFindViewById = this.f352a.findViewById(R.id.movie_icon);
        this.c = viewFindViewById;
        n.a(viewFindViewById, 0, 0, n.a(16.0f, 18.0f), n.a(16.0f, 44.0f));
        this.d = (ImageView) this.f352a.findViewById(R.id.movie_gradient);
        return this.f352a;
    }

    @Override // com.naver.glink.android.sdk.ui.home.AbsHomeBanner
    protected void b(final Responses.HomeResponse.HomeBanner homeBanner, Context context) {
        Glide.with(context).load(Uri.parse(homeBanner.imageUrl)).centerCrop().into(this.b);
        this.c.setVisibility(homeBanner.isMovie() ? 0 : 8);
        this.d.setVisibility(homeBanner.isMovie() ? 0 : 8);
        c.h().a(this.c, 42, 42);
        setSmallClickListener(new SmallTouchView.a() { // from class: com.naver.glink.android.sdk.ui.home.HomeBannerFullView.1
            @Override // com.naver.glink.android.sdk.ui.widget.SmallTouchView.a
            public void a() {
                com.naver.glink.android.sdk.a.a.a().post(new AbsHomeBanner.a(homeBanner));
            }
        });
    }
}
