package com.naver.glink.android.sdk.ui.widget.a;

import android.app.Dialog;
import android.app.DialogFragment;
import android.app.Fragment;
import android.app.FragmentManager;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.ProgressBar;
import android.widget.TextView;
import androidx.viewpager.widget.PagerAdapter;
import androidx.viewpager.widget.ViewPager;
import com.bumptech.glide.Glide;
import com.bumptech.glide.load.engine.DiskCacheStrategy;
import com.bumptech.glide.load.resource.drawable.GlideDrawable;
import com.bumptech.glide.load.resource.gif.GifDrawable;
import com.bumptech.glide.request.RequestListener;
import com.bumptech.glide.request.target.Target;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.ui.widget.a.c;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import uk.co.senab.photoview.PhotoView;
import uk.co.senab.photoview.d;

/* JADX INFO: compiled from: FullImageViewerDialog.java */
/* JADX INFO: loaded from: classes5.dex */
public class b extends DialogFragment {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private View f466a;
    private TextView b;
    private int c;
    private List<String> d;
    private int e;
    private PagerAdapter f;
    private c.a g;

    public static b a(int i, List<String> list) {
        Bundle bundle = new Bundle();
        b bVar = new b();
        bVar.setArguments(bundle);
        bVar.d = list;
        if (list != null) {
            bVar.c = list.size();
        }
        bVar.e = i;
        return bVar;
    }

    @Override // android.app.DialogFragment
    public Dialog onCreateDialog(Bundle bundle) {
        Dialog dialogOnCreateDialog = super.onCreateDialog(bundle);
        dialogOnCreateDialog.getWindow().requestFeature(1);
        dialogOnCreateDialog.getWindow().addFlags(16777216);
        if (this.c != 0) {
            return dialogOnCreateDialog;
        }
        dismissAllowingStateLoss();
        return null;
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onStart() {
        super.onStart();
        if (getDialog() == null) {
            return;
        }
        WindowManager.LayoutParams attributes = getDialog().getWindow().getAttributes();
        attributes.width = -1;
        attributes.height = -1;
        getDialog().getWindow().setAttributes(attributes);
        getDialog().getWindow().addFlags(1024);
        getDialog().getWindow().setBackgroundDrawableResource(R.color.viewer_bg);
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_full_image, viewGroup, false);
    }

    /* JADX WARN: Multi-variable type inference failed */
    @Override // android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        this.f466a = view.findViewById(R.id.full_image_top_layout);
        TextView textView = (TextView) view.findViewById(R.id.full_image_title);
        this.b = textView;
        textView.setText((this.e + 1) + "/" + this.c);
        ViewPager viewPager = (ViewPager) view.findViewById(R.id.full_image_pager);
        Object[] objArr = 0;
        if (com.naver.glink.android.sdk.c.i()) {
            this.f = new C0097b();
        } else {
            this.f = new a(getChildFragmentManager());
        }
        viewPager.setAdapter(this.f);
        PagerAdapter pagerAdapter = this.f;
        viewPager.addOnPageChangeListener(pagerAdapter instanceof ViewPager.OnPageChangeListener ? (ViewPager.OnPageChangeListener) pagerAdapter : null);
        int i = this.e;
        if (i >= this.c) {
            viewPager.setCurrentItem(0);
        } else {
            viewPager.setCurrentItem(i);
        }
        view.findViewById(R.id.full_image_close).setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.widget.a.b.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                b.this.dismissAllowingStateLoss();
            }
        });
        this.g = new c.a() { // from class: com.naver.glink.android.sdk.ui.widget.a.b.2
            @Override // com.naver.glink.android.sdk.ui.widget.a.c.a
            public void a(boolean z) {
                if (b.this.f466a == null) {
                    return;
                }
                if (z) {
                    b.this.f466a.setVisibility(8);
                } else {
                    b.this.f466a.setVisibility(0);
                }
            }

            @Override // com.naver.glink.android.sdk.ui.widget.a.c.a
            public void a() {
                b.this.f466a.setVisibility(0);
            }
        };
    }

    @Override // android.app.Fragment
    public void onDestroy() {
        PagerAdapter pagerAdapter = this.f;
        if (pagerAdapter != null && (pagerAdapter instanceof C0097b)) {
            ((C0097b) pagerAdapter).a();
        }
        super.onDestroy();
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.widget.a.b$b, reason: collision with other inner class name */
    /* JADX INFO: compiled from: FullImageViewerDialog.java */
    private class C0097b extends PagerAdapter implements ViewPager.OnPageChangeListener {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        HashMap<Integer, PhotoView> f470a;
        RequestListener b;

        @Override // androidx.viewpager.widget.PagerAdapter
        public boolean isViewFromObject(View view, Object obj) {
            return view == obj;
        }

        @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
        public void onPageScrollStateChanged(int i) {
        }

        @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
        public void onPageScrolled(int i, float f, int i2) {
        }

        private C0097b() {
            this.f470a = new HashMap<>();
        }

        public void a() {
            Iterator<Integer> it = this.f470a.keySet().iterator();
            while (it.hasNext()) {
                PhotoView photoView = this.f470a.get(it.next());
                if (photoView.getDrawable() instanceof GifDrawable) {
                    ((GifDrawable) photoView.getDrawable()).stop();
                }
                Glide.clear(photoView);
                Glide.get(b.this.getActivity()).clearMemory();
                c.a(photoView);
            }
            this.f470a.clear();
        }

        @Override // androidx.viewpager.widget.PagerAdapter
        public int getCount() {
            return b.this.c;
        }

        @Override // androidx.viewpager.widget.PagerAdapter
        public void destroyItem(ViewGroup viewGroup, int i, Object obj) {
            if (obj != null) {
                View view = (View) obj;
                PhotoView photoView = (PhotoView) view.getTag(R.id.full_image);
                if (photoView.getDrawable() instanceof GifDrawable) {
                    ((GifDrawable) photoView.getDrawable()).stop();
                }
                Glide.clear(photoView);
                Glide.get(b.this.getActivity()).clearMemory();
                c.a(photoView);
                viewGroup.removeView(view);
                ((ViewGroup) obj).removeAllViews();
                this.f470a.remove(Integer.valueOf(i));
            }
        }

        @Override // androidx.viewpager.widget.PagerAdapter
        public Object instantiateItem(ViewGroup viewGroup, final int i) {
            View viewInflate = b.this.getActivity().getLayoutInflater().inflate(R.layout.item_full_image, viewGroup, false);
            final PhotoView photoView = (PhotoView) viewInflate.findViewById(R.id.full_image);
            final ProgressBar progressBar = (ProgressBar) viewInflate.findViewById(R.id.full_image_progress);
            final View viewFindViewById = viewInflate.findViewById(R.id.viewer_error_view);
            View viewFindViewById2 = viewInflate.findViewById(R.id.retry);
            viewGroup.addView(viewInflate, -1, -1);
            this.b = new RequestListener<String, GlideDrawable>() { // from class: com.naver.glink.android.sdk.ui.widget.a.b.b.1
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public boolean onException(Exception exc, String str, Target<GlideDrawable> target, boolean z) {
                    viewFindViewById.setVisibility(0);
                    b.this.f466a.setVisibility(0);
                    return false;
                }

                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public boolean onResourceReady(GlideDrawable glideDrawable, String str, Target<GlideDrawable> target, boolean z, boolean z2) {
                    progressBar.setVisibility(8);
                    viewFindViewById.setVisibility(8);
                    return false;
                }
            };
            photoView.setOnViewTapListener(new d.f() { // from class: com.naver.glink.android.sdk.ui.widget.a.b.b.2
                private boolean b = false;

                @Override // uk.co.senab.photoview.d.f
                public void a(View view, float f, float f2) {
                    if (b.this.f466a == null) {
                        return;
                    }
                    if (this.b) {
                        b.this.f466a.setVisibility(8);
                    } else {
                        b.this.f466a.setVisibility(0);
                    }
                    this.b = !this.b;
                }
            });
            viewFindViewById2.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.widget.a.b.b.3
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    Glide.with(b.this.getActivity()).load((String) b.this.d.get(i)).diskCacheStrategy(DiskCacheStrategy.SOURCE).listener(C0097b.this.b).into(photoView);
                }
            });
            viewInflate.setTag(R.id.full_image, photoView);
            this.f470a.put(Integer.valueOf(i), photoView);
            if (i == b.this.e) {
                a(i, photoView);
            }
            return viewInflate;
        }

        @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
        public void onPageSelected(int i) {
            b.this.b.setText((i + 1) + "/" + b.this.c);
            a(i);
        }

        private void a(int i, PhotoView photoView) {
            if (photoView == null) {
                return;
            }
            Glide.with(b.this.getActivity()).load((String) b.this.d.get(i)).diskCacheStrategy(DiskCacheStrategy.SOURCE).listener(this.b).into(photoView);
        }

        private void a(int i) {
            PhotoView photoView;
            PhotoView photoView2 = this.f470a.get(Integer.valueOf(i));
            if (photoView2 != null) {
                a(i, photoView2);
            }
            for (Integer num : this.f470a.keySet()) {
                if (num.intValue() != i && (photoView = this.f470a.get(num)) != null && (photoView.getDrawable() instanceof GifDrawable)) {
                    ((GifDrawable) photoView.getDrawable()).stop();
                }
            }
        }
    }

    /* JADX INFO: compiled from: FullImageViewerDialog.java */
    private class a extends com.naver.glink.android.sdk.ui.widget.a.a implements ViewPager.OnPageChangeListener {
        private static final int b = 3;
        private HashMap<Integer, c> c;

        @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
        public void onPageScrollStateChanged(int i) {
        }

        @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
        public void onPageScrolled(int i, float f, int i2) {
        }

        public a(FragmentManager fragmentManager) {
            super(fragmentManager);
            this.c = new HashMap<>(3);
        }

        @Override // com.naver.glink.android.sdk.ui.widget.a.a
        public Fragment a(int i) {
            if (this.c.get(Integer.valueOf(i)) == null) {
                this.c.put(Integer.valueOf(i), c.a(i, (String) b.this.d.get(i), b.this.g, i == b.this.e));
            }
            return this.c.get(Integer.valueOf(i));
        }

        @Override // androidx.viewpager.widget.PagerAdapter
        public int getCount() {
            return b.this.d.size();
        }

        @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
        public void onPageSelected(int i) {
            b(i);
            c(i);
        }

        private void b(int i) {
            b.this.b.setText((i + 1) + "/" + b.this.c);
        }

        @Override // com.naver.glink.android.sdk.ui.widget.a.a, androidx.viewpager.widget.PagerAdapter
        public void destroyItem(ViewGroup viewGroup, int i, Object obj) {
            this.c.remove(Integer.valueOf(i));
            super.destroyItem(viewGroup, i, obj);
        }

        private void c(int i) {
            c cVar;
            c cVar2 = this.c.get(Integer.valueOf(i));
            if (cVar2 != null) {
                cVar2.a(i);
            }
            for (Integer num : this.c.keySet()) {
                if (num.intValue() != i && (cVar = this.c.get(num)) != null) {
                    cVar.b();
                }
            }
        }
    }
}
