package skin.support.widget;

import android.content.res.TypedArray;
import android.graphics.drawable.Drawable;
import android.util.AttributeSet;
import android.widget.ImageView;
import androidx.appcompat.R;
import skin.support.content.res.SkinCompatVectorResources;

/* JADX INFO: loaded from: classes7.dex */
public class SkinCompatImageHelper extends SkinCompatHelper {
    private static final String TAG = "SkinCompatImageHelper";
    private final ImageView mView;
    private int mSrcResId = 0;
    private int mSrcCompatResId = 0;

    public SkinCompatImageHelper(ImageView imageView) {
        this.mView = imageView;
    }

    public void loadFromAttributes(AttributeSet attributeSet, int i) {
        TypedArray typedArrayObtainStyledAttributes = null;
        try {
            typedArrayObtainStyledAttributes = this.mView.getContext().obtainStyledAttributes(attributeSet, R.styleable.AppCompatImageView, i, 0);
            this.mSrcResId = typedArrayObtainStyledAttributes.getResourceId(R.styleable.AppCompatImageView_android_src, 0);
            applySkin();
        } finally {
            if (typedArrayObtainStyledAttributes != null) {
                typedArrayObtainStyledAttributes.recycle();
            }
        }
    }

    public void setImageResource(int i) {
        this.mSrcResId = i;
        applySkin();
    }

    @Override // skin.support.widget.SkinCompatHelper
    public void applySkin() {
        Drawable drawableCompat;
        int iCheckResourceId = checkResourceId(this.mSrcCompatResId);
        this.mSrcCompatResId = iCheckResourceId;
        if (iCheckResourceId != 0) {
            Drawable drawableCompat2 = SkinCompatVectorResources.getDrawableCompat(this.mView.getContext(), this.mSrcCompatResId);
            if (drawableCompat2 != null) {
                this.mView.setImageDrawable(drawableCompat2);
                return;
            }
            return;
        }
        int iCheckResourceId2 = checkResourceId(this.mSrcResId);
        this.mSrcResId = iCheckResourceId2;
        if (iCheckResourceId2 == 0 || (drawableCompat = SkinCompatVectorResources.getDrawableCompat(this.mView.getContext(), this.mSrcResId)) == null) {
            return;
        }
        this.mView.setImageDrawable(drawableCompat);
    }
}
