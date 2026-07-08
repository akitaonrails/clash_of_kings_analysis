package com.naver.glink.android.sdk.ui.a;

import android.app.ListFragment;
import android.os.Bundle;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.TextView;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.api.Response;
import java.util.Iterator;
import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;

/* JADX INFO: compiled from: GlinkListFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public abstract class c extends ListFragment implements e {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private ViewGroup f173a;
    private List<Runnable> b = new CopyOnWriteArrayList();

    @Override // com.naver.glink.android.sdk.ui.a.e
    public void b() {
    }

    @Override // com.naver.glink.android.sdk.ui.a.e
    public void f() {
    }

    @Override // com.naver.glink.android.sdk.ui.a.e
    public void g() {
    }

    @Override // android.app.Fragment
    public void onResume() {
        try {
            com.naver.glink.android.sdk.a.a.a().register(this);
        } catch (RuntimeException e) {
            e.printStackTrace();
        }
        Iterator<Runnable> it = this.b.iterator();
        while (it.hasNext()) {
            it.next().run();
        }
        this.b.clear();
        super.onResume();
    }

    protected void a(Runnable runnable) {
        if (isResumed()) {
            runnable.run();
        } else {
            this.b.add(runnable);
        }
    }

    @Override // android.app.Fragment
    public void onPause() {
        try {
            com.naver.glink.android.sdk.a.a.a().unregister(this);
        } catch (RuntimeException e) {
            e.printStackTrace();
        }
        j();
        com.naver.glink.android.sdk.ui.tabs.b.j();
        super.onPause();
    }

    @Override // android.app.ListFragment, android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        ViewGroup viewGroup = (ViewGroup) view.findViewById(R.id.fragment_error_view);
        this.f173a = viewGroup;
        if (viewGroup != null) {
            View viewFindViewById = viewGroup.findViewById(R.id.retry);
            com.naver.glink.android.sdk.c.e().f(viewFindViewById);
            viewFindViewById.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.a.c.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    c.this.b();
                }
            });
        }
    }

    public void a(String str) {
        ViewGroup viewGroup = this.f173a;
        if (viewGroup != null) {
            ((TextView) viewGroup.findViewById(R.id.message)).setText(str);
            this.f173a.setVisibility(0);
        }
    }

    public void b(int i) {
        a(getString(i));
    }

    public void a(Response response) {
        a(Response.getErrorMessage(getActivity(), response));
    }

    public void h() {
        ViewGroup viewGroup = this.f173a;
        if (viewGroup != null) {
            viewGroup.setVisibility(8);
        }
    }

    @Override // com.naver.glink.android.sdk.ui.a.e
    public void a(Object obj) {
        com.naver.glink.android.sdk.a.a.a().post(obj);
    }

    public EditText i() {
        return f.a(getActivity());
    }

    public void j() {
        f.b(getActivity());
    }

    public void a(EditText editText) {
        f.a(getActivity(), editText);
    }

    protected void b(int i, int i2) {
        ((ImageView) getListView().getEmptyView().findViewById(R.id.empty_image)).setImageResource(i);
        ((TextView) getListView().getEmptyView().findViewById(R.id.empty_message)).setText(getString(i2));
    }

    /* JADX INFO: Access modifiers changed from: protected */
    public View k() {
        return getListView().getEmptyView().findViewById(R.id.empty_contents_layout);
    }
}
