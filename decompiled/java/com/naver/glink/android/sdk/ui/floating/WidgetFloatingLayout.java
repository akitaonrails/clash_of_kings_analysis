package com.naver.glink.android.sdk.ui.floating;

import android.app.Activity;
import android.content.Context;
import android.graphics.Point;
import android.os.Handler;
import android.os.Message;
import android.util.AttributeSet;
import android.util.Log;
import android.view.Display;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.view.animation.Animation;
import android.view.animation.AnimationUtils;
import android.widget.FrameLayout;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.g;
import com.naver.glink.android.sdk.d;
import java.util.Timer;
import java.util.TimerTask;

/* JADX INFO: loaded from: classes5.dex */
public class WidgetFloatingLayout extends FrameLayout {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final int f326a = 40;
    private static final int b = 400;
    private static final int c = 1;
    private static final int d = 2;
    private static final int e = 6;
    private static WidgetFloatingLayout f;
    private final int g;
    private Animation h;
    private Animation i;
    private Animation j;
    private float k;
    private float l;
    private int m;
    private int n;
    private int o;
    private Point p;
    private boolean q;
    private boolean r;
    private Handler s;
    private WindowManager.LayoutParams t;
    private WindowManager u;
    private View v;
    private a w;

    public interface a {
        void a();

        void a(MotionEvent motionEvent);

        void a(MotionEvent motionEvent, int i, int i2);

        void b(MotionEvent motionEvent);
    }

    private boolean a(int i) {
        return true;
    }

    public WidgetFloatingLayout(Context context) {
        super(context);
        a(context);
        this.g = getMoveSpeed();
    }

    public WidgetFloatingLayout(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        a(context);
        this.g = getMoveSpeed();
    }

    public WidgetFloatingLayout(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        a(context);
        this.g = getMoveSpeed();
    }

    public WidgetFloatingLayout(Context context, AttributeSet attributeSet, int i, int i2) {
        super(context, attributeSet, i, i2);
        a(context);
        this.g = getMoveSpeed();
    }

    public static boolean a(Activity activity) {
        LayoutInflater layoutInflater = activity.getLayoutInflater();
        if (!d()) {
            WidgetFloatingLayout widgetFloatingLayout = (WidgetFloatingLayout) layoutInflater.inflate(R.layout.widget_floating_layout, (ViewGroup) null);
            f = widgetFloatingLayout;
            return widgetFloatingLayout.b(activity);
        }
        if (e()) {
            return false;
        }
        c();
        return false;
    }

    public static void setListener(a aVar) {
        WidgetFloatingLayout widgetFloatingLayout = f;
        if (widgetFloatingLayout != null) {
            widgetFloatingLayout.w = aVar;
        }
    }

    public static void a() {
        WidgetFloatingLayout widgetFloatingLayout = f;
        if (widgetFloatingLayout != null) {
            try {
                widgetFloatingLayout.u.removeViewImmediate(widgetFloatingLayout);
                f = null;
            } catch (Exception e2) {
                Log.e("glink", "[error] closeFlotingView. " + e2.getMessage());
                f = null;
            }
        }
    }

    public static void b() {
        WidgetFloatingLayout widgetFloatingLayout = f;
        if (widgetFloatingLayout != null) {
            widgetFloatingLayout.setVisibility(8);
        }
    }

    public static void c() {
        WidgetFloatingLayout widgetFloatingLayout = f;
        if (widgetFloatingLayout != null) {
            widgetFloatingLayout.setVisibility(0);
            WidgetFloatingLayout widgetFloatingLayout2 = f;
            widgetFloatingLayout2.v.startAnimation(widgetFloatingLayout2.j);
        }
    }

    public static boolean d() {
        return f != null;
    }

    public static boolean e() {
        WidgetFloatingLayout widgetFloatingLayout = f;
        return widgetFloatingLayout != null && widgetFloatingLayout.getVisibility() == 0;
    }

    private int getMoveSpeed() {
        int dimensionPixelSize = getResources().getDimensionPixelSize(R.dimen.widget_speed);
        if (dimensionPixelSize > 6) {
            return 6;
        }
        return dimensionPixelSize;
    }

    private void a(Context context) {
        this.s = new c();
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        f = null;
        super.onDetachedFromWindow();
    }

    private boolean b(Activity activity) {
        Point pointA = d.a();
        this.p = pointA;
        if (pointA == null) {
            Display defaultDisplay = activity.getWindowManager().getDefaultDisplay();
            Point point = new Point();
            this.p = point;
            defaultDisplay.getSize(point);
        }
        WindowManager.LayoutParams layoutParams = new WindowManager.LayoutParams();
        this.t = layoutParams;
        layoutParams.width = -2;
        this.t.height = -2;
        this.t.gravity = 51;
        boolean zA = com.naver.glink.android.sdk.c.a((Context) activity);
        boolean zB = com.naver.glink.android.sdk.c.b();
        this.h = AnimationUtils.loadAnimation(getContext(), R.anim.widget_half_left);
        this.i = AnimationUtils.loadAnimation(getContext(), (zA && zB) ? R.anim.widget_alpha_right : R.anim.widget_half_right);
        Animation.AnimationListener animationListener = new Animation.AnimationListener() { // from class: com.naver.glink.android.sdk.ui.floating.WidgetFloatingLayout.1
            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationRepeat(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationStart(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationEnd(Animation animation) {
                if (WidgetFloatingLayout.f != null) {
                    g.a(WidgetFloatingLayout.f.getContext(), WidgetFloatingLayout.f.t.x < WidgetFloatingLayout.this.p.x / 2 ? 1 : 2, WidgetFloatingLayout.f.t.y);
                }
            }
        };
        this.h.setAnimationListener(animationListener);
        this.i.setAnimationListener(animationListener);
        try {
            Point pointI = g.i(activity);
            this.j = pointI.x == 1 ? this.h : this.i;
            if (pointI.x == -1) {
                this.t.x = 0;
                this.t.y = this.p.y / 2;
                this.j = this.h;
            } else {
                this.t.x = pointI.x == 1 ? 0 : this.p.x - getResources().getDimensionPixelSize(R.dimen.glink_widget_size_normal);
                if (pointI.y < 0 || pointI.y > this.p.y) {
                    this.t.y = this.p.y / 2;
                } else {
                    this.t.y = pointI.y;
                }
            }
            this.t.format = -3;
            this.t.flags = 263176;
            this.t.windowAnimations = R.style.widget_dialog_anim;
            WindowManager windowManager = (WindowManager) activity.getSystemService("window");
            this.u = windowManager;
            windowManager.addView(this, this.t);
            View viewFindViewById = findViewById(R.id.btremove);
            this.v = viewFindViewById;
            viewFindViewById.startAnimation(this.j);
            return true;
        } catch (Exception e2) {
            Log.e("glink", "[error] addToWindow. " + e2.getMessage());
            f = null;
            return false;
        }
    }

    @Override // android.view.View
    public boolean onTouchEvent(MotionEvent motionEvent) {
        a aVar;
        if (!this.q && getVisibility() != 8 && this.v != null) {
            int rawX = (int) (motionEvent.getRawX() - this.k);
            int rawY = (int) (motionEvent.getRawY() - this.l);
            if (motionEvent.getEventTime() - motionEvent.getDownTime() > 400 && !this.r && (aVar = this.w) != null) {
                aVar.a();
                this.r = true;
            }
            int action = motionEvent.getAction();
            if (action == 0) {
                this.v.clearAnimation();
                this.v.invalidate();
                this.k = motionEvent.getRawX();
                this.l = motionEvent.getRawY();
                this.m = this.t.x;
                this.n = this.t.y;
            } else if (action == 1) {
                if (motionEvent.getRawX() > this.p.x / 2) {
                    new b(this.s, 2).a();
                } else {
                    new b(this.s, 1).a();
                }
                a aVar2 = this.w;
                if (aVar2 != null) {
                    aVar2.a(motionEvent);
                    this.r = false;
                }
                if (Math.abs(this.l - motionEvent.getRawY()) < 40.0f && Math.abs(this.k - motionEvent.getRawX()) < 40.0f && this.w != null && a((int) motionEvent.getRawX())) {
                    this.w.a(motionEvent, this.m + rawX, this.n + rawY);
                }
            } else if (action == 2) {
                if (this.m + rawX > this.p.x - getResources().getDimensionPixelSize(R.dimen.glink_widget_size_normal)) {
                    this.t.x = this.p.x - getResources().getDimensionPixelSize(R.dimen.glink_widget_size_normal);
                } else {
                    this.t.x = this.m + rawX;
                }
                if (this.n + rawY > this.p.y - getResources().getDimensionPixelSize(R.dimen.glink_widget_size_normal)) {
                    this.t.y = this.p.y - getResources().getDimensionPixelSize(R.dimen.glink_widget_size_normal);
                } else {
                    this.t.y = this.n + rawY;
                }
                this.u.updateViewLayout(this, this.t);
                a aVar3 = this.w;
                if (aVar3 != null) {
                    aVar3.b(motionEvent);
                }
            }
        }
        return true;
    }

    @Override // android.view.ViewGroup
    protected void removeDetachedView(View view, boolean z) {
        super.removeDetachedView(view, z);
    }

    @Override // android.view.ViewGroup
    protected void detachAllViewsFromParent() {
        super.detachAllViewsFromParent();
    }

    class c extends Handler {
        c() {
        }

        @Override // android.os.Handler
        public void handleMessage(Message message) {
            int i = message.arg1;
            if (WidgetFloatingLayout.this.o > i) {
                if (message.what == 1) {
                    View view = WidgetFloatingLayout.this.v;
                    WidgetFloatingLayout widgetFloatingLayout = WidgetFloatingLayout.this;
                    view.startAnimation(widgetFloatingLayout.j = widgetFloatingLayout.h);
                    return;
                } else {
                    if (message.what == 2) {
                        View view2 = WidgetFloatingLayout.this.v;
                        WidgetFloatingLayout widgetFloatingLayout2 = WidgetFloatingLayout.this;
                        view2.startAnimation(widgetFloatingLayout2.j = widgetFloatingLayout2.i);
                        return;
                    }
                    return;
                }
            }
            int i2 = message.what;
            if (i2 == 1) {
                int i3 = i - WidgetFloatingLayout.this.o;
                WidgetFloatingLayout.this.t.x -= i3 > 0 ? WidgetFloatingLayout.this.g : WidgetFloatingLayout.this.g - i3;
                if (WidgetFloatingLayout.this.t.x < 0) {
                    WidgetFloatingLayout.this.t.x = 0;
                }
                WidgetFloatingLayout.this.o += WidgetFloatingLayout.this.g;
            } else if (i2 == 2) {
                int i4 = i - WidgetFloatingLayout.this.o;
                WidgetFloatingLayout.this.t.x += i4 > 0 ? WidgetFloatingLayout.this.g : WidgetFloatingLayout.this.g - i4;
                if (WidgetFloatingLayout.this.t.x < 0) {
                    WidgetFloatingLayout.this.t.x = 0;
                } else if (WidgetFloatingLayout.this.t.x + WidgetFloatingLayout.this.v.getWidth() > WidgetFloatingLayout.this.p.x) {
                    WidgetFloatingLayout.this.t.x = WidgetFloatingLayout.this.p.x - WidgetFloatingLayout.this.v.getWidth();
                }
                WidgetFloatingLayout.this.o += WidgetFloatingLayout.this.g;
            }
            if (WidgetFloatingLayout.f != null) {
                WindowManager windowManager = WidgetFloatingLayout.this.u;
                WidgetFloatingLayout widgetFloatingLayout3 = WidgetFloatingLayout.this;
                windowManager.updateViewLayout(widgetFloatingLayout3, widgetFloatingLayout3.t);
            }
            if (WidgetFloatingLayout.this.o >= i || WidgetFloatingLayout.f == null) {
                if (message.what == 1) {
                    View view3 = WidgetFloatingLayout.this.v;
                    WidgetFloatingLayout widgetFloatingLayout4 = WidgetFloatingLayout.this;
                    view3.startAnimation(widgetFloatingLayout4.j = widgetFloatingLayout4.h);
                } else if (message.what == 2) {
                    View view4 = WidgetFloatingLayout.this.v;
                    WidgetFloatingLayout widgetFloatingLayout5 = WidgetFloatingLayout.this;
                    view4.startAnimation(widgetFloatingLayout5.j = widgetFloatingLayout5.i);
                }
            }
        }
    }

    class b extends Timer {
        private TimerTask b;
        private int c;

        b(final Handler handler, final int i) {
            WidgetFloatingLayout.this.o = 0;
            if (i == 2) {
                this.c = (WidgetFloatingLayout.this.p.x - WidgetFloatingLayout.this.t.x) + WidgetFloatingLayout.this.t.width;
            } else if (i != 1) {
                return;
            } else {
                this.c = WidgetFloatingLayout.this.t.x;
            }
            this.b = new TimerTask() { // from class: com.naver.glink.android.sdk.ui.floating.WidgetFloatingLayout.b.1
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    WidgetFloatingLayout.this.q = true;
                    Message message = new Message();
                    message.what = i;
                    message.arg1 = b.this.c;
                    handler.sendMessage(message);
                    if (WidgetFloatingLayout.this.o >= b.this.c || WidgetFloatingLayout.f == null) {
                        b.this.cancel();
                        WidgetFloatingLayout.this.q = false;
                    }
                }
            };
        }

        public void a() {
            schedule(this.b, 0L, 1L);
        }
    }
}
