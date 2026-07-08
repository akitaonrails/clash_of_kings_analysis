package com.naver.glink.android.sdk.ui.floating;

import android.app.Activity;
import android.app.FragmentManager;
import android.view.MotionEvent;
import android.view.View;
import android.widget.Toast;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.ui.b.c;
import com.naver.glink.android.sdk.ui.floating.WidgetFloatingLayout;
import com.naver.glink.android.sdk.ui.floating.a;
import com.naver.glink.android.sdk.ui.floating.b;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/* JADX INFO: compiled from: WidgetControlHelper.java */
/* JADX INFO: loaded from: classes5.dex */
public class c {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f345a = "W_T";
    private static final String b = "R_T";
    private static final String c = "R_S_T";
    private static c d = new c();

    private c() {
    }

    public static c a() {
        return d;
    }

    public void a(Activity activity, FragmentManager fragmentManager) {
        if (WidgetFloatingLayout.a(activity)) {
            b(activity, fragmentManager);
        }
    }

    private void b(final Activity activity, final FragmentManager fragmentManager) {
        WidgetFloatingLayout.setListener(new WidgetFloatingLayout.a() { // from class: com.naver.glink.android.sdk.ui.floating.c.1
            @Override // com.naver.glink.android.sdk.ui.floating.WidgetFloatingLayout.a
            public void a() {
                if (WidgetTrashLayout.b()) {
                    return;
                }
                WidgetTrashLayout.a(activity);
            }

            @Override // com.naver.glink.android.sdk.ui.floating.WidgetFloatingLayout.a
            public void a(MotionEvent motionEvent, int i, int i2) {
                a aVarA = a.a(i, i2);
                if (aVarA == null) {
                    return;
                }
                c.this.a(activity, aVarA, fragmentManager);
                fragmentManager.beginTransaction().add(aVarA, c.f345a).commit();
                if (WidgetFloatingLayout.d()) {
                    WidgetFloatingLayout.b();
                }
            }

            @Override // com.naver.glink.android.sdk.ui.floating.WidgetFloatingLayout.a
            public void a(MotionEvent motionEvent) {
                if (WidgetTrashLayout.b()) {
                    if (WidgetTrashLayout.a((int) motionEvent.getRawX(), (int) motionEvent.getRawY())) {
                        WidgetFloatingLayout.a();
                        Activity activity2 = activity;
                        Toast.makeText(activity2, activity2.getResources().getText(R.string.widget_trash), 0).show();
                    }
                    WidgetTrashLayout.a();
                }
            }

            @Override // com.naver.glink.android.sdk.ui.floating.WidgetFloatingLayout.a
            public void b(MotionEvent motionEvent) {
                if (WidgetTrashLayout.b()) {
                    if (WidgetTrashLayout.a((int) motionEvent.getRawX(), (int) motionEvent.getRawY())) {
                        WidgetTrashLayout.setBackgoundVisible(0);
                    } else {
                        WidgetTrashLayout.setBackgoundVisible(4);
                    }
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(final Activity activity, final a aVar, final FragmentManager fragmentManager) {
        aVar.a(new a.b() { // from class: com.naver.glink.android.sdk.ui.floating.c.2
            @Override // com.naver.glink.android.sdk.ui.floating.a.b
            public void a() {
                WidgetFloatingLayout.c();
            }
        });
        aVar.a(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.floating.c.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                aVar.dismiss();
                int id = view.getId();
                if (id == R.id.float_item_cafe) {
                    Glink.startHome(activity);
                    WidgetFloatingLayout.a();
                    return;
                }
                if (id == R.id.float_item_capture) {
                    com.naver.glink.android.sdk.b.d();
                    WidgetFloatingLayout.a();
                    return;
                }
                if (id == R.id.float_item_video) {
                    if (com.naver.glink.android.sdk.c.j() && c.this.a(activity) && fragmentManager.findFragmentByTag(c.c) == null && fragmentManager.findFragmentByTag(c.b) == null) {
                        com.naver.glink.android.sdk.ui.b.c cVarA = com.naver.glink.android.sdk.ui.b.c.a();
                        cVarA.a(new c.a() { // from class: com.naver.glink.android.sdk.ui.floating.c.3.1
                            @Override // com.naver.glink.android.sdk.ui.b.c.a
                            public void a(com.naver.glink.android.sdk.ui.b.a aVar2) {
                                WidgetFloatingLayout.a();
                                b bVarA = b.a(aVar2);
                                c.this.a(activity, bVarA);
                                fragmentManager.beginTransaction().add(bVarA, c.b).commit();
                            }
                        });
                        fragmentManager.beginTransaction().add(cVarA, c.c).commit();
                        return;
                    }
                    return;
                }
                if (id == R.id.float_item_write) {
                    Glink.startWrite(activity, -1, "", "");
                    WidgetFloatingLayout.a();
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(final Activity activity, final b bVar) {
        bVar.a(new b.InterfaceC0086b() { // from class: com.naver.glink.android.sdk.ui.floating.c.4
            @Override // com.naver.glink.android.sdk.ui.floating.b.InterfaceC0086b
            public void a(MotionEvent motionEvent, int i, int i2) {
            }

            @Override // com.naver.glink.android.sdk.ui.floating.b.InterfaceC0086b
            public void a() {
                if (WidgetTrashLayout.b()) {
                    return;
                }
                WidgetTrashLayout.a(activity);
            }

            @Override // com.naver.glink.android.sdk.ui.floating.b.InterfaceC0086b
            public void a(MotionEvent motionEvent) {
                if (WidgetTrashLayout.b()) {
                    if (WidgetTrashLayout.a((int) motionEvent.getRawX(), (int) motionEvent.getRawY())) {
                        bVar.dismissAllowingStateLoss();
                    }
                    WidgetTrashLayout.a();
                }
            }

            @Override // com.naver.glink.android.sdk.ui.floating.b.InterfaceC0086b
            public void b(MotionEvent motionEvent) {
                if (WidgetTrashLayout.b()) {
                    if (WidgetTrashLayout.a((int) motionEvent.getRawX(), (int) motionEvent.getRawY())) {
                        WidgetTrashLayout.setBackgoundVisible(0);
                    } else {
                        WidgetTrashLayout.setBackgoundVisible(4);
                    }
                }
            }
        });
    }

    public void b() {
        WidgetFloatingLayout.a();
    }

    public boolean c() {
        return WidgetFloatingLayout.d();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean a(Activity activity) {
        if (activity == null) {
            return false;
        }
        List<String> listAsList = Arrays.asList("android.permission.WRITE_EXTERNAL_STORAGE", "android.permission.RECORD_AUDIO");
        ArrayList arrayList = new ArrayList();
        for (String str : listAsList) {
            if (ContextCompat.checkSelfPermission(activity, str) != 0) {
                arrayList.add(str);
            }
        }
        if (arrayList.size() <= 0) {
            return true;
        }
        ActivityCompat.requestPermissions(activity, (String[]) arrayList.toArray(new String[arrayList.size()]), 8080);
        return true;
    }
}
