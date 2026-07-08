package com.naver.glink.android.sdk.ui.b;

import android.graphics.Point;
import android.os.Environment;
import com.naver.glink.android.sdk.d;
import java.io.File;
import java.text.SimpleDateFormat;
import java.util.Date;

/* JADX INFO: compiled from: RecordInfo.java */
/* JADX INFO: loaded from: classes5.dex */
public class a {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final int f300a = 360;
    public static final int b = 480;
    public static final int c = 720;
    public static final int d = 900000;
    public static final int e = 2200000;
    public static final int f = 4000000;
    public static int g = 480;
    public static int h = 2200000;
    public static int i = 30;
    private int j;
    private int k = i;
    private int l;
    private String m;

    public a(int i2, int i3) {
        this.j = i2;
        a(i2, i3);
        if (i2 != 480 && i2 != 720 && i2 != 360) {
            f();
        } else {
            if (i3 == 900000 || i3 == 2200000 || i3 == 4000000) {
                return;
            }
            f();
        }
    }

    private void f() {
        int i2 = g;
        this.j = i2;
        this.k = i;
        a(i2, h);
    }

    private void a(int i2, int i3) {
        if (i2 == 720) {
            this.l = i3;
            return;
        }
        if (i2 == 480) {
            this.l = (int) (i3 * 0.7f);
        } else if (i2 == 360) {
            this.l = (int) (i3 * 0.5f);
        } else {
            this.l = (int) (i3 * 0.7f);
        }
    }

    public int a() {
        return this.j;
    }

    public int b() {
        return this.k;
    }

    public int c() {
        return this.l;
    }

    public Point d() {
        double d2;
        double d3;
        Point point = new Point();
        boolean zB = com.naver.glink.android.sdk.c.b();
        Point pointA = d.a();
        if (pointA == null) {
            return null;
        }
        if (zB) {
            d2 = (((double) this.j) / ((double) pointA.y)) * ((double) pointA.x);
            d3 = this.j;
        } else {
            int i2 = this.j;
            d2 = i2;
            d3 = ((double) pointA.y) * (((double) i2) / ((double) pointA.x));
        }
        point.x = (int) d2;
        point.y = (int) d3;
        if (point.x % 16 != 0) {
            point.x = ((point.x / 16) + 1) * 16;
        }
        if (point.y % 16 != 0) {
            point.y = ((point.y / 16) + 1) * 16;
        }
        return point;
    }

    public String e() {
        if (this.m == null) {
            File externalStoragePublicDirectory = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES);
            if (!externalStoragePublicDirectory.exists()) {
                externalStoragePublicDirectory.mkdir();
            }
            this.m = externalStoragePublicDirectory + g();
        }
        return this.m;
    }

    private String g() {
        return "/NCR_" + a(System.currentTimeMillis()) + ".mp4";
    }

    private String a(long j) {
        return new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date(j));
    }
}
