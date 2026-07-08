package com.nhn.android.naverlogin.ui.view;

import android.app.Activity;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.drawable.BitmapDrawable;
import android.util.AttributeSet;
import android.view.View;
import android.widget.ImageButton;
import com.nhn.android.naverlogin.OAuthLogin;
import com.nhn.android.naverlogin.OAuthLoginHandler;
import com.nhn.android.naverlogin.ui.OAuthLoginImage;

/* JADX WARN: Classes with same name are omitted, all sources:
  classes5.dex
  com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk:3rdparty_login_library_android_4.1.4_source.jar:com/nhn/android/naverlogin/ui/view/OAuthLoginButton.class
 */
/* JADX INFO: loaded from: classes5.dex */
public class OAuthLoginButton extends ImageButton {
    private static OAuthLoginHandler mOAuthLoginHandler;
    private int mBgDrawableResId;
    private Context mContext;

    public OAuthLoginButton(Context context) {
        super(context);
        this.mBgDrawableResId = -1;
        init(context);
    }

    public OAuthLoginButton(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mBgDrawableResId = -1;
        init(context);
    }

    public OAuthLoginButton(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mBgDrawableResId = -1;
        init(context);
    }

    public void setOAuthLoginHandler(OAuthLoginHandler oAuthLoginHandler) {
        mOAuthLoginHandler = oAuthLoginHandler;
    }

    @Deprecated
    public void setBgType(String str, String str2) {
        setBgType();
    }

    public void setBgResourceId(int i) {
        this.mBgDrawableResId = i;
    }

    private void setBgType() {
        Bitmap bitmapDecodeByteArray;
        BitmapDrawable bitmapDrawable;
        int width;
        int i;
        double height;
        int width2;
        if (-1 != this.mBgDrawableResId) {
            setBackground(getResources().getDrawable(this.mBgDrawableResId));
            return;
        }
        byte[] bArrHexToByteArray = OAuthLoginImage.hexToByteArray(OAuthLoginImage.getDrawableByteStrLoginBtnImg());
        try {
            bitmapDecodeByteArray = BitmapFactory.decodeByteArray(bArrHexToByteArray, 0, bArrHexToByteArray.length);
        } catch (Exception unused) {
            bitmapDecodeByteArray = BitmapFactory.decodeByteArray(bArrHexToByteArray, 0, bArrHexToByteArray.length, new BitmapFactory.Options());
        }
        try {
            width = getLayoutParams().height;
        } catch (Exception e) {
            bitmapDrawable = new BitmapDrawable(getResources(), bitmapDecodeByteArray);
            e.printStackTrace();
        }
        try {
            if (width > 0) {
                height = ((double) width) / ((double) bitmapDecodeByteArray.getHeight());
                width2 = bitmapDecodeByteArray.getWidth();
            } else {
                i = getLayoutParams().width;
                if (i > 0) {
                    width = (int) ((((double) i) / ((double) bitmapDecodeByteArray.getWidth())) * ((double) bitmapDecodeByteArray.getHeight()));
                    bitmapDrawable = new BitmapDrawable(getResources(), Bitmap.createScaledBitmap(bitmapDecodeByteArray, i, width, true));
                    setBackground(bitmapDrawable);
                    return;
                } else {
                    width = 80;
                    height = ((double) 80) / ((double) bitmapDecodeByteArray.getHeight());
                    width2 = bitmapDecodeByteArray.getWidth();
                }
            }
            setBackground(bitmapDrawable);
            return;
        } catch (Exception e2) {
            e2.printStackTrace();
            return;
        }
        i = (int) (height * ((double) width2));
        bitmapDrawable = new BitmapDrawable(getResources(), Bitmap.createScaledBitmap(bitmapDecodeByteArray, i, width, true));
    }

    private void init(Context context) {
        this.mBgDrawableResId = -1;
        this.mContext = context;
        setOnClickListener(new View.OnClickListener() { // from class: com.nhn.android.naverlogin.ui.view.OAuthLoginButton.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                OAuthLogin.getInstance().startOauthLoginActivity((Activity) OAuthLoginButton.this.mContext, OAuthLoginButton.mOAuthLoginHandler);
            }
        });
    }

    @Override // android.view.View
    protected void onLayout(boolean z, int i, int i2, int i3, int i4) {
        if (isInEditMode()) {
            return;
        }
        setBgType();
        super.onLayout(z, i, i2, i3, i4);
    }
}
