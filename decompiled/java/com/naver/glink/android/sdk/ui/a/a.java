package com.naver.glink.android.sdk.ui.a;

import android.app.Fragment;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.TextView;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.ui.VideoPlayActivity;
import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;

/* JADX INFO: compiled from: GlinkFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public abstract class a extends Fragment implements e {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private ViewGroup f169a;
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
        for (Runnable runnable : this.b) {
            if (runnable != null) {
                runnable.run();
            }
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
        e();
        com.naver.glink.android.sdk.ui.tabs.b.j();
        super.onPause();
    }

    @Override // android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        ViewGroup viewGroup = (ViewGroup) view.findViewById(R.id.fragment_error_view);
        this.f169a = viewGroup;
        if (viewGroup != null) {
            View viewFindViewById = viewGroup.findViewById(R.id.retry);
            com.naver.glink.android.sdk.c.e().f(viewFindViewById);
            viewFindViewById.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.a.a.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    a.this.b();
                }
            });
        }
    }

    public void a(String str) {
        if (str == null) {
            a(getString(R.string.network_error));
            return;
        }
        ViewGroup viewGroup = this.f169a;
        if (viewGroup != null) {
            ((TextView) viewGroup.findViewById(R.id.message)).setText(str);
            this.f169a.setVisibility(0);
        }
    }

    public void b(int i) {
        a(getString(i));
    }

    public void a(Response response) {
        a(Response.getErrorMessage(getActivity(), response));
    }

    public void c() {
        ViewGroup viewGroup = this.f169a;
        if (viewGroup != null) {
            viewGroup.setVisibility(8);
        }
    }

    @Override // com.naver.glink.android.sdk.ui.a.e
    public void a(Object obj) {
        com.naver.glink.android.sdk.a.a.a().post(obj);
    }

    public EditText d() {
        return f.a(getActivity());
    }

    public void e() {
        f.b(getActivity());
    }

    public void a(EditText editText) {
        f.a(getActivity(), editText);
    }

    /* JADX INFO: Access modifiers changed from: protected */
    public void b(String str) {
        Intent intent = new Intent(getActivity(), (Class<?>) VideoPlayActivity.class);
        intent.putExtra(VideoPlayActivity.f166a, str);
        getActivity().startActivity(intent);
    }
}
