package com.naver.glink.android.sdk.ui.profile;

import android.app.Activity;
import android.content.Context;
import android.graphics.Bitmap;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.ImageView;
import android.widget.RelativeLayout;
import android.widget.TextView;
import androidx.core.content.ContextCompat;
import androidx.core.graphics.drawable.RoundedBitmapDrawable;
import androidx.core.graphics.drawable.RoundedBitmapDrawableFactory;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.target.BitmapImageViewTarget;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.j;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.Responses;

/* JADX INFO: loaded from: classes5.dex */
public class CafeInfoView extends RelativeLayout {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private a f365a;
    private boolean b;

    public interface a {
        void a();
    }

    public CafeInfoView(Context context) {
        super(context);
        a(context);
    }

    public CafeInfoView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        a(context);
    }

    public CafeInfoView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        a(context);
    }

    private void a(final Context context) {
        this.b = false;
        ViewGroup viewGroup = (ViewGroup) ((LayoutInflater) context.getSystemService("layout_inflater")).inflate(R.layout.item_profile_cafe_info, this);
        Button button = (Button) viewGroup.findViewById(R.id.btn_login);
        com.naver.glink.android.sdk.c.e().a(button);
        button.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.CafeInfoView.1
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view) {
                com.naver.glink.android.sdk.login.a.b((Activity) context, new Glink.OnLoggedInListener() { // from class: com.naver.glink.android.sdk.ui.profile.CafeInfoView.1.1
                    @Override // com.naver.glink.android.sdk.Glink.OnLoggedInListener
                    public void onLoggedIn(boolean z) {
                        if (!z || CafeInfoView.this.f365a == null) {
                            return;
                        }
                        CafeInfoView.this.f365a.a();
                    }
                }).a();
            }
        });
        a(context, viewGroup);
    }

    private void a(final Context context, View view) {
        Responses.CafeResponse cafeResponse = CacheRequests.getCafeResponse();
        if (cafeResponse == null || this.b) {
            return;
        }
        ImageView imageView = (ImageView) view.findViewById(R.id.cafe_background_img);
        View viewFindViewById = view.findViewById(R.id.thumbnail_image);
        ImageView imageView2 = (ImageView) view.findViewById(R.id.cafe_icon_img);
        ImageView imageView3 = (ImageView) view.findViewById(R.id.cafe_icon_img_stroke);
        TextView textView = (TextView) view.findViewById(R.id.cafe_name);
        TextView textView2 = (TextView) view.findViewById(R.id.cafe_info);
        TextView textView3 = (TextView) view.findViewById(R.id.cafe_url);
        ImageView imageView4 = (ImageView) view.findViewById(R.id.copyright);
        TextView textView4 = (TextView) view.findViewById(R.id.join_cafe);
        TextView textView5 = (TextView) view.findViewById(R.id.profile_cafe_information);
        com.naver.glink.android.sdk.c.h().a(viewFindViewById, 64, 64);
        com.naver.glink.android.sdk.c.h().a(imageView2, 62, 62);
        com.naver.glink.android.sdk.c.h().a(imageView3, 64, 64);
        BitmapImageViewTarget bitmapImageViewTarget = new BitmapImageViewTarget(imageView2) { // from class: com.naver.glink.android.sdk.ui.profile.CafeInfoView.2
            /* JADX INFO: Access modifiers changed from: protected */
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // com.bumptech.glide.request.target.BitmapImageViewTarget, com.bumptech.glide.request.target.ImageViewTarget
            public void setResource(Bitmap bitmap) {
                if (CafeInfoView.this.b) {
                    return;
                }
                RoundedBitmapDrawable roundedBitmapDrawableCreate = RoundedBitmapDrawableFactory.create(CafeInfoView.this.getResources(), bitmap);
                roundedBitmapDrawableCreate.setCornerRadius((int) (n.a(19.0f) * com.naver.glink.android.sdk.c.h().e));
                setDrawable(roundedBitmapDrawableCreate);
            }
        };
        if (TextUtils.isEmpty(cafeResponse.iconImageUrl)) {
            Glide.with(context).load(Integer.valueOf(R.drawable.gl_img_cafeprofile_none)).asBitmap().fitCenter().into(bitmapImageViewTarget);
        } else {
            Glide.with(context).load(cafeResponse.iconImageUrl).asBitmap().fitCenter().into(bitmapImageViewTarget);
        }
        String str = cafeResponse.fullCoverImageUrl;
        if (TextUtils.isEmpty(str)) {
            imageView.setImageBitmap(null);
            imageView.setBackgroundColor(ContextCompat.getColor(context, R.color.green1));
        } else {
            Glide.with(context).load(str).asBitmap().into(imageView);
        }
        imageView4.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.CafeInfoView.3
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view2) {
                com.naver.glink.android.sdk.c.l((Activity) context);
            }
        });
        Glide.with(context).load(com.naver.glink.android.sdk.c.b() ? "https://ssl.pstatic.net/static/m/cafe/plug/default/with_n_plug_white_a2.png" : "https://ssl.pstatic.net/static/m/cafe/plug/default/with_n_plug_a2.png").asBitmap().fitCenter().into(imageView4);
        com.naver.glink.android.sdk.c.h().a(imageView4, 38, 14);
        textView.setText(cafeResponse.cafeName);
        textView2.setText(cafeResponse.desc);
        textView3.setText(cafeResponse.cafeUrl);
        textView2.setVerticalScrollBarEnabled(false);
        textView2.setHorizontallyScrolling(false);
        textView2.setVerticalFadingEdgeEnabled(false);
        textView2.setScroller(null);
        if (textView2.getLineCount() > 2) {
            textView2.setSingleLine();
            textView2.setTextSize(n.a(5.0f));
        }
        textView4.setText(com.naver.glink.android.sdk.c.g() ? context.getString(R.string.join_plug) : context.getString(R.string.join_cafe));
        textView5.setText(com.naver.glink.android.sdk.c.g() ? context.getString(R.string.profile_plug_information) : context.getString(R.string.profile_cafe_information));
    }

    public void setOnCafeInfoListener(a aVar) {
        this.f365a = aVar;
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        super.onDetachedFromWindow();
        this.f365a = null;
        this.b = true;
    }
}
