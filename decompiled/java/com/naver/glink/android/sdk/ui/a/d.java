package com.naver.glink.android.sdk.ui.a;

import android.app.Activity;
import android.graphics.drawable.ColorDrawable;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import com.elex.timeline.utils.SystemBarUtil;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.p;
import com.naver.glink.android.sdk.ui.widget.TouchInterceptLayout;

/* JADX INFO: compiled from: GlinkTransparentHelper.java */
/* JADX INFO: loaded from: classes5.dex */
public class d {
    public static void a(ViewGroup viewGroup, ViewGroup viewGroup2) {
        viewGroup.setEnabled(false);
        viewGroup.setClickable(false);
        viewGroup.setLongClickable(false);
        viewGroup2.setEnabled(false);
    }

    public static void b(ViewGroup viewGroup, ViewGroup viewGroup2) {
        View viewFindViewById = viewGroup2.findViewById(R.id.transparent_seekbar);
        View viewFindViewById2 = viewGroup2.findViewById(R.id.close);
        if (viewGroup instanceof TouchInterceptLayout) {
            TouchInterceptLayout touchInterceptLayout = (TouchInterceptLayout) viewGroup;
            touchInterceptLayout.a(viewFindViewById);
            touchInterceptLayout.a(viewFindViewById2);
        }
    }

    public static void a(Activity activity, View view, boolean z) {
        if (com.naver.glink.android.sdk.c.i()) {
            ViewGroup viewGroup = (ViewGroup) activity.getWindow().getDecorView().findViewById(android.R.id.content);
            if (viewGroup == null) {
                return;
            }
            View viewFindViewById = viewGroup.findViewById(R.id.glink_root);
            if (viewFindViewById instanceof TouchInterceptLayout) {
                ((TouchInterceptLayout) viewFindViewById).setInterceptable(z);
                return;
            }
            return;
        }
        view.setEnabled(z);
        view.setClickable(z);
    }

    public static void a(Activity activity, boolean z) {
        if (com.naver.glink.android.sdk.c.i()) {
            ViewGroup viewGroup = (ViewGroup) activity.getWindow().getDecorView().findViewById(android.R.id.content);
            if (viewGroup == null) {
                return;
            }
            View viewFindViewById = viewGroup.findViewById(R.id.glink_root);
            if (z) {
                viewFindViewById.setBackgroundResource(android.R.color.transparent);
                return;
            } else {
                p.a(viewFindViewById, new ColorDrawable(SystemBarUtil.DEFAULT_TINT_COLOR));
                return;
            }
        }
        com.naver.glink.android.sdk.ui.b bVar = (com.naver.glink.android.sdk.ui.b) activity.getFragmentManager().findFragmentByTag(b.f171a);
        if (bVar != null) {
            bVar.a(!z);
        }
    }

    public static void a(Activity activity, MotionEvent motionEvent) {
        activity.onWindowFocusChanged(true);
        activity.dispatchGenericMotionEvent(motionEvent);
    }

    public static void b(Activity activity, MotionEvent motionEvent) {
        activity.onWindowFocusChanged(true);
        activity.getWindow().injectInputEvent(MotionEvent.obtain(motionEvent));
    }
}
