package com.naver.glink.android.sdk.a;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.pm.ResolveInfo;
import android.net.Uri;
import android.util.Log;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.ui.a;
import java.net.URISyntaxException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/* JADX INFO: compiled from: CafeAppUtils.java */
/* JADX INFO: loaded from: classes5.dex */
public class c {
    public static void a(final Activity activity, String str) {
        if (!c(activity)) {
            com.naver.glink.android.sdk.ui.a.a(activity.getFragmentManager(), activity.getString(R.string.cafe_app_install_confirm_message), new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.a.c.1
                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                public void a(DialogInterface dialogInterface, int i) {
                    c.b(activity);
                }
            });
            return;
        }
        HashMap map = new HashMap();
        map.put("cafeId", String.valueOf(com.naver.glink.android.sdk.c.d().d.f131a));
        map.put("memberId", str);
        b(activity, a("memberprofile", map));
    }

    public static void b(Activity activity, String str) {
        if (str.startsWith("intent://")) {
            try {
                b(activity, Intent.parseUri(str, 1));
                return;
            } catch (URISyntaxException e) {
                Log.d("CafeAppUtils", e.toString());
                return;
            }
        }
        Intent intent = new Intent("android.intent.action.VIEW");
        intent.setData(Uri.parse(str));
        b(activity, intent);
    }

    public static boolean a(Context context, Intent intent) {
        List<ResolveInfo> listQueryIntentActivities;
        return (context == null || intent == null || (listQueryIntentActivities = context.getPackageManager().queryIntentActivities(intent, 65536)) == null || listQueryIntentActivities.size() <= 0) ? false : true;
    }

    public static void b(Context context, Intent intent) {
        if (context == null || intent == null) {
            return;
        }
        if (a(context, intent)) {
            context.startActivity(intent);
            return;
        }
        try {
            context.startActivity(new Intent("android.intent.action.VIEW", Uri.parse("market://details?id=" + intent.getPackage())));
        } catch (ActivityNotFoundException e) {
            Log.d("CafeAppUtils", e.toString());
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void b(Context context) {
        Intent intent = new Intent("android.intent.action.VIEW", Uri.parse("market://details?id=com.nhn.android.navercafe"));
        intent.addCategory("android.intent.category.BROWSABLE");
        b(context, intent);
    }

    private static boolean c(Context context) {
        return !context.getPackageManager().queryIntentActivities(a(), 65536).isEmpty();
    }

    private static Intent a() {
        return a("", (Map<String, String>) null);
    }

    private static Intent a(String str, Map<String, String> map) {
        String string;
        if (map == null) {
            string = "";
        } else {
            StringBuilder sb = new StringBuilder();
            for (Map.Entry<String, String> entry : map.entrySet()) {
                StringBuilder sb2 = new StringBuilder();
                sb2.append(sb.length() == 0 ? "?" : "&");
                sb2.append(entry.getKey());
                sb2.append("=");
                sb2.append(entry.getValue());
                sb.append(sb2.toString());
            }
            string = sb.toString();
        }
        return new Intent("android.intent.action.VIEW", Uri.parse("navercafe://" + str + string));
    }
}
