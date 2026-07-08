package uk.co.senab.photoview.a;

import android.content.Context;
import android.view.MotionEvent;
import android.view.VelocityTracker;
import android.view.ViewConfiguration;

/* JADX INFO: compiled from: CupcakeGestureDetector.java */
/* JADX INFO: loaded from: classes7.dex */
public class a implements d {
    private static final String f = "CupcakeGestureDetector";

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    final float f667a;
    final float b;
    protected e c;
    float d;
    float e;
    private VelocityTracker g;
    private boolean h;

    @Override // uk.co.senab.photoview.a.d
    public boolean a() {
        return false;
    }

    public a(Context context) {
        ViewConfiguration viewConfiguration = ViewConfiguration.get(context);
        this.b = viewConfiguration.getScaledMinimumFlingVelocity();
        this.f667a = viewConfiguration.getScaledTouchSlop();
    }

    @Override // uk.co.senab.photoview.a.d
    public void a(e eVar) {
        this.c = eVar;
    }

    float a(MotionEvent motionEvent) {
        return motionEvent.getX();
    }

    float b(MotionEvent motionEvent) {
        return motionEvent.getY();
    }

    @Override // uk.co.senab.photoview.a.d
    public boolean b() {
        return this.h;
    }

    @Override // uk.co.senab.photoview.a.d
    public boolean c(MotionEvent motionEvent) {
        VelocityTracker velocityTracker;
        int action = motionEvent.getAction();
        if (action == 0) {
            VelocityTracker velocityTrackerObtain = VelocityTracker.obtain();
            this.g = velocityTrackerObtain;
            if (velocityTrackerObtain != null) {
                velocityTrackerObtain.addMovement(motionEvent);
            } else {
                uk.co.senab.photoview.b.a.a().c(f, "Velocity tracker is null");
            }
            this.d = a(motionEvent);
            this.e = b(motionEvent);
            this.h = false;
        } else if (action == 1) {
            if (this.h && this.g != null) {
                this.d = a(motionEvent);
                this.e = b(motionEvent);
                this.g.addMovement(motionEvent);
                this.g.computeCurrentVelocity(1000);
                float xVelocity = this.g.getXVelocity();
                float yVelocity = this.g.getYVelocity();
                if (Math.max(Math.abs(xVelocity), Math.abs(yVelocity)) >= this.b) {
                    this.c.a(this.d, this.e, -xVelocity, -yVelocity);
                }
            }
            VelocityTracker velocityTracker2 = this.g;
            if (velocityTracker2 != null) {
                velocityTracker2.recycle();
                this.g = null;
            }
        } else if (action == 2) {
            float fA = a(motionEvent);
            float fB = b(motionEvent);
            float f2 = fA - this.d;
            float f3 = fB - this.e;
            if (!this.h) {
                this.h = Math.sqrt((double) ((f2 * f2) + (f3 * f3))) >= ((double) this.f667a);
            }
            if (this.h) {
                this.c.a(f2, f3);
                this.d = fA;
                this.e = fB;
                VelocityTracker velocityTracker3 = this.g;
                if (velocityTracker3 != null) {
                    velocityTracker3.addMovement(motionEvent);
                }
            }
        } else if (action == 3 && (velocityTracker = this.g) != null) {
            velocityTracker.recycle();
            this.g = null;
        }
        return true;
    }
}
