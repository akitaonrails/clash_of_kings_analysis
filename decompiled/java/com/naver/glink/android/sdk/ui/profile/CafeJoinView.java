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
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.RelativeLayout;
import android.widget.TextView;
import androidx.core.content.ContextCompat;
import androidx.core.graphics.drawable.RoundedBitmapDrawable;
import androidx.core.graphics.drawable.RoundedBitmapDrawableFactory;
import com.android.volley.VolleyError;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.target.BitmapImageViewTarget;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.e;
import com.naver.glink.android.sdk.a.j;
import com.naver.glink.android.sdk.a.k;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.ui.a.f;
import com.naver.glink.android.sdk.ui.profile.a;

/* JADX INFO: loaded from: classes5.dex */
public class CafeJoinView extends RelativeLayout {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f370a = "http://cafe.naver.com/common/cafein_service.htm";
    private EditText b;
    private TextView c;
    private Button d;
    private TextView e;
    private ViewGroup f;
    private CheckBox g;
    private View h;
    private com.naver.glink.android.sdk.ui.profile.a i;
    private Responses.AvailableResponse j;
    private a k;

    public interface a {
        void a();

        void a(Response response);

        void b(Response response);
    }

    public CafeJoinView(Context context) {
        super(context);
        a(context);
    }

    public CafeJoinView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        a(context);
    }

    public CafeJoinView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        a(context);
    }

    private void a(final Context context) {
        ViewGroup viewGroup = (ViewGroup) ((LayoutInflater) context.getSystemService("layout_inflater")).inflate(R.layout.item_profile_cafe_join, this);
        TextView textView = (TextView) viewGroup.findViewById(R.id.valid_check_text);
        this.c = textView;
        textView.setText(com.naver.glink.android.sdk.ui.profile.a.a(context));
        EditText editText = (EditText) viewGroup.findViewById(R.id.nickname);
        this.b = editText;
        editText.setFilters(com.naver.glink.android.sdk.ui.profile.a.a());
        View viewFindViewById = viewGroup.findViewById(R.id.nickname_deletion);
        this.h = viewFindViewById;
        viewFindViewById.setVisibility(4);
        this.h.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.CafeJoinView.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                CafeJoinView.this.b.setText((CharSequence) null);
            }
        });
        this.f = (ViewGroup) viewGroup.findViewById(R.id.agree_layout);
        this.g = (CheckBox) viewGroup.findViewById(R.id.agree_check);
        com.naver.glink.android.sdk.c.h().a(this.g, 20, 20);
        this.e = (TextView) viewGroup.findViewById(R.id.agree_text);
        Button button = (Button) viewGroup.findViewById(R.id.join);
        this.d = button;
        button.setEnabled(false);
        if (com.naver.glink.android.sdk.c.c()) {
            ImageView imageView = (ImageView) viewGroup.findViewById(R.id.copyright);
            com.naver.glink.android.sdk.c.h().a(imageView, 38, 14);
            imageView.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.CafeJoinView.2
                @Override // com.naver.glink.android.sdk.a.j
                public void a(View view) {
                    com.naver.glink.android.sdk.c.l((Activity) context);
                }
            });
            Glide.with(context).load("https://ssl.pstatic.net/static/m/cafe/plug/default/with_n_plug_a2.png").asBitmap().fitCenter().into(imageView);
        }
    }

    public void a(final Activity activity, final Responses.MemberResponse memberResponse) {
        if (memberResponse == null) {
            return;
        }
        a();
        this.f.setVisibility(memberResponse.getError().isAgreeTermsError() ? 0 : 8);
        this.b.addTextChangedListener(new e() { // from class: com.naver.glink.android.sdk.ui.profile.CafeJoinView.3
            @Override // com.naver.glink.android.sdk.a.e, android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                if (CafeJoinView.this.i == null) {
                    return;
                }
                CafeJoinView.this.h.setVisibility(TextUtils.isEmpty(charSequence.toString()) ? 4 : 0);
                CafeJoinView.this.i.a(charSequence.toString(), true, true, memberResponse, activity);
            }
        });
        this.d.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.CafeJoinView.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (CafeJoinView.this.i == null) {
                    return;
                }
                CafeJoinView.this.a(activity);
                CafeJoinView.this.i.a(CafeJoinView.this.b.getText().toString(), memberResponse, activity);
            }
        });
        this.g.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.naver.glink.android.sdk.ui.profile.CafeJoinView.5
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                if (CafeJoinView.this.d == null) {
                    return;
                }
                if (!z) {
                    CafeJoinView.this.d.setEnabled(false);
                } else if (CafeJoinView.this.j != null) {
                    CafeJoinView.this.d.setEnabled(CafeJoinView.this.j.available);
                }
            }
        });
        this.e.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.CafeJoinView.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                com.naver.glink.android.sdk.a.c.b(activity, CafeJoinView.f370a);
            }
        });
    }

    public void a(Activity activity, View view, Responses.CafeResponse cafeResponse, final boolean z) {
        if (cafeResponse == null || activity == null || view == null || !z) {
            return;
        }
        ImageView imageView = (ImageView) view.findViewById(R.id.cafe_background_img);
        View viewFindViewById = view.findViewById(R.id.thumbnail_image);
        ImageView imageView2 = (ImageView) view.findViewById(R.id.cafe_icon_img);
        ImageView imageView3 = (ImageView) view.findViewById(R.id.cafe_icon_img_stroke);
        TextView textView = (TextView) view.findViewById(R.id.cafe_name);
        TextView textView2 = (TextView) view.findViewById(R.id.cafe_info);
        TextView textView3 = (TextView) view.findViewById(R.id.cafe_url);
        View viewFindViewById2 = view.findViewById(R.id.btn_logout);
        com.naver.glink.android.sdk.c.h().a(viewFindViewById, 64, 64);
        com.naver.glink.android.sdk.c.h().a(imageView2, 62, 62);
        com.naver.glink.android.sdk.c.h().a(imageView3, 64, 64);
        BitmapImageViewTarget bitmapImageViewTarget = new BitmapImageViewTarget(imageView2) { // from class: com.naver.glink.android.sdk.ui.profile.CafeJoinView.7
            /* JADX INFO: Access modifiers changed from: protected */
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // com.bumptech.glide.request.target.BitmapImageViewTarget, com.bumptech.glide.request.target.ImageViewTarget
            public void setResource(Bitmap bitmap) {
                if (z) {
                    RoundedBitmapDrawable roundedBitmapDrawableCreate = RoundedBitmapDrawableFactory.create(CafeJoinView.this.getResources(), bitmap);
                    roundedBitmapDrawableCreate.setCornerRadius((int) (n.a(19.0f) * com.naver.glink.android.sdk.c.h().e));
                    setDrawable(roundedBitmapDrawableCreate);
                }
            }
        };
        if (TextUtils.isEmpty(cafeResponse.iconImageUrl)) {
            Glide.with(activity).load(Integer.valueOf(R.drawable.gl_img_cafeprofile_none)).asBitmap().fitCenter().into(bitmapImageViewTarget);
        } else {
            Glide.with(activity).load(cafeResponse.iconImageUrl).asBitmap().fitCenter().into(bitmapImageViewTarget);
        }
        String str = cafeResponse.fullCoverImageUrl;
        if (TextUtils.isEmpty(str)) {
            imageView.setImageBitmap(null);
            imageView.setBackgroundColor(ContextCompat.getColor(activity, R.color.green1));
        } else {
            Glide.with(activity).load(str).asBitmap().centerCrop().into(imageView);
        }
        textView.setText(cafeResponse.cafeName);
        textView2.setText(cafeResponse.desc);
        textView3.setText(cafeResponse.cafeUrl);
        viewFindViewById2.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.CafeJoinView.8
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                if (CafeJoinView.this.k != null) {
                    CafeJoinView.this.k.a();
                }
            }
        });
    }

    public void a(Activity activity) {
        f.a(activity, this.b);
    }

    public void a(String str, boolean z, int i) {
        k kVar = new k();
        kVar.a(str, ContextCompat.getColor(getContext(), i));
        this.c.setText(kVar.a());
        this.d.setEnabled(z);
        if (this.f.getVisibility() == 0) {
            this.d.setEnabled(z && this.g.isChecked());
        } else {
            this.d.setEnabled(z);
        }
    }

    private void a() {
        this.i = new com.naver.glink.android.sdk.ui.profile.a(new a.InterfaceC0091a() { // from class: com.naver.glink.android.sdk.ui.profile.CafeJoinView.9
            @Override // com.naver.glink.android.sdk.ui.profile.a.InterfaceC0091a
            public void a() {
                if (CafeJoinView.this.d != null) {
                    CafeJoinView.this.d.setEnabled(false);
                    CafeJoinView.this.j = null;
                }
            }

            @Override // com.naver.glink.android.sdk.ui.profile.a.InterfaceC0091a
            public void a(Responses.AvailableResponse availableResponse, String str, boolean z, int i) {
                if (CafeJoinView.this.i != null) {
                    CafeJoinView.this.a(str, z, i);
                    CafeJoinView.this.j = availableResponse;
                }
            }

            @Override // com.naver.glink.android.sdk.ui.profile.a.InterfaceC0091a
            public void a(Response response) {
                if (response != null && (response instanceof Responses.JoinResponse) && ((Responses.JoinResponse) response).success && CafeJoinView.this.k != null) {
                    CafeJoinView.this.k.a(response);
                }
            }

            @Override // com.naver.glink.android.sdk.ui.profile.a.InterfaceC0091a
            public void a(Response response, VolleyError volleyError) {
                if (CafeJoinView.this.k != null) {
                    CafeJoinView.this.k.b(response);
                }
            }
        });
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        super.onDetachedFromWindow();
        this.i = null;
        this.k = null;
        this.j = null;
    }

    public void setCafeJoinListener(a aVar) {
        this.k = aVar;
    }
}
