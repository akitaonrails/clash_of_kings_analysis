package com.naver.glink.android.sdk.ui.profile.image;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.PorterDuff;
import android.graphics.PorterDuffXfermode;
import android.graphics.Rect;
import android.graphics.RectF;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.util.AttributeSet;
import android.util.Log;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.view.animation.Animation;
import android.view.animation.DecelerateInterpolator;
import android.view.animation.Transformation;
import android.widget.ImageView;
import androidx.core.view.ViewCompat;
import com.alibaba.fastjson.asm.Opcodes;
import com.naver.glink.android.sdk.a.n;

/* JADX INFO: loaded from: classes5.dex */
public class ImageEditView extends ImageView {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final String f433a = ImageType.DEFAULT.getType();
    public static final String b = ImageType.ROUND.getType();
    public static final int c = 2000;
    public static final int d = 3001;
    private static final int g = 50;
    private static final int h = 200;
    private static final int i = 1;
    private static final int j = 5;
    private static final int k = 7;
    private static final int l = 9;
    private static final int m = 3;
    private int A;
    private int B;
    private Matrix C;
    private Matrix D;
    private float E;
    private float F;
    private float G;
    private boolean H;
    private boolean I;
    private Rect J;
    private Path K;
    private boolean L;
    private int M;
    private int N;
    private int O;
    private Bitmap P;
    private Canvas Q;
    private boolean R;
    private boolean S;
    private ImageType T;
    private Rect U;
    public int e;
    public int f;
    private int n;
    private int o;
    private int p;
    private int q;
    private int r;
    private Paint s;
    private Paint t;
    private Paint u;
    private Paint v;
    private Bitmap w;
    private Bitmap x;
    private int y;
    private int z;

    public ImageEditView(Context context, AttributeSet attributeSet, int i2) {
        super(context, attributeSet, i2);
        this.n = 2000;
        this.o = 200;
        this.p = 200;
        this.M = 2;
        this.N = 10;
        this.O = 32;
        this.R = false;
        this.S = false;
        this.T = ImageType.DEFAULT;
        h();
    }

    public ImageEditView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.n = 2000;
        this.o = 200;
        this.p = 200;
        this.M = 2;
        this.N = 10;
        this.O = 32;
        this.R = false;
        this.S = false;
        this.T = ImageType.DEFAULT;
        h();
    }

    public ImageEditView(Context context) {
        super(context);
        this.n = 2000;
        this.o = 200;
        this.p = 200;
        this.M = 2;
        this.N = 10;
        this.O = 32;
        this.R = false;
        this.S = false;
        this.T = ImageType.DEFAULT;
        h();
    }

    @Override // android.widget.ImageView, android.view.View
    protected void onMeasure(int i2, int i3) {
        super.onMeasure(i2, i3);
        if (this.f == 0) {
            this.f = View.MeasureSpec.getSize(i2);
        }
        if (this.e == 0) {
            this.e = View.MeasureSpec.getSize(i3);
        }
    }

    public void setType(ImageType imageType) {
        this.T = imageType;
    }

    private void h() {
        if (getContext() != null) {
            this.M = n.a(1.0f);
            this.N = n.a(5.0f);
            this.O = n.a(16.0f);
        }
        this.C = new Matrix();
        this.D = new Matrix();
        this.K = new Path();
        Paint paint = new Paint(4);
        this.s = paint;
        paint.setColor(-1710619);
        this.s.setStyle(Paint.Style.STROKE);
        this.s.setStrokeWidth(2.0f);
        Paint paint2 = new Paint(4);
        this.t = paint2;
        paint2.setColor(-857348635);
        this.t.setStyle(Paint.Style.STROKE);
        this.t.setStrokeWidth(this.M);
        Paint paint3 = new Paint(4);
        this.u = paint3;
        paint3.setColor(-1305267405);
        this.u.setStyle(Paint.Style.FILL);
        this.u.setStrokeWidth(this.M);
        Paint paint4 = new Paint(4);
        this.v = paint4;
        paint4.setStrokeJoin(Paint.Join.MITER);
        this.v.setStrokeCap(Paint.Cap.SQUARE);
        this.v.setColor(-1051914);
        this.v.setStyle(Paint.Style.STROKE);
        this.v.setStrokeWidth(this.N);
    }

    public void setBitmap(Bitmap bitmap) {
        if (this.w != null) {
            this.w = null;
        }
        this.w = bitmap;
        this.y = bitmap.getWidth();
        int height = bitmap.getHeight();
        this.z = height;
        this.G = 0.0f;
        a(this.y, height);
        Matrix matrix = this.C;
        float f = this.E;
        matrix.setScale(f, f);
        this.C.invert(this.D);
    }

    private void i() {
        int i2;
        int width = getWidth();
        int height = getHeight();
        int iMin = (Math.min(width, height) * 4) / 5;
        if ((this.q == 0) | (this.r == 0)) {
            Log.d("imgedit", "CROP_ASPECTX & CROP_ASPECTY is == 0");
        }
        int i3 = this.q;
        int i4 = this.r;
        if (i3 > i4) {
            i2 = (i4 * iMin) / i3;
        } else {
            int i5 = (i3 * iMin) / i4;
            i2 = iMin;
            iMin = i5;
        }
        int i6 = (width - iMin) / 2;
        int i7 = (height - i2) / 2;
        this.J = new Rect(i6, i7, iMin + i6, i2 + i7);
    }

    private void a(int i2, int i3) {
        int i4 = this.f;
        float f = i2;
        float f2 = i4 / f;
        float f3 = i3;
        float f4 = f2 * f3;
        int i5 = this.e;
        if (f4 < i5) {
            this.E = f2;
            this.F = f / i4;
        } else {
            this.E = i5 / f3;
            this.F = f3 / i5;
        }
        forceLayout();
        ViewGroup.LayoutParams layoutParams = getLayoutParams();
        layoutParams.height = (int) (f3 * this.E);
        layoutParams.width = (int) (f * this.E);
        requestLayout();
    }

    /* JADX WARN: Removed duplicated region for block: B:19:0x004e  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void a() {
        /*
            r21 = this;
            r0 = r21
            boolean r1 = r0.H
            if (r1 == 0) goto L7
            return
        L7:
            r1 = 1
            r0.H = r1
            float r2 = r0.G
            r3 = 1119092736(0x42b40000, float:90.0)
            float r2 = r2 - r3
            r0.G = r2
            r3 = 1135869952(0x43b40000, float:360.0)
            int r3 = (r2 > r3 ? 1 : (r2 == r3 ? 0 : -1))
            if (r3 >= 0) goto L1d
            r3 = -1011613696(0xffffffffc3b40000, float:-360.0)
            int r2 = (r2 > r3 ? 1 : (r2 == r3 ? 0 : -1))
            if (r2 > 0) goto L20
        L1d:
            r2 = 0
            r0.G = r2
        L20:
            int r2 = r21.getHeight()
            int r3 = r21.getWidth()
            float r3 = (float) r3
            float r2 = (float) r2
            float r4 = r3 / r2
            float r5 = r2 * r4
            float r6 = r3 * r4
            int r7 = r0.e
            float r8 = (float) r7
            int r8 = (r6 > r8 ? 1 : (r6 == r8 ? 0 : -1))
            if (r8 <= 0) goto L42
            int r8 = r0.f
            float r8 = (float) r8
            int r8 = (r5 > r8 ? 1 : (r5 == r8 ? 0 : -1))
            if (r8 > 0) goto L42
            float r2 = (float) r7
            float r4 = r2 / r3
            goto L66
        L42:
            int r8 = r0.f
            float r9 = (float) r8
            int r9 = (r5 > r9 ? 1 : (r5 == r9 ? 0 : -1))
            if (r9 >= 0) goto L52
            float r9 = (float) r7
            int r9 = (r6 > r9 ? 1 : (r6 == r9 ? 0 : -1))
            if (r9 > 0) goto L52
        L4e:
            float r3 = (float) r8
            float r4 = r3 / r2
            goto L66
        L52:
            float r9 = (float) r7
            int r6 = (r6 > r9 ? 1 : (r6 == r9 ? 0 : -1))
            if (r6 <= 0) goto L66
            float r6 = (float) r8
            int r5 = (r5 > r6 ? 1 : (r5 == r6 ? 0 : -1))
            if (r5 <= 0) goto L66
            float r4 = (float) r7
            float r4 = r4 / r3
            float r3 = r4 * r2
            float r5 = (float) r7
            int r3 = (r3 > r5 ? 1 : (r3 == r5 ? 0 : -1))
            if (r3 <= 0) goto L66
            goto L4e
        L66:
            r9 = r4
            android.view.animation.AnimationSet r2 = new android.view.animation.AnimationSet
            r2.<init>(r1)
            r3 = 250(0xfa, double:1.235E-321)
            r2.setDuration(r3)
            android.view.animation.DecelerateInterpolator r3 = new android.view.animation.DecelerateInterpolator
            r4 = 1073741824(0x40000000, float:2.0)
            r3.<init>(r4)
            r2.setInterpolator(r3)
            r2.setFillAfter(r1)
            android.view.animation.ScaleAnimation r1 = new android.view.animation.ScaleAnimation
            r12 = 1
            r13 = 1056964608(0x3f000000, float:0.5)
            r6 = 1065353216(0x3f800000, float:1.0)
            r8 = 1065353216(0x3f800000, float:1.0)
            r10 = 1
            r11 = 1056964608(0x3f000000, float:0.5)
            r5 = r1
            r7 = r9
            r5.<init>(r6, r7, r8, r9, r10, r11, r12, r13)
            r2.addAnimation(r1)
            android.view.animation.RotateAnimation r1 = new android.view.animation.RotateAnimation
            r19 = 1
            r20 = 1056964608(0x3f000000, float:0.5)
            r15 = 0
            r16 = -1028390912(0xffffffffc2b40000, float:-90.0)
            r17 = 1
            r18 = 1056964608(0x3f000000, float:0.5)
            r14 = r1
            r14.<init>(r15, r16, r17, r18, r19, r20)
            r2.addAnimation(r1)
            com.naver.glink.android.sdk.ui.profile.image.ImageEditView$1 r1 = new com.naver.glink.android.sdk.ui.profile.image.ImageEditView$1
            r1.<init>()
            r2.setAnimationListener(r1)
            r0.startAnimation(r2)
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.naver.glink.android.sdk.ui.profile.image.ImageEditView.a():void");
    }

    public void setRotate() {
        if (((int) this.G) % Opcodes.GETFIELD != 0) {
            a(this.z, this.y);
        } else {
            a(this.y, this.z);
        }
        getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.naver.glink.android.sdk.ui.profile.image.ImageEditView.2
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                ImageEditView.this.getViewTreeObserver().removeGlobalOnLayoutListener(this);
                ImageEditView.this.j();
                ImageEditView.this.setAnimation(null);
                ImageEditView.this.invalidate();
                ImageEditView.this.H = false;
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void j() {
        Matrix matrix = this.C;
        if (matrix == null) {
            this.C = new Matrix();
        } else {
            matrix.reset();
        }
        float width = getWidth() / 2.0f;
        float height = getHeight() / 2.0f;
        this.C.postTranslate(width - (this.y / 2.0f), height - (this.z / 2.0f));
        Matrix matrix2 = this.C;
        float f = this.E;
        matrix2.postScale(f, f, width, height);
        this.C.postRotate(this.G, width, height);
        Matrix matrix3 = this.D;
        if (matrix3 == null) {
            this.D = new Matrix();
        } else {
            matrix3.reset();
        }
        this.C.invert(this.D);
    }

    @Override // android.widget.ImageView, android.view.View
    protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
        canvas.save();
        canvas.concat(this.C);
        Bitmap bitmap = this.x;
        if (bitmap != null && !bitmap.isRecycled()) {
            canvas.drawBitmap(this.x, 0.0f, 0.0f, (Paint) null);
        } else {
            Bitmap bitmap2 = this.w;
            if (bitmap2 != null && !bitmap2.isRecycled()) {
                canvas.drawBitmap(this.w, 0.0f, 0.0f, (Paint) null);
            }
        }
        canvas.restore();
        a(canvas);
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.profile.image.ImageEditView$4, reason: invalid class name */
    static /* synthetic */ class AnonymousClass4 {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final /* synthetic */ int[] f437a;

        static {
            int[] iArr = new int[ImageType.values().length];
            f437a = iArr;
            try {
                iArr[ImageType.DEFAULT.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                f437a[ImageType.ROUND.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
        }
    }

    private void a(Canvas canvas) {
        int i2 = AnonymousClass4.f437a[this.T.ordinal()];
        if (i2 == 1) {
            a(canvas, this.T);
        } else {
            if (i2 != 2) {
                return;
            }
            a(canvas, this.T);
            b(canvas);
        }
    }

    private void a(Canvas canvas, ImageType imageType) {
        if (this.n != 3001) {
            return;
        }
        this.P.eraseColor(0);
        this.Q.drawColor(1275068416);
        canvas.drawBitmap(this.P, 0.0f, 0.0f, (Paint) null);
        Rect rect = new Rect(this.J.left, this.J.top, this.J.right, this.J.bottom);
        this.U = rect;
        canvas.drawRect(rect, this.s);
        int i2 = this.U.top;
        int i3 = this.U.left;
        int i4 = this.U.right;
        int i5 = this.U.bottom;
        if (!this.I) {
            int i6 = (int) ((this.U.right - this.U.left) / 3.0f);
            int i7 = (int) ((this.U.bottom - this.U.top) / 3.0f);
            int i8 = i2 + i7;
            float f = i3;
            float f2 = i8;
            float f3 = i4;
            canvas.drawLine(f, f2, f3, f2, this.t);
            float f4 = i8 + i7;
            canvas.drawLine(f, f4, f3, f4, this.t);
            int i9 = i3 + i6;
            float f5 = i9;
            float f6 = i2;
            float f7 = i5;
            canvas.drawLine(f5, f6, f5, f7, this.t);
            float f8 = i9 + i6;
            canvas.drawLine(f8, f6, f8, f7, this.t);
        }
        int i10 = (int) (this.N / 2.0f);
        int i11 = i3 - i10;
        int i12 = i2 - i10;
        int i13 = i5 + i10;
        int i14 = i4 + i10;
        this.K.reset();
        int i15 = this.O;
        float f9 = i11;
        float f10 = i12 + i15;
        this.K.moveTo(f9, f10);
        float f11 = i12;
        this.K.lineTo(f9, f11);
        float f12 = i11 + i15;
        this.K.lineTo(f12, f11);
        float f13 = i13 - i15;
        this.K.moveTo(f9, f13);
        float f14 = i13;
        this.K.lineTo(f9, f14);
        this.K.lineTo(f12, f14);
        float f15 = i14 - i15;
        this.K.moveTo(f15, f11);
        float f16 = i14;
        this.K.lineTo(f16, f11);
        this.K.lineTo(f16, f10);
        this.K.moveTo(f16, f13);
        this.K.lineTo(f16, f14);
        this.K.lineTo(f15, f14);
        canvas.drawPath(this.K, this.v);
    }

    private void b(Canvas canvas) {
        if (this.n != 3001) {
            return;
        }
        int i2 = this.J.top;
        int i3 = this.J.left;
        int i4 = this.J.right - i3;
        int i5 = this.J.bottom - i2;
        Bitmap bitmapCreateBitmap = Bitmap.createBitmap(i4, i5, Bitmap.Config.ARGB_8888);
        Canvas canvas2 = new Canvas(bitmapCreateBitmap);
        Paint paint = new Paint();
        paint.setStyle(Paint.Style.FILL);
        paint.setColor(-1442840576);
        canvas2.drawRect(0.0f, 0.0f, i4, i5, paint);
        Paint paint2 = new Paint();
        paint2.setAntiAlias(true);
        paint2.setColor(-1);
        paint2.setFilterBitmap(false);
        paint2.setXfermode(new PorterDuffXfermode(PorterDuff.Mode.DST_OUT));
        float f = i4 / 2;
        canvas2.drawCircle(f, i5 / 2, f, paint2);
        canvas.drawBitmap(bitmapCreateBitmap, i3, i2, (Paint) null);
    }

    public Bitmap getMergedBitmap() {
        Matrix matrix = new Matrix();
        int i2 = this.y;
        int i3 = this.z;
        float f = this.G;
        if (f % 360.0f != 0.0f) {
            matrix.setRotate(f, i2 / 2.0f, i3 / 2.0f);
            if (this.G % 180.0f != 0.0f) {
                matrix.postTranslate((int) ((this.z - this.y) / 2.0f), -r1);
                i2 = this.z;
                i3 = this.y;
            }
        }
        if (i3 == 0 || i2 == 0) {
            return null;
        }
        Bitmap bitmapCreateBitmap = Bitmap.createBitmap(i2, i3, Bitmap.Config.ARGB_8888);
        a(new Canvas(bitmapCreateBitmap), matrix);
        return bitmapCreateBitmap;
    }

    private void a(Canvas canvas, Matrix matrix) {
        Bitmap bitmap = this.w;
        if (bitmap == null || bitmap.isRecycled()) {
            return;
        }
        canvas.concat(matrix);
        canvas.drawBitmap(this.w, 0.0f, 0.0f, (Paint) null);
    }

    public void b() {
        RectF rectF = new RectF(this.J);
        Matrix matrix = new Matrix();
        matrix.setRotate(-this.G, getWidth() / 2.0f, getWidth() / 2.0f);
        float f = this.F;
        matrix.setScale(f, f);
        matrix.mapRect(rectF);
        a((int) rectF.left, (int) rectF.top, (int) rectF.right, (int) rectF.bottom);
        setEditMode(2000);
    }

    private void a(int i2, int i3, int i4, int i5) {
        int i6 = i2 < i4 ? i2 : i4;
        int i7 = i3 < i5 ? i3 : i5;
        int iAbs = Math.abs(i4 - i2);
        int iAbs2 = Math.abs(i5 - i3);
        Bitmap mergedBitmap = getMergedBitmap();
        if (mergedBitmap == null) {
            return;
        }
        int width = mergedBitmap.getWidth();
        int height = mergedBitmap.getHeight();
        if (i6 + iAbs > width) {
            iAbs = width - i6;
        }
        if (i7 + iAbs2 > height) {
            iAbs2 = height - i7;
        }
        a(Bitmap.createBitmap(mergedBitmap, i6, i7, iAbs, iAbs2));
        this.L = true;
    }

    private void a(Bitmap bitmap) {
        int i2 = AnonymousClass4.f437a[this.T.ordinal()];
        if (i2 == 1) {
            setBitmap(bitmap);
        } else {
            if (i2 != 2) {
                return;
            }
            setBitmap(bitmap);
            setRoundEffectedBitmap(bitmap);
        }
    }

    private void setRoundEffectedBitmap(Bitmap bitmap) {
        this.x = Bitmap.createBitmap(bitmap.getWidth(), bitmap.getHeight(), Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(this.x);
        canvas.drawBitmap(bitmap, 0.0f, 0.0f, (Paint) null);
        c(canvas);
    }

    private void c(Canvas canvas) {
        Bitmap bitmapCreateBitmap = Bitmap.createBitmap(canvas.getWidth(), canvas.getHeight(), Bitmap.Config.ARGB_8888);
        Canvas canvas2 = new Canvas(bitmapCreateBitmap);
        canvas2.drawColor(ViewCompat.MEASURED_SIZE_MASK);
        Paint paint = new Paint();
        paint.setStyle(Paint.Style.FILL);
        paint.setAntiAlias(true);
        paint.setColor(-1);
        paint.setFilterBitmap(false);
        canvas2.drawCircle(canvas.getWidth() / 2, canvas.getHeight() / 2, canvas.getWidth() / 2, paint);
        Paint paint2 = new Paint();
        paint2.setXfermode(new PorterDuffXfermode(PorterDuff.Mode.DST_IN));
        canvas.drawBitmap(bitmapCreateBitmap, 0.0f, 0.0f, paint2);
    }

    public void c() {
        if (ImageType.ROUND.equals(this.T)) {
            setRoundEffectedBitmap(this.w);
        }
    }

    public boolean d() {
        return this.G != 0.0f || this.L;
    }

    public void e() {
        this.L = false;
    }

    /* JADX WARN: Removed duplicated region for block: B:41:0x011d  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void b(int r18, int r19) {
        /*
            Method dump skipped, instruction units count: 295
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.naver.glink.android.sdk.ui.profile.image.ImageEditView.b(int, int):void");
    }

    private void a(int i2, int i3, int i4, int i5, int i6) {
        int i7 = this.J.right + i4;
        int i8 = this.J.left + i2;
        int i9 = 0;
        if (i7 - i8 < this.o) {
            if (i2 > 0) {
                i2 = 0;
            }
            if (i4 < 0) {
                i4 = 0;
            }
        }
        int i10 = this.J.bottom + i5;
        int i11 = this.J.top + i3;
        if (i10 - i11 < this.p) {
            if (i5 < 0) {
                i5 = 0;
            }
            if (i3 > 0) {
                i3 = 0;
            }
        }
        if (i8 < 0) {
            if (i6 == 7) {
                Log.d("imgedit", "move => 왼쪽으로 붙은경우 7방향 크롭은 처리하면 안됨.");
                i2 = 0;
                i3 = 0;
            } else if (i6 == 1) {
                Log.d("imgedit", "move => 왼쪽으로 붙은경우 1방향 크롭은 처리하면 안됨.");
                i2 = 0;
                i4 = 0;
                i5 = 0;
            } else {
                i2 = 0;
            }
            i4 = 0;
        }
        if (i7 > getWidth()) {
            if (i6 == 9) {
                Log.d("imgedit", "move => 오른쪽으로 붙은경우 9방향 크롭은 처리하면 안됨.");
                i2 = 0;
                i3 = 0;
            } else if (i6 == 3) {
                Log.d("imgedit", "move => 오른쪽으로 붙은경우 9방향 크롭은 처리하면 안됨.");
                i2 = 0;
                i4 = 0;
                i5 = 0;
            } else {
                i2 = 0;
            }
            i4 = 0;
        }
        if (i10 > getHeight()) {
            if (i6 == 1) {
                Log.d("imgedit", "move => 아래쪽으로 붙은경우 1방향 크롭은 처리하면 안됨.");
                i2 = 0;
            } else {
                if (i6 == 3) {
                    Log.d("imgedit", "move => 아래쪽으로 붙은경우 3방향 크롭은 처리하면 안됨.");
                    i3 = 0;
                    i4 = 0;
                }
                i5 = 0;
            }
            i3 = 0;
            i5 = 0;
        }
        if (i11 < 0) {
            if (i6 == 7) {
                Log.d("yang", "move => 위쪽으로 붙은경우 9방향 크롭은 처리하면 안됨.");
            } else if (i6 == 9) {
                Log.d("yang", "move => 위쪽으로 붙은경우 9방향 크롭은 처리하면 안됨.");
                i9 = i2;
                i3 = 0;
                i4 = 0;
                i5 = 0;
            } else {
                i9 = i2;
            }
            i3 = 0;
            i5 = 0;
        } else {
            i9 = i2;
        }
        this.J.left += i9;
        this.J.top += i3;
        this.J.right += i4;
        this.J.bottom += i5;
    }

    public void setCropRectAspects(int i2, int i3) {
        this.q = i2;
        this.r = i3;
        this.o = i2 < i3 ? 200 : (i2 * 200) / i3;
        this.p = i2 <= i3 ? (i3 * 200) / i2 : 200;
    }

    public boolean f() {
        Bitmap bitmap = this.w;
        return bitmap != null && !bitmap.isRecycled() && this.w.getWidth() >= 50 && this.w.getHeight() >= 50;
    }

    public void setEditMode(final int i2) {
        if (i2 == 3001) {
            Bitmap bitmap = this.P;
            if (bitmap != null) {
                bitmap.recycle();
            }
            Bitmap bitmap2 = this.x;
            if (bitmap2 != null) {
                bitmap2.recycle();
            }
            this.P = Bitmap.createBitmap(getWidth(), getHeight(), Bitmap.Config.ARGB_8888);
            this.Q = new Canvas(this.P);
            this.n = i2;
            i();
            startAnimation(new a());
            return;
        }
        if (this.n == 3001) {
            b bVar = new b();
            bVar.setAnimationListener(new Animation.AnimationListener() { // from class: com.naver.glink.android.sdk.ui.profile.image.ImageEditView.3
                @Override // android.view.animation.Animation.AnimationListener
                public void onAnimationRepeat(Animation animation) {
                }

                @Override // android.view.animation.Animation.AnimationListener
                public void onAnimationStart(Animation animation) {
                    ImageEditView.this.I = true;
                }

                @Override // android.view.animation.Animation.AnimationListener
                public void onAnimationEnd(Animation animation) {
                    ImageEditView.this.n = i2;
                    ImageEditView.this.invalidate();
                    ImageEditView.this.I = false;
                }
            });
            startAnimation(bVar);
            return;
        }
        this.n = i2;
    }

    public int getEditMode() {
        return this.n;
    }

    @Override // android.view.View
    public boolean onTouchEvent(MotionEvent motionEvent) {
        int action = motionEvent.getAction();
        float[] fArr = {motionEvent.getX(), motionEvent.getY()};
        int i2 = (int) fArr[0];
        int i3 = (int) fArr[1];
        this.D.mapPoints(fArr);
        if (action != 0) {
            if (action == 1) {
                this.S = false;
                this.R = false;
            } else if (action == 2) {
                if (this.n == 3001) {
                    b(i2, i3);
                }
                this.A = i2;
                this.B = i3;
            }
        } else if (this.J != null) {
            boolean zC = c(i2, i3);
            this.R = zC;
            this.S = !zC;
            this.A = i2;
            this.B = i3;
        }
        invalidate();
        return true;
    }

    private boolean c(int i2, int i3) {
        return (i2 > this.J.left + 50 && i2 < this.J.right + (-50)) && (i3 > this.J.top + 50 && i3 < this.J.bottom + (-50));
    }

    private class a extends Animation {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        int f438a;
        int b;
        int c;
        int d;

        public a() {
            this.f438a = ImageEditView.this.J.left;
            this.b = ImageEditView.this.J.top;
            this.c = ImageEditView.this.J.right;
            this.d = ImageEditView.this.J.bottom;
            setInterpolator(new DecelerateInterpolator(1.0f));
            setDuration(250L);
        }

        @Override // android.view.animation.Animation
        protected void applyTransformation(float f, Transformation transformation) {
            float f2 = 1.0f - f;
            ImageEditView.this.J.left = (int) (this.f438a * f);
            ImageEditView.this.J.top = (int) (this.b * f);
            ImageEditView.this.J.right = (int) (this.c + (this.f438a * f2));
            ImageEditView.this.J.bottom = (int) (this.d + (this.b * f2));
            ImageEditView.this.s.setAlpha((int) (f * 255.0f));
            ImageEditView.this.invalidate();
        }
    }

    private class b extends Animation {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        int f439a;
        int b;
        int c;
        int d;

        public b() {
            this.f439a = ImageEditView.this.J.left;
            this.b = ImageEditView.this.J.top;
            this.c = ImageEditView.this.J.right;
            this.d = ImageEditView.this.J.bottom;
            setInterpolator(new DecelerateInterpolator(2.0f));
            setDuration(100L);
        }

        @Override // android.view.animation.Animation
        protected void applyTransformation(float f, Transformation transformation) {
            float f2 = 1.0f - f;
            if (this.f439a > 0) {
                ImageEditView.this.J.left = (int) (this.f439a * f2);
            }
            if (this.b > 0) {
                ImageEditView.this.J.top = (int) (this.b * f2);
            }
            if (this.c < ImageEditView.this.getWidth()) {
                ImageEditView.this.J.right = (int) (this.c + ((r0 - r2) * f));
            }
            if (this.d < ImageEditView.this.getHeight()) {
                ImageEditView.this.J.bottom = (int) (this.d + ((r0 - r2) * f));
            }
            ImageEditView.this.s.setAlpha((int) (f2 * 255.0f));
            ImageEditView.this.invalidate();
        }
    }

    public void g() {
        Bitmap bitmap;
        Bitmap bitmap2 = this.w;
        if (bitmap2 != null && !bitmap2.isRecycled()) {
            this.w.recycle();
        }
        Drawable drawable = getDrawable();
        if (drawable == null || !(drawable instanceof BitmapDrawable) || (bitmap = ((BitmapDrawable) drawable).getBitmap()) == null) {
            return;
        }
        bitmap.recycle();
    }

    public enum ImageType {
        DEFAULT("default", 1, 1),
        ROUND("round", 1, 1);

        private int aspectX;
        private int aspectY;
        private String type;

        ImageType(String str, int i, int i2) {
            this.type = str;
            this.aspectX = i;
            this.aspectY = i2;
        }

        public String getType() {
            return this.type;
        }

        public int getAspectX() {
            return this.aspectX;
        }

        public int getAspectY() {
            return this.aspectY;
        }

        public static ImageType findImageType(String str) {
            for (ImageType imageType : values()) {
                if (imageType.getType().equals(str)) {
                    return imageType;
                }
            }
            return DEFAULT;
        }
    }
}
