package com.naver.glink.android.sdk.ui.widget.a;

import android.app.Fragment;
import android.graphics.Bitmap;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.ProgressBar;
import com.bumptech.glide.Glide;
import com.bumptech.glide.load.engine.DiskCacheStrategy;
import com.bumptech.glide.load.resource.drawable.GlideDrawable;
import com.bumptech.glide.load.resource.gif.GifDrawable;
import com.bumptech.glide.request.RequestListener;
import com.bumptech.glide.request.target.Target;
import com.naver.glink.android.sdk.R;
import uk.co.senab.photoview.PhotoView;
import uk.co.senab.photoview.d;

/* JADX INFO: compiled from: ImageViewerFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class c extends Fragment {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private PhotoView f474a;
    private View b;
    private ProgressBar c;
    private String d;
    private GifDrawable e = null;
    private int f;
    private float g;
    private boolean h;
    private a i;

    /* JADX INFO: compiled from: ImageViewerFragment.java */
    public interface a {
        void a();

        void a(boolean z);
    }

    public static c a(int i, String str, a aVar, boolean z) {
        Bundle bundle = new Bundle();
        c cVar = new c();
        cVar.setArguments(bundle);
        cVar.d = str;
        cVar.f = i;
        cVar.h = z;
        cVar.i = aVar;
        return cVar;
    }

    public static void a(ImageView imageView) {
        if (imageView == null) {
            return;
        }
        try {
            Drawable drawable = imageView.getDrawable();
            if (drawable instanceof BitmapDrawable) {
                Bitmap bitmap = ((BitmapDrawable) drawable).getBitmap();
                if (bitmap != null) {
                    bitmap.recycle();
                }
                drawable.setCallback(null);
            }
            imageView.setImageDrawable(null);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.item_full_image, viewGroup, false);
    }

    @Override // android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        this.c = (ProgressBar) view.findViewById(R.id.full_image_progress);
        this.b = view.findViewById(R.id.viewer_error_view);
        view.findViewById(R.id.retry).setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.widget.a.c.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                c.this.a();
            }
        });
        PhotoView photoView = (PhotoView) view.findViewById(R.id.full_image);
        this.f474a = photoView;
        photoView.setOnViewTapListener(new d.f() { // from class: com.naver.glink.android.sdk.ui.widget.a.c.2
            private boolean b = false;

            @Override // uk.co.senab.photoview.d.f
            public void a(View view2, float f, float f2) {
                if (c.this.i != null) {
                    c.this.i.a(this.b);
                }
                this.b = !this.b;
            }
        });
        if (this.h) {
            a();
        }
    }

    public void a(a aVar) {
        this.i = aVar;
    }

    public void a(int i) {
        a();
    }

    public void a() {
        GifDrawable gifDrawable = this.e;
        if (gifDrawable != null) {
            gifDrawable.start();
        } else {
            Glide.with(this).load(this.d).diskCacheStrategy(DiskCacheStrategy.SOURCE).dontTransform().listener(new RequestListener<String, GlideDrawable>() { // from class: com.naver.glink.android.sdk.ui.widget.a.c.3
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public boolean onException(Exception exc, String str, Target<GlideDrawable> target, boolean z) {
                    if (c.this.isAdded() && c.this.b != null) {
                        c.this.b.setVisibility(0);
                        if (c.this.i != null) {
                            c.this.i.a();
                        }
                        return false;
                    }
                    Glide.clear(target);
                    return false;
                }

                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public boolean onResourceReady(GlideDrawable glideDrawable, String str, Target<GlideDrawable> target, boolean z, boolean z2) {
                    if (c.this.isAdded() && c.this.b != null) {
                        c.this.c.setVisibility(8);
                        c.this.b.setVisibility(8);
                        if (glideDrawable instanceof GifDrawable) {
                            c.this.e = (GifDrawable) glideDrawable;
                            c.this.e.start();
                        } else {
                            c.this.e = null;
                        }
                        c cVar = c.this;
                        cVar.g = cVar.f474a.getScale();
                        return false;
                    }
                    Glide.clear(target);
                    return false;
                }
            }).into(this.f474a);
        }
    }

    @Override // android.app.Fragment
    public void onDestroy() {
        c();
        d();
        Glide.get(getActivity()).clearMemory();
        e();
        super.onDestroy();
    }

    @Override // android.app.Fragment, android.content.ComponentCallbacks
    public void onLowMemory() {
        c();
        d();
        Glide.get(getActivity()).clearMemory();
        e();
        super.onLowMemory();
    }

    public void b() {
        c();
        if (this.g != this.f474a.getScale()) {
            this.f474a.setScale(this.g);
        }
    }

    public void c() {
        GifDrawable gifDrawable = this.e;
        if (gifDrawable != null) {
            gifDrawable.stop();
        }
    }

    public void d() {
        this.e = null;
        Glide.clear(this.f474a);
    }

    public void e() {
        a(this.f474a);
    }
}
