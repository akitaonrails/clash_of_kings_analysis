package com.elex.chatservice.view.blog;

import android.R;
import android.animation.ValueAnimator;
import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.Drawable;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowManager;
import android.widget.ImageView;
import android.widget.PopupWindow;
import android.widget.Toast;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import org.hcg.stac.empire.publish.IPublishChannel;

/* JADX INFO: loaded from: classes3.dex */
public class SharePopWindow extends PopupWindow {
    private Drawable mBackgroundDrawable;
    private Context mContext;
    private float mShowAlpha;
    private String title;
    private String url;

    private SharePopWindow(Context context) {
        this.mShowAlpha = 1.0f;
        this.mContext = context;
        initBasePopupWindow();
    }

    public SharePopWindow(Context context, String str, String str2) {
        this(context);
        this.title = str;
        this.url = str2;
    }

    @Override // android.widget.PopupWindow
    public void setOutsideTouchable(boolean z) {
        super.setOutsideTouchable(z);
        if (z) {
            if (this.mBackgroundDrawable == null) {
                this.mBackgroundDrawable = new ColorDrawable(0);
            }
            super.setBackgroundDrawable(this.mBackgroundDrawable);
            return;
        }
        super.setBackgroundDrawable(null);
    }

    @Override // android.widget.PopupWindow
    public void setBackgroundDrawable(Drawable drawable) {
        this.mBackgroundDrawable = drawable;
        setOutsideTouchable(isOutsideTouchable());
    }

    private void initBasePopupWindow() {
        setAnimationStyle(R.style.Animation.Dialog);
        setHeight(-2);
        setWidth(-1);
        setOutsideTouchable(true);
        setFocusable(true);
        View viewInflate = LayoutInflater.from(this.mContext).inflate(com.elex.chatservice.R.layout.blog_layout_share, (ViewGroup) null);
        setContentView(viewInflate);
        ImageView imageView = (ImageView) viewInflate.findViewById(com.elex.chatservice.R.id.share_fb);
        ImageView imageView2 = (ImageView) viewInflate.findViewById(com.elex.chatservice.R.id.share_weixin);
        ImageView imageView3 = (ImageView) viewInflate.findViewById(com.elex.chatservice.R.id.share_weixin_friend);
        ImageView imageView4 = (ImageView) viewInflate.findViewById(com.elex.chatservice.R.id.share_weibo);
        ImageView imageView5 = (ImageView) viewInflate.findViewById(com.elex.chatservice.R.id.share_save);
        if (ConfigManager.getInstance().publishChannel.equalsIgnoreCase(IPublishChannel.PUBLISH_CN1)) {
            imageView.setVisibility(8);
        } else if (ConfigManager.getInstance().publishChannel.equalsIgnoreCase(IPublishChannel.PUBLISH_TENCENT) || (ConfigManager.getInstance().publishChannel.length() > 3 && ConfigManager.getInstance().publishChannel.startsWith(IPublishChannel.PUBLISH_XG))) {
            imageView.setVisibility(8);
            imageView2.setVisibility(8);
            imageView3.setVisibility(8);
        }
        imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.blog.SharePopWindow.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                JniController.getInstance().excuteJNIMethod("fbShare", new Object[]{SharePopWindow.this.title, SharePopWindow.this.url});
            }
        });
        imageView2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.blog.SharePopWindow.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                JniController.getInstance().excuteJNIMethod("weixinChatShare", new Object[]{SharePopWindow.this.title, SharePopWindow.this.title, SharePopWindow.this.url});
            }
        });
        imageView3.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.blog.SharePopWindow.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                JniController.getInstance().excuteJNIMethod("weixinFriendShare", new Object[]{SharePopWindow.this.title, SharePopWindow.this.title, SharePopWindow.this.url});
            }
        });
        imageView4.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.blog.SharePopWindow.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                JniController.getInstance().excuteJNIMethod("weiboShare", new Object[]{SharePopWindow.this.title, SharePopWindow.this.url});
            }
        });
        imageView5.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.blog.SharePopWindow.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SharePopWindow sharePopWindow = SharePopWindow.this;
                sharePopWindow.setClipData(sharePopWindow.url);
                Toast.makeText(SharePopWindow.this.getContext(), LanguageManager.getLangByKey(LanguageKeys.BOLG_SHARE_COPYURL), 0).show();
                SharePopWindow.this.dismiss();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setClipData(String str) {
        ((ClipboardManager) getContext().getSystemService("clipboard")).setPrimaryClip(ClipData.newPlainText(null, str));
    }

    @Override // android.widget.PopupWindow
    public void setContentView(View view) {
        if (view != null) {
            view.measure(0, 0);
            super.setContentView(view);
            addKeyListener(view);
        }
    }

    public Context getContext() {
        return this.mContext;
    }

    @Override // android.widget.PopupWindow
    public void showAtLocation(View view, int i, int i2, int i3) {
        super.showAtLocation(view, i, i2, i3);
        showAnimator().start();
    }

    @Override // android.widget.PopupWindow
    public void showAsDropDown(View view) {
        super.showAsDropDown(view);
        showAnimator().start();
    }

    @Override // android.widget.PopupWindow
    public void showAsDropDown(View view, int i, int i2) {
        super.showAsDropDown(view, i, i2);
        showAnimator().start();
    }

    @Override // android.widget.PopupWindow
    public void dismiss() {
        super.dismiss();
        dismissAnimator().start();
    }

    private ValueAnimator showAnimator() {
        ValueAnimator valueAnimatorOfFloat = ValueAnimator.ofFloat(1.0f, this.mShowAlpha);
        valueAnimatorOfFloat.addUpdateListener(new ValueAnimator.AnimatorUpdateListener() { // from class: com.elex.chatservice.view.blog.SharePopWindow.6
            @Override // android.animation.ValueAnimator.AnimatorUpdateListener
            public void onAnimationUpdate(ValueAnimator valueAnimator) {
            }
        });
        valueAnimatorOfFloat.setDuration(360L);
        return valueAnimatorOfFloat;
    }

    private ValueAnimator dismissAnimator() {
        ValueAnimator valueAnimatorOfFloat = ValueAnimator.ofFloat(this.mShowAlpha, 1.0f);
        valueAnimatorOfFloat.addUpdateListener(new ValueAnimator.AnimatorUpdateListener() { // from class: com.elex.chatservice.view.blog.SharePopWindow.7
            @Override // android.animation.ValueAnimator.AnimatorUpdateListener
            public void onAnimationUpdate(ValueAnimator valueAnimator) {
            }
        });
        valueAnimatorOfFloat.setDuration(320L);
        return valueAnimatorOfFloat;
    }

    private void addKeyListener(View view) {
        if (view != null) {
            view.setFocusable(true);
            view.setFocusableInTouchMode(true);
            view.setOnKeyListener(new View.OnKeyListener() { // from class: com.elex.chatservice.view.blog.SharePopWindow.8
                @Override // android.view.View.OnKeyListener
                public boolean onKey(View view2, int i, KeyEvent keyEvent) {
                    if (i != 4) {
                        return false;
                    }
                    SharePopWindow.this.dismiss();
                    return true;
                }
            });
        }
    }

    private void setWindowBackgroundAlpha(float f) {
        Window window = ((Activity) getContext()).getWindow();
        WindowManager.LayoutParams attributes = window.getAttributes();
        attributes.alpha = f;
        window.setAttributes(attributes);
    }
}
