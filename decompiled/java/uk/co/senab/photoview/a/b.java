package uk.co.senab.photoview.a;

import android.content.Context;
import android.view.MotionEvent;

/* JADX INFO: compiled from: EclairGestureDetector.java */
/* JADX INFO: loaded from: classes7.dex */
public class b extends a {
    private static final int f = -1;
    private int g;
    private int h;

    public b(Context context) {
        super(context);
        this.g = -1;
        this.h = 0;
    }

    @Override // uk.co.senab.photoview.a.a
    float a(MotionEvent motionEvent) {
        try {
            return motionEvent.getX(this.h);
        } catch (Exception unused) {
            return motionEvent.getX();
        }
    }

    @Override // uk.co.senab.photoview.a.a
    float b(MotionEvent motionEvent) {
        try {
            return motionEvent.getY(this.h);
        } catch (Exception unused) {
            return motionEvent.getY();
        }
    }

    @Override // uk.co.senab.photoview.a.a, uk.co.senab.photoview.a.d
    public boolean c(MotionEvent motionEvent) {
        int action = motionEvent.getAction() & 255;
        if (action != 0) {
            if (action == 1 || action == 3) {
                this.g = -1;
            } else if (action == 6) {
                int iA = uk.co.senab.photoview.a.a(motionEvent.getAction());
                if (motionEvent.getPointerId(iA) == this.g) {
                    int i = iA != 0 ? 0 : 1;
                    this.g = motionEvent.getPointerId(i);
                    this.d = motionEvent.getX(i);
                    this.e = motionEvent.getY(i);
                }
            }
        } else {
            this.g = motionEvent.getPointerId(0);
        }
        int i2 = this.g;
        this.h = motionEvent.findPointerIndex(i2 != -1 ? i2 : 0);
        return super.c(motionEvent);
    }
}
