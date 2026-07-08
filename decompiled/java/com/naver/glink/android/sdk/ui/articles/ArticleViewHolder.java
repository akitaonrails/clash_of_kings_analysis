package com.naver.glink.android.sdk.ui.articles;

import android.content.Context;
import android.text.TextUtils;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;
import com.bumptech.glide.Glide;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.l;
import com.naver.glink.android.sdk.model.Article;

/* JADX INFO: loaded from: classes5.dex */
public class ArticleViewHolder {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private TextView f267a;
    private TextView b;
    private TextView c;
    private TextView d;
    private TextView e;
    private View f;
    private ImageView g;
    private ImageView h;
    private ImageView i;

    public enum Type {
        ARTICLES,
        PROFILE
    }

    public ArticleViewHolder(View view) {
        this.f267a = (TextView) view.findViewById(R.id.title);
        this.b = (TextView) view.findViewById(R.id.writer_nickname);
        this.c = (TextView) view.findViewById(R.id.write_date);
        this.d = (TextView) view.findViewById(R.id.like_count);
        this.e = (TextView) view.findViewById(R.id.comment_count);
        this.f = view.findViewById(R.id.thumbnail_layout);
        this.g = (ImageView) view.findViewById(R.id.thumbnail_image);
        this.h = (ImageView) view.findViewById(R.id.movie_icon);
        this.i = (ImageView) view.findViewById(R.id.gif_icon);
    }

    public void a(Context context, Article article, Type type) {
        a(context, article, type, null);
    }

    public void a(Context context, Article article, Type type, String str) {
        if (TextUtils.isEmpty(str)) {
            this.f267a.setText(article.subject);
        } else {
            this.f267a.setText(a.a(article.subject.replaceAll("<b>", "").replaceAll("</b>", ""), str, com.naver.glink.android.sdk.c.e().b));
        }
        this.b.setText(article.writerNickname);
        this.c.setText(article.getFormattedWriteDate());
        this.e.setText(l.a(context, article.commentCount));
        this.d.setText(l.a(context, article.likeCount));
        this.d.setCompoundDrawablesWithIntrinsicBounds(article.likeIt ? R.drawable.gl_ls_icon_listlike_pressed : R.drawable.gl_ls_icon_listlike, 0, 0, 0);
        if (com.naver.glink.android.sdk.c.f()) {
            this.d.setVisibility(8);
        } else {
            this.d.setVisibility(0);
        }
        if (TextUtils.isEmpty(article.thumbnailImage)) {
            this.f.setVisibility(8);
        } else {
            this.f.setVisibility(0);
            Glide.with(context).load(article.thumbnailImage).centerCrop().into(this.g);
        }
        this.h.setVisibility(article.movie ? 0 : 8);
        this.i.setVisibility(article.gif ? 0 : 8);
    }
}
