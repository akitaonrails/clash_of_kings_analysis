package uk.co.senab.photoview;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.Matrix;
import android.graphics.RectF;
import android.graphics.drawable.Drawable;
import android.util.Log;
import android.view.GestureDetector;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewParent;
import android.view.ViewTreeObserver;
import android.view.animation.AccelerateDecelerateInterpolator;
import android.view.animation.Interpolator;
import android.widget.ImageView;
import java.lang.ref.WeakReference;

/* JADX INFO: compiled from: PhotoViewAttacher.java */
/* JADX INFO: loaded from: classes7.dex */
public class d implements View.OnTouchListener, ViewTreeObserver.OnGlobalLayoutListener, uk.co.senab.photoview.a.e, uk.co.senab.photoview.c {
    static final int f = -1;
    static final int g = 0;
    static final int h = 1;
    static final int i = 2;
    private InterfaceC0165d A;
    private f B;
    private View.OnLongClickListener C;
    private e D;
    private int E;
    private int F;
    private int G;
    private int H;
    private b I;
    private int J;
    private boolean K;
    private ImageView.ScaleType L;
    int j;
    private final Matrix m;
    private final Matrix n;
    private final Matrix o;
    private final RectF p;
    private final float[] q;
    private float r;
    private float s;
    private float t;
    private boolean u;
    private boolean v;
    private WeakReference<ImageView> w;
    private GestureDetector x;
    private uk.co.senab.photoview.a.d y;
    private c z;
    static final Interpolator e = new AccelerateDecelerateInterpolator();
    private static final String k = "PhotoViewAttacher";
    private static final boolean l = Log.isLoggable(k, 3);

    /* JADX INFO: compiled from: PhotoViewAttacher.java */
    public interface c {
        void a(RectF rectF);
    }

    /* JADX INFO: renamed from: uk.co.senab.photoview.d$d, reason: collision with other inner class name */
    /* JADX INFO: compiled from: PhotoViewAttacher.java */
    public interface InterfaceC0165d {
        void a(View view, float f, float f2);
    }

    /* JADX INFO: compiled from: PhotoViewAttacher.java */
    public interface e {
        void a(float f, float f2, float f3);
    }

    /* JADX INFO: compiled from: PhotoViewAttacher.java */
    public interface f {
        void a(View view, float f, float f2);
    }

    @Override // uk.co.senab.photoview.c
    public uk.co.senab.photoview.c getIPhotoViewImplementation() {
        return this;
    }

    public d(ImageView imageView) {
        this(imageView, true);
    }

    public d(ImageView imageView, boolean z) {
        this.m = new Matrix();
        this.n = new Matrix();
        this.o = new Matrix();
        this.p = new RectF();
        this.q = new float[9];
        this.j = 200;
        this.r = 1.0f;
        this.s = 1.75f;
        this.t = 3.0f;
        this.u = true;
        this.v = false;
        this.J = 2;
        this.L = ImageView.ScaleType.FIT_CENTER;
        this.w = new WeakReference<>(imageView);
        imageView.setDrawingCacheEnabled(true);
        imageView.setOnTouchListener(this);
        ViewTreeObserver viewTreeObserver = imageView.getViewTreeObserver();
        if (viewTreeObserver != null) {
            viewTreeObserver.addOnGlobalLayoutListener(this);
        }
        b(imageView);
        if (imageView.isInEditMode()) {
            return;
        }
        this.y = uk.co.senab.photoview.a.f.a(imageView.getContext(), this);
        GestureDetector gestureDetector = new GestureDetector(imageView.getContext(), new GestureDetector.SimpleOnGestureListener() { // from class: uk.co.senab.photoview.d.1
            @Override // android.view.GestureDetector.SimpleOnGestureListener, android.view.GestureDetector.OnGestureListener
            public void onLongPress(MotionEvent motionEvent) {
                if (d.this.C != null) {
                    d.this.C.onLongClick(d.this.c());
                }
            }
        });
        this.x = gestureDetector;
        gestureDetector.setOnDoubleTapListener(new uk.co.senab.photoview.b(this));
        setZoomable(z);
    }

    private static void b(float f2, float f3, float f4) {
        if (f2 >= f3) {
            throw new IllegalArgumentException("MinZoom has to be less than MidZoom");
        }
        if (f3 >= f4) {
            throw new IllegalArgumentException("MidZoom has to be less than MaxZoom");
        }
    }

    private static boolean a(ImageView imageView) {
        return (imageView == null || imageView.getDrawable() == null) ? false : true;
    }

    /* JADX INFO: renamed from: uk.co.senab.photoview.d$2, reason: invalid class name */
    /* JADX INFO: compiled from: PhotoViewAttacher.java */
    static /* synthetic */ class AnonymousClass2 {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final /* synthetic */ int[] f675a;

        static {
            int[] iArr = new int[ImageView.ScaleType.values().length];
            f675a = iArr;
            try {
                iArr[ImageView.ScaleType.MATRIX.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                f675a[ImageView.ScaleType.FIT_START.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                f675a[ImageView.ScaleType.FIT_END.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                f675a[ImageView.ScaleType.FIT_CENTER.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
            try {
                f675a[ImageView.ScaleType.FIT_XY.ordinal()] = 5;
            } catch (NoSuchFieldError unused5) {
            }
        }
    }

    private static boolean a(ImageView.ScaleType scaleType) {
        if (scaleType == null) {
            return false;
        }
        if (AnonymousClass2.f675a[scaleType.ordinal()] != 1) {
            return true;
        }
        throw new IllegalArgumentException(scaleType.name() + " is not supported in PhotoView");
    }

    private static void b(ImageView imageView) {
        if (imageView == null || (imageView instanceof uk.co.senab.photoview.c) || ImageView.ScaleType.MATRIX.equals(imageView.getScaleType())) {
            return;
        }
        imageView.setScaleType(ImageView.ScaleType.MATRIX);
    }

    @Override // uk.co.senab.photoview.c
    public void setOnDoubleTapListener(GestureDetector.OnDoubleTapListener onDoubleTapListener) {
        if (onDoubleTapListener != null) {
            this.x.setOnDoubleTapListener(onDoubleTapListener);
        } else {
            this.x.setOnDoubleTapListener(new uk.co.senab.photoview.b(this));
        }
    }

    @Override // uk.co.senab.photoview.c
    public void setOnScaleChangeListener(e eVar) {
        this.D = eVar;
    }

    @Override // uk.co.senab.photoview.c
    public boolean a() {
        return this.K;
    }

    public void b() {
        WeakReference<ImageView> weakReference = this.w;
        if (weakReference == null) {
            return;
        }
        ImageView imageView = weakReference.get();
        if (imageView != null) {
            ViewTreeObserver viewTreeObserver = imageView.getViewTreeObserver();
            if (viewTreeObserver != null && viewTreeObserver.isAlive()) {
                viewTreeObserver.removeGlobalOnLayoutListener(this);
            }
            imageView.setOnTouchListener(null);
            g();
        }
        GestureDetector gestureDetector = this.x;
        if (gestureDetector != null) {
            gestureDetector.setOnDoubleTapListener(null);
        }
        this.z = null;
        this.A = null;
        this.B = null;
        this.w = null;
    }

    @Override // uk.co.senab.photoview.c
    public RectF getDisplayRect() {
        j();
        return b(e());
    }

    @Override // uk.co.senab.photoview.c
    public boolean a(Matrix matrix) {
        if (matrix == null) {
            throw new IllegalArgumentException("Matrix cannot be null");
        }
        ImageView imageViewC = c();
        if (imageViewC == null || imageViewC.getDrawable() == null) {
            return false;
        }
        this.o.set(matrix);
        c(e());
        j();
        return true;
    }

    @Override // uk.co.senab.photoview.c
    public void setPhotoViewRotation(float f2) {
        this.o.setRotate(f2 % 360.0f);
        h();
    }

    @Override // uk.co.senab.photoview.c
    public void setRotationTo(float f2) {
        this.o.setRotate(f2 % 360.0f);
        h();
    }

    @Override // uk.co.senab.photoview.c
    public void setRotationBy(float f2) {
        this.o.postRotate(f2 % 360.0f);
        h();
    }

    public ImageView c() {
        WeakReference<ImageView> weakReference = this.w;
        ImageView imageView = weakReference != null ? weakReference.get() : null;
        if (imageView == null) {
            b();
            uk.co.senab.photoview.b.a.a().c(k, "ImageView no longer exists. You should not use this PhotoViewAttacher any more.");
        }
        return imageView;
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public float getMinScale() {
        return getMinimumScale();
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public void setMinScale(float f2) {
        setMinimumScale(f2);
    }

    @Override // uk.co.senab.photoview.c
    public float getMinimumScale() {
        return this.r;
    }

    @Override // uk.co.senab.photoview.c
    public void setMinimumScale(float f2) {
        b(f2, this.s, this.t);
        this.r = f2;
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public float getMidScale() {
        return getMediumScale();
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public void setMidScale(float f2) {
        setMediumScale(f2);
    }

    @Override // uk.co.senab.photoview.c
    public float getMediumScale() {
        return this.s;
    }

    @Override // uk.co.senab.photoview.c
    public void setMediumScale(float f2) {
        b(this.r, f2, this.t);
        this.s = f2;
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public float getMaxScale() {
        return getMaximumScale();
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public void setMaxScale(float f2) {
        setMaximumScale(f2);
    }

    @Override // uk.co.senab.photoview.c
    public float getMaximumScale() {
        return this.t;
    }

    @Override // uk.co.senab.photoview.c
    public void setMaximumScale(float f2) {
        b(this.r, this.s, f2);
        this.t = f2;
    }

    @Override // uk.co.senab.photoview.c
    public float getScale() {
        return (float) Math.sqrt(((float) Math.pow(a(this.o, 0), 2.0d)) + ((float) Math.pow(a(this.o, 3), 2.0d)));
    }

    @Override // uk.co.senab.photoview.c
    public void setScale(float f2) {
        setScale(f2, false);
    }

    @Override // uk.co.senab.photoview.c
    public ImageView.ScaleType getScaleType() {
        return this.L;
    }

    @Override // uk.co.senab.photoview.c
    public void setScaleType(ImageView.ScaleType scaleType) {
        if (!a(scaleType) || scaleType == this.L) {
            return;
        }
        this.L = scaleType;
        d();
    }

    @Override // uk.co.senab.photoview.a.e
    public void a(float f2, float f3) {
        if (this.y.a()) {
            return;
        }
        if (l) {
            uk.co.senab.photoview.b.a.a().b(k, String.format("onDrag: dx: %.2f. dy: %.2f", Float.valueOf(f2), Float.valueOf(f3)));
        }
        ImageView imageViewC = c();
        this.o.postTranslate(f2, f3);
        h();
        ViewParent parent = imageViewC.getParent();
        if (!this.u || this.y.a() || this.v) {
            if (parent != null) {
                parent.requestDisallowInterceptTouchEvent(true);
                return;
            }
            return;
        }
        int i2 = this.J;
        if ((i2 == 2 || ((i2 == 0 && f2 >= 1.0f) || (i2 == 1 && f2 <= -1.0f))) && parent != null) {
            parent.requestDisallowInterceptTouchEvent(false);
        }
    }

    @Override // uk.co.senab.photoview.a.e
    public void a(float f2, float f3, float f4, float f5) {
        if (l) {
            uk.co.senab.photoview.b.a.a().b(k, "onFling. sX: " + f2 + " sY: " + f3 + " Vx: " + f4 + " Vy: " + f5);
        }
        ImageView imageViewC = c();
        b bVar = new b(imageViewC.getContext());
        this.I = bVar;
        bVar.a(c(imageViewC), d(imageViewC), (int) f4, (int) f5);
        imageViewC.post(this.I);
    }

    @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
    public void onGlobalLayout() {
        ImageView imageViewC = c();
        if (imageViewC != null) {
            if (this.K) {
                int top = imageViewC.getTop();
                int right = imageViewC.getRight();
                int bottom = imageViewC.getBottom();
                int left = imageViewC.getLeft();
                if (top == this.E && bottom == this.G && left == this.H && right == this.F) {
                    return;
                }
                a(imageViewC.getDrawable());
                this.E = top;
                this.F = right;
                this.G = bottom;
                this.H = left;
                return;
            }
            a(imageViewC.getDrawable());
        }
    }

    @Override // uk.co.senab.photoview.a.e
    public void a(float f2, float f3, float f4) {
        if (l) {
            uk.co.senab.photoview.b.a.a().b(k, String.format("onScale: scale: %.2f. fX: %.2f. fY: %.2f", Float.valueOf(f2), Float.valueOf(f3), Float.valueOf(f4)));
        }
        if (getScale() < this.t || f2 < 1.0f) {
            e eVar = this.D;
            if (eVar != null) {
                eVar.a(f2, f3, f4);
            }
            this.o.postScale(f2, f2, f3, f4);
            h();
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:24:0x0062  */
    /* JADX WARN: Removed duplicated region for block: B:39:0x0095  */
    @Override // android.view.View.OnTouchListener
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public boolean onTouch(android.view.View r11, android.view.MotionEvent r12) {
        /*
            r10 = this;
            boolean r0 = r10.K
            r1 = 0
            if (r0 == 0) goto La1
            r0 = r11
            android.widget.ImageView r0 = (android.widget.ImageView) r0
            boolean r0 = a(r0)
            if (r0 == 0) goto La1
            android.view.ViewParent r0 = r11.getParent()
            int r2 = r12.getAction()
            r3 = 1
            if (r2 == 0) goto L49
            if (r2 == r3) goto L1f
            r0 = 3
            if (r2 == r0) goto L1f
            goto L5d
        L1f:
            float r0 = r10.getScale()
            float r2 = r10.r
            int r0 = (r0 > r2 ? 1 : (r0 == r2 ? 0 : -1))
            if (r0 >= 0) goto L5d
            android.graphics.RectF r0 = r10.getDisplayRect()
            if (r0 == 0) goto L5d
            uk.co.senab.photoview.d$a r2 = new uk.co.senab.photoview.d$a
            float r6 = r10.getScale()
            float r7 = r10.r
            float r8 = r0.centerX()
            float r9 = r0.centerY()
            r4 = r2
            r5 = r10
            r4.<init>(r6, r7, r8, r9)
            r11.post(r2)
            r11 = 1
            goto L5e
        L49:
            if (r0 == 0) goto L4f
            r0.requestDisallowInterceptTouchEvent(r3)
            goto L5a
        L4f:
            uk.co.senab.photoview.b.b r11 = uk.co.senab.photoview.b.a.a()
            java.lang.String r0 = "PhotoViewAttacher"
            java.lang.String r2 = "onTouch getParent() returned null"
            r11.c(r0, r2)
        L5a:
            r10.g()
        L5d:
            r11 = 0
        L5e:
            uk.co.senab.photoview.a.d r0 = r10.y
            if (r0 == 0) goto L95
            boolean r11 = r0.a()
            uk.co.senab.photoview.a.d r0 = r10.y
            boolean r0 = r0.b()
            uk.co.senab.photoview.a.d r2 = r10.y
            boolean r2 = r2.c(r12)
            if (r11 != 0) goto L7e
            uk.co.senab.photoview.a.d r11 = r10.y
            boolean r11 = r11.a()
            if (r11 != 0) goto L7e
            r11 = 1
            goto L7f
        L7e:
            r11 = 0
        L7f:
            if (r0 != 0) goto L8b
            uk.co.senab.photoview.a.d r0 = r10.y
            boolean r0 = r0.b()
            if (r0 != 0) goto L8b
            r0 = 1
            goto L8c
        L8b:
            r0 = 0
        L8c:
            if (r11 == 0) goto L91
            if (r0 == 0) goto L91
            r1 = 1
        L91:
            r10.v = r1
            r1 = r2
            goto L96
        L95:
            r1 = r11
        L96:
            android.view.GestureDetector r11 = r10.x
            if (r11 == 0) goto La1
            boolean r11 = r11.onTouchEvent(r12)
            if (r11 == 0) goto La1
            r1 = 1
        La1:
            return r1
        */
        throw new UnsupportedOperationException("Method not decompiled: uk.co.senab.photoview.d.onTouch(android.view.View, android.view.MotionEvent):boolean");
    }

    @Override // uk.co.senab.photoview.c
    public void setAllowParentInterceptOnEdge(boolean z) {
        this.u = z;
    }

    @Override // uk.co.senab.photoview.c
    public void setScaleLevels(float f2, float f3, float f4) {
        b(f2, f3, f4);
        this.r = f2;
        this.s = f3;
        this.t = f4;
    }

    @Override // uk.co.senab.photoview.c
    public void setOnLongClickListener(View.OnLongClickListener onLongClickListener) {
        this.C = onLongClickListener;
    }

    @Override // uk.co.senab.photoview.c
    public void setOnMatrixChangeListener(c cVar) {
        this.z = cVar;
    }

    @Override // uk.co.senab.photoview.c
    public InterfaceC0165d getOnPhotoTapListener() {
        return this.A;
    }

    @Override // uk.co.senab.photoview.c
    public void setOnPhotoTapListener(InterfaceC0165d interfaceC0165d) {
        this.A = interfaceC0165d;
    }

    @Override // uk.co.senab.photoview.c
    public f getOnViewTapListener() {
        return this.B;
    }

    @Override // uk.co.senab.photoview.c
    public void setOnViewTapListener(f fVar) {
        this.B = fVar;
    }

    @Override // uk.co.senab.photoview.c
    public void setScale(float f2, boolean z) {
        if (c() != null) {
            setScale(f2, r0.getRight() / 2, r0.getBottom() / 2, z);
        }
    }

    @Override // uk.co.senab.photoview.c
    public void setScale(float f2, float f3, float f4, boolean z) {
        ImageView imageViewC = c();
        if (imageViewC != null) {
            if (f2 < this.r || f2 > this.t) {
                uk.co.senab.photoview.b.a.a().c(k, "Scale must be within the range of minScale and maxScale");
            } else if (z) {
                imageViewC.post(new a(getScale(), f2, f3, f4));
            } else {
                this.o.setScale(f2, f2, f3, f4);
                h();
            }
        }
    }

    @Override // uk.co.senab.photoview.c
    public void setZoomable(boolean z) {
        this.K = z;
        d();
    }

    public void d() {
        ImageView imageViewC = c();
        if (imageViewC != null) {
            if (this.K) {
                b(imageViewC);
                a(imageViewC.getDrawable());
            } else {
                k();
            }
        }
    }

    @Override // uk.co.senab.photoview.c
    public Matrix getDisplayMatrix() {
        return new Matrix(e());
    }

    public Matrix e() {
        this.n.set(this.m);
        this.n.postConcat(this.o);
        return this.n;
    }

    private void g() {
        b bVar = this.I;
        if (bVar != null) {
            bVar.a();
            this.I = null;
        }
    }

    private void h() {
        if (j()) {
            c(e());
        }
    }

    private void i() {
        ImageView imageViewC = c();
        if (imageViewC != null && !(imageViewC instanceof uk.co.senab.photoview.c) && !ImageView.ScaleType.MATRIX.equals(imageViewC.getScaleType())) {
            throw new IllegalStateException("The ImageView's ScaleType has been changed since attaching a PhotoViewAttacher");
        }
    }

    private boolean j() {
        RectF rectFB;
        float f2;
        float f3;
        float f4;
        float f5;
        float f6;
        float f7;
        ImageView imageViewC = c();
        if (imageViewC == null || (rectFB = b(e())) == null) {
            return false;
        }
        float fHeight = rectFB.height();
        float fWidth = rectFB.width();
        float fD = d(imageViewC);
        float f8 = 0.0f;
        if (fHeight <= fD) {
            int i2 = AnonymousClass2.f675a[this.L.ordinal()];
            if (i2 != 2) {
                if (i2 == 3) {
                    fD -= fHeight;
                    f3 = rectFB.top;
                } else {
                    fD = (fD - fHeight) / 2.0f;
                    f3 = rectFB.top;
                }
                f2 = fD - f3;
            } else {
                f4 = rectFB.top;
                f2 = -f4;
            }
        } else if (rectFB.top > 0.0f) {
            f4 = rectFB.top;
            f2 = -f4;
        } else if (rectFB.bottom < fD) {
            f3 = rectFB.bottom;
            f2 = fD - f3;
        } else {
            f2 = 0.0f;
        }
        float fC = c(imageViewC);
        if (fWidth <= fC) {
            int i3 = AnonymousClass2.f675a[this.L.ordinal()];
            if (i3 != 2) {
                if (i3 == 3) {
                    f6 = fC - fWidth;
                    f7 = rectFB.left;
                } else {
                    f6 = (fC - fWidth) / 2.0f;
                    f7 = rectFB.left;
                }
                f5 = f6 - f7;
            } else {
                f5 = -rectFB.left;
            }
            f8 = f5;
            this.J = 2;
        } else if (rectFB.left > 0.0f) {
            this.J = 0;
            f8 = -rectFB.left;
        } else if (rectFB.right < fC) {
            f8 = fC - rectFB.right;
            this.J = 1;
        } else {
            this.J = -1;
        }
        this.o.postTranslate(f8, f2);
        return true;
    }

    private RectF b(Matrix matrix) {
        Drawable drawable;
        ImageView imageViewC = c();
        if (imageViewC == null || (drawable = imageViewC.getDrawable()) == null) {
            return null;
        }
        this.p.set(0.0f, 0.0f, drawable.getIntrinsicWidth(), drawable.getIntrinsicHeight());
        matrix.mapRect(this.p);
        return this.p;
    }

    @Override // uk.co.senab.photoview.c
    public Bitmap getVisibleRectangleBitmap() {
        ImageView imageViewC = c();
        if (imageViewC == null) {
            return null;
        }
        return imageViewC.getDrawingCache();
    }

    @Override // uk.co.senab.photoview.c
    public void setZoomTransitionDuration(int i2) {
        if (i2 < 0) {
            i2 = 200;
        }
        this.j = i2;
    }

    private float a(Matrix matrix, int i2) {
        matrix.getValues(this.q);
        return this.q[i2];
    }

    private void k() {
        this.o.reset();
        c(e());
        j();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void c(Matrix matrix) {
        RectF rectFB;
        ImageView imageViewC = c();
        if (imageViewC != null) {
            i();
            imageViewC.setImageMatrix(matrix);
            if (this.z == null || (rectFB = b(matrix)) == null) {
                return;
            }
            this.z.a(rectFB);
        }
    }

    private void a(Drawable drawable) {
        ImageView imageViewC = c();
        if (imageViewC == null || drawable == null) {
            return;
        }
        float fC = c(imageViewC);
        float fD = d(imageViewC);
        int intrinsicWidth = drawable.getIntrinsicWidth();
        int intrinsicHeight = drawable.getIntrinsicHeight();
        this.m.reset();
        float f2 = intrinsicWidth;
        float f3 = fC / f2;
        float f4 = intrinsicHeight;
        float f5 = fD / f4;
        if (this.L == ImageView.ScaleType.CENTER) {
            this.m.postTranslate((fC - f2) / 2.0f, (fD - f4) / 2.0f);
        } else if (this.L == ImageView.ScaleType.CENTER_CROP) {
            float fMax = Math.max(f3, f5);
            this.m.postScale(fMax, fMax);
            this.m.postTranslate((fC - (f2 * fMax)) / 2.0f, (fD - (f4 * fMax)) / 2.0f);
        } else if (this.L == ImageView.ScaleType.CENTER_INSIDE) {
            float fMin = Math.min(1.0f, Math.min(f3, f5));
            this.m.postScale(fMin, fMin);
            this.m.postTranslate((fC - (f2 * fMin)) / 2.0f, (fD - (f4 * fMin)) / 2.0f);
        } else {
            RectF rectF = new RectF(0.0f, 0.0f, f2, f4);
            RectF rectF2 = new RectF(0.0f, 0.0f, fC, fD);
            int i2 = AnonymousClass2.f675a[this.L.ordinal()];
            if (i2 == 2) {
                this.m.setRectToRect(rectF, rectF2, Matrix.ScaleToFit.START);
            } else if (i2 == 3) {
                this.m.setRectToRect(rectF, rectF2, Matrix.ScaleToFit.END);
            } else if (i2 == 4) {
                this.m.setRectToRect(rectF, rectF2, Matrix.ScaleToFit.CENTER);
            } else if (i2 == 5) {
                this.m.setRectToRect(rectF, rectF2, Matrix.ScaleToFit.FILL);
            }
        }
        k();
    }

    private int c(ImageView imageView) {
        if (imageView == null) {
            return 0;
        }
        return (imageView.getWidth() - imageView.getPaddingLeft()) - imageView.getPaddingRight();
    }

    private int d(ImageView imageView) {
        if (imageView == null) {
            return 0;
        }
        return (imageView.getHeight() - imageView.getPaddingTop()) - imageView.getPaddingBottom();
    }

    /* JADX INFO: compiled from: PhotoViewAttacher.java */
    private class a implements Runnable {
        private final float b;
        private final float c;
        private final long d = System.currentTimeMillis();
        private final float e;
        private final float f;

        public a(float f, float f2, float f3, float f4) {
            this.b = f3;
            this.c = f4;
            this.e = f;
            this.f = f2;
        }

        @Override // java.lang.Runnable
        public void run() {
            ImageView imageViewC = d.this.c();
            if (imageViewC == null) {
                return;
            }
            float fA = a();
            float f = this.e;
            d.this.a((f + ((this.f - f) * fA)) / d.this.getScale(), this.b, this.c);
            if (fA < 1.0f) {
                uk.co.senab.photoview.a.a(imageViewC, this);
            }
        }

        private float a() {
            return d.e.getInterpolation(Math.min(1.0f, ((System.currentTimeMillis() - this.d) * 1.0f) / d.this.j));
        }
    }

    /* JADX INFO: compiled from: PhotoViewAttacher.java */
    private class b implements Runnable {
        private final uk.co.senab.photoview.c.d b;
        private int c;
        private int d;

        public b(Context context) {
            this.b = uk.co.senab.photoview.c.d.a(context);
        }

        public void a() {
            if (d.l) {
                uk.co.senab.photoview.b.a.a().b(d.k, "Cancel Fling");
            }
            this.b.a(true);
        }

        public void a(int i, int i2, int i3, int i4) {
            int i5;
            int iRound;
            int i6;
            int iRound2;
            RectF displayRect = d.this.getDisplayRect();
            if (displayRect == null) {
                return;
            }
            int iRound3 = Math.round(-displayRect.left);
            float f = i;
            if (f < displayRect.width()) {
                iRound = Math.round(displayRect.width() - f);
                i5 = 0;
            } else {
                i5 = iRound3;
                iRound = i5;
            }
            int iRound4 = Math.round(-displayRect.top);
            float f2 = i2;
            if (f2 < displayRect.height()) {
                iRound2 = Math.round(displayRect.height() - f2);
                i6 = 0;
            } else {
                i6 = iRound4;
                iRound2 = i6;
            }
            this.c = iRound3;
            this.d = iRound4;
            if (d.l) {
                uk.co.senab.photoview.b.a.a().b(d.k, "fling. StartX:" + iRound3 + " StartY:" + iRound4 + " MaxX:" + iRound + " MaxY:" + iRound2);
            }
            if (iRound3 == iRound && iRound4 == iRound2) {
                return;
            }
            this.b.a(iRound3, iRound4, i3, i4, i5, iRound, i6, iRound2, 0, 0);
        }

        @Override // java.lang.Runnable
        public void run() {
            ImageView imageViewC;
            if (this.b.b() || (imageViewC = d.this.c()) == null || !this.b.a()) {
                return;
            }
            int iC = this.b.c();
            int iD = this.b.d();
            if (d.l) {
                uk.co.senab.photoview.b.a.a().b(d.k, "fling run(). CurrentX:" + this.c + " CurrentY:" + this.d + " NewX:" + iC + " NewY:" + iD);
            }
            d.this.o.postTranslate(this.c - iC, this.d - iD);
            d dVar = d.this;
            dVar.c(dVar.e());
            this.c = iC;
            this.d = iD;
            uk.co.senab.photoview.a.a(imageViewC, this);
        }
    }
}
