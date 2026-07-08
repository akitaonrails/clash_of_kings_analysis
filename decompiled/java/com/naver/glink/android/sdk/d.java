package com.naver.glink.android.sdk;

import android.app.Activity;
import android.graphics.Bitmap;
import android.graphics.Point;
import android.graphics.drawable.BitmapDrawable;
import android.util.Log;
import android.view.Display;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.RelativeLayout;
import android.widget.SeekBar;
import android.widget.TextView;
import androidx.core.content.ContextCompat;
import androidx.core.util.Pair;
import com.naver.glink.android.sdk.a.g;
import com.naver.glink.android.sdk.a.j;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.configure.SdkBuildPhase;
import com.naver.glink.android.sdk.model.BaseModel;
import com.naver.glink.android.sdk.ui.tabs.Tab;
import com.naver.glink.android.sdk.ui.widget.TransparentGlinkLayout;

/* JADX INFO: compiled from: ViewSize.java */
/* JADX INFO: loaded from: classes5.dex */
public class d extends BaseModel {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    static final String f136a = "GlinkViewSize";
    private static Point l;
    public final boolean b;
    public final int c;
    public final int d;
    public final float e;
    public final int f;
    public final int g;
    public final int h;
    public final int i;
    public final int j;
    public final int k;

    private d() {
        this.b = false;
        this.c = 0;
        this.d = 0;
        this.e = 0.0f;
        this.f = 0;
        this.g = 0;
        this.h = 0;
        this.i = 0;
        this.j = 0;
        this.k = 0;
    }

    d(Activity activity) {
        boolean z = activity.getResources().getConfiguration().orientation == 2;
        this.b = z;
        Display defaultDisplay = activity.getWindowManager().getDefaultDisplay();
        Point point = new Point();
        defaultDisplay.getSize(point);
        l = point;
        int iA = n.a(44.0f);
        int iA2 = n.a(34.0f);
        float fA = n.a(44.0f);
        if (z) {
            int iMax = Math.max(point.x, point.y) / 14;
            this.f = iMax;
            this.e = iMax / fA;
            this.g = iMax;
            this.c = (iMax * 13) + iA;
            this.d = (iMax * 6) + iA2;
            int i = iMax * 12;
            this.h = i;
            this.i = i / 2;
            this.j = iMax * 9;
            this.k = (iMax * 5) + n.a(10.0f);
        } else {
            int iMax2 = Math.max(point.x, point.y) / 14;
            this.g = iMax2;
            this.e = iMax2 / fA;
            int i2 = (iMax2 * 7) / 5;
            this.f = i2;
            int i3 = (iMax2 * 7) + iA > point.x ? point.x : (iMax2 * 7) + iA;
            this.c = i3;
            this.d = (iMax2 * 12) + iA2;
            this.h = i3;
            this.i = i3 - iA;
            this.j = (i2 * 4) + n.a(24.0f);
            this.k = i2 * 3;
        }
        Log.d(f136a, "device size x: " + point.x + ", y: " + point.y);
        Log.d(f136a, "buttonWidth: " + this.f + ", buttonHeight: " + this.g);
        Log.d(f136a, "width: " + this.c + ", height: " + this.d);
        StringBuilder sb = new StringBuilder("contentWidth: ");
        sb.append(this.h);
        Log.d(f136a, sb.toString());
        Log.d(f136a, "bannerWidth: " + this.i);
        Log.d(f136a, "ratio: " + this.e);
        Log.d(f136a, "shadowWidth: " + iA + " shadowHeight: " + iA2);
    }

    public static Point a() {
        return l;
    }

    public static void a(Point point) {
        l = new Point(point);
    }

    static d b() {
        return new d();
    }

    public void a(Activity activity, View view, boolean z) {
        b(activity, view, z);
        a(activity, view);
    }

    public void a(Activity activity, View view, boolean z, ViewGroup viewGroup) {
        a(activity, view, z);
        com.naver.glink.android.sdk.ui.a.d.b(viewGroup, (ViewGroup) view);
    }

    private void b(final Activity activity, View view, boolean z) {
        View viewFindViewById = view.findViewById(R.id.top_layout);
        View viewFindViewById2 = view.findViewById(R.id.close);
        viewFindViewById2.setVisibility(0);
        viewFindViewById2.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.d.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                if (g.h(activity)) {
                    if (c.d(activity)) {
                        com.naver.glink.android.sdk.ui.write.d dVarC = c.c(activity);
                        if (dVarC == null) {
                            return;
                        }
                        dVarC.b(new Runnable() { // from class: com.naver.glink.android.sdk.d.1.1
                            @Override // java.lang.Runnable
                            public void run() {
                                c.g(activity);
                            }
                        });
                        return;
                    }
                    c.g(activity);
                    return;
                }
                if (!com.naver.glink.android.sdk.ui.tabs.b.b() && (com.naver.glink.android.sdk.ui.tabs.b.h() == Tab.Type.HOME || com.naver.glink.android.sdk.ui.a.b.a())) {
                    c.g(activity);
                } else {
                    c.m(activity);
                }
            }
        });
        TextView textView = (TextView) view.findViewById(R.id.version);
        String string = activity.getString(R.string.version, new Object[]{c.d().f129a});
        if (c.d().b != SdkBuildPhase.REAL) {
            string = string + " - " + c.d().b.name();
        }
        textView.setText(string);
        TextView textView2 = (TextView) view.findViewById(R.id.channel_text);
        TextView textView3 = (TextView) view.findViewById(R.id.channel_name);
        if (c.d().e()) {
            textView2.setVisibility(0);
            textView3.setVisibility(0);
            textView3.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.d.2
                @Override // com.naver.glink.android.sdk.a.j
                public void a(View view2) {
                    c.l(activity);
                }
            });
        } else {
            textView2.setVisibility(4);
            textView3.setVisibility(4);
        }
        View viewFindViewById3 = view.findViewById(R.id.glink);
        ViewGroup.LayoutParams layoutParams = viewFindViewById3.getLayoutParams();
        layoutParams.width = this.c;
        layoutParams.height = this.d;
        viewFindViewById3.setLayoutParams(layoutParams);
        viewFindViewById3.setVisibility(0);
        ((RelativeLayout.LayoutParams) viewFindViewById.getLayoutParams()).setMargins(n.a(22.0f), 0, this.b ? (int) (n.a(22.0f) * this.e) : n.a(22.0f), 0);
        a(viewFindViewById2, 23, 23);
    }

    private void a(final Activity activity, View view) {
        activity.getWindowManager().getDefaultDisplay().getSize(new Point());
        final ViewGroup viewGroup = (ViewGroup) view;
        ViewGroup viewGroup2 = (ViewGroup) view.findViewById(R.id.glink_touchi_layout);
        final TransparentGlinkLayout transparentGlinkLayout = (TransparentGlinkLayout) view.findViewById(R.id.transparent_glink);
        SeekBar seekBar = (SeekBar) view.findViewById(R.id.transparent_seekbar);
        c.e().a(seekBar);
        if (!g.e(activity)) {
            seekBar.setVisibility(4);
        }
        com.naver.glink.android.sdk.ui.a.d.a(viewGroup2, viewGroup);
        seekBar.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() { // from class: com.naver.glink.android.sdk.d.3
            @Override // android.widget.SeekBar.OnSeekBarChangeListener
            public void onStartTrackingTouch(SeekBar seekBar2) {
            }

            @Override // android.widget.SeekBar.OnSeekBarChangeListener
            public void onStopTrackingTouch(SeekBar seekBar2) {
            }

            @Override // android.widget.SeekBar.OnSeekBarChangeListener
            public void onProgressChanged(SeekBar seekBar2, int i, boolean z) {
                if (i < 10) {
                    seekBar2.setProgress(10);
                    return;
                }
                transparentGlinkLayout.setWindowAlpha((TransparentGlinkLayout.f464a * i) / 100);
                if (i != 100) {
                    com.naver.glink.android.sdk.ui.a.d.a(activity, viewGroup, true);
                    com.naver.glink.android.sdk.ui.a.d.a(activity, true);
                } else {
                    com.naver.glink.android.sdk.ui.a.d.a(activity, viewGroup, false);
                    com.naver.glink.android.sdk.ui.a.d.a(activity, false);
                }
            }
        });
        viewGroup.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.d.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
            }
        });
        viewGroup.setOnGenericMotionListener(new View.OnGenericMotionListener() { // from class: com.naver.glink.android.sdk.d.5
            @Override // android.view.View.OnGenericMotionListener
            public boolean onGenericMotion(View view2, MotionEvent motionEvent) {
                com.naver.glink.android.sdk.ui.a.d.a(activity, motionEvent);
                return true;
            }
        });
        viewGroup.setOnTouchListener(new View.OnTouchListener() { // from class: com.naver.glink.android.sdk.d.6
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                com.naver.glink.android.sdk.ui.a.d.b(activity, motionEvent);
                return true;
            }
        });
        try {
            seekBar.setThumb(new BitmapDrawable(activity.getResources(), Bitmap.createScaledBitmap(((BitmapDrawable) ContextCompat.getDrawable(activity, R.drawable.gl_btn_alphacontrol_normal)).getBitmap(), (int) (n.a(31.0f) * this.e), (int) (n.a(37.0f) * this.e), true)));
            seekBar.setThumbOffset((int) (n.a(8.0f) * this.e));
        } catch (Exception e) {
            e.printStackTrace();
        }
        a(seekBar, -1, 37);
    }

    public void a(View view, int i, int i2) {
        ViewGroup.LayoutParams layoutParams = view.getLayoutParams();
        if (i != -2 && i != -1 && i != -1) {
            layoutParams.width = (int) (n.a(i) * this.e);
        }
        if (i2 != -2 && i2 != -1 && i2 != -1) {
            layoutParams.height = (int) (n.a(i2) * this.e);
        }
        view.setLayoutParams(layoutParams);
    }

    public static Pair<Integer, Integer> a(int i, int i2) {
        if (i <= 4096 && i2 <= 4096) {
            return Pair.create(Integer.valueOf(i), Integer.valueOf(i2));
        }
        float fMax = (Math.max(i, i2) - 4096) / Math.max(i, i2);
        return Pair.create(Integer.valueOf(i - ((int) (i * fMax))), Integer.valueOf(i2 - ((int) (i2 * fMax))));
    }
}
