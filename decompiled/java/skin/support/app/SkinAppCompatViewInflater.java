package skin.support.app;

import android.app.Activity;
import android.content.Context;
import android.content.res.TypedArray;
import android.util.AttributeSet;
import android.view.View;
import android.view.ViewParent;
import androidx.appcompat.R;
import androidx.appcompat.widget.TintContextWrapper;
import androidx.appcompat.widget.VectorEnabledTintResources;
import androidx.core.view.ViewCompat;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.google.common.base.Ascii;
import skin.support.content.res.SkinCompatVectorResources;
import skin.support.utils.Slog;
import skin.support.view.ContextThemeWrapper;
import skin.support.widget.SkinCompatAutoCompleteTextView;
import skin.support.widget.SkinCompatButton;
import skin.support.widget.SkinCompatCheckBox;
import skin.support.widget.SkinCompatCheckedTextView;
import skin.support.widget.SkinCompatEditText;
import skin.support.widget.SkinCompatFrameLayout;
import skin.support.widget.SkinCompatImageButton;
import skin.support.widget.SkinCompatImageView;
import skin.support.widget.SkinCompatLinearLayout;
import skin.support.widget.SkinCompatMultiAutoCompleteTextView;
import skin.support.widget.SkinCompatProgressBar;
import skin.support.widget.SkinCompatRadioButton;
import skin.support.widget.SkinCompatRadioGroup;
import skin.support.widget.SkinCompatRatingBar;
import skin.support.widget.SkinCompatRelativeLayout;
import skin.support.widget.SkinCompatScrollView;
import skin.support.widget.SkinCompatSeekBar;
import skin.support.widget.SkinCompatSpinner;
import skin.support.widget.SkinCompatTextView;
import skin.support.widget.SkinCompatToolbar;
import skin.support.widget.SkinCompatView;

/* JADX INFO: loaded from: classes7.dex */
public class SkinAppCompatViewInflater implements SkinLayoutInflater, SkinWrapper {
    private static final String LOG_TAG = "SkinAppCompatViewInflater";

    public SkinAppCompatViewInflater() {
        SkinCompatVectorResources.getInstance();
    }

    @Override // skin.support.app.SkinLayoutInflater
    public View createView(Context context, String str, AttributeSet attributeSet) {
        View viewCreateViewFromFV = createViewFromFV(context, str, attributeSet);
        return viewCreateViewFromFV == null ? createViewFromV7(context, str, attributeSet) : viewCreateViewFromFV;
    }

    /* JADX WARN: Failed to restore switch over string. Please report as a decompilation issue */
    private View createViewFromFV(Context context, String str, AttributeSet attributeSet) {
        if (str.contains(InstructionFileId.DOT)) {
            return null;
        }
        str.hashCode();
        byte b = -1;
        switch (str.hashCode()) {
            case -1946472170:
                if (str.equals("RatingBar")) {
                    b = 0;
                }
                break;
            case -1495589242:
                if (str.equals("ProgressBar")) {
                    b = 1;
                }
                break;
            case -1455429095:
                if (str.equals("CheckedTextView")) {
                    b = 2;
                }
                break;
            case -1346021293:
                if (str.equals("MultiAutoCompleteTextView")) {
                    b = 3;
                }
                break;
            case -938935918:
                if (str.equals("TextView")) {
                    b = 4;
                }
                break;
            case -937446323:
                if (str.equals("ImageButton")) {
                    b = 5;
                }
                break;
            case -658531749:
                if (str.equals("SeekBar")) {
                    b = 6;
                }
                break;
            case -443652810:
                if (str.equals("RelativeLayout")) {
                    b = 7;
                }
                break;
            case -339785223:
                if (str.equals("Spinner")) {
                    b = 8;
                }
                break;
            case 2666181:
                if (str.equals("View")) {
                    b = 9;
                }
                break;
            case 776382189:
                if (str.equals("RadioButton")) {
                    b = 10;
                }
                break;
            case 1125864064:
                if (str.equals("ImageView")) {
                    b = 11;
                }
                break;
            case 1127291599:
                if (str.equals("LinearLayout")) {
                    b = 12;
                }
                break;
            case 1310765783:
                if (str.equals("FrameLayout")) {
                    b = 13;
                }
                break;
            case 1413872058:
                if (str.equals("AutoCompleteTextView")) {
                    b = 14;
                }
                break;
            case 1601505219:
                if (str.equals("CheckBox")) {
                    b = Ascii.SI;
                }
                break;
            case 1666676343:
                if (str.equals("EditText")) {
                    b = Ascii.DLE;
                }
                break;
            case 1969230692:
                if (str.equals("RadioGroup")) {
                    b = 17;
                }
                break;
            case 2001146706:
                if (str.equals("Button")) {
                    b = Ascii.DC2;
                }
                break;
            case 2059813682:
                if (str.equals("ScrollView")) {
                    b = 19;
                }
                break;
        }
        switch (b) {
            case 0:
                return new SkinCompatRatingBar(context, attributeSet);
            case 1:
                return new SkinCompatProgressBar(context, attributeSet);
            case 2:
                return new SkinCompatCheckedTextView(context, attributeSet);
            case 3:
                return new SkinCompatMultiAutoCompleteTextView(context, attributeSet);
            case 4:
                return new SkinCompatTextView(context, attributeSet);
            case 5:
                return new SkinCompatImageButton(context, attributeSet);
            case 6:
                return new SkinCompatSeekBar(context, attributeSet);
            case 7:
                return new SkinCompatRelativeLayout(context, attributeSet);
            case 8:
                return new SkinCompatSpinner(context, attributeSet);
            case 9:
                return new SkinCompatView(context, attributeSet);
            case 10:
                return new SkinCompatRadioButton(context, attributeSet);
            case 11:
                return new SkinCompatImageView(context, attributeSet);
            case 12:
                return new SkinCompatLinearLayout(context, attributeSet);
            case 13:
                return new SkinCompatFrameLayout(context, attributeSet);
            case 14:
                return new SkinCompatAutoCompleteTextView(context, attributeSet);
            case 15:
                return new SkinCompatCheckBox(context, attributeSet);
            case 16:
                return new SkinCompatEditText(context, attributeSet);
            case 17:
                return new SkinCompatRadioGroup(context, attributeSet);
            case 18:
                return new SkinCompatButton(context, attributeSet);
            case 19:
                return new SkinCompatScrollView(context, attributeSet);
            default:
                return null;
        }
    }

    private View createViewFromV7(Context context, String str, AttributeSet attributeSet) {
        str.hashCode();
        if (str.equals("androidx.appcompat.widget.Toolbar")) {
            return new SkinCompatToolbar(context, attributeSet);
        }
        return null;
    }

    @Override // skin.support.app.SkinWrapper
    public Context wrapContext(Context context, View view, AttributeSet attributeSet) {
        boolean zShouldBeUsed = VectorEnabledTintResources.shouldBeUsed();
        Context contextThemifyContext = themifyContext(context, attributeSet, false, true);
        return zShouldBeUsed ? TintContextWrapper.wrap(contextThemifyContext) : contextThemifyContext;
    }

    private boolean shouldInheritContext(Context context, ViewParent viewParent) {
        if (viewParent != null && (context instanceof Activity)) {
            View decorView = ((Activity) context).getWindow().getDecorView();
            while (viewParent != null) {
                if (viewParent != decorView && (viewParent instanceof View) && !ViewCompat.isAttachedToWindow((View) viewParent)) {
                    viewParent = viewParent.getParent();
                }
            }
            return true;
        }
        return false;
    }

    private static Context themifyContext(Context context, AttributeSet attributeSet, boolean z, boolean z2) {
        TypedArray typedArrayObtainStyledAttributes = context.obtainStyledAttributes(attributeSet, R.styleable.View, 0, 0);
        int resourceId = z ? typedArrayObtainStyledAttributes.getResourceId(R.styleable.View_android_theme, 0) : 0;
        if (z2 && resourceId == 0 && (resourceId = typedArrayObtainStyledAttributes.getResourceId(R.styleable.View_theme, 0)) != 0) {
            Slog.i(LOG_TAG, "app:theme is now deprecated. Please move to using android:theme instead.");
        }
        typedArrayObtainStyledAttributes.recycle();
        return resourceId != 0 ? ((context instanceof ContextThemeWrapper) && ((ContextThemeWrapper) context).getThemeResId() == resourceId) ? context : new ContextThemeWrapper(context, resourceId) : context;
    }
}
