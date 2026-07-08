package uk.co.senab.photoview.c;

import android.content.Context;
import android.widget.OverScroller;

/* JADX INFO: compiled from: GingerScroller.java */
/* JADX INFO: loaded from: classes7.dex */
public class a extends d {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    protected final OverScroller f672a;
    private boolean b = false;

    public a(Context context) {
        this.f672a = new OverScroller(context);
    }

    @Override // uk.co.senab.photoview.c.d
    public boolean a() {
        if (this.b) {
            this.f672a.computeScrollOffset();
            this.b = false;
        }
        return this.f672a.computeScrollOffset();
    }

    @Override // uk.co.senab.photoview.c.d
    public void a(int i, int i2, int i3, int i4, int i5, int i6, int i7, int i8, int i9, int i10) {
        this.f672a.fling(i, i2, i3, i4, i5, i6, i7, i8, i9, i10);
    }

    @Override // uk.co.senab.photoview.c.d
    public void a(boolean z) {
        this.f672a.forceFinished(z);
    }

    @Override // uk.co.senab.photoview.c.d
    public boolean b() {
        return this.f672a.isFinished();
    }

    @Override // uk.co.senab.photoview.c.d
    public int c() {
        return this.f672a.getCurrX();
    }

    @Override // uk.co.senab.photoview.c.d
    public int d() {
        return this.f672a.getCurrY();
    }
}
