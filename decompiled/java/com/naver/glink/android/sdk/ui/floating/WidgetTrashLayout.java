package com.naver.glink.android.sdk.ui.floating;

import android.app.Activity;
import android.content.Context;
import android.graphics.Point;
import android.util.AttributeSet;
import android.util.Log;
import android.view.Display;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.RelativeLayout;
import com.naver.glink.android.sdk.R;

/* JADX INFO: loaded from: classes5.dex */
public class WidgetTrashLayout extends RelativeLayout {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static int f331a;
    private static volatile WidgetTrashLayout b;
    private WindowManager.LayoutParams c;
    private WindowManager d;
    private View e;
    private View f;
    private Point g;

    public WidgetTrashLayout(Context context) {
        super(context);
    }

    public WidgetTrashLayout(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public WidgetTrashLayout(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    public WidgetTrashLayout(Context context, AttributeSet attributeSet, int i, int i2) {
        super(context, attributeSet, i, i2);
    }

    public static void a(Activity activity) {
        LayoutInflater layoutInflater = activity.getLayoutInflater();
        if (b == null) {
            b = (WidgetTrashLayout) layoutInflater.inflate(R.layout.widget_trash_layout, (ViewGroup) null);
            b.b(activity);
        }
    }

    public static void a() {
        if (b != null) {
            try {
                WidgetTrashLayout widgetTrashLayout = b;
                widgetTrashLayout.d.removeView(widgetTrashLayout);
                b = null;
            } catch (Exception e) {
                Log.e("glink", "[error] closeFlotingView. " + e.getMessage());
                b = null;
            }
        }
    }

    public static boolean a(int i, int i2) {
        if (b != null) {
            int[] iArr = new int[2];
            b.e.getLocationOnScreen(iArr);
            int i3 = iArr[0];
            if (i >= i3 - f331a) {
                int width = i3 + b.e.getWidth();
                int i4 = f331a;
                if (i <= width + i4) {
                    int i5 = iArr[1];
                    if (i2 >= i5 - i4 && i2 <= i5 + b.e.getHeight() + f331a) {
                        return true;
                    }
                }
            }
        }
        return false;
    }

    public static boolean b() {
        return b != null;
    }

    public static void setBackgoundVisible(int i) {
        if (b != null) {
            b.f.setVisibility(i);
        }
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        super.onDetachedFromWindow();
        b = null;
    }

    private void b(Activity activity) {
        Display defaultDisplay = activity.getWindowManager().getDefaultDisplay();
        Point point = new Point();
        this.g = point;
        defaultDisplay.getSize(point);
        try {
            WindowManager.LayoutParams layoutParams = new WindowManager.LayoutParams();
            this.c = layoutParams;
            layoutParams.width = -2;
            this.c.height = -2;
            this.c.gravity = 51;
            this.c.x = (this.g.x / 2) - (getResources().getDimensionPixelSize(R.dimen.glink_widget_size_normal) / 2);
            this.c.y = getResources().getDimensionPixelSize(R.dimen.glink_trash_top_margine);
            this.c.format = -3;
            this.c.type = 1002;
            this.c.flags = 262152;
            WindowManager windowManager = (WindowManager) activity.getSystemService("window");
            this.d = windowManager;
            windowManager.addView(this, this.c);
            this.e = findViewById(R.id.btn_trash);
            View viewFindViewById = findViewById(R.id.trash_background);
            this.f = viewFindViewById;
            viewFindViewById.setVisibility(4);
            f331a = getResources().getDimensionPixelSize(R.dimen.glink_widget_size_normal) / 2;
        } catch (Exception e) {
            Log.e("glink", "[error] addToWindow. " + e.getMessage());
            b = null;
        }
    }
}
