package com.naver.glink.android.sdk.ui.a;

import android.app.ProgressDialog;
import android.content.Context;
import android.text.TextUtils;
import android.util.Log;
import com.naver.glink.android.sdk.R;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;

/* JADX INFO: compiled from: ProgressDialogHelper.java */
/* JADX INFO: loaded from: classes5.dex */
public class g {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f175a = "ProgressDialogHelper";
    private static ProgressDialog b;
    private static Map<String, ProgressDialog> c = new HashMap();

    public static void a(Context context, CharSequence charSequence) {
        a(context, charSequence, false);
    }

    public static void a(Context context, CharSequence charSequence, boolean z) {
        a();
        try {
            if (z) {
                ProgressDialog progressDialog = new ProgressDialog(context, R.style.notitle_defaultdialog_msg);
                b = progressDialog;
                progressDialog.setProgressStyle(1);
                b.setMessage(charSequence);
                b.setCancelable(false);
                b.show();
            } else if (TextUtils.isEmpty(charSequence)) {
                com.naver.glink.android.sdk.ui.widget.a aVar = new com.naver.glink.android.sdk.ui.widget.a(context);
                b = aVar;
                aVar.show();
            } else {
                ProgressDialog progressDialog2 = new ProgressDialog(context, R.style.notitle_defaultdialog_msg);
                b = progressDialog2;
                progressDialog2.setMessage(charSequence);
                b.setCancelable(false);
                b.show();
            }
        } catch (Exception e) {
            if (Log.isLoggable(f175a, 3)) {
                Log.d(f175a, "exception: " + e);
            }
        }
    }

    public static void a() {
        try {
            ProgressDialog progressDialog = b;
            if (progressDialog != null) {
                progressDialog.dismiss();
                b = null;
            }
        } catch (Exception e) {
            if (Log.isLoggable(f175a, 3)) {
                Log.d(f175a, "exception: " + e);
            }
        }
    }

    public static boolean b() {
        ProgressDialog progressDialog = b;
        return progressDialog != null && progressDialog.isShowing();
    }

    public static void a(Context context, String str) {
        if (c.get(str) != null) {
            return;
        }
        try {
            com.naver.glink.android.sdk.ui.widget.a aVar = new com.naver.glink.android.sdk.ui.widget.a(context);
            aVar.show();
            c.put(str, aVar);
        } catch (Exception e) {
            if (Log.isLoggable(f175a, 3)) {
                Log.d(f175a, "exception: " + e);
            }
        }
    }

    public static void a(String str) {
        try {
            ProgressDialog progressDialog = c.get(str);
            if (progressDialog != null) {
                progressDialog.dismiss();
                c.remove(str);
            }
        } catch (Exception e) {
            if (Log.isLoggable(f175a, 3)) {
                Log.d(f175a, "exception: " + e);
            }
        }
    }

    public static void c() {
        a();
        Iterator<String> it = c.keySet().iterator();
        while (it.hasNext()) {
            a(it.next());
        }
    }

    public static void a(int i) {
        ProgressDialog progressDialog = b;
        if (progressDialog != null) {
            progressDialog.setProgress(progressDialog.getProgress() + i);
        }
    }
}
