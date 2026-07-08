package com.naver.glink.android.sdk.ui;

import android.app.Dialog;
import android.app.DialogFragment;
import android.app.Fragment;
import android.app.FragmentManager;
import android.content.Context;
import android.content.DialogInterface;
import android.graphics.Point;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.SurfaceView;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.webkit.WebChromeClient;
import android.widget.FrameLayout;
import androidx.core.content.ContextCompat;
import com.github.rtoshiro.view.video.FullscreenVideoLayout;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.ui.write.d;

/* JADX INFO: compiled from: GlinkMainDialogFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class b extends DialogFragment {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final float f296a = 0.6f;
    private View b;
    private Fragment c;
    private FrameLayout d;
    private View e;
    private WebChromeClient.CustomViewCallback f;
    private boolean g;
    private float h = 0.6f;
    private boolean i;
    private View j;
    private int k;
    private int l;
    private boolean m;

    public static b a(Fragment fragment, boolean z) {
        Bundle bundle = new Bundle();
        b bVar = new b();
        bVar.setArguments(bundle);
        bVar.c = fragment;
        bVar.g = z;
        bVar.l = -1;
        return bVar;
    }

    @Override // android.app.DialogFragment
    public Dialog onCreateDialog(Bundle bundle) {
        a aVar = new a(getActivity(), getTheme());
        aVar.getWindow().requestFeature(1);
        aVar.getWindow().addFlags(16777216);
        return aVar;
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onStart() {
        super.onStart();
        if (getDialog() == null) {
            return;
        }
        getActivity().getWindowManager().getDefaultDisplay().getSize(new Point());
        this.k = ContextCompat.getColor(getActivity(), R.color.black2_opacity_50);
        this.b.findViewById(R.id.glink_touchi_layout).getLayoutParams().height = r1.y - 1;
        this.b.setBackgroundColor(this.k);
        WindowManager.LayoutParams attributes = getDialog().getWindow().getAttributes();
        attributes.width = -1;
        attributes.height = -2;
        getDialog().getWindow().setAttributes(attributes);
        getDialog().getWindow().addFlags(1024);
        getDialog().getWindow().setSoftInputMode(34);
        getDialog().setCanceledOnTouchOutside(false);
        getDialog().getWindow().setBackgroundDrawable(new ColorDrawable(0));
        getDialog().getWindow().clearFlags(2);
    }

    @Override // android.app.Fragment
    public void onResume() {
        super.onResume();
        a();
        com.naver.glink.android.sdk.a.a.a().register(this);
        if (this.m || !com.naver.glink.android.sdk.ui.a.b.b()) {
            return;
        }
        b(this.m);
    }

    @Override // android.app.Fragment
    public void onPause() {
        super.onPause();
        com.naver.glink.android.sdk.a.a.a().unregister(this);
        if (this.i) {
            c();
        }
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.b = layoutInflater.inflate(R.layout.view_glink, viewGroup, false);
        com.naver.glink.android.sdk.c.h().a(getActivity(), this.b, this.g);
        this.d = (FrameLayout) this.b.findViewById(R.id.fullscreen_custom_content);
        this.i = false;
        return this.b;
    }

    @Override // android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        if (this.c != null) {
            com.naver.glink.android.sdk.ui.a.b.a(getActivity(), this.c, getChildFragmentManager());
        }
    }

    public void a() {
        if (this.k == 0) {
            this.k = ContextCompat.getColor(getActivity(), R.color.black2_opacity_50);
        }
        if (this.l == -1) {
            this.l = this.k;
        }
        a(this.l == this.k);
    }

    public void a(boolean z) {
        if (this.k == 0) {
            this.k = ContextCompat.getColor(getActivity(), R.color.black2_opacity_50);
        }
        View view = this.b;
        if (view != null) {
            int i = z ? this.k : 0;
            this.l = i;
            view.setBackgroundColor(i);
        }
    }

    public void a(View view, WebChromeClient.CustomViewCallback customViewCallback) {
        if (this.e != null) {
            customViewCallback.onCustomViewHidden();
            return;
        }
        SurfaceView surfaceViewA = a((ViewGroup) view);
        if (surfaceViewA != null) {
            surfaceViewA.setZOrderOnTop(true);
        }
        view.setBackgroundResource(android.R.color.black);
        this.d.addView(view);
        this.e = view;
        this.f = customViewCallback;
        this.d.setVisibility(0);
        getDialog().getWindow().setDimAmount(0.0f);
    }

    public void b() {
        View view = this.e;
        if (view == null) {
            return;
        }
        view.setVisibility(8);
        this.d.removeView(this.e);
        this.e = null;
        this.d.setVisibility(8);
        this.f.onCustomViewHidden();
        getDialog().getWindow().setDimAmount(0.6f);
    }

    private SurfaceView a(ViewGroup viewGroup) {
        SurfaceView surfaceViewA;
        int childCount = viewGroup.getChildCount();
        for (int i = 0; i < childCount; i++) {
            View childAt = viewGroup.getChildAt(i);
            if ((childAt instanceof ViewGroup) && (surfaceViewA = a((ViewGroup) childAt)) != null) {
                return surfaceViewA;
            }
            if (childAt instanceof SurfaceView) {
                return (SurfaceView) childAt;
            }
        }
        return null;
    }

    public void a(boolean z, View view) {
        this.i = z;
        if (!z) {
            this.j = null;
        } else {
            this.j = view;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void c() {
        View view = this.j;
        if (view != null && (view instanceof FullscreenVideoLayout)) {
            ((FullscreenVideoLayout) view).setFullscreen(false);
        }
        this.i = false;
        this.j = null;
    }

    public void b(boolean z) {
        if (z) {
            getDialog().show();
        } else {
            getDialog().hide();
        }
        this.m = z;
    }

    /* JADX INFO: compiled from: GlinkMainDialogFragment.java */
    private class a extends Dialog {
        public a(Context context) {
            super(context);
            a();
        }

        public a(Context context, int i) {
            super(context, i);
            a();
        }

        protected a(Context context, boolean z, DialogInterface.OnCancelListener onCancelListener) {
            super(context, z, onCancelListener);
            a();
        }

        private void a() {
            setOnKeyListener(new DialogInterface.OnKeyListener() { // from class: com.naver.glink.android.sdk.ui.b.a.1
                @Override // android.content.DialogInterface.OnKeyListener
                public boolean onKey(DialogInterface dialogInterface, int i, KeyEvent keyEvent) {
                    FragmentManager childFragmentManager = b.this.getChildFragmentManager();
                    if (b.this.c != null && childFragmentManager != null && i == 4 && keyEvent.getAction() == 1) {
                        if (b.this.e == null) {
                            if (b.this.i) {
                                b.this.c();
                                return true;
                            }
                            if (childFragmentManager.getBackStackEntryCount() > 0) {
                                a.this.a(true);
                                return true;
                            }
                        } else {
                            b.this.b();
                            return true;
                        }
                    }
                    return false;
                }
            });
        }

        void a(boolean z) {
            FragmentManager childFragmentManager = b.this.getChildFragmentManager();
            if (childFragmentManager.getBackStackEntryCount() > 0) {
                if (z && com.naver.glink.android.sdk.c.d(b.this.getActivity())) {
                    d dVarC = com.naver.glink.android.sdk.c.c(b.this.getActivity());
                    if (dVarC == null) {
                        return;
                    }
                    dVarC.b(new Runnable() { // from class: com.naver.glink.android.sdk.ui.b.a.2
                        @Override // java.lang.Runnable
                        public void run() {
                            a.this.a(false);
                        }
                    });
                    return;
                }
                childFragmentManager.popBackStack(childFragmentManager.getBackStackEntryAt(childFragmentManager.getBackStackEntryCount() - 1).getName(), 1);
            }
        }
    }
}
