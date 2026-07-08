package com.elex.chatservice.view.misc.ui.Components;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.util.AttributeSet;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import androidx.core.view.InputDeviceCompat;
import androidx.core.view.ViewCompat;
import com.elex.chatservice.view.misc.messenger.FileLog;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes3.dex */
public class FrameLayoutFixed extends FrameLayout {
    private final ArrayList<View> mMatchParentChildren;

    public FrameLayoutFixed(Context context) {
        super(context);
        this.mMatchParentChildren = new ArrayList<>(1);
    }

    public FrameLayoutFixed(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mMatchParentChildren = new ArrayList<>(1);
    }

    public FrameLayoutFixed(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mMatchParentChildren = new ArrayList<>(1);
    }

    public final int getMeasuredStateFixed(View view) {
        return ((view.getMeasuredHeight() >> 16) & InputDeviceCompat.SOURCE_ANY) | (view.getMeasuredWidth() & ViewCompat.MEASURED_STATE_MASK);
    }

    public static int resolveSizeAndStateFixed(int i, int i2, int i3) {
        int mode = View.MeasureSpec.getMode(i2);
        int size = View.MeasureSpec.getSize(i2);
        if (mode != Integer.MIN_VALUE) {
            if (mode == 1073741824) {
                i = size;
            }
        } else if (size < i) {
            i = 16777216 | size;
        }
        return i | ((-16777216) & i3);
    }

    @Override // android.widget.FrameLayout, android.view.View
    protected void onMeasure(int i, int i2) {
        int childMeasureSpec;
        int childMeasureSpec2;
        try {
            int childCount = getChildCount();
            boolean z = (View.MeasureSpec.getMode(i) == 1073741824 && View.MeasureSpec.getMode(i2) == 1073741824) ? false : true;
            this.mMatchParentChildren.clear();
            int measuredStateFixed = 0;
            int iMax = 0;
            int iMax2 = 0;
            for (int i3 = 0; i3 < childCount; i3++) {
                View childAt = getChildAt(i3);
                if (childAt.getVisibility() != 8) {
                    measureChildWithMargins(childAt, i, 0, i2, 0);
                    FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) childAt.getLayoutParams();
                    iMax2 = Math.max(iMax2, childAt.getMeasuredWidth() + layoutParams.leftMargin + layoutParams.rightMargin);
                    iMax = Math.max(iMax, childAt.getMeasuredHeight() + layoutParams.topMargin + layoutParams.bottomMargin);
                    measuredStateFixed |= getMeasuredStateFixed(childAt);
                    if (z && (layoutParams.width == -1 || layoutParams.height == -1)) {
                        this.mMatchParentChildren.add(childAt);
                    }
                }
            }
            int i4 = measuredStateFixed;
            int paddingLeft = iMax2 + getPaddingLeft() + getPaddingRight();
            int iMax3 = Math.max(iMax + getPaddingTop() + getPaddingBottom(), getSuggestedMinimumHeight());
            int iMax4 = Math.max(paddingLeft, getSuggestedMinimumWidth());
            Drawable foreground = getForeground();
            if (foreground != null) {
                iMax3 = Math.max(iMax3, foreground.getMinimumHeight());
                iMax4 = Math.max(iMax4, foreground.getMinimumWidth());
            }
            setMeasuredDimension(resolveSizeAndStateFixed(iMax4, i, i4), resolveSizeAndStateFixed(iMax3, i2, i4 << 16));
            int size = this.mMatchParentChildren.size();
            if (size > 1) {
                for (int i5 = 0; i5 < size; i5++) {
                    View view = this.mMatchParentChildren.get(i5);
                    ViewGroup.MarginLayoutParams marginLayoutParams = (ViewGroup.MarginLayoutParams) view.getLayoutParams();
                    if (marginLayoutParams.width == -1) {
                        childMeasureSpec = View.MeasureSpec.makeMeasureSpec((((getMeasuredWidth() - getPaddingLeft()) - getPaddingRight()) - marginLayoutParams.leftMargin) - marginLayoutParams.rightMargin, 1073741824);
                    } else {
                        childMeasureSpec = getChildMeasureSpec(i, getPaddingLeft() + getPaddingRight() + marginLayoutParams.leftMargin + marginLayoutParams.rightMargin, marginLayoutParams.width);
                    }
                    if (marginLayoutParams.height == -1) {
                        childMeasureSpec2 = View.MeasureSpec.makeMeasureSpec((((getMeasuredHeight() - getPaddingTop()) - getPaddingBottom()) - marginLayoutParams.topMargin) - marginLayoutParams.bottomMargin, 1073741824);
                    } else {
                        childMeasureSpec2 = getChildMeasureSpec(i2, getPaddingTop() + getPaddingBottom() + marginLayoutParams.topMargin + marginLayoutParams.bottomMargin, marginLayoutParams.height);
                    }
                    view.measure(childMeasureSpec, childMeasureSpec2);
                }
            }
        } catch (Exception e) {
            FileLog.e("tmessages", e);
            try {
                super.onMeasure(i, i2);
            } catch (Exception e2) {
                FileLog.e("tmessages", e2);
            }
        }
    }
}
