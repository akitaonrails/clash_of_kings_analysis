package com.github.clans.fab;

import android.content.Context;
import android.content.res.ColorStateList;
import android.content.res.TypedArray;
import android.graphics.Canvas;
import android.graphics.ColorFilter;
import android.graphics.Outline;
import android.graphics.Paint;
import android.graphics.PorterDuff;
import android.graphics.PorterDuffXfermode;
import android.graphics.RectF;
import android.graphics.Xfermode;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.RippleDrawable;
import android.graphics.drawable.ShapeDrawable;
import android.graphics.drawable.StateListDrawable;
import android.graphics.drawable.shapes.OvalShape;
import android.graphics.drawable.shapes.Shape;
import android.os.Parcel;
import android.os.Parcelable;
import android.os.SystemClock;
import android.util.AttributeSet;
import android.view.GestureDetector;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewOutlineProvider;
import android.view.animation.Animation;
import android.view.animation.AnimationUtils;
import android.widget.ImageButton;
import androidx.core.content.ContextCompat;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.c;

/* JADX INFO: loaded from: classes3.dex */
public class FloatingActionButton extends ImageButton {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final int f17a = 0;
    public static final int b = 1;
    private static final Xfermode j = new PorterDuffXfermode(PorterDuff.Mode.CLEAR);
    private static final long k = 200;
    private static final double l = 500.0d;
    private static final int m = 270;
    private boolean A;
    private int B;
    private int C;
    private int D;
    private boolean E;
    private float F;
    private float G;
    private boolean H;
    private RectF I;
    private Paint J;
    private Paint K;
    private boolean L;
    private long M;
    private float N;
    private long O;
    private double P;
    private boolean Q;
    private int R;
    private float S;
    private float T;
    private float U;
    private int V;
    private boolean W;
    private boolean aa;
    private boolean ab;
    private int ac;
    private boolean ad;
    int c;
    boolean d;
    int e;
    int f;
    int g;
    int h;
    GestureDetector i;
    private int n;
    private int o;
    private int p;
    private int q;
    private Drawable r;
    private int s;
    private Animation t;
    private Animation u;
    private String v;
    private View.OnClickListener w;
    private Drawable x;
    private boolean y;
    private boolean z;

    void f() {
    }

    void g() {
    }

    public FloatingActionButton(Context context) {
        this(context, null);
    }

    public FloatingActionButton(Context context, AttributeSet attributeSet) {
        this(context, attributeSet, 0);
    }

    public FloatingActionButton(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.f = com.github.clans.fab.a.a(getContext(), 4.0f);
        this.g = com.github.clans.fab.a.a(getContext(), 1.0f);
        this.h = com.github.clans.fab.a.a(getContext(), 3.0f);
        this.i = new GestureDetector(getContext(), new GestureDetector.SimpleOnGestureListener() { // from class: com.github.clans.fab.FloatingActionButton.1
            @Override // android.view.GestureDetector.SimpleOnGestureListener, android.view.GestureDetector.OnGestureListener
            public boolean onDown(MotionEvent motionEvent) {
                Label label = (Label) FloatingActionButton.this.getTag(R.id.fab_label);
                if (label != null) {
                    label.d();
                }
                FloatingActionButton.this.f();
                return super.onDown(motionEvent);
            }

            @Override // android.view.GestureDetector.SimpleOnGestureListener, android.view.GestureDetector.OnGestureListener
            public boolean onSingleTapUp(MotionEvent motionEvent) {
                Label label = (Label) FloatingActionButton.this.getTag(R.id.fab_label);
                if (label != null) {
                    label.e();
                }
                FloatingActionButton.this.g();
                return super.onSingleTapUp(motionEvent);
            }
        });
        this.s = com.github.clans.fab.a.a(getContext(), 24.0f);
        this.B = com.github.clans.fab.a.a(getContext(), 6.0f);
        this.F = -1.0f;
        this.G = -1.0f;
        this.I = new RectF();
        this.J = new Paint(1);
        this.K = new Paint(1);
        this.N = 195.0f;
        this.O = 0L;
        this.Q = true;
        this.R = 16;
        this.ac = 100;
        a(context, attributeSet, i);
    }

    public FloatingActionButton(Context context, AttributeSet attributeSet, int i, int i2) {
        super(context, attributeSet, i, i2);
        this.f = com.github.clans.fab.a.a(getContext(), 4.0f);
        this.g = com.github.clans.fab.a.a(getContext(), 1.0f);
        this.h = com.github.clans.fab.a.a(getContext(), 3.0f);
        this.i = new GestureDetector(getContext(), new GestureDetector.SimpleOnGestureListener() { // from class: com.github.clans.fab.FloatingActionButton.1
            @Override // android.view.GestureDetector.SimpleOnGestureListener, android.view.GestureDetector.OnGestureListener
            public boolean onDown(MotionEvent motionEvent) {
                Label label = (Label) FloatingActionButton.this.getTag(R.id.fab_label);
                if (label != null) {
                    label.d();
                }
                FloatingActionButton.this.f();
                return super.onDown(motionEvent);
            }

            @Override // android.view.GestureDetector.SimpleOnGestureListener, android.view.GestureDetector.OnGestureListener
            public boolean onSingleTapUp(MotionEvent motionEvent) {
                Label label = (Label) FloatingActionButton.this.getTag(R.id.fab_label);
                if (label != null) {
                    label.e();
                }
                FloatingActionButton.this.g();
                return super.onSingleTapUp(motionEvent);
            }
        });
        this.s = com.github.clans.fab.a.a(getContext(), 24.0f);
        this.B = com.github.clans.fab.a.a(getContext(), 6.0f);
        this.F = -1.0f;
        this.G = -1.0f;
        this.I = new RectF();
        this.J = new Paint(1);
        this.K = new Paint(1);
        this.N = 195.0f;
        this.O = 0L;
        this.Q = true;
        this.R = 16;
        this.ac = 100;
        a(context, attributeSet, i);
    }

    private void a(Context context, AttributeSet attributeSet, int i) {
        TypedArray typedArrayObtainStyledAttributes = context.obtainStyledAttributes(attributeSet, R.styleable.FloatingActionButton, i, 0);
        this.n = typedArrayObtainStyledAttributes.getColor(R.styleable.FloatingActionButton_fab_colorNormal, -2473162);
        this.o = typedArrayObtainStyledAttributes.getColor(R.styleable.FloatingActionButton_fab_colorPressed, -1617853);
        this.p = typedArrayObtainStyledAttributes.getColor(R.styleable.FloatingActionButton_fab_colorDisabled, -5592406);
        this.q = typedArrayObtainStyledAttributes.getColor(R.styleable.FloatingActionButton_fab_colorRipple, -1711276033);
        this.d = typedArrayObtainStyledAttributes.getBoolean(R.styleable.FloatingActionButton_fab_showShadow, true);
        this.e = typedArrayObtainStyledAttributes.getColor(R.styleable.FloatingActionButton_fab_shadowColor, 1711276032);
        this.f = typedArrayObtainStyledAttributes.getDimensionPixelSize(R.styleable.FloatingActionButton_fab_shadowRadius, this.f);
        this.g = typedArrayObtainStyledAttributes.getDimensionPixelSize(R.styleable.FloatingActionButton_fab_shadowXOffset, this.g);
        this.h = typedArrayObtainStyledAttributes.getDimensionPixelSize(R.styleable.FloatingActionButton_fab_shadowYOffset, this.h);
        this.c = typedArrayObtainStyledAttributes.getInt(R.styleable.FloatingActionButton_fab_size, 0);
        this.v = typedArrayObtainStyledAttributes.getString(R.styleable.FloatingActionButton_fab_label);
        this.aa = typedArrayObtainStyledAttributes.getBoolean(R.styleable.FloatingActionButton_fab_progress_indeterminate, false);
        this.C = typedArrayObtainStyledAttributes.getColor(R.styleable.FloatingActionButton_fab_progress_color, -16738680);
        this.D = typedArrayObtainStyledAttributes.getColor(R.styleable.FloatingActionButton_fab_progress_backgroundColor, 1291845632);
        this.ac = typedArrayObtainStyledAttributes.getInt(R.styleable.FloatingActionButton_fab_progress_max, this.ac);
        this.ad = typedArrayObtainStyledAttributes.getBoolean(R.styleable.FloatingActionButton_fab_progress_showBackground, true);
        if (typedArrayObtainStyledAttributes.hasValue(R.styleable.FloatingActionButton_fab_progress)) {
            this.V = typedArrayObtainStyledAttributes.getInt(R.styleable.FloatingActionButton_fab_progress, 0);
            this.ab = true;
        }
        if (typedArrayObtainStyledAttributes.hasValue(R.styleable.FloatingActionButton_fab_elevationCompat)) {
            float dimensionPixelOffset = typedArrayObtainStyledAttributes.getDimensionPixelOffset(R.styleable.FloatingActionButton_fab_elevationCompat, 0);
            if (isInEditMode()) {
                setElevation(dimensionPixelOffset);
            } else {
                setElevationCompat(dimensionPixelOffset);
            }
        }
        a(typedArrayObtainStyledAttributes);
        b(typedArrayObtainStyledAttributes);
        typedArrayObtainStyledAttributes.recycle();
        if (isInEditMode()) {
            if (this.aa) {
                setIndeterminate(true);
            } else if (this.ab) {
                r();
                setProgress(this.V, false);
            }
        }
        c.e().a(getResources(), getId(), this);
        setClickable(true);
    }

    private void a(TypedArray typedArray) {
        this.t = AnimationUtils.loadAnimation(getContext(), typedArray.getResourceId(R.styleable.FloatingActionButton_fab_showAnimation, R.anim.fab_scale_up));
    }

    private void b(TypedArray typedArray) {
        this.u = AnimationUtils.loadAnimation(getContext(), typedArray.getResourceId(R.styleable.FloatingActionButton_fab_hideAnimation, R.anim.fab_scale_down));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int getCircleSize() {
        return getResources().getDimensionPixelSize(this.c == 0 ? R.dimen.glink_widget_size_normal : R.dimen.fab_size_mini);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int m() {
        int circleSize = getCircleSize();
        return this.A ? circleSize + (this.B * 2) : circleSize;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int n() {
        int circleSize = getCircleSize();
        return this.A ? circleSize + (this.B * 2) : circleSize;
    }

    int a() {
        if (h()) {
            return getShadowX() * 2;
        }
        return 0;
    }

    int b() {
        if (h()) {
            return getShadowY() * 2;
        }
        return 0;
    }

    private int getShadowX() {
        return this.f + Math.abs(this.g);
    }

    private int getShadowY() {
        return this.f + Math.abs(this.h);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public float o() {
        return getMeasuredWidth() / 2;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public float p() {
        return getMeasuredHeight() / 2;
    }

    @Override // android.widget.ImageView, android.view.View
    protected void onMeasure(int i, int i2) {
        setMeasuredDimension(m(), n());
    }

    @Override // android.widget.ImageView, android.view.View
    protected void onDraw(Canvas canvas) {
        float f;
        float f2;
        super.onDraw(canvas);
        if (this.A) {
            if (this.ad) {
                canvas.drawArc(this.I, 360.0f, 360.0f, false, this.J);
            }
            boolean z = true;
            if (this.L) {
                long jUptimeMillis = SystemClock.uptimeMillis() - this.M;
                float f3 = (jUptimeMillis * this.N) / 1000.0f;
                a(jUptimeMillis);
                float f4 = this.T + f3;
                this.T = f4;
                if (f4 > 360.0f) {
                    this.T = f4 - 360.0f;
                }
                this.M = SystemClock.uptimeMillis();
                float f5 = this.T - 90.0f;
                float f6 = this.R + this.S;
                if (isInEditMode()) {
                    f = 0.0f;
                    f2 = 135.0f;
                } else {
                    f = f5;
                    f2 = f6;
                }
                canvas.drawArc(this.I, f, f2, false, this.K);
            } else {
                if (this.T != this.U) {
                    float fUptimeMillis = ((SystemClock.uptimeMillis() - this.M) / 1000.0f) * this.N;
                    float f7 = this.T;
                    float f8 = this.U;
                    if (f7 > f8) {
                        this.T = Math.max(f7 - fUptimeMillis, f8);
                    } else {
                        this.T = Math.min(f7 + fUptimeMillis, f8);
                    }
                    this.M = SystemClock.uptimeMillis();
                } else {
                    z = false;
                }
                canvas.drawArc(this.I, -90.0f, this.T, false, this.K);
            }
            if (z) {
                invalidate();
            }
        }
    }

    private void a(long j2) {
        long j3 = this.O;
        if (j3 >= k) {
            double d = this.P + j2;
            this.P = d;
            if (d > l) {
                this.P = d - l;
                this.O = 0L;
                this.Q = !this.Q;
            }
            float fCos = (((float) Math.cos(((this.P / l) + 1.0d) * 3.141592653589793d)) / 2.0f) + 0.5f;
            float f = 270 - this.R;
            if (this.Q) {
                this.S = fCos * f;
                return;
            }
            float f2 = f * (1.0f - fCos);
            this.T += this.S - f2;
            this.S = f2;
            return;
        }
        this.O = j3 + j2;
    }

    @Override // android.view.View
    protected void onSizeChanged(int i, int i2, int i3, int i4) {
        r();
        if (this.aa) {
            setIndeterminate(true);
            this.aa = false;
        } else if (this.ab) {
            setProgress(this.V, this.W);
            this.ab = false;
        } else if (this.E) {
            s();
            this.E = false;
        }
        super.onSizeChanged(i, i2, i3, i4);
        u();
        t();
        c();
    }

    @Override // android.view.View
    public void setLayoutParams(ViewGroup.LayoutParams layoutParams) {
        if ((layoutParams instanceof ViewGroup.MarginLayoutParams) && this.z) {
            ViewGroup.MarginLayoutParams marginLayoutParams = (ViewGroup.MarginLayoutParams) layoutParams;
            marginLayoutParams.leftMargin += getShadowX();
            marginLayoutParams.topMargin += getShadowY();
            marginLayoutParams.rightMargin += getShadowX();
            marginLayoutParams.bottomMargin += getShadowY();
        }
        super.setLayoutParams(layoutParams);
    }

    void c() {
        setBackgroundCompat(getIconDrawable());
    }

    protected Drawable getIconDrawable() {
        Drawable drawable = this.r;
        return drawable != null ? drawable : new ColorDrawable(0);
    }

    private Drawable q() {
        StateListDrawable stateListDrawable = new StateListDrawable();
        stateListDrawable.addState(new int[0], getIconDrawable());
        if (com.github.clans.fab.a.b()) {
            RippleDrawable rippleDrawable = new RippleDrawable(new ColorStateList(new int[][]{new int[0]}, new int[]{this.q}), stateListDrawable, null);
            setOutlineProvider(new ViewOutlineProvider() { // from class: com.github.clans.fab.FloatingActionButton.2
                @Override // android.view.ViewOutlineProvider
                public void getOutline(View view, Outline outline) {
                    outline.setOval(0, 0, view.getWidth(), view.getHeight());
                }
            });
            setClipToOutline(true);
            this.x = rippleDrawable;
            return rippleDrawable;
        }
        this.x = stateListDrawable;
        return stateListDrawable;
    }

    private Drawable a(int i) {
        a aVar = new a(new OvalShape());
        aVar.getPaint().setColor(i);
        return aVar;
    }

    private void setBackgroundCompat(Drawable drawable) {
        if (com.github.clans.fab.a.a()) {
            setBackground(drawable);
        } else {
            setBackgroundDrawable(drawable);
        }
    }

    private void r() {
        if (this.H) {
            return;
        }
        if (this.F == -1.0f) {
            this.F = getX();
        }
        if (this.G == -1.0f) {
            this.G = getY();
        }
        this.H = true;
    }

    private void s() {
        float x;
        float y;
        if (this.A) {
            x = this.F > getX() ? getX() + this.B : getX() - this.B;
            y = this.G > getY() ? getY() + this.B : getY() - this.B;
        } else {
            x = this.F;
            y = this.G;
        }
        setX(x);
        setY(y);
    }

    private void t() {
        this.J.setColor(this.D);
        this.J.setStyle(Paint.Style.STROKE);
        this.J.setStrokeWidth(this.B);
        this.K.setColor(this.C);
        this.K.setStyle(Paint.Style.STROKE);
        this.K.setStrokeWidth(this.B);
    }

    private void u() {
        int shadowX = h() ? getShadowX() : 0;
        int shadowY = h() ? getShadowY() : 0;
        int i = this.B;
        this.I = new RectF((i / 2) + shadowX, (i / 2) + shadowY, (m() - shadowX) - (this.B / 2), (n() - shadowY) - (this.B / 2));
    }

    Animation getShowAnimation() {
        return this.t;
    }

    public void setShowAnimation(Animation animation) {
        this.t = animation;
    }

    Animation getHideAnimation() {
        return this.u;
    }

    public void setHideAnimation(Animation animation) {
        this.u = animation;
    }

    void d() {
        this.u.cancel();
        startAnimation(this.t);
    }

    void e() {
        this.t.cancel();
        startAnimation(this.u);
    }

    View.OnClickListener getOnClickListener() {
        return this.w;
    }

    @Override // android.view.View
    public void setOnClickListener(View.OnClickListener onClickListener) {
        super.setOnClickListener(onClickListener);
        this.w = onClickListener;
        View view = (View) getTag(R.id.fab_label);
        if (view != null) {
            view.setOnClickListener(new View.OnClickListener() { // from class: com.github.clans.fab.FloatingActionButton.3
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    if (FloatingActionButton.this.w != null) {
                        FloatingActionButton.this.w.onClick(FloatingActionButton.this);
                    }
                }
            });
        }
    }

    Label getLabelView() {
        return (Label) getTag(R.id.fab_label);
    }

    void a(int i, int i2, int i3) {
        this.n = i;
        this.o = i2;
        this.q = i3;
    }

    @Override // android.view.View
    public boolean onTouchEvent(MotionEvent motionEvent) {
        if (this.w != null && isEnabled()) {
            Label label = (Label) getTag(R.id.fab_label);
            if (label == null) {
                return super.onTouchEvent(motionEvent);
            }
            int action = motionEvent.getAction();
            if (action == 1) {
                if (label != null) {
                    label.e();
                }
                g();
            } else if (action == 3) {
                if (label != null) {
                    label.e();
                }
                g();
            }
            this.i.onTouchEvent(motionEvent);
        }
        return super.onTouchEvent(motionEvent);
    }

    @Override // android.view.View
    public Parcelable onSaveInstanceState() {
        ProgressSavedState progressSavedState = new ProgressSavedState(super.onSaveInstanceState());
        progressSavedState.f22a = this.T;
        progressSavedState.b = this.U;
        progressSavedState.c = this.N;
        progressSavedState.e = this.B;
        progressSavedState.f = this.C;
        progressSavedState.g = this.D;
        progressSavedState.k = this.L;
        progressSavedState.l = this.A && this.V > 0 && !this.L;
        progressSavedState.d = this.V;
        progressSavedState.m = this.W;
        progressSavedState.n = this.ad;
        return progressSavedState;
    }

    @Override // android.view.View
    public void onRestoreInstanceState(Parcelable parcelable) {
        if (!(parcelable instanceof ProgressSavedState)) {
            super.onRestoreInstanceState(parcelable);
            return;
        }
        ProgressSavedState progressSavedState = (ProgressSavedState) parcelable;
        super.onRestoreInstanceState(progressSavedState.getSuperState());
        this.T = progressSavedState.f22a;
        this.U = progressSavedState.b;
        this.N = progressSavedState.c;
        this.B = progressSavedState.e;
        this.C = progressSavedState.f;
        this.D = progressSavedState.g;
        this.aa = progressSavedState.k;
        this.ab = progressSavedState.l;
        this.V = progressSavedState.d;
        this.W = progressSavedState.m;
        this.ad = progressSavedState.n;
        this.M = SystemClock.uptimeMillis();
    }

    @Override // android.widget.ImageView
    public void setImageDrawable(Drawable drawable) {
        if (this.r != drawable) {
            this.r = drawable;
            c();
        }
    }

    @Override // android.widget.ImageView
    public void setImageResource(int i) {
        Drawable drawable = ContextCompat.getDrawable(getContext(), i);
        if (this.r != drawable) {
            this.r = drawable;
            c();
        }
    }

    public int getButtonSize() {
        return this.c;
    }

    public void setButtonSize(int i) {
        if (i != 0 && i != 1) {
            throw new IllegalArgumentException("Use @FabSize constants only!");
        }
        if (this.c != i) {
            this.c = i;
            c();
        }
    }

    public void setColorNormalResId(int i) {
        setColorNormal(ContextCompat.getColor(getContext(), i));
    }

    public int getColorNormal() {
        return this.n;
    }

    public void setColorNormal(int i) {
        if (this.n != i) {
            this.n = i;
            c();
        }
    }

    public void setColorPressedResId(int i) {
        setColorPressed(ContextCompat.getColor(getContext(), i));
    }

    public int getColorPressed() {
        return this.o;
    }

    public void setColorPressed(int i) {
        if (i != this.o) {
            this.o = i;
            c();
        }
    }

    public void setColorRippleResId(int i) {
        setColorRipple(ContextCompat.getColor(getContext(), i));
    }

    public int getColorRipple() {
        return this.q;
    }

    public void setColorRipple(int i) {
        if (i != this.q) {
            this.q = i;
            c();
        }
    }

    public void setColorDisabledResId(int i) {
        setColorDisabled(ContextCompat.getColor(getContext(), i));
    }

    public int getColorDisabled() {
        return this.p;
    }

    public void setColorDisabled(int i) {
        if (i != this.p) {
            this.p = i;
            c();
        }
    }

    public void setShowShadow(boolean z) {
        if (this.d != z) {
            this.d = z;
            c();
        }
    }

    public boolean h() {
        return !this.y && this.d;
    }

    public void setShadowRadius(int i) {
        int dimensionPixelSize = getResources().getDimensionPixelSize(i);
        if (this.f != dimensionPixelSize) {
            this.f = dimensionPixelSize;
            requestLayout();
            c();
        }
    }

    public int getShadowRadius() {
        return this.f;
    }

    public void setShadowRadius(float f) {
        this.f = com.github.clans.fab.a.a(getContext(), f);
        requestLayout();
        c();
    }

    public void setShadowXOffset(int i) {
        int dimensionPixelSize = getResources().getDimensionPixelSize(i);
        if (this.g != dimensionPixelSize) {
            this.g = dimensionPixelSize;
            requestLayout();
            c();
        }
    }

    public int getShadowXOffset() {
        return this.g;
    }

    public void setShadowXOffset(float f) {
        this.g = com.github.clans.fab.a.a(getContext(), f);
        requestLayout();
        c();
    }

    public void setShadowYOffset(int i) {
        int dimensionPixelSize = getResources().getDimensionPixelSize(i);
        if (this.h != dimensionPixelSize) {
            this.h = dimensionPixelSize;
            requestLayout();
            c();
        }
    }

    public int getShadowYOffset() {
        return this.h;
    }

    public void setShadowYOffset(float f) {
        this.h = com.github.clans.fab.a.a(getContext(), f);
        requestLayout();
        c();
    }

    public void setShadowColorResource(int i) {
        int color = ContextCompat.getColor(getContext(), i);
        if (this.e != color) {
            this.e = color;
            c();
        }
    }

    public int getShadowColor() {
        return this.e;
    }

    public void setShadowColor(int i) {
        if (this.e != i) {
            this.e = i;
            c();
        }
    }

    public boolean i() {
        return getVisibility() == 4;
    }

    public void a(boolean z) {
        if (i()) {
            if (z) {
                d();
            }
            super.setVisibility(0);
        }
    }

    public void b(boolean z) {
        if (i()) {
            return;
        }
        if (z) {
            e();
        }
        super.setVisibility(4);
    }

    public void c(boolean z) {
        if (i()) {
            a(z);
        } else {
            b(z);
        }
    }

    public String getLabelText() {
        return this.v;
    }

    public void setLabelText(String str) {
        this.v = str;
        Label labelView = getLabelView();
        if (labelView != null) {
            labelView.setText(str);
        }
    }

    public int getLabelVisibility() {
        Label labelView = getLabelView();
        if (labelView != null) {
            return labelView.getVisibility();
        }
        return -1;
    }

    public void setLabelVisibility(int i) {
        Label labelView = getLabelView();
        if (labelView != null) {
            labelView.setVisibility(i);
            labelView.setHandleVisibilityChanges(i == 0);
        }
    }

    @Override // android.view.View
    public void setElevation(float f) {
        if (!com.github.clans.fab.a.b() || f <= 0.0f) {
            return;
        }
        super.setElevation(f);
        if (!isInEditMode()) {
            this.y = true;
            this.d = false;
        }
        c();
    }

    public void setElevationCompat(float f) {
        this.e = 637534208;
        float f2 = f / 2.0f;
        this.f = Math.round(f2);
        this.g = 0;
        if (this.c == 0) {
            f2 = f;
        }
        this.h = Math.round(f2);
        if (com.github.clans.fab.a.b()) {
            super.setElevation(f);
            this.z = true;
            this.d = false;
            c();
            ViewGroup.LayoutParams layoutParams = getLayoutParams();
            if (layoutParams != null) {
                setLayoutParams(layoutParams);
                return;
            }
            return;
        }
        this.d = true;
        c();
    }

    public synchronized void setIndeterminate(boolean z) {
        if (!z) {
            this.T = 0.0f;
            this.A = z;
            this.E = true;
            this.L = z;
            this.M = SystemClock.uptimeMillis();
            u();
            r();
            c();
        } else {
            this.A = z;
            this.E = true;
            this.L = z;
            this.M = SystemClock.uptimeMillis();
            u();
            r();
            c();
        }
    }

    public synchronized int getMax() {
        return this.ac;
    }

    public synchronized void setMax(int i) {
        this.ac = i;
    }

    public synchronized void setProgress(int i, boolean z) {
        if (this.L) {
            return;
        }
        this.V = i;
        this.W = z;
        if (!this.H) {
            this.ab = true;
            return;
        }
        this.A = true;
        this.E = true;
        u();
        r();
        c();
        if (i < 0) {
            i = 0;
        } else {
            int i2 = this.ac;
            if (i > i2) {
                i = i2;
            }
        }
        float f = i;
        if (f == this.U) {
            return;
        }
        int i3 = this.ac;
        this.U = i3 > 0 ? (f / i3) * 360.0f : 0.0f;
        this.M = SystemClock.uptimeMillis();
        if (!z) {
            this.T = this.U;
        }
        invalidate();
    }

    public synchronized int getProgress() {
        return this.L ? 0 : this.V;
    }

    public synchronized void j() {
        this.A = false;
        this.E = true;
        c();
    }

    public synchronized void setShowProgressBackground(boolean z) {
        this.ad = z;
    }

    public synchronized boolean k() {
        return this.ad;
    }

    @Override // android.view.View
    public void setEnabled(boolean z) {
        super.setEnabled(z);
        Label label = (Label) getTag(R.id.fab_label);
        if (label != null) {
            label.setEnabled(z);
        }
    }

    @Override // android.widget.ImageView, android.view.View
    public void setVisibility(int i) {
        super.setVisibility(i);
        Label label = (Label) getTag(R.id.fab_label);
        if (label != null) {
            label.setVisibility(i);
        }
    }

    public void d(boolean z) {
        if (i() || getVisibility() == 8) {
            return;
        }
        b(z);
        Label labelView = getLabelView();
        if (labelView != null) {
            labelView.b(z);
        }
        getHideAnimation().setAnimationListener(new Animation.AnimationListener() { // from class: com.github.clans.fab.FloatingActionButton.4
            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationRepeat(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationStart(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationEnd(Animation animation) {
                FloatingActionButton.this.setVisibility(8);
                FloatingActionButton.this.getHideAnimation().setAnimationListener(null);
            }
        });
    }

    public void e(boolean z) {
        if (getVisibility() == 0) {
            return;
        }
        setVisibility(4);
        a(z);
        Label labelView = getLabelView();
        if (labelView != null) {
            labelView.a(z);
        }
    }

    static class ProgressSavedState extends View.BaseSavedState {
        public static final Parcelable.Creator<ProgressSavedState> CREATOR = new Parcelable.Creator<ProgressSavedState>() { // from class: com.github.clans.fab.FloatingActionButton.ProgressSavedState.1
            @Override // android.os.Parcelable.Creator
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public ProgressSavedState createFromParcel(Parcel parcel) {
                return new ProgressSavedState(parcel);
            }

            @Override // android.os.Parcelable.Creator
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public ProgressSavedState[] newArray(int i) {
                return new ProgressSavedState[i];
            }
        };

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        float f22a;
        float b;
        float c;
        int d;
        int e;
        int f;
        int g;
        boolean h;
        boolean i;
        boolean j;
        boolean k;
        boolean l;
        boolean m;
        boolean n;

        ProgressSavedState(Parcelable parcelable) {
            super(parcelable);
        }

        private ProgressSavedState(Parcel parcel) {
            super(parcel);
            this.f22a = parcel.readFloat();
            this.b = parcel.readFloat();
            this.h = parcel.readInt() != 0;
            this.c = parcel.readFloat();
            this.d = parcel.readInt();
            this.e = parcel.readInt();
            this.f = parcel.readInt();
            this.g = parcel.readInt();
            this.i = parcel.readInt() != 0;
            this.j = parcel.readInt() != 0;
            this.k = parcel.readInt() != 0;
            this.l = parcel.readInt() != 0;
            this.m = parcel.readInt() != 0;
            this.n = parcel.readInt() != 0;
        }

        @Override // android.view.View.BaseSavedState, android.view.AbsSavedState, android.os.Parcelable
        public void writeToParcel(Parcel parcel, int i) {
            super.writeToParcel(parcel, i);
            parcel.writeFloat(this.f22a);
            parcel.writeFloat(this.b);
            parcel.writeInt(this.h ? 1 : 0);
            parcel.writeFloat(this.c);
            parcel.writeInt(this.d);
            parcel.writeInt(this.e);
            parcel.writeInt(this.f);
            parcel.writeInt(this.g);
            parcel.writeInt(this.i ? 1 : 0);
            parcel.writeInt(this.j ? 1 : 0);
            parcel.writeInt(this.k ? 1 : 0);
            parcel.writeInt(this.l ? 1 : 0);
            parcel.writeInt(this.m ? 1 : 0);
            parcel.writeInt(this.n ? 1 : 0);
        }
    }

    private class a extends ShapeDrawable {
        private int b;
        private int c;

        private a() {
        }

        private a(Shape shape) {
            super(shape);
            this.b = FloatingActionButton.this.h() ? FloatingActionButton.this.f + Math.abs(FloatingActionButton.this.g) : 0;
            this.c = FloatingActionButton.this.h() ? Math.abs(FloatingActionButton.this.h) + FloatingActionButton.this.f : 0;
            if (FloatingActionButton.this.A) {
                this.b += FloatingActionButton.this.B;
                this.c += FloatingActionButton.this.B;
            }
        }

        @Override // android.graphics.drawable.ShapeDrawable, android.graphics.drawable.Drawable
        public void draw(Canvas canvas) {
            setBounds(this.b, this.c, FloatingActionButton.this.m() - this.b, FloatingActionButton.this.n() - this.c);
            super.draw(canvas);
        }
    }

    private class b extends Drawable {
        private Paint b = new Paint(1);
        private Paint c = new Paint(1);
        private float d;

        @Override // android.graphics.drawable.Drawable
        public int getOpacity() {
            return 0;
        }

        @Override // android.graphics.drawable.Drawable
        public void setAlpha(int i) {
        }

        @Override // android.graphics.drawable.Drawable
        public void setColorFilter(ColorFilter colorFilter) {
        }

        private b() {
            a();
        }

        private void a() {
            FloatingActionButton.this.setLayerType(1, null);
            this.b.setStyle(Paint.Style.FILL);
            this.b.setColor(FloatingActionButton.this.n);
            this.c.setXfermode(FloatingActionButton.j);
            if (!FloatingActionButton.this.isInEditMode()) {
                this.b.setShadowLayer(FloatingActionButton.this.f, FloatingActionButton.this.g, FloatingActionButton.this.h, FloatingActionButton.this.e);
            }
            this.d = FloatingActionButton.this.getCircleSize() / 2;
            if (FloatingActionButton.this.A && FloatingActionButton.this.ad) {
                this.d += FloatingActionButton.this.B;
            }
        }

        @Override // android.graphics.drawable.Drawable
        public void draw(Canvas canvas) {
            canvas.drawCircle(FloatingActionButton.this.o(), FloatingActionButton.this.p(), this.d, this.b);
            canvas.drawCircle(FloatingActionButton.this.o(), FloatingActionButton.this.p(), this.d, this.c);
        }
    }
}
