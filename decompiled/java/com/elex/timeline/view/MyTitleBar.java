package com.elex.timeline.view;

import android.content.Context;
import android.content.res.Resources;
import android.graphics.drawable.Drawable;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import com.elex.timeline.R;
import java.util.LinkedList;

/* JADX INFO: loaded from: classes3.dex */
public class MyTitleBar extends ViewGroup implements View.OnClickListener {
    private static final int DEFAULT_ACTION_TEXT_SIZE = 15;
    private static final int DEFAULT_MAIN_TEXT_SIZE = 18;
    private static final int DEFAULT_SUB_TEXT_SIZE = 12;
    private static final int DEFAULT_TITLE_BAR_HEIGHT = 48;
    private static final String STATUS_BAR_HEIGHT_RES_NAME = "status_bar_height";
    private int mActionPadding;
    private int mActionTextColor;
    private LinearLayout mCenterLayout;
    private TextView mCenterText;
    private View mCustomCenterView;
    private View mDividerView;
    private int mHeight;
    private boolean mImmersive;
    private LinearLayout mLeftLayout;
    private TextView mLeftText;
    private int mOutPadding;
    private LinearLayout mRightLayout;
    private TextView mRightText;
    private int mScreenWidth;
    private int mStatusBarHeight;
    private TextView mSubTitleText;

    public interface Action {
        int getDrawable();

        String getText();

        void performAction(View view);
    }

    public static class ActionList extends LinkedList<Action> {
    }

    public MyTitleBar(Context context) {
        super(context);
        init(context);
    }

    public MyTitleBar(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        init(context);
    }

    public MyTitleBar(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        init(context);
    }

    private void init(Context context) {
        this.mScreenWidth = getResources().getDisplayMetrics().widthPixels;
        if (this.mImmersive) {
            this.mStatusBarHeight = getStatusBarHeight();
        }
        this.mActionPadding = dip2px(5);
        this.mOutPadding = dip2px(10);
        this.mHeight = dip2px(48);
        initView(context);
    }

    private void initView(Context context) {
        this.mLeftLayout = new LinearLayout(context);
        this.mCenterLayout = new LinearLayout(context);
        this.mRightLayout = new LinearLayout(context);
        this.mDividerView = new View(context);
        ViewGroup.LayoutParams layoutParams = new ViewGroup.LayoutParams(-2, -1);
        TextView textView = new TextView(context);
        this.mLeftText = textView;
        int i = this.mOutPadding;
        textView.setPadding(i, i, i, i);
        this.mLeftLayout.addView(this.mLeftText);
        this.mLeftLayout.setGravity(17);
        this.mLeftText.setTextSize(15.0f);
        this.mLeftText.setSingleLine();
        this.mLeftText.setGravity(16);
        this.mLeftText.setTextColor(getResources().getColor(R.color.white));
        TextView textView2 = new TextView(context);
        this.mCenterText = textView2;
        textView2.setTextColor(context.getResources().getColor(R.color.white));
        this.mSubTitleText = new TextView(context);
        this.mCenterLayout.addView(this.mCenterText);
        this.mCenterLayout.addView(this.mSubTitleText);
        this.mCenterLayout.setGravity(17);
        this.mCenterText.setTextSize(18.0f);
        this.mCenterText.setSingleLine();
        this.mCenterText.setGravity(17);
        this.mCenterText.setEllipsize(TextUtils.TruncateAt.END);
        this.mSubTitleText.setTextSize(12.0f);
        this.mSubTitleText.setSingleLine();
        this.mSubTitleText.setGravity(17);
        this.mSubTitleText.setEllipsize(TextUtils.TruncateAt.END);
        TextView textView3 = new TextView(context);
        this.mRightText = textView3;
        int i2 = this.mOutPadding;
        textView3.setPadding(i2, i2, i2, i2);
        this.mRightLayout.addView(this.mRightText);
        this.mRightLayout.setGravity(17);
        this.mRightText.setTextSize(15.0f);
        this.mRightText.setSingleLine();
        this.mRightText.setGravity(16);
        this.mRightText.setTextColor(getResources().getColor(R.color.white));
        addView(this.mLeftLayout, layoutParams);
        addView(this.mCenterLayout);
        addView(this.mRightLayout, layoutParams);
        addView(this.mDividerView, new ViewGroup.LayoutParams(-1, 1));
    }

    public void setImmersive(boolean z) {
        this.mImmersive = z;
        if (z) {
            this.mStatusBarHeight = getStatusBarHeight();
        } else {
            this.mStatusBarHeight = 0;
        }
    }

    public void setHeight(int i) {
        this.mHeight = i;
        setMeasuredDimension(getMeasuredWidth(), this.mHeight);
    }

    public void setLeftImageResource(int i) {
        this.mLeftText.setCompoundDrawablesWithIntrinsicBounds(i, 0, 0, 0);
    }

    public void setRightImageResource(int i) {
        this.mRightText.setCompoundDrawablesWithIntrinsicBounds(i, 0, 0, 0);
    }

    public void setRightText(CharSequence charSequence) {
        this.mRightText.setText(charSequence);
    }

    public void setLeftClickListener(View.OnClickListener onClickListener) {
        this.mLeftLayout.setOnClickListener(onClickListener);
    }

    public void setLeftText(CharSequence charSequence) {
        this.mLeftText.setText(charSequence);
    }

    public void setLeftText(int i) {
        this.mLeftText.setText(i);
    }

    public void setLeftTextSize(float f) {
        this.mLeftText.setTextSize(f);
    }

    public void setLeftTextColor(int i) {
        this.mLeftText.setTextColor(i);
    }

    public void setLeftVisible(boolean z) {
        this.mLeftText.setVisibility(z ? 0 : 8);
    }

    public void setTitle(CharSequence charSequence) {
        int iIndexOf = charSequence.toString().indexOf("\n");
        if (iIndexOf > 0) {
            setTitle(charSequence.subSequence(0, iIndexOf), charSequence.subSequence(iIndexOf + 1, charSequence.length()), 1);
            return;
        }
        int iIndexOf2 = charSequence.toString().indexOf("\t");
        if (iIndexOf2 > 0) {
            setTitle(charSequence.subSequence(0, iIndexOf2), "  " + ((Object) charSequence.subSequence(iIndexOf2 + 1, charSequence.length())), 0);
            return;
        }
        this.mCenterText.setText(charSequence);
        this.mSubTitleText.setVisibility(8);
    }

    private void setTitle(CharSequence charSequence, CharSequence charSequence2, int i) {
        this.mCenterLayout.setOrientation(i);
        this.mCenterText.setText(charSequence);
        this.mSubTitleText.setText(charSequence2);
        this.mSubTitleText.setVisibility(0);
    }

    public void setCenterClickListener(View.OnClickListener onClickListener) {
        this.mCenterLayout.setOnClickListener(onClickListener);
    }

    public void setTitle(int i) {
        setTitle(getResources().getString(i));
    }

    public void setTitleColor(int i) {
        this.mCenterText.setTextColor(i);
    }

    public void setTitleSize(float f) {
        this.mCenterText.setTextSize(f);
    }

    public void setTitleBackground(int i) {
        this.mCenterText.setBackgroundResource(i);
    }

    public void setSubTitleColor(int i) {
        this.mSubTitleText.setTextColor(i);
    }

    public void setSubTitleSize(float f) {
        this.mSubTitleText.setTextSize(f);
    }

    public void setCustomTitle(View view) {
        if (view == null) {
            this.mCenterText.setVisibility(0);
            View view2 = this.mCustomCenterView;
            if (view2 != null) {
                this.mCenterLayout.removeView(view2);
                return;
            }
            return;
        }
        View view3 = this.mCustomCenterView;
        if (view3 != null) {
            this.mCenterLayout.removeView(view3);
        }
        ViewGroup.LayoutParams layoutParams = new ViewGroup.LayoutParams(-1, -1);
        this.mCustomCenterView = view;
        this.mCenterLayout.addView(view, layoutParams);
        this.mCenterText.setVisibility(8);
    }

    public void setDivider(Drawable drawable) {
        this.mDividerView.setBackgroundDrawable(drawable);
    }

    public void setDividerColor(int i) {
        this.mDividerView.setBackgroundColor(i);
    }

    public void setDividerHeight(int i) {
        this.mDividerView.getLayoutParams().height = i;
    }

    public void setActionTextColor(int i) {
        this.mActionTextColor = i;
    }

    public void setOnTitleClickListener(View.OnClickListener onClickListener) {
        this.mCenterText.setOnClickListener(onClickListener);
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        Object tag = view.getTag();
        if (tag instanceof Action) {
            ((Action) tag).performAction(view);
        }
    }

    public void addActions(ActionList actionList) {
        int size = actionList.size();
        for (int i = 0; i < size; i++) {
            addAction(actionList.get(i));
        }
    }

    public View addAction(Action action) {
        return addAction(action, this.mRightLayout.getChildCount());
    }

    public View addAction(Action action, int i) {
        LinearLayout.LayoutParams layoutParams = new LinearLayout.LayoutParams(-2, -1);
        View viewInflateAction = inflateAction(action);
        this.mRightLayout.addView(viewInflateAction, i, layoutParams);
        return viewInflateAction;
    }

    public void removeAllActions() {
        this.mRightLayout.removeAllViews();
    }

    public void removeActionAt(int i) {
        this.mRightLayout.removeViewAt(i);
    }

    public void removeAction(Action action) {
        int childCount = this.mRightLayout.getChildCount();
        for (int i = 0; i < childCount; i++) {
            View childAt = this.mRightLayout.getChildAt(i);
            if (childAt != null) {
                Object tag = childAt.getTag();
                if ((tag instanceof Action) && tag.equals(action)) {
                    this.mRightLayout.removeView(childAt);
                }
            }
        }
    }

    public int getActionCount() {
        return this.mRightLayout.getChildCount();
    }

    private View inflateAction(Action action) {
        View view;
        if (TextUtils.isEmpty(action.getText())) {
            ImageView imageView = new ImageView(getContext());
            imageView.setImageResource(action.getDrawable());
            view = imageView;
        } else {
            TextView textView = new TextView(getContext());
            textView.setGravity(17);
            textView.setText(action.getText());
            textView.setTextSize(15.0f);
            int i = this.mActionTextColor;
            view = textView;
            if (i != 0) {
                textView.setTextColor(i);
                view = textView;
            }
        }
        int i2 = this.mActionPadding;
        view.setPadding(i2, 0, i2, 0);
        view.setTag(action);
        view.setOnClickListener(this);
        return view;
    }

    public TextView getLeftText() {
        return this.mLeftText;
    }

    public TextView getTitleView() {
        return this.mCenterText;
    }

    public View getViewByAction(Action action) {
        return findViewWithTag(action);
    }

    @Override // android.view.View
    protected void onMeasure(int i, int i2) {
        int size;
        if (View.MeasureSpec.getMode(i2) != 1073741824) {
            int i3 = this.mHeight;
            size = this.mStatusBarHeight + i3;
            i2 = View.MeasureSpec.makeMeasureSpec(i3, 1073741824);
        } else {
            size = View.MeasureSpec.getSize(i2) + this.mStatusBarHeight;
        }
        measureChild(this.mLeftLayout, i, i2);
        measureChild(this.mRightLayout, i, i2);
        if (this.mLeftLayout.getMeasuredWidth() > this.mRightLayout.getMeasuredWidth()) {
            this.mCenterLayout.measure(View.MeasureSpec.makeMeasureSpec(this.mScreenWidth - (this.mLeftLayout.getMeasuredWidth() * 2), 1073741824), i2);
        } else {
            this.mCenterLayout.measure(View.MeasureSpec.makeMeasureSpec(this.mScreenWidth - (this.mRightLayout.getMeasuredWidth() * 2), 1073741824), i2);
        }
        measureChild(this.mDividerView, i, i2);
        setMeasuredDimension(View.MeasureSpec.getSize(i), size);
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void onLayout(boolean z, int i, int i2, int i3, int i4) {
        LinearLayout linearLayout = this.mLeftLayout;
        linearLayout.layout(0, this.mStatusBarHeight, linearLayout.getMeasuredWidth(), this.mLeftLayout.getMeasuredHeight() + this.mStatusBarHeight);
        this.mLeftLayout.setGravity(17);
        this.mLeftLayout.setPadding(0, 20, 20, 20);
        this.mRightLayout.setPadding(20, 20, 20, 20);
        LinearLayout linearLayout2 = this.mRightLayout;
        linearLayout2.layout(this.mScreenWidth - linearLayout2.getMeasuredWidth(), this.mStatusBarHeight, this.mScreenWidth, this.mRightLayout.getMeasuredHeight() + this.mStatusBarHeight);
        this.mRightLayout.setPadding(10, 10, 10, 10);
        this.mRightLayout.setGravity(17);
        if (this.mLeftLayout.getMeasuredWidth() > this.mRightLayout.getMeasuredWidth()) {
            this.mCenterLayout.layout(this.mLeftLayout.getMeasuredWidth(), this.mStatusBarHeight, this.mScreenWidth - this.mLeftLayout.getMeasuredWidth(), getMeasuredHeight());
        } else {
            this.mCenterLayout.layout(this.mRightLayout.getMeasuredWidth(), this.mStatusBarHeight, this.mScreenWidth - this.mRightLayout.getMeasuredWidth(), getMeasuredHeight());
        }
        this.mDividerView.layout(0, getMeasuredHeight() - this.mDividerView.getMeasuredHeight(), getMeasuredWidth(), getMeasuredHeight());
    }

    public static int dip2px(int i) {
        return (int) ((i * Resources.getSystem().getDisplayMetrics().density) + 0.5f);
    }

    public static int getStatusBarHeight() {
        return getInternalDimensionSize(Resources.getSystem(), STATUS_BAR_HEIGHT_RES_NAME);
    }

    private static int getInternalDimensionSize(Resources resources, String str) {
        int identifier = resources.getIdentifier(str, "dimen", "android");
        if (identifier > 0) {
            return resources.getDimensionPixelSize(identifier);
        }
        return 0;
    }

    public void setRightClickListener(View.OnClickListener onClickListener) {
        this.mRightLayout.setOnClickListener(onClickListener);
    }

    public static abstract class ImageAction implements Action {
        private int mDrawable;

        @Override // com.elex.timeline.view.MyTitleBar.Action
        public String getText() {
            return null;
        }

        public ImageAction(int i) {
            this.mDrawable = i;
        }

        @Override // com.elex.timeline.view.MyTitleBar.Action
        public int getDrawable() {
            return this.mDrawable;
        }
    }

    public static abstract class TextAction implements Action {
        private final String mText;

        @Override // com.elex.timeline.view.MyTitleBar.Action
        public int getDrawable() {
            return 0;
        }

        public TextAction(String str) {
            this.mText = str;
        }

        @Override // com.elex.timeline.view.MyTitleBar.Action
        public String getText() {
            return this.mText;
        }
    }
}
