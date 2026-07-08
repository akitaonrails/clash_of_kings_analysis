package com.naver.glink.android.sdk.configure;

import android.R;
import android.app.Activity;
import android.content.Context;
import android.content.res.ColorStateList;
import android.content.res.Resources;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.PorterDuff;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.LayerDrawable;
import android.graphics.drawable.StateListDrawable;
import android.util.SparseIntArray;
import android.util.StateSet;
import android.view.View;
import android.widget.Button;
import android.widget.ImageView;
import android.widget.SeekBar;
import android.widget.TextView;
import androidx.core.content.ContextCompat;
import com.bumptech.glide.Glide;
import com.bumptech.glide.load.Transformation;
import com.bumptech.glide.load.engine.Resource;
import com.bumptech.glide.load.engine.bitmap_recycle.BitmapPool;
import com.bumptech.glide.load.resource.bitmap.BitmapResource;
import com.bumptech.glide.request.target.BitmapImageViewTarget;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.a.p;

/* JADX INFO: compiled from: SdkTheme.java */
/* JADX INFO: loaded from: classes5.dex */
public class c {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final String f133a = "#00c73c";
    private static final int d = Color.parseColor(f133a);
    public final int b;
    public final int c;
    private final int e;
    private SparseIntArray f;

    public c(String str, String str2) {
        this.b = Color.parseColor(str);
        this.e = Color.parseColor(str.replace("#", "#5b"));
        this.c = Color.parseColor(str2);
    }

    private boolean g(View view) {
        return view == null || com.naver.glink.android.sdk.c.k() == null;
    }

    private Context a() {
        return com.naver.glink.android.sdk.c.k();
    }

    public void a(View view) {
        if (g(view)) {
            return;
        }
        StateListDrawable stateListDrawable = new StateListDrawable();
        stateListDrawable.addState(new int[]{R.attr.state_activated}, a(this.b));
        stateListDrawable.addState(StateSet.WILD_CARD, a(this.c));
        p.a(view, stateListDrawable);
    }

    public void b(View view) {
        if (g(view)) {
            return;
        }
        StateListDrawable stateListDrawable = new StateListDrawable();
        stateListDrawable.addState(new int[]{R.attr.state_selected}, a(this.b));
        stateListDrawable.addState(StateSet.WILD_CARD, b(com.naver.glink.android.sdk.R.drawable.empty_rectangle_background));
        p.a(view, stateListDrawable);
    }

    public void a(View view, int i) {
        if (g(view)) {
            return;
        }
        StateListDrawable stateListDrawable = new StateListDrawable();
        stateListDrawable.addState(new int[]{R.attr.state_pressed}, a(a(), 153));
        stateListDrawable.addState(StateSet.WILD_CARD, a(a(), 230));
        p.a(view.findViewById(com.naver.glink.android.sdk.R.id.floating_button_background), stateListDrawable);
        view.findViewById(com.naver.glink.android.sdk.R.id.floating_button_image).setBackgroundResource(i);
    }

    public void a(SeekBar seekBar) {
        if (g(seekBar)) {
            return;
        }
        ((LayerDrawable) seekBar.getProgressDrawable()).findDrawableByLayerId(R.id.progress).setColorFilter(this.b, PorterDuff.Mode.SRC_IN);
    }

    public void c(View view) {
        if (g(view)) {
            return;
        }
        ((TextView) view.findViewById(com.naver.glink.android.sdk.R.id.name)).setTextColor(b());
        d(view.findViewById(com.naver.glink.android.sdk.R.id.disclosure_icon));
    }

    public void d(View view) {
        if (g(view)) {
            return;
        }
        Drawable drawableB = b(com.naver.glink.android.sdk.R.drawable.gl_ls_boards_btn_move_on);
        Drawable drawableB2 = b(com.naver.glink.android.sdk.R.drawable.gl_ls_boards_btn_move_off);
        if (drawableB == null || drawableB2 == null) {
            return;
        }
        if (this.b != d) {
            drawableB.setColorFilter(this.b, PorterDuff.Mode.SRC_IN);
        }
        StateListDrawable stateListDrawable = new StateListDrawable();
        stateListDrawable.addState(new int[]{R.attr.state_activated}, drawableB);
        stateListDrawable.addState(new int[]{R.attr.state_pressed}, drawableB);
        stateListDrawable.addState(StateSet.WILD_CARD, drawableB2);
        p.a(view, stateListDrawable);
    }

    public void e(View view) {
        if (g(view)) {
            return;
        }
        ((TextView) view.findViewById(com.naver.glink.android.sdk.R.id.name)).setTextColor(b());
        StateListDrawable stateListDrawable = new StateListDrawable();
        stateListDrawable.addState(new int[]{R.attr.state_activated}, a(a(), 255));
        p.a(view.findViewById(com.naver.glink.android.sdk.R.id.check_icon), stateListDrawable);
    }

    public void a(Button button) {
        if (g(button)) {
            return;
        }
        if (com.naver.glink.android.sdk.c.c()) {
            com.naver.glink.android.sdk.c.e().f(button);
        } else {
            button.setTextColor(com.naver.glink.android.sdk.c.e().b);
            h(button);
        }
    }

    private void h(View view) {
        if (g(view)) {
            return;
        }
        Drawable drawableB = b(com.naver.glink.android.sdk.R.drawable.empty_rectangle_background_pressed);
        Drawable drawableB2 = b(com.naver.glink.android.sdk.R.drawable.empty_rectangle_background);
        if (drawableB == null || drawableB2 == null) {
            return;
        }
        if (drawableB instanceof GradientDrawable) {
            ((GradientDrawable) drawableB).setColor(this.e);
        }
        if (drawableB2 instanceof GradientDrawable) {
            ((GradientDrawable) drawableB2).setStroke(n.a(1.0f), this.b);
        }
        StateListDrawable stateListDrawable = new StateListDrawable();
        stateListDrawable.addState(new int[]{R.attr.state_pressed}, drawableB);
        stateListDrawable.addState(StateSet.WILD_CARD, drawableB2);
        p.a(view, stateListDrawable);
    }

    public void f(View view) {
        if (g(view)) {
            return;
        }
        StateListDrawable stateListDrawable = new StateListDrawable();
        stateListDrawable.addState(new int[]{R.attr.state_pressed}, a(this.e));
        stateListDrawable.addState(new int[]{-16842910}, a(Color.parseColor("#f2f2f2")));
        stateListDrawable.addState(StateSet.WILD_CARD, a(this.b));
        p.a(view, stateListDrawable);
    }

    private Drawable a(int i) {
        return a(i, 255);
    }

    private Drawable a(int i, int i2) {
        new ColorDrawable(i).setAlpha(i2);
        return new ColorDrawable(i);
    }

    private Drawable a(Context context, int i) {
        Drawable drawable = context.getResources().getDrawable(com.naver.glink.android.sdk.R.drawable.floating_button_background);
        if (drawable instanceof GradientDrawable) {
            ((GradientDrawable) drawable).setColor(this.b);
        }
        drawable.setAlpha(i);
        return drawable;
    }

    private Drawable b(int i) {
        Activity activityK = com.naver.glink.android.sdk.c.k();
        if (activityK == null) {
            return null;
        }
        return ContextCompat.getDrawable(activityK, i);
    }

    private ColorStateList b() {
        return new ColorStateList(new int[][]{new int[]{R.attr.state_activated}, StateSet.WILD_CARD}, new int[]{this.b, Color.parseColor("#ff000000")});
    }

    public void a(final Resources resources, int i, ImageView imageView) {
        if (this.f == null) {
            SparseIntArray sparseIntArray = new SparseIntArray();
            this.f = sparseIntArray;
            sparseIntArray.put(com.naver.glink.android.sdk.R.id.float_menu, com.naver.glink.android.sdk.R.drawable.gl_icon_close_normal);
            this.f.put(com.naver.glink.android.sdk.R.id.float_item_cafe, com.naver.glink.android.sdk.R.drawable.gl_icon_home_normal);
            this.f.put(com.naver.glink.android.sdk.R.id.float_item_capture, com.naver.glink.android.sdk.R.drawable.gl_icon_capture_normal);
            this.f.put(com.naver.glink.android.sdk.R.id.float_item_video, com.naver.glink.android.sdk.R.drawable.gl_icon_video_normal);
            this.f.put(com.naver.glink.android.sdk.R.id.float_item_write, com.naver.glink.android.sdk.R.drawable.gl_icon_write_normal);
        }
        int i2 = this.f.get(i, -1);
        if (g(imageView) || resources == null || i2 == -1) {
            return;
        }
        Glide.with(com.naver.glink.android.sdk.c.k()).load(Integer.valueOf(i2)).asBitmap().transform(new Transformation[]{new a(com.naver.glink.android.sdk.c.k(), this.b)}).into(new BitmapImageViewTarget(imageView) { // from class: com.naver.glink.android.sdk.configure.c.1
            /* JADX INFO: Access modifiers changed from: protected */
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // com.bumptech.glide.request.target.BitmapImageViewTarget, com.bumptech.glide.request.target.ImageViewTarget
            public void setResource(Bitmap bitmap) {
                StateListDrawable stateListDrawable = new StateListDrawable();
                BitmapDrawable bitmapDrawable = new BitmapDrawable(resources, bitmap);
                bitmapDrawable.setAlpha(217);
                stateListDrawable.addState(new int[]{R.attr.state_pressed}, bitmapDrawable);
                stateListDrawable.addState(StateSet.WILD_CARD, new BitmapDrawable(resources, bitmap));
                getView().setImageDrawable(stateListDrawable);
            }
        });
    }

    /* JADX INFO: compiled from: SdkTheme.java */
    private static class a implements Transformation<Bitmap> {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private final BitmapPool f135a;
        private final int b;

        private a(Context context, int i) {
            this(Glide.get(context).getBitmapPool(), i);
        }

        private a(BitmapPool bitmapPool, int i) {
            this.f135a = bitmapPool;
            this.b = i;
        }

        public Resource<Bitmap> transform(Resource<Bitmap> resource, int i, int i2) {
            Bitmap bitmap = resource.get();
            int width = bitmap.getWidth();
            int height = bitmap.getHeight();
            Bitmap.Config config = bitmap.getConfig() != null ? bitmap.getConfig() : Bitmap.Config.ARGB_8888;
            Bitmap bitmapCreateBitmap = this.f135a.get(width, height, config);
            if (bitmapCreateBitmap == null) {
                bitmapCreateBitmap = Bitmap.createBitmap(width, height, config);
            }
            Canvas canvas = new Canvas(bitmapCreateBitmap);
            Paint paint = new Paint();
            paint.setColor(this.b);
            paint.setAntiAlias(true);
            canvas.drawCircle(width / 2, height / 2, r6 - 11, paint);
            canvas.drawBitmap(bitmap, 0.0f, 0.0f, paint);
            return BitmapResource.obtain(bitmapCreateBitmap, this.f135a);
        }

        public String getId() {
            return "WidgetTransformation(" + this.b + ")";
        }
    }
}
