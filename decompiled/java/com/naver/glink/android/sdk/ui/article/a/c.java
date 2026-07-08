package com.naver.glink.android.sdk.ui.article.a;

import android.view.View;
import android.widget.TextView;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.j;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.ui.article.ArticleFragment;

/* JADX INFO: compiled from: HeaderViewHolder.java */
/* JADX INFO: loaded from: classes5.dex */
public class c {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private final View f234a;
    private final TextView b;
    private final View c;
    private final TextView d;

    public c(View view) {
        this.f234a = view.findViewById(R.id.menu_icon);
        this.b = (TextView) view.findViewById(R.id.menu_name);
        this.c = view.findViewById(R.id.more_actions);
        this.d = (TextView) view.findViewById(R.id.subject);
    }

    public void a(final ArticleFragment articleFragment, GResponses.ArticleResponse articleResponse) {
        if (articleFragment == null) {
            return;
        }
        this.f234a.setBackgroundColor(com.naver.glink.android.sdk.c.e().b);
        this.b.setText(articleResponse.menuName);
        this.b.setTextColor(com.naver.glink.android.sdk.c.e().b);
        this.d.setText(articleResponse.subject);
        this.c.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.article.a.c.1
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view) {
                articleFragment.d();
            }
        });
    }
}
