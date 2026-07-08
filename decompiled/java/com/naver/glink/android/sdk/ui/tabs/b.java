package com.naver.glink.android.sdk.ui.tabs;

import android.app.Activity;
import android.app.Fragment;
import android.app.FragmentManager;
import android.app.FragmentTransaction;
import android.text.TextUtils;
import android.util.Log;
import com.google.android.gms.common.Scopes;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.api.request.CommentRequests;
import com.naver.glink.android.sdk.model.Menu;
import com.naver.glink.android.sdk.ui.article.ArticleFragment;
import com.naver.glink.android.sdk.ui.article.WebViewArticleFragment;
import com.naver.glink.android.sdk.ui.c;
import com.naver.glink.android.sdk.ui.tabs.Tab;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: compiled from: TabsHelper.java */
/* JADX INFO: loaded from: classes5.dex */
public class b {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f457a = "b";
    private static final String b = "cafe.sdk.child.";

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.tabs.b$1, reason: invalid class name */
    /* JADX INFO: compiled from: TabsHelper.java */
    static /* synthetic */ class AnonymousClass1 {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final /* synthetic */ int[] f458a;

        static {
            int[] iArr = new int[Tab.Type.values().length];
            f458a = iArr;
            try {
                iArr[Tab.Type.HOME.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                f458a[Tab.Type.NOTICE.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                f458a[Tab.Type.EVENT.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                f458a[Tab.Type.MENU.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
            try {
                f458a[Tab.Type.PROFILE.ordinal()] = 5;
            } catch (NoSuchFieldError unused5) {
            }
            try {
                f458a[Tab.Type.MEMBER.ordinal()] = 6;
            } catch (NoSuchFieldError unused6) {
            }
        }
    }

    private static Tab b(Tab.Type type) {
        switch (AnonymousClass1.f458a[type.ordinal()]) {
            case 1:
                return new Tab(Tab.Type.HOME, com.naver.glink.android.sdk.ui.home.a.a(), false);
            case 2:
                return new Tab(Tab.Type.NOTICE, com.naver.glink.android.sdk.ui.articles.b.a(Tab.Type.NOTICE), false);
            case 3:
                return new Tab(Tab.Type.EVENT, com.naver.glink.android.sdk.ui.articles.b.a(Tab.Type.EVENT), false);
            case 4:
                return new Tab(Tab.Type.MENU, c.a(), false);
            case 5:
                return new Tab(Tab.Type.PROFILE, com.naver.glink.android.sdk.ui.profile.c.a(false), false);
            case 6:
                return new Tab(Tab.Type.PROFILE, com.naver.glink.android.sdk.ui.profile.c.a(false), false);
            default:
                throw new IllegalArgumentException("지원하지 않는 type 입니다.");
        }
    }

    static List<Tab> a() {
        return a((List<Tab.Type>) Arrays.asList(Tab.Type.HOME, Tab.Type.NOTICE, Tab.Type.EVENT, Tab.Type.MENU, Tab.Type.PROFILE));
    }

    public static List<Tab> a(List<Tab.Type> list) {
        ArrayList arrayList = new ArrayList();
        Iterator<Tab.Type> it = list.iterator();
        while (it.hasNext()) {
            arrayList.add(b(it.next()));
        }
        return Collections.unmodifiableList(arrayList);
    }

    public static void b(List<Tab> list) {
        a aVarE = e();
        if (aVarE == null) {
            return;
        }
        aVarE.a(list);
    }

    private static String a(String str) {
        return b + str;
    }

    private static boolean b(String str) {
        return !TextUtils.isEmpty(str) && str.startsWith(b);
    }

    public static void a(int i) {
        Fragment fragmentA;
        if (com.naver.glink.android.sdk.c.f()) {
            fragmentA = WebViewArticleFragment.a(i);
        } else {
            fragmentA = ArticleFragment.a(i);
        }
        a(fragmentA, a("article"), true);
    }

    public static boolean b() {
        FragmentManager fragmentManagerF = f();
        return (fragmentManagerF == null || fragmentManagerF.findFragmentByTag(a("article")) == null) ? false : true;
    }

    public static void b(int i) {
        a(WebViewArticleFragment.a(i), a("link.article"), false);
    }

    public static void c(int i) {
        a(com.naver.glink.android.sdk.ui.articles.b.a(Tab.Type.MENU, i), a("articles"), true);
    }

    public static void a(Menu menu) {
        a(com.naver.glink.android.sdk.ui.articles.c.a(menu), a(FirebaseAnalytics.Event.SEARCH), true);
    }

    public static void a(String str, boolean z) {
        a(com.naver.glink.android.sdk.ui.profile.c.a(false, true, str, z), a(Scopes.PROFILE), false);
    }

    public static void a(String str, int i, int i2, int i3, boolean z, String str2) {
        a(com.naver.glink.android.sdk.ui.profile.b.a(str, i, i2, i3, z, str2), a("profileArticles"), false);
    }

    public static void a(int i, GResponses.ArticleResponse articleResponse, CommentRequests.CommentsResponse.CommonComment commonComment, boolean z) {
        a(ArticleFragment.a(i, articleResponse, commonComment, z), a("replies"), true);
    }

    static void c() {
        List<String> listG = g();
        if (listG.isEmpty()) {
            return;
        }
        c(listG.get(0));
    }

    public static void d() {
        List<String> listG = g();
        if (listG.isEmpty()) {
            return;
        }
        c(listG.get(listG.size() - 1));
    }

    private static void c(String str) {
        FragmentManager fragmentManagerF;
        Activity activityK = com.naver.glink.android.sdk.c.k();
        if (activityK == null || (fragmentManagerF = f()) == null) {
            return;
        }
        com.naver.glink.android.sdk.ui.a.b.a(activityK, fragmentManagerF, str);
    }

    public static void a(FragmentManager fragmentManager) {
        FragmentTransaction fragmentTransactionBeginTransaction = fragmentManager.beginTransaction();
        ArrayList arrayList = new ArrayList();
        for (Tab.Type type : Tab.Type.values()) {
            arrayList.add(type.fragmentTag);
        }
        Iterator it = arrayList.iterator();
        while (it.hasNext()) {
            Fragment fragmentFindFragmentByTag = fragmentManager.findFragmentByTag((String) it.next());
            if (fragmentFindFragmentByTag != null) {
                fragmentTransactionBeginTransaction.remove(fragmentFindFragmentByTag);
            }
        }
        fragmentTransactionBeginTransaction.commit();
    }

    private static void a(Fragment fragment, String str, boolean z) {
        FragmentManager fragmentManagerF = f();
        if (fragmentManagerF == null) {
            return;
        }
        if (!z) {
            c(str);
        }
        FragmentTransaction fragmentTransactionBeginTransaction = fragmentManagerF.beginTransaction();
        fragmentTransactionBeginTransaction.add(R.id.tab_contents, fragment, str);
        fragmentTransactionBeginTransaction.addToBackStack(str).commit();
    }

    public static a e() {
        FragmentManager fragmentManagerJ = com.naver.glink.android.sdk.c.j(com.naver.glink.android.sdk.c.k());
        if (fragmentManagerJ == null) {
            return null;
        }
        return (a) fragmentManagerJ.findFragmentByTag(a.class.getName());
    }

    public static FragmentManager f() {
        a aVarE = e();
        if (aVarE == null) {
            return null;
        }
        return aVarE.getFragmentManager();
    }

    public static List<String> g() {
        ArrayList arrayList = new ArrayList();
        for (String str : com.naver.glink.android.sdk.ui.a.b.b(f())) {
            if (b(str)) {
                arrayList.add(str);
            }
        }
        return arrayList;
    }

    public static void a(Tab.Type type) {
        a aVarE = e();
        if (aVarE == null) {
            return;
        }
        aVarE.a(type);
    }

    public static Tab.Type h() {
        a aVarE = e();
        if (aVarE == null) {
            return null;
        }
        return aVarE.h();
    }

    public static void i() {
        a aVarE = e();
        if (aVarE == null) {
            return;
        }
        aVarE.i();
    }

    public static void j() {
        a aVarE = e();
        if (aVarE == null) {
            return;
        }
        aVarE.j();
    }

    public static void k() {
        a aVarE = e();
        if (aVarE == null) {
            return;
        }
        aVarE.a();
    }

    public static void l() {
        Log.d(f457a, "getAllChildBackStackNames: " + g());
    }
}
