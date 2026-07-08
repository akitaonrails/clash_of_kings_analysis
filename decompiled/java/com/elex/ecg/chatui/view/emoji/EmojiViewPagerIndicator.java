package com.elex.ecg.chatui.view.emoji;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.util.AttributeSet;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;
import com.elex.chatservice.R;
import com.elex.chatservice.util.ScaleUtil;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class EmojiViewPagerIndicator extends LinearLayout {
    private Context context;
    private int dotHeight;
    private List<ImageView> dotViews;
    private Bitmap selectedBitmap;
    private Bitmap unselectedBitmap;

    public EmojiViewPagerIndicator(Context context, AttributeSet attributeSet, int i) {
        this(context, null);
    }

    public EmojiViewPagerIndicator(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.dotHeight = 12;
        init(context, attributeSet);
    }

    public EmojiViewPagerIndicator(Context context) {
        this(context, null);
    }

    private void init(Context context, AttributeSet attributeSet) {
        this.context = context;
        this.dotHeight = ScaleUtil.dip2px(context, this.dotHeight);
        this.selectedBitmap = BitmapFactory.decodeResource(context.getResources(), R.drawable.dot_emoj_selected);
        this.unselectedBitmap = BitmapFactory.decodeResource(context.getResources(), R.drawable.dot_emoj_unselected);
        setGravity(1);
    }

    public void clearAllDotViews() {
        removeAllViews();
    }

    public void init(int i) {
        this.dotViews = new ArrayList();
        for (int i2 = 0; i2 < i; i2++) {
            RelativeLayout relativeLayout = new RelativeLayout(this.context);
            int i3 = this.dotHeight;
            ViewGroup.LayoutParams layoutParams = new LinearLayout.LayoutParams(i3, i3);
            RelativeLayout.LayoutParams layoutParams2 = new RelativeLayout.LayoutParams(-2, -2);
            layoutParams2.addRule(13);
            ImageView imageView = new ImageView(this.context);
            if (i2 == 0) {
                imageView.setImageBitmap(this.selectedBitmap);
                relativeLayout.addView(imageView, layoutParams2);
            } else {
                imageView.setImageBitmap(this.unselectedBitmap);
                relativeLayout.addView(imageView, layoutParams2);
            }
            addView(relativeLayout, layoutParams);
            this.dotViews.add(imageView);
        }
    }

    public void updateIndicator(int i) {
        if (this.dotViews == null) {
            return;
        }
        for (int i2 = 0; i2 < this.dotViews.size(); i2++) {
            if (i2 >= i) {
                this.dotViews.get(i2).setVisibility(8);
                ((View) this.dotViews.get(i2).getParent()).setVisibility(8);
            } else {
                this.dotViews.get(i2).setVisibility(0);
                ((View) this.dotViews.get(i2).getParent()).setVisibility(0);
            }
        }
        if (i > this.dotViews.size()) {
            int size = i - this.dotViews.size();
            for (int i3 = 0; i3 < size; i3++) {
                RelativeLayout relativeLayout = new RelativeLayout(this.context);
                int i4 = this.dotHeight;
                ViewGroup.LayoutParams layoutParams = new LinearLayout.LayoutParams(i4, i4);
                RelativeLayout.LayoutParams layoutParams2 = new RelativeLayout.LayoutParams(-2, -2);
                layoutParams2.addRule(13);
                ImageView imageView = new ImageView(this.context);
                imageView.setImageBitmap(this.unselectedBitmap);
                relativeLayout.addView(imageView, layoutParams2);
                relativeLayout.setVisibility(8);
                imageView.setVisibility(8);
                addView(relativeLayout, layoutParams);
                this.dotViews.add(imageView);
            }
        }
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        super.onDetachedFromWindow();
        Bitmap bitmap = this.selectedBitmap;
        if (bitmap != null) {
            bitmap.recycle();
        }
        Bitmap bitmap2 = this.unselectedBitmap;
        if (bitmap2 != null) {
            bitmap2.recycle();
        }
    }

    public void selectTo(int i) {
        List<ImageView> list = this.dotViews;
        if (list == null) {
            return;
        }
        for (ImageView imageView : list) {
            if (imageView != null) {
                imageView.setImageBitmap(this.unselectedBitmap);
            }
        }
        if (this.dotViews.size() <= i || i < 0) {
            return;
        }
        this.dotViews.get(i).setImageBitmap(this.selectedBitmap);
    }

    public void selectTo(int i, int i2) {
        ImageView imageView = this.dotViews.get(i);
        ImageView imageView2 = this.dotViews.get(i2);
        imageView.setImageBitmap(this.unselectedBitmap);
        imageView2.setImageBitmap(this.selectedBitmap);
    }
}
