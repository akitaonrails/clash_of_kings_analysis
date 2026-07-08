package com.naver.glink.android.sdk.ui.article.a;

import android.graphics.Bitmap;
import android.net.Uri;
import android.text.TextUtils;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.ListView;
import android.widget.ProgressBar;
import androidx.core.util.Pair;
import com.bumptech.glide.Glide;
import com.bumptech.glide.load.engine.DiskCacheStrategy;
import com.bumptech.glide.load.resource.gif.GifDrawable;
import com.bumptech.glide.request.RequestListener;
import com.bumptech.glide.request.target.Target;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.ui.article.ArticleFragment;
import com.naver.glink.android.sdk.ui.write.model.ImageAttachment;

/* JADX INFO: compiled from: ImageViewHolder.java */
/* JADX INFO: loaded from: classes5.dex */
public class d {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final int f236a = 360;
    private static final int b = 540;
    private boolean c;
    private ImageView d;
    private ImageView e;
    private ImageView f;
    private ProgressBar g;

    public d(View view) {
        this.d = (ImageView) view.findViewById(R.id.image_view);
        this.e = (ImageView) view.findViewById(R.id.gif_image_view);
        this.f = (ImageView) view.findViewById(R.id.gif_play);
        this.g = (ProgressBar) view.findViewById(R.id.gif_progress_bar);
    }

    private int b() {
        return com.naver.glink.android.sdk.c.b() ? com.naver.glink.android.sdk.c.h().h : com.naver.glink.android.sdk.c.h().f * 5;
    }

    private Pair<Integer, Integer> a(ImageAttachment imageAttachment) {
        int i = com.naver.glink.android.sdk.c.b() ? b : 360;
        int iB = b() - (n.a(22.0f) * 2);
        if (imageAttachment.c() <= i) {
            iB = (imageAttachment.c() * iB) / i;
        }
        return com.naver.glink.android.sdk.d.a(iB, (imageAttachment.d() * iB) / imageAttachment.c());
    }

    public void a(final ArticleFragment articleFragment, final ImageAttachment imageAttachment, final GResponses.ArticleResponse articleResponse) {
        if (articleFragment != null && imageAttachment.c() > 0 && imageAttachment.d() > 0) {
            this.c = imageAttachment.f();
            Pair<Integer, Integer> pairA = a(imageAttachment);
            final int iIntValue = pairA.first.intValue();
            final int iIntValue2 = pairA.second.intValue();
            a(this.d, iIntValue, iIntValue2);
            a(this.e, iIntValue, iIntValue2);
            this.f.setVisibility(8);
            this.f.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.article.a.d.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    articleFragment.c();
                    d.this.a(articleFragment, imageAttachment, iIntValue, iIntValue2);
                }
            });
            String string = imageAttachment.h().toString();
            if (!TextUtils.equals(string, (String) this.d.getTag(R.id.glide_image_url_tag))) {
                this.d.setTag(R.id.glide_image_url_tag, string);
                Glide.with(articleFragment.getActivity()).load(string).asBitmap().override(iIntValue, iIntValue2).dontAnimate().listener(new RequestListener<String, Bitmap>() { // from class: com.naver.glink.android.sdk.ui.article.a.d.2
                    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                    public boolean onException(Exception exc, String str, Target<Bitmap> target, boolean z) {
                        d.this.d.setTag(R.id.glide_image_url_tag, null);
                        return false;
                    }

                    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                    public boolean onResourceReady(Bitmap bitmap, String str, Target<Bitmap> target, boolean z, boolean z2) {
                        d.this.d.setTag(R.id.glide_image_url_tag, null);
                        d.this.f.setVisibility(d.this.c ? 0 : 8);
                        return false;
                    }
                }).into(this.d);
            }
            this.d.setVisibility(0);
            this.d.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.article.a.d.3
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    articleFragment.c();
                    d.this.b(articleFragment, imageAttachment, articleResponse);
                }
            });
            Glide.clear(this.e);
            this.e.setVisibility(8);
            this.e.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.article.a.d.4
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    articleFragment.c();
                    d.this.b(articleFragment, imageAttachment, articleResponse);
                }
            });
            this.g.setVisibility(8);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b(ArticleFragment articleFragment, ImageAttachment imageAttachment, GResponses.ArticleResponse articleResponse) {
        com.naver.glink.android.sdk.ui.article.b.a(articleFragment.getActivity(), articleResponse.getAllImagesForSlide().indexOf(imageAttachment), articleResponse.getAllImageUrlsForSlide());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(ArticleFragment articleFragment, ImageAttachment imageAttachment, int i, int i2) {
        a(articleFragment.getListView());
        this.d.setVisibility(0);
        this.e.setVisibility(8);
        this.f.setVisibility(8);
        this.g.setVisibility(0);
        Glide.with(articleFragment.getActivity()).load(imageAttachment.g()).asGif().dontAnimate().dontTransform().skipMemoryCache(true).diskCacheStrategy(DiskCacheStrategy.SOURCE).override(i, i2).listener(new RequestListener<Uri, GifDrawable>() { // from class: com.naver.glink.android.sdk.ui.article.a.d.5
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public boolean onException(Exception exc, Uri uri, Target<GifDrawable> target, boolean z) {
                d.this.a();
                return false;
            }

            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public boolean onResourceReady(GifDrawable gifDrawable, Uri uri, Target<GifDrawable> target, boolean z, boolean z2) {
                d.this.d.setVisibility(8);
                d.this.e.setVisibility(0);
                d.this.f.setVisibility(8);
                d.this.g.setVisibility(8);
                return false;
            }
        }).into(this.e);
    }

    private void a(ListView listView) {
        d dVar;
        for (int i = 0; i < listView.getChildCount(); i++) {
            View childAt = listView.getChildAt(i);
            if (childAt != null && (childAt.getTag() instanceof d) && this != (dVar = (d) childAt.getTag())) {
                dVar.a();
            }
        }
    }

    public void a() {
        Glide.clear(this.e);
        this.d.setVisibility(0);
        this.e.setVisibility(8);
        this.f.setVisibility(this.c ? 0 : 8);
        this.g.setVisibility(8);
    }

    private void a(View view, int i, int i2) {
        ViewGroup.LayoutParams layoutParams = view.getLayoutParams();
        layoutParams.width = i;
        layoutParams.height = i2;
        view.setLayoutParams(layoutParams);
    }
}
