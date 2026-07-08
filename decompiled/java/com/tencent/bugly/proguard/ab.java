package com.tencent.bugly.proguard;

import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: compiled from: BUGLY */
/* JADX INFO: loaded from: classes5.dex */
public final class ab extends Thread {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private boolean f612a = false;
    private boolean b = false;
    private List<aa> c = new ArrayList();
    private List<ac> d = new ArrayList();
    private ArrayList<aa> e = new ArrayList<>();

    public final void a() {
        a(new Handler(Looper.getMainLooper()), 5000L);
    }

    public final void b() {
        for (int i = 0; i < this.c.size(); i++) {
            try {
                if (this.c.get(i).d().equals(Looper.getMainLooper().getThread().getName())) {
                    x.c("remove handler::%s", this.c.get(i));
                    this.c.remove(i);
                }
            } catch (Exception e) {
                x.b(e);
                return;
            }
        }
    }

    private void a(Handler handler, long j) {
        if (handler == null) {
            x.e("addThread handler should not be null", new Object[0]);
            return;
        }
        String name = handler.getLooper().getThread().getName();
        for (int i = 0; i < this.c.size(); i++) {
            try {
                if (this.c.get(i).d().equals(handler.getLooper().getThread().getName())) {
                    x.e("addThread fail ,this thread has been added in monitor queue", new Object[0]);
                    return;
                }
            } catch (Exception e) {
                x.b(e);
            }
            this.c.add(new aa(handler, name, 5000L));
        }
        this.c.add(new aa(handler, name, 5000L));
    }

    public final boolean c() {
        this.f612a = true;
        if (!isAlive()) {
            return false;
        }
        try {
            interrupt();
        } catch (Exception e) {
            x.b(e);
        }
        return true;
    }

    public final boolean d() {
        if (isAlive()) {
            return false;
        }
        try {
            start();
            return true;
        } catch (Exception e) {
            x.b(e);
            return false;
        }
    }

    private int e() {
        int iMax = 0;
        for (int i = 0; i < this.c.size(); i++) {
            try {
                iMax = Math.max(iMax, this.c.get(i).c());
            } catch (Exception e) {
                x.b(e);
            }
        }
        return iMax;
    }

    public final void a(ac acVar) {
        if (this.d.contains(acVar)) {
            x.c("addThreadMonitorListeners fail ,this threadMonitorListener has been added in monitor queue", new Object[0]);
        } else {
            this.d.add(acVar);
        }
    }

    public final void b(ac acVar) {
        this.d.remove(acVar);
    }

    @Override // java.lang.Thread, java.lang.Runnable
    public final void run() {
        while (!this.f612a) {
            for (int i = 0; i < this.c.size(); i++) {
                try {
                    this.c.get(i).a();
                } catch (Exception e) {
                    x.b(e);
                } catch (OutOfMemoryError e2) {
                    x.b(e2);
                }
            }
            long jUptimeMillis = SystemClock.uptimeMillis();
            for (long jUptimeMillis2 = 2000; jUptimeMillis2 > 0 && !isInterrupted(); jUptimeMillis2 = 2000 - (SystemClock.uptimeMillis() - jUptimeMillis)) {
                sleep(jUptimeMillis2);
            }
            int iE = e();
            if (iE != 0 && iE != 1) {
                this.e.clear();
                for (int i2 = 0; i2 < this.c.size(); i2++) {
                    aa aaVar = this.c.get(i2);
                    if (aaVar.b()) {
                        this.e.add(aaVar);
                        aaVar.a(Long.MAX_VALUE);
                    }
                }
                int i3 = 0;
                while (true) {
                    if (this.b) {
                        break;
                    }
                    x.c("wait for anr signal", new Object[0]);
                    sleep(2000L);
                    i3++;
                    if (i3 == 15) {
                        this.e.clear();
                        for (int i4 = 0; i4 < this.c.size(); i4++) {
                            this.c.get(i4).a(5000L);
                        }
                    }
                }
                for (int i5 = 0; i5 < this.e.size(); i5++) {
                    aa aaVar2 = this.e.get(i5);
                    for (int i6 = 0; i6 < this.d.size(); i6++) {
                        x.e("main thread blocked,now begin to upload anr stack", new Object[0]);
                        this.d.get(i6).a(aaVar2);
                        this.b = false;
                    }
                }
            }
        }
    }

    public final void a(boolean z) {
        this.b = true;
    }
}
