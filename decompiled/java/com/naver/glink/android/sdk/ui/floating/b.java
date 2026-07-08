package com.naver.glink.android.sdk.ui.floating;

import android.R;
import android.app.Dialog;
import android.app.DialogFragment;
import android.content.Intent;
import android.graphics.Point;
import android.graphics.drawable.ColorDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Message;
import android.view.Display;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.TextView;
import android.widget.Toast;
import com.facebook.internal.security.CertificateUtil;
import com.google.android.gms.cast.CastStatusCodes;
import com.naver.glink.android.sdk.d;
import com.naver.glink.android.sdk.ui.b.b;
import java.text.DecimalFormat;
import java.util.Timer;
import java.util.TimerTask;

/* JADX INFO: compiled from: RecordWidgetDialog.java */
/* JADX INFO: loaded from: classes5.dex */
public class b extends DialogFragment {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final int f338a = 40;
    private static final int b = 400;
    private static final int c = 1;
    private static final int d = 2;
    private static final int e = 3;
    private static final int f = 4;
    private View g;
    private View h;
    private View i;
    private View j;
    private TextView k;
    private float l;
    private float m;
    private int n;
    private int o;
    private int p;
    private Point q;
    private boolean r;
    private boolean s;
    private boolean t;
    private Handler u = new c();
    private WindowManager.LayoutParams v;
    private WindowManager w;
    private InterfaceC0086b x;
    private com.naver.glink.android.sdk.ui.b.a y;
    private long z;

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.floating.b$b, reason: collision with other inner class name */
    /* JADX INFO: compiled from: RecordWidgetDialog.java */
    public interface InterfaceC0086b {
        void a();

        void a(MotionEvent motionEvent);

        void a(MotionEvent motionEvent, int i, int i2);

        void b(MotionEvent motionEvent);
    }

    static /* synthetic */ int u(b bVar) {
        int i = bVar.p;
        bVar.p = i + 1;
        return i;
    }

    public static b a(com.naver.glink.android.sdk.ui.b.a aVar) {
        Bundle bundle = new Bundle();
        b bVar = new b();
        bVar.setArguments(bundle);
        bVar.y = aVar;
        return bVar;
    }

    @Override // android.app.DialogFragment
    public Dialog onCreateDialog(Bundle bundle) {
        Dialog dialogOnCreateDialog = super.onCreateDialog(bundle);
        if (this.y == null) {
            dismissAllowingStateLoss();
        }
        WindowManager.LayoutParams attributes = dialogOnCreateDialog.getWindow().getAttributes();
        attributes.flags = R.string.face_error_security_update_required;
        dialogOnCreateDialog.getWindow().requestFeature(1);
        dialogOnCreateDialog.getWindow().addFlags(16777216);
        if (Build.VERSION.SDK_INT < 25) {
            dialogOnCreateDialog.getWindow().setType(CastStatusCodes.APPLICATION_NOT_RUNNING);
        }
        attributes.gravity = 51;
        attributes.width = -2;
        attributes.height = -2;
        attributes.dimAmount = 0.0f;
        attributes.format = -3;
        attributes.x = 0;
        attributes.y = 0;
        dialogOnCreateDialog.setCanceledOnTouchOutside(false);
        dialogOnCreateDialog.getWindow().setBackgroundDrawable(new ColorDrawable(0));
        dialogOnCreateDialog.getWindow().setWindowAnimations(com.naver.glink.android.sdk.R.style.record_widget_anim);
        this.v = attributes;
        this.w = dialogOnCreateDialog.getWindow().getWindowManager();
        return dialogOnCreateDialog;
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onStart() {
        super.onStart();
        if (getDialog() == null) {
            return;
        }
        getDialog().getWindow().setDimAmount(0.0f);
    }

    @Override // android.app.Fragment
    public void onResume() {
        super.onResume();
        Point pointA = d.a();
        this.q = pointA;
        if (pointA == null) {
            Display defaultDisplay = getActivity().getWindowManager().getDefaultDisplay();
            Point point = new Point();
            this.q = point;
            defaultDisplay.getSize(point);
            d.a(this.q);
        }
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        View viewInflate = layoutInflater.inflate(com.naver.glink.android.sdk.R.layout.widget_record_layout, viewGroup, false);
        this.g = viewInflate;
        return viewInflate;
    }

    @Override // android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        this.i = view.findViewById(com.naver.glink.android.sdk.R.id.record_view);
        this.j = view.findViewById(com.naver.glink.android.sdk.R.id.record_view_stop);
        this.k = (TextView) view.findViewById(com.naver.glink.android.sdk.R.id.record_timer);
        this.h = getDialog().getWindow().getDecorView();
        this.g.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.floating.b.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
            }
        });
        this.g.setOnTouchListener(new View.OnTouchListener() { // from class: com.naver.glink.android.sdk.ui.floating.b.2
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                if (b.this.r || b.this.g.getVisibility() == 8) {
                    return true;
                }
                int rawX = (int) (motionEvent.getRawX() - b.this.l);
                int rawY = (int) (motionEvent.getRawY() - b.this.m);
                if (motionEvent.getEventTime() - motionEvent.getDownTime() > 400 && !b.this.s && b.this.x != null && !b.this.t) {
                    b.this.x.a();
                    b.this.s = true;
                }
                int action = motionEvent.getAction();
                if (action == 0) {
                    b.this.l = motionEvent.getRawX();
                    b.this.m = motionEvent.getRawY();
                    b bVar = b.this;
                    bVar.n = bVar.v.x;
                    b bVar2 = b.this;
                    bVar2.o = bVar2.v.y;
                } else if (action == 1) {
                    if (b.this.x != null) {
                        b.this.x.a(motionEvent);
                        b.this.s = false;
                    }
                    if (motionEvent.getRawX() > b.this.q.x / 2 && motionEvent.getRawY() < b.this.q.y / 2) {
                        b bVar3 = b.this;
                        bVar3.new a(bVar3.u, 3).a();
                    } else if (motionEvent.getRawX() < b.this.q.x / 2 && motionEvent.getRawY() < b.this.q.y / 2) {
                        b bVar4 = b.this;
                        bVar4.new a(bVar4.u, 1).a();
                    } else if (motionEvent.getRawX() > b.this.q.x / 2 && motionEvent.getRawY() > b.this.q.y / 2) {
                        b bVar5 = b.this;
                        bVar5.new a(bVar5.u, 4).a();
                    } else {
                        b bVar6 = b.this;
                        bVar6.new a(bVar6.u, 2).a();
                    }
                    if (Math.abs(b.this.m - motionEvent.getRawY()) < 40.0f && Math.abs(b.this.l - motionEvent.getRawX()) < 40.0f && b.this.x != null) {
                        long jCurrentTimeMillis = System.currentTimeMillis();
                        if (b.this.z == 0 || jCurrentTimeMillis - b.this.z >= 800) {
                            b.this.z = jCurrentTimeMillis;
                            b.this.x.a(motionEvent, b.this.n + rawX, b.this.o + rawY);
                            if (b.this.t) {
                                com.naver.glink.android.sdk.ui.b.b.c();
                            } else {
                                b bVar7 = b.this;
                                com.naver.glink.android.sdk.ui.b.b.a(bVar7, bVar7.y);
                                com.naver.glink.android.sdk.ui.b.b.b().a(b.this.a());
                            }
                        }
                    }
                } else if (action == 2) {
                    if (b.this.n + rawX > b.this.q.x - b.this.getResources().getDimensionPixelSize(com.naver.glink.android.sdk.R.dimen.glink_widget_size_normal)) {
                        b.this.v.x = b.this.q.x - b.this.getResources().getDimensionPixelSize(com.naver.glink.android.sdk.R.dimen.glink_widget_size_normal);
                    } else {
                        b.this.v.x = b.this.n + rawX;
                    }
                    if (b.this.o + rawY > b.this.q.y - b.this.getResources().getDimensionPixelSize(com.naver.glink.android.sdk.R.dimen.glink_widget_size_normal)) {
                        b.this.v.y = b.this.q.y - b.this.getResources().getDimensionPixelSize(com.naver.glink.android.sdk.R.dimen.glink_widget_size_normal);
                    } else {
                        b.this.v.y = b.this.o + rawY;
                    }
                    if (b.this.h != null) {
                        b.this.w.updateViewLayout(b.this.h, b.this.v);
                    }
                    if (b.this.x != null) {
                        b.this.x.b(motionEvent);
                    }
                }
                return false;
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public b.InterfaceC0083b a() {
        final DecimalFormat decimalFormat = new DecimalFormat("00");
        return new b.InterfaceC0083b() { // from class: com.naver.glink.android.sdk.ui.floating.b.3
            @Override // com.naver.glink.android.sdk.ui.b.b.InterfaceC0083b
            public void a() {
                b.this.t = true;
                b.this.i.setVisibility(8);
                b.this.j.setVisibility(0);
            }

            @Override // com.naver.glink.android.sdk.ui.b.b.InterfaceC0083b
            public void a(String str) {
                if (b.this.getActivity() != null) {
                    b.this.i.setVisibility(0);
                    b.this.j.setVisibility(8);
                    b.this.k.setText("00:00");
                    Toast.makeText(b.this.getActivity(), b.this.getResources().getString(com.naver.glink.android.sdk.R.string.record_saved), 0).show();
                    b.this.getActivity().sendBroadcast(new Intent("android.intent.action.MEDIA_SCANNER_SCAN_FILE", Uri.parse("file://" + str)));
                }
                com.naver.glink.android.sdk.b.b(Uri.parse("file://" + str).toString());
                b.this.dismissAllowingStateLoss();
            }

            @Override // com.naver.glink.android.sdk.ui.b.b.InterfaceC0083b
            public void b() {
                Toast.makeText(b.this.getActivity(), b.this.getResources().getString(com.naver.glink.android.sdk.R.string.record_error), 0).show();
            }

            @Override // com.naver.glink.android.sdk.ui.b.b.InterfaceC0083b
            public void a(long j) {
                if (b.this.t) {
                    int i = (int) j;
                    String str = decimalFormat.format(i / 60);
                    String str2 = decimalFormat.format(i % 60);
                    b.this.k.setText(str + CertificateUtil.DELIMITER + str2);
                }
            }
        };
    }

    public void a(InterfaceC0086b interfaceC0086b) {
        this.x = interfaceC0086b;
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onStop() {
        super.onStop();
    }

    @Override // android.app.Fragment
    public void onPause() {
        super.onPause();
        if (this.t) {
            com.naver.glink.android.sdk.ui.b.b.c();
            dismissAllowingStateLoss();
        }
    }

    @Override // android.app.Fragment
    public void onDestroy() {
        super.onDestroy();
        this.h = null;
        com.naver.glink.android.sdk.ui.b.b.a();
    }

    @Override // android.app.DialogFragment
    public void dismiss() {
        this.h = null;
        super.dismiss();
    }

    @Override // android.app.DialogFragment
    public void dismissAllowingStateLoss() {
        this.h = null;
        super.dismissAllowingStateLoss();
    }

    @Override // android.app.Fragment
    public void onActivityResult(int i, int i2, Intent intent) {
        if (!com.naver.glink.android.sdk.ui.b.b.a(i, i2, intent)) {
            this.t = false;
        }
        super.onActivityResult(i, i2, intent);
    }

    /* JADX INFO: compiled from: RecordWidgetDialog.java */
    class c extends Handler {
        c() {
        }

        @Override // android.os.Handler
        public void handleMessage(Message message) {
            int i = message.arg1;
            int i2 = message.arg2;
            int i3 = message.what;
            if (i3 == 1) {
                b.this.v.x -= i;
                b.this.v.y -= i2;
            } else if (i3 == 2) {
                b.this.v.x -= i;
                b.this.v.y += i2;
            } else if (i3 == 3) {
                b.this.v.x += i;
                b.this.v.y -= i2;
            } else if (i3 == 4) {
                b.this.v.x += i;
                b.this.v.y += i2;
            }
            if (b.this.v.x < 0) {
                b.this.v.x = 0;
            } else if (b.this.v.x + b.this.g.getWidth() > b.this.q.x) {
                b.this.v.x = b.this.q.x - b.this.g.getWidth();
            }
            if (b.this.v.y < 0) {
                b.this.v.y = 0;
            } else if (b.this.v.y + b.this.g.getHeight() > b.this.q.y) {
                b.this.v.y = b.this.q.y - b.this.g.getHeight();
            }
            b.u(b.this);
            if (b.this.h != null) {
                b.this.w.updateViewLayout(b.this.h, b.this.v);
            }
        }
    }

    /* JADX INFO: compiled from: RecordWidgetDialog.java */
    class a extends Timer {
        private final int b = 200;
        private TimerTask c;
        private int d;
        private int e;

        a(final Handler handler, final int i) {
            int i2;
            b.this.p = 0;
            if (i == 3) {
                int i3 = (b.this.q.x - b.this.v.x) + b.this.v.width;
                i2 = b.this.v.y > 0 ? b.this.v.y : 0;
                int i4 = i3 / 200;
                this.d = i4 > 0 ? i4 + 1 : 1;
                int i5 = i2 / 200;
                this.e = i5 > 0 ? 1 + i5 : 1;
            } else if (i == 1) {
                int i6 = b.this.v.x;
                i2 = b.this.v.y > 0 ? b.this.v.y : 0;
                int i7 = i6 / 200;
                this.d = i7 > 0 ? i7 + 1 : 1;
                int i8 = i2 / 200;
                this.e = i8 > 0 ? 1 + i8 : 1;
            } else if (i == 4) {
                int i9 = b.this.v.x;
                int i10 = (b.this.q.y - b.this.v.y) + b.this.v.height;
                int i11 = i9 / 200;
                this.d = i11 > 0 ? i11 + 1 : 1;
                int i12 = i10 / 200;
                this.e = i12 > 0 ? 1 + i12 : 1;
            } else {
                if (i != 2) {
                    return;
                }
                int i13 = b.this.v.x;
                int i14 = (b.this.q.y - b.this.v.y) + b.this.v.height;
                int i15 = i13 / 200;
                this.d = i15 > 0 ? i15 + 1 : 1;
                int i16 = i14 / 200;
                this.e = i16 > 0 ? 1 + i16 : 1;
            }
            this.c = new TimerTask() { // from class: com.naver.glink.android.sdk.ui.floating.b.a.1
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    b.this.r = true;
                    Message message = new Message();
                    message.what = i;
                    message.arg1 = a.this.d;
                    message.arg2 = a.this.e;
                    handler.sendMessage(message);
                    if (b.this.p >= 200) {
                        a.this.cancel();
                        b.this.r = false;
                    }
                }
            };
        }

        public void a() {
            schedule(this.c, 0L, 1L);
        }
    }
}
