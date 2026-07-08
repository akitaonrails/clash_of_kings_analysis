package uk.co.senab.photoview;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.Matrix;
import android.graphics.RectF;
import android.graphics.drawable.Drawable;
import android.net.Uri;
import android.util.AttributeSet;
import android.view.GestureDetector;
import android.view.View;
import android.widget.ImageView;
import uk.co.senab.photoview.d;

/* JADX INFO: loaded from: classes7.dex */
public class PhotoView extends ImageView implements c {
    private d e;
    private ImageView.ScaleType f;

    public PhotoView(Context context) {
        this(context, null);
    }

    public PhotoView(Context context, AttributeSet attributeSet) {
        this(context, attributeSet, 0);
    }

    public PhotoView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        super.setScaleType(ImageView.ScaleType.MATRIX);
        b();
    }

    protected void b() {
        d dVar = this.e;
        if (dVar == null || dVar.c() == null) {
            this.e = new d(this);
        }
        ImageView.ScaleType scaleType = this.f;
        if (scaleType != null) {
            setScaleType(scaleType);
            this.f = null;
        }
    }

    @Override // uk.co.senab.photoview.c
    public void setPhotoViewRotation(float f) {
        this.e.setRotationTo(f);
    }

    @Override // uk.co.senab.photoview.c
    public void setRotationTo(float f) {
        this.e.setRotationTo(f);
    }

    @Override // uk.co.senab.photoview.c
    public void setRotationBy(float f) {
        this.e.setRotationBy(f);
    }

    @Override // uk.co.senab.photoview.c
    public boolean a() {
        return this.e.a();
    }

    @Override // uk.co.senab.photoview.c
    public RectF getDisplayRect() {
        return this.e.getDisplayRect();
    }

    @Override // uk.co.senab.photoview.c
    public Matrix getDisplayMatrix() {
        return this.e.getDisplayMatrix();
    }

    @Override // uk.co.senab.photoview.c
    public boolean a(Matrix matrix) {
        return this.e.a(matrix);
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public float getMinScale() {
        return getMinimumScale();
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public void setMinScale(float f) {
        setMinimumScale(f);
    }

    @Override // uk.co.senab.photoview.c
    public float getMinimumScale() {
        return this.e.getMinimumScale();
    }

    @Override // uk.co.senab.photoview.c
    public void setMinimumScale(float f) {
        this.e.setMinimumScale(f);
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public float getMidScale() {
        return getMediumScale();
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public void setMidScale(float f) {
        setMediumScale(f);
    }

    @Override // uk.co.senab.photoview.c
    public float getMediumScale() {
        return this.e.getMediumScale();
    }

    @Override // uk.co.senab.photoview.c
    public void setMediumScale(float f) {
        this.e.setMediumScale(f);
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public float getMaxScale() {
        return getMaximumScale();
    }

    @Override // uk.co.senab.photoview.c
    @Deprecated
    public void setMaxScale(float f) {
        setMaximumScale(f);
    }

    @Override // uk.co.senab.photoview.c
    public float getMaximumScale() {
        return this.e.getMaximumScale();
    }

    @Override // uk.co.senab.photoview.c
    public void setMaximumScale(float f) {
        this.e.setMaximumScale(f);
    }

    @Override // uk.co.senab.photoview.c
    public float getScale() {
        return this.e.getScale();
    }

    @Override // uk.co.senab.photoview.c
    public void setScale(float f) {
        this.e.setScale(f);
    }

    @Override // android.widget.ImageView, uk.co.senab.photoview.c
    public ImageView.ScaleType getScaleType() {
        return this.e.getScaleType();
    }

    @Override // android.widget.ImageView, uk.co.senab.photoview.c
    public void setScaleType(ImageView.ScaleType scaleType) {
        d dVar = this.e;
        if (dVar != null) {
            dVar.setScaleType(scaleType);
        } else {
            this.f = scaleType;
        }
    }

    @Override // uk.co.senab.photoview.c
    public void setAllowParentInterceptOnEdge(boolean z) {
        this.e.setAllowParentInterceptOnEdge(z);
    }

    @Override // uk.co.senab.photoview.c
    public void setScaleLevels(float f, float f2, float f3) {
        this.e.setScaleLevels(f, f2, f3);
    }

    @Override // android.widget.ImageView
    public void setImageDrawable(Drawable drawable) {
        super.setImageDrawable(drawable);
        d dVar = this.e;
        if (dVar != null) {
            dVar.d();
        }
    }

    @Override // android.widget.ImageView
    public void setImageResource(int i) {
        super.setImageResource(i);
        d dVar = this.e;
        if (dVar != null) {
            dVar.d();
        }
    }

    @Override // android.widget.ImageView
    public void setImageURI(Uri uri) {
        super.setImageURI(uri);
        d dVar = this.e;
        if (dVar != null) {
            dVar.d();
        }
    }

    @Override // uk.co.senab.photoview.c
    public void setOnMatrixChangeListener(d.c cVar) {
        this.e.setOnMatrixChangeListener(cVar);
    }

    @Override // android.view.View, uk.co.senab.photoview.c
    public void setOnLongClickListener(View.OnLongClickListener onLongClickListener) {
        this.e.setOnLongClickListener(onLongClickListener);
    }

    @Override // uk.co.senab.photoview.c
    public d.InterfaceC0165d getOnPhotoTapListener() {
        return this.e.getOnPhotoTapListener();
    }

    @Override // uk.co.senab.photoview.c
    public void setOnPhotoTapListener(d.InterfaceC0165d interfaceC0165d) {
        this.e.setOnPhotoTapListener(interfaceC0165d);
    }

    @Override // uk.co.senab.photoview.c
    public d.f getOnViewTapListener() {
        return this.e.getOnViewTapListener();
    }

    @Override // uk.co.senab.photoview.c
    public void setOnViewTapListener(d.f fVar) {
        this.e.setOnViewTapListener(fVar);
    }

    @Override // uk.co.senab.photoview.c
    public void setScale(float f, boolean z) {
        this.e.setScale(f, z);
    }

    @Override // uk.co.senab.photoview.c
    public void setScale(float f, float f2, float f3, boolean z) {
        this.e.setScale(f, f2, f3, z);
    }

    @Override // uk.co.senab.photoview.c
    public void setZoomable(boolean z) {
        this.e.setZoomable(z);
    }

    @Override // uk.co.senab.photoview.c
    public Bitmap getVisibleRectangleBitmap() {
        return this.e.getVisibleRectangleBitmap();
    }

    @Override // uk.co.senab.photoview.c
    public void setZoomTransitionDuration(int i) {
        this.e.setZoomTransitionDuration(i);
    }

    @Override // uk.co.senab.photoview.c
    public c getIPhotoViewImplementation() {
        return this.e;
    }

    @Override // uk.co.senab.photoview.c
    public void setOnDoubleTapListener(GestureDetector.OnDoubleTapListener onDoubleTapListener) {
        this.e.setOnDoubleTapListener(onDoubleTapListener);
    }

    @Override // uk.co.senab.photoview.c
    public void setOnScaleChangeListener(d.e eVar) {
        this.e.setOnScaleChangeListener(eVar);
    }

    @Override // android.widget.ImageView, android.view.View
    protected void onDetachedFromWindow() {
        this.e.b();
        super.onDetachedFromWindow();
    }

    @Override // android.widget.ImageView, android.view.View
    protected void onAttachedToWindow() {
        b();
        super.onAttachedToWindow();
    }
}
