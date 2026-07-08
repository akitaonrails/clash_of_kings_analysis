package com.elex.timeline.widget.alphatabs;

import android.content.Context;
import android.content.res.TypedArray;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.RectF;
import android.graphics.Typeface;
import android.graphics.drawable.BitmapDrawable;
import android.os.Looper;
import android.util.AttributeSet;
import android.util.TypedValue;
import android.view.View;
import androidx.core.internal.view.SupportMenu;
import com.elex.timeline.R;

/* JADX INFO: loaded from: classes3.dex */
public class AlphaTabView extends View {
    private boolean isShowPoint;
    private boolean isShowRemove;
    private float mAlpha;
    private int mBadgeBackgroundColor;
    private int mBadgeNumber;
    private Context mContext;
    private Paint.FontMetricsInt mFmi;
    private Rect mIconAvailableRect;
    private Rect mIconDrawRect;
    private Bitmap mIconNormal;
    private Bitmap mIconSelected;
    private int mPadding;
    private Paint mSelectedPaint;
    private String mText;
    private Rect mTextBound;
    private int mTextColorNormal;
    private int mTextColorSelected;
    private Paint mTextPaint;
    private int mTextSize;

    public AlphaTabView(Context context) {
        this(context, null);
        this.mContext = context;
    }

    public AlphaTabView(Context context, AttributeSet attributeSet) {
        this(context, attributeSet, 0);
        this.mContext = context;
    }

    public AlphaTabView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mTextColorNormal = -6710887;
        this.mTextColorSelected = -12140517;
        this.mTextSize = 12;
        this.mPadding = 5;
        this.mSelectedPaint = new Paint();
        this.mIconAvailableRect = new Rect();
        this.mIconDrawRect = new Rect();
        this.mBadgeBackgroundColor = SupportMenu.CATEGORY_MASK;
        this.mContext = context;
        this.mTextSize = (int) TypedValue.applyDimension(2, this.mTextSize, getResources().getDisplayMetrics());
        this.mPadding = (int) TypedValue.applyDimension(1, this.mPadding, getResources().getDisplayMetrics());
        TypedArray typedArrayObtainStyledAttributes = context.obtainStyledAttributes(attributeSet, R.styleable.AlphaTabView);
        BitmapDrawable bitmapDrawable = (BitmapDrawable) typedArrayObtainStyledAttributes.getDrawable(R.styleable.AlphaTabView_tabIconNormal);
        if (bitmapDrawable != null) {
            this.mIconNormal = bitmapDrawable.getBitmap();
        }
        BitmapDrawable bitmapDrawable2 = (BitmapDrawable) typedArrayObtainStyledAttributes.getDrawable(R.styleable.AlphaTabView_tabIconSelected);
        if (bitmapDrawable2 != null) {
            this.mIconSelected = bitmapDrawable2.getBitmap();
        }
        Bitmap bitmap = this.mIconNormal;
        if (bitmap != null) {
            Bitmap bitmap2 = this.mIconSelected;
            this.mIconSelected = bitmap2 != null ? bitmap2 : bitmap;
        } else {
            Bitmap bitmap3 = this.mIconSelected;
            this.mIconNormal = bitmap3 != null ? bitmap3 : bitmap;
        }
        this.mText = typedArrayObtainStyledAttributes.getString(R.styleable.AlphaTabView_tabText);
        this.mTextSize = typedArrayObtainStyledAttributes.getDimensionPixelSize(R.styleable.AlphaTabView_tabTextSize, this.mTextSize);
        this.mTextColorNormal = typedArrayObtainStyledAttributes.getColor(R.styleable.AlphaTabView_textColorNormal, this.mTextColorNormal);
        this.mTextColorSelected = typedArrayObtainStyledAttributes.getColor(R.styleable.AlphaTabView_textColorSelected, this.mTextColorSelected);
        this.mBadgeBackgroundColor = typedArrayObtainStyledAttributes.getColor(R.styleable.AlphaTabView_badgeBackgroundColor, this.mBadgeBackgroundColor);
        this.mPadding = (int) typedArrayObtainStyledAttributes.getDimension(R.styleable.AlphaTabView_paddingTexwithIcon, this.mPadding);
        typedArrayObtainStyledAttributes.recycle();
        initText();
    }

    public void setTabText(String str) {
        this.mText = str;
    }

    private void initText() {
        if (this.mText != null) {
            this.mTextBound = new Rect();
            Paint paint = new Paint();
            this.mTextPaint = paint;
            paint.setTextSize(this.mTextSize);
            this.mTextPaint.setAntiAlias(true);
            this.mTextPaint.setDither(true);
            Paint paint2 = this.mTextPaint;
            String str = this.mText;
            paint2.getTextBounds(str, 0, str.length(), this.mTextBound);
            this.mFmi = this.mTextPaint.getFontMetricsInt();
        }
    }

    @Override // android.view.View
    protected void onMeasure(int i, int i2) {
        super.onMeasure(i, i2);
        if (this.mText == null && (this.mIconNormal == null || this.mIconSelected == null)) {
            throw new IllegalArgumentException("必须设置 tabText 或者 tabIconSelected、tabIconNormal 两个，或者全部设置");
        }
        int paddingLeft = getPaddingLeft();
        int paddingTop = getPaddingTop();
        int paddingRight = getPaddingRight();
        int paddingBottom = getPaddingBottom();
        int measuredWidth = (getMeasuredWidth() - paddingLeft) - paddingRight;
        int measuredHeight = (getMeasuredHeight() - paddingTop) - paddingBottom;
        String str = this.mText;
        if (str != null && this.mIconNormal != null) {
            this.mIconAvailableRect.set(paddingLeft, paddingTop, paddingLeft + measuredWidth, (measuredHeight - (this.mTextBound.height() + this.mPadding)) + paddingTop);
            int iWidth = paddingLeft + ((measuredWidth - this.mTextBound.width()) / 2);
            int i3 = this.mIconAvailableRect.bottom + this.mPadding;
            Rect rect = this.mTextBound;
            rect.set(iWidth, i3, rect.width() + iWidth, this.mTextBound.height() + i3);
            return;
        }
        if (str == null) {
            this.mIconAvailableRect.set(paddingLeft, paddingTop, measuredWidth + paddingLeft, measuredHeight + paddingTop);
        } else if (this.mIconNormal == null) {
            int iWidth2 = paddingLeft + ((measuredWidth - this.mTextBound.width()) / 2);
            int iHeight = paddingTop + ((measuredHeight - this.mTextBound.height()) / 2);
            Rect rect2 = this.mTextBound;
            rect2.set(iWidth2, iHeight, rect2.width() + iWidth2, this.mTextBound.height() + iHeight);
        }
    }

    @Override // android.view.View
    protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
        int iCeil = (int) Math.ceil(this.mAlpha * 255.0f);
        Bitmap bitmap = this.mIconNormal;
        if (bitmap != null && this.mIconSelected != null) {
            Rect rectAvailableToDrawRect = availableToDrawRect(this.mIconAvailableRect, bitmap);
            this.mSelectedPaint.reset();
            this.mSelectedPaint.setAntiAlias(true);
            this.mSelectedPaint.setFilterBitmap(true);
            this.mSelectedPaint.setAlpha(255 - iCeil);
            canvas.drawBitmap(this.mIconNormal, (Rect) null, rectAvailableToDrawRect, this.mSelectedPaint);
            this.mSelectedPaint.reset();
            this.mSelectedPaint.setAntiAlias(true);
            this.mSelectedPaint.setFilterBitmap(true);
            this.mSelectedPaint.setAlpha(iCeil);
            canvas.drawBitmap(this.mIconSelected, (Rect) null, rectAvailableToDrawRect, this.mSelectedPaint);
        }
        if (this.mText != null) {
            this.mTextPaint.setColor(this.mTextColorNormal);
            this.mTextPaint.setAlpha(255 - iCeil);
            canvas.drawText(this.mText, this.mTextBound.left, this.mTextBound.bottom - (this.mFmi.bottom / 2), this.mTextPaint);
            this.mTextPaint.setColor(this.mTextColorSelected);
            this.mTextPaint.setAlpha(iCeil);
            canvas.drawText(this.mText, this.mTextBound.left, this.mTextBound.bottom - (this.mFmi.bottom / 2), this.mTextPaint);
        }
        if (this.isShowRemove) {
            return;
        }
        drawBadge(canvas);
    }

    private void drawBadge(Canvas canvas) {
        int iDp2px;
        Bitmap bitmapCreateBitmap;
        int measuredWidth = getMeasuredWidth() / 14;
        int measuredHeight = getMeasuredHeight() / 9;
        if (measuredWidth >= measuredHeight) {
            measuredWidth = measuredHeight;
        }
        int i = this.mBadgeNumber;
        if (i > 0) {
            Paint paint = new Paint();
            paint.setColor(this.mBadgeBackgroundColor);
            paint.setAntiAlias(true);
            int i2 = this.mBadgeNumber;
            String strValueOf = i2 > 99 ? "99+" : String.valueOf(i2);
            float f = measuredWidth;
            float f2 = f / 1.5f;
            if (f2 == 0.0f) {
                f2 = 5.0f;
            }
            int iDp2px2 = (int) dp2px(this.mContext, f);
            if (strValueOf.length() == 1) {
                iDp2px = (int) dp2px(this.mContext, f);
                bitmapCreateBitmap = Bitmap.createBitmap(iDp2px, iDp2px2, Bitmap.Config.ARGB_8888);
            } else if (strValueOf.length() == 2) {
                iDp2px = (int) dp2px(this.mContext, measuredWidth + 5);
                bitmapCreateBitmap = Bitmap.createBitmap(iDp2px, iDp2px2, Bitmap.Config.ARGB_8888);
            } else {
                iDp2px = (int) dp2px(this.mContext, measuredWidth + 8);
                bitmapCreateBitmap = Bitmap.createBitmap(iDp2px, iDp2px, Bitmap.Config.ARGB_8888);
            }
            Canvas canvas2 = new Canvas(bitmapCreateBitmap);
            float f3 = iDp2px;
            float f4 = iDp2px2;
            canvas2.drawRoundRect(new RectF(0.0f, 0.0f, f3, f4), 50.0f, 50.0f, paint);
            Paint paint2 = new Paint();
            paint2.setColor(-1);
            paint2.setTextSize(dp2px(this.mContext, f2));
            paint2.setAntiAlias(true);
            paint2.setTextAlign(Paint.Align.CENTER);
            paint2.setTypeface(Typeface.DEFAULT_BOLD);
            Paint.FontMetrics fontMetrics = paint2.getFontMetrics();
            canvas2.drawText(strValueOf, f3 / 2.0f, ((f4 / 2.0f) - fontMetrics.descent) + ((fontMetrics.descent - fontMetrics.ascent) / 2.0f), paint2);
            canvas.drawBitmap(bitmapCreateBitmap, (getMeasuredWidth() / 10) * 6.0f, dp2px(this.mContext, 5.0f), (Paint) null);
            bitmapCreateBitmap.recycle();
            return;
        }
        if (i != 0 && this.isShowPoint) {
            Paint paint3 = new Paint();
            paint3.setColor(this.mBadgeBackgroundColor);
            paint3.setAntiAlias(true);
            float measuredWidth2 = (getMeasuredWidth() / 10) * 6.0f;
            float fDp2px = dp2px(getContext(), 5.0f);
            if (measuredWidth > 10) {
                measuredWidth = 10;
            }
            float fDp2px2 = dp2px(getContext(), measuredWidth);
            canvas.drawOval(new RectF(measuredWidth2, fDp2px, measuredWidth2 + fDp2px2, fDp2px2 + fDp2px), paint3);
        }
    }

    public void showPoint() {
        this.isShowRemove = false;
        this.mBadgeNumber = -1;
        this.isShowPoint = true;
        invalidate();
    }

    public void showNumber(int i) {
        this.isShowRemove = false;
        this.isShowPoint = false;
        this.mBadgeNumber = i;
        if (i > 0) {
            invalidate();
        } else {
            this.isShowRemove = true;
            invalidate();
        }
    }

    public void removeShow() {
        this.mBadgeNumber = 0;
        this.isShowPoint = false;
        this.isShowRemove = true;
        invalidate();
    }

    public int getBadgeNumber() {
        return this.mBadgeNumber;
    }

    public boolean isShowPoint() {
        return this.isShowPoint;
    }

    private Rect availableToDrawRect(Rect rect, Bitmap bitmap) {
        float fHeight;
        float fWidth = (rect.width() * 1.0f) / bitmap.getWidth();
        float fHeight2 = (rect.height() * 1.0f) / bitmap.getHeight();
        float fWidth2 = 0.0f;
        if (fWidth > fHeight2) {
            fWidth2 = (rect.width() - (fHeight2 * bitmap.getWidth())) / 2.0f;
            fHeight = 0.0f;
        } else {
            fHeight = (rect.height() - (fWidth * bitmap.getHeight())) / 2.0f;
        }
        this.mIconDrawRect.set((int) (rect.left + fWidth2 + 0.5f), (int) (rect.top + fHeight + 0.5f), (int) ((rect.right - fWidth2) + 0.5f), (int) ((rect.bottom - fHeight) + 0.5f));
        return this.mIconDrawRect;
    }

    public void setIconAlpha(float f) {
        if (f < 0.0f || f > 1.0f) {
            throw new IllegalArgumentException("透明度必须是 0.0 - 1.0");
        }
        this.mAlpha = f;
        invalidateView();
    }

    private void invalidateView() {
        if (Looper.getMainLooper() == Looper.myLooper()) {
            invalidate();
        } else {
            postInvalidate();
        }
    }

    private float dp2px(Context context, float f) {
        return (int) (f * context.getResources().getDisplayMetrics().density);
    }
}
