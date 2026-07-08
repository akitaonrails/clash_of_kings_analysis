package uk.co.senab.photoview;

import android.graphics.RectF;
import android.view.GestureDetector;
import android.view.MotionEvent;
import android.widget.ImageView;

/* JADX INFO: compiled from: DefaultOnDoubleTapListener.java */
/* JADX INFO: loaded from: classes7.dex */
public class b implements GestureDetector.OnDoubleTapListener {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private d f669a;

    @Override // android.view.GestureDetector.OnDoubleTapListener
    public boolean onDoubleTapEvent(MotionEvent motionEvent) {
        return false;
    }

    public b(d dVar) {
        a(dVar);
    }

    public void a(d dVar) {
        this.f669a = dVar;
    }

    @Override // android.view.GestureDetector.OnDoubleTapListener
    public boolean onSingleTapConfirmed(MotionEvent motionEvent) {
        RectF displayRect;
        d dVar = this.f669a;
        if (dVar == null) {
            return false;
        }
        ImageView imageViewC = dVar.c();
        if (this.f669a.getOnPhotoTapListener() != null && (displayRect = this.f669a.getDisplayRect()) != null) {
            float x = motionEvent.getX();
            float y = motionEvent.getY();
            if (displayRect.contains(x, y)) {
                this.f669a.getOnPhotoTapListener().a(imageViewC, (x - displayRect.left) / displayRect.width(), (y - displayRect.top) / displayRect.height());
                return true;
            }
        }
        if (this.f669a.getOnViewTapListener() != null) {
            this.f669a.getOnViewTapListener().a(imageViewC, motionEvent.getX(), motionEvent.getY());
        }
        return false;
    }

    @Override // android.view.GestureDetector.OnDoubleTapListener
    public boolean onDoubleTap(MotionEvent motionEvent) {
        d dVar = this.f669a;
        if (dVar == null) {
            return false;
        }
        try {
            float scale = dVar.getScale();
            float x = motionEvent.getX();
            float y = motionEvent.getY();
            if (scale < this.f669a.getMediumScale()) {
                d dVar2 = this.f669a;
                dVar2.setScale(dVar2.getMediumScale(), x, y, true);
            } else if (scale >= this.f669a.getMediumScale() && scale < this.f669a.getMaximumScale()) {
                d dVar3 = this.f669a;
                dVar3.setScale(dVar3.getMaximumScale(), x, y, true);
            } else {
                d dVar4 = this.f669a;
                dVar4.setScale(dVar4.getMinimumScale(), x, y, true);
            }
        } catch (ArrayIndexOutOfBoundsException unused) {
        }
        return true;
    }
}
