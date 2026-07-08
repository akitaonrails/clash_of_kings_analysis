package uk.co.senab.photoview.c;

import android.content.Context;
import android.widget.Scroller;

/* JADX INFO: compiled from: PreGingerScroller.java */
/* JADX INFO: loaded from: classes7.dex */
public class c extends d {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private final Scroller f673a;

    public c(Context context) {
        this.f673a = new Scroller(context);
    }

    @Override // uk.co.senab.photoview.c.d
    public boolean a() {
        return this.f673a.computeScrollOffset();
    }

    @Override // uk.co.senab.photoview.c.d
    public void a(int i, int i2, int i3, int i4, int i5, int i6, int i7, int i8, int i9, int i10) {
        this.f673a.fling(i, i2, i3, i4, i5, i6, i7, i8);
    }

    @Override // uk.co.senab.photoview.c.d
    public void a(boolean z) {
        this.f673a.forceFinished(z);
    }

    @Override // uk.co.senab.photoview.c.d
    public boolean b() {
        return this.f673a.isFinished();
    }

    @Override // uk.co.senab.photoview.c.d
    public int c() {
        return this.f673a.getCurrX();
    }

    @Override // uk.co.senab.photoview.c.d
    public int d() {
        return this.f673a.getCurrY();
    }
}
