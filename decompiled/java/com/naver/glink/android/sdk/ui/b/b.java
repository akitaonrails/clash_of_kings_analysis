package com.naver.glink.android.sdk.ui.b;

import android.app.Fragment;
import android.content.Intent;
import android.graphics.Point;
import android.hardware.display.VirtualDisplay;
import android.media.MediaRecorder;
import android.media.projection.MediaProjection;
import android.media.projection.MediaProjectionManager;
import android.os.Handler;
import android.os.Message;
import android.util.DisplayMetrics;
import android.util.Log;
import java.io.IOException;
import java.util.Timer;
import java.util.TimerTask;

/* JADX INFO: compiled from: RecordManager.java */
/* JADX INFO: loaded from: classes5.dex */
public class b {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f301a = "naverRecord";
    private static final int b = 8864;
    private static b c;
    private MediaProjectionManager d;
    private MediaProjection e;
    private VirtualDisplay f;
    private com.naver.glink.android.sdk.ui.b.a h;
    private c i;
    private boolean k;
    private boolean l;
    private boolean m;
    private InterfaceC0083b n;
    private MediaRecorder g = new MediaRecorder();
    private a o = new a();
    private int j = 0;

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.b.b$b, reason: collision with other inner class name */
    /* JADX INFO: compiled from: RecordManager.java */
    public interface InterfaceC0083b {
        void a();

        void a(long j);

        void a(String str);

        void b();
    }

    private b() {
        a();
    }

    public static void a() {
        b bVar = c;
        if (bVar != null) {
            bVar.k = false;
            bVar.l = false;
            bVar.m = false;
        }
    }

    public static b b() {
        if (c == null) {
            synchronized (b.class) {
                if (c == null) {
                    c = new b();
                }
            }
        }
        return c;
    }

    public static void a(com.naver.glink.android.sdk.ui.b.a aVar) {
        b bVar = c;
        if (bVar == null) {
            return;
        }
        bVar.h = aVar;
    }

    public static synchronized void a(Fragment fragment, com.naver.glink.android.sdk.ui.b.a aVar) {
        b();
        b bVar = c;
        if (bVar != null && fragment != null) {
            if (bVar.k) {
                return;
            }
            if (bVar.l) {
                return;
            }
            if (bVar.m) {
                return;
            }
            a(aVar);
            if (c.j == 0) {
                DisplayMetrics displayMetrics = new DisplayMetrics();
                fragment.getActivity().getWindowManager().getDefaultDisplay().getMetrics(displayMetrics);
                c.j = displayMetrics.densityDpi;
            }
            b bVar2 = c;
            if (bVar2.d == null) {
                bVar2.d = (MediaProjectionManager) fragment.getActivity().getSystemService("media_projection");
            }
            b bVar3 = c;
            MediaProjection mediaProjection = bVar3.e;
            if (mediaProjection == null) {
                fragment.startActivityForResult(bVar3.d.createScreenCaptureIntent(), 8864);
                c.l = true;
            } else {
                bVar3.l = false;
                mediaProjection.registerCallback(bVar3.o, null);
                c.e();
            }
        }
    }

    public static synchronized void c() {
        b bVar = c;
        if (bVar == null) {
            return;
        }
        if (bVar.k) {
            if (bVar.m) {
                return;
            }
            try {
                try {
                    bVar.m = true;
                    bVar.j();
                    c.g.stop();
                    c.g.reset();
                    c.i.cancel();
                } catch (RuntimeException e) {
                    e.printStackTrace();
                    Log.e(f301a, "record stop error!");
                }
            } catch (IllegalStateException e2) {
                e2.printStackTrace();
            }
        }
    }

    public static boolean a(int i, int i2, Intent intent) {
        b bVar = c;
        if (bVar == null) {
            return false;
        }
        if (i != 8864) {
            Log.e(f301a, "Unknown request code: " + i);
            return false;
        }
        bVar.l = false;
        if (i2 != -1) {
            Log.e(f301a, "Screen Cast Permission Denied " + i);
            return false;
        }
        if (bVar.k) {
            return false;
        }
        bVar.e = bVar.d.getMediaProjection(i2, intent);
        b bVar2 = c;
        bVar2.e.registerCallback(bVar2.o, null);
        c.e();
        return true;
    }

    private void e() {
        if (c.g()) {
            b bVar = c;
            bVar.k = true;
            bVar.f = bVar.h();
            b bVar2 = c;
            if (bVar2.f == null) {
                return;
            }
            bVar2.g.start();
            c cVar = c.i;
            if (cVar != null) {
                cVar.cancel();
            }
            b bVar3 = c;
            b bVar4 = c;
            bVar4.getClass();
            bVar3.i = bVar4.new c();
            c.i.a();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public com.naver.glink.android.sdk.ui.b.a f() {
        if (this.h == null) {
            this.h = new com.naver.glink.android.sdk.ui.b.a(com.naver.glink.android.sdk.ui.b.a.b, com.naver.glink.android.sdk.ui.b.a.e);
        }
        return this.h;
    }

    private synchronized boolean g() {
        try {
            this.g.reset();
            this.g.setVideoSource(2);
            if (com.naver.glink.android.sdk.c.a("android.permission.RECORD_AUDIO")) {
                this.g.setAudioSource(1);
            }
            this.g.setOutputFormat(2);
            this.g.setVideoEncoder(2);
            this.g.setVideoFrameRate(f().b());
            this.g.setVideoEncodingBitRate(f().c());
            if (com.naver.glink.android.sdk.c.a("android.permission.RECORD_AUDIO")) {
                this.g.setAudioEncoder(1);
                this.g.setAudioEncodingBitRate(128000);
            }
            Point pointD = f().d();
            if (pointD == null) {
                return false;
            }
            this.g.setVideoSize(pointD.x, pointD.y);
            this.g.setOutputFile(f().e());
            this.g.setOnInfoListener(new MediaRecorder.OnInfoListener() { // from class: com.naver.glink.android.sdk.ui.b.b.1
                @Override // android.media.MediaRecorder.OnInfoListener
                public void onInfo(MediaRecorder mediaRecorder, int i, int i2) {
                    Log.i(b.f301a, "record onInfo" + i + " " + i2);
                }
            });
            this.g.setOnErrorListener(new MediaRecorder.OnErrorListener() { // from class: com.naver.glink.android.sdk.ui.b.b.2
                @Override // android.media.MediaRecorder.OnErrorListener
                public void onError(MediaRecorder mediaRecorder, int i, int i2) {
                    Log.i(b.f301a, "record onError" + i + " " + i2);
                    b.a();
                    if (b.this.n != null) {
                        b.this.n.b();
                    }
                }
            });
            i();
        } catch (Exception e) {
            e.printStackTrace();
            this.g.release();
            a();
            InterfaceC0083b interfaceC0083b = this.n;
            if (interfaceC0083b != null) {
                interfaceC0083b.b();
            }
        }
        return true;
    }

    private VirtualDisplay h() {
        Point pointD = f().d();
        if (pointD == null) {
            return null;
        }
        return this.e.createVirtualDisplay(f301a, pointD.x, pointD.y, this.j, 2, this.g.getSurface(), new VirtualDisplay.Callback() { // from class: com.naver.glink.android.sdk.ui.b.b.3
            @Override // android.hardware.display.VirtualDisplay.Callback
            public void onPaused() {
                super.onPaused();
                Log.i(b.f301a, "record callback onPaused");
            }

            @Override // android.hardware.display.VirtualDisplay.Callback
            public void onResumed() {
                super.onResumed();
                Log.i(b.f301a, "record callback onResumed");
                if (b.this.n != null) {
                    b.this.n.a();
                }
            }

            @Override // android.hardware.display.VirtualDisplay.Callback
            public void onStopped() {
                super.onStopped();
                Log.i(b.f301a, "record callback onStopped");
                b.this.e = null;
                if (b.this.n != null) {
                    b.this.n.a(b.this.f().e());
                }
                b.c.k = false;
                b.c.m = false;
            }
        }, null);
    }

    private void i() throws IOException {
        this.g.prepare();
    }

    private void j() {
        VirtualDisplay virtualDisplay = this.f;
        if (virtualDisplay == null) {
            return;
        }
        virtualDisplay.release();
        k();
    }

    private void k() {
        MediaProjection mediaProjection = this.e;
        if (mediaProjection != null) {
            mediaProjection.unregisterCallback(this.o);
            this.e.stop();
            this.e = null;
        }
    }

    public void a(InterfaceC0083b interfaceC0083b) {
        this.n = interfaceC0083b;
    }

    /* JADX INFO: compiled from: RecordManager.java */
    private class a extends MediaProjection.Callback {
        private a() {
        }

        @Override // android.media.projection.MediaProjection.Callback
        public void onStop() {
            Log.i(b.f301a, "record MediaProjectionCallback onStop");
        }
    }

    /* JADX INFO: compiled from: RecordManager.java */
    private class d extends Handler {
        private d() {
        }

        @Override // android.os.Handler
        public void handleMessage(Message message) {
            super.handleMessage(message);
            if (b.this.n != null) {
                b.this.n.a(message.arg1);
            }
        }
    }

    /* JADX INFO: compiled from: RecordManager.java */
    private class c extends Timer {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        Handler f306a;
        TimerTask b;
        int c = 0;

        public c() {
            this.f306a = new d();
            this.b = new TimerTask() { // from class: com.naver.glink.android.sdk.ui.b.b.c.1
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    if (b.c == null) {
                        cancel();
                    }
                    if (!b.c.k) {
                        cancel();
                    }
                    Message message = new Message();
                    c cVar = c.this;
                    int i = cVar.c;
                    cVar.c = i + 1;
                    message.arg1 = i;
                    c.this.f306a.sendMessage(message);
                }
            };
        }

        public void a() {
            scheduleAtFixedRate(this.b, 1L, 1000L);
        }
    }
}
