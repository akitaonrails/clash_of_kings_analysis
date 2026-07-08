package net.aihelp.ui.widget;

import android.animation.LayoutTransition;
import android.app.Activity;
import android.content.Context;
import android.content.res.TypedArray;
import android.graphics.Bitmap;
import android.util.AttributeSet;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import androidx.appcompat.content.res.AppCompatResources;
import androidx.appcompat.widget.AppCompatImageView;
import net.aihelp.core.ui.image.Picasso;
import net.aihelp.core.ui.image.TargetAdapter;
import net.aihelp.core.ui.loading.indicator.LoadingIndicatorView;
import net.aihelp.data.model.cs.ConversationMsg;
import net.aihelp.utils.DomainSupportHelper;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;

/* JADX INFO: loaded from: classes6.dex */
public class AIHelpLoadingImageView extends FrameLayout {
    private AppCompatImageView imageView;
    private boolean isLoading;
    private boolean isVideo;
    private AppCompatImageView ivPlay;
    private LoadingIndicatorView loadingView;
    private View maskView;

    public boolean isLoading() {
        return this.isLoading;
    }

    public void setLoading(boolean z) {
        this.isLoading = z;
    }

    public AppCompatImageView getRealImageView() {
        return this.imageView;
    }

    public AIHelpLoadingImageView(Context context) {
        super(context);
    }

    public AIHelpLoadingImageView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        getAttributes(context, attributeSet);
        init(context);
    }

    public AIHelpLoadingImageView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        getAttributes(context, attributeSet);
        init(context);
    }

    private void getAttributes(Context context, AttributeSet attributeSet) {
        int[] styleable = ResResolver.getStyleable("aihelp_widget");
        if (styleable != null) {
            TypedArray typedArrayObtainStyledAttributes = context.getTheme().obtainStyledAttributes(attributeSet, styleable, 0, 0);
            this.isVideo = typedArrayObtainStyledAttributes.getBoolean(ResResolver.getStyleableFieldIndex("aihelp_widget", "aihelp_widget_is_video"), false);
            typedArrayObtainStyledAttributes.recycle();
        }
    }

    private void init(Context context) {
        setLayoutTransition(new LayoutTransition());
        setBackground(AppCompatResources.getDrawable(context, ResResolver.getDrawableId("aihelp_bg_uploading_mask")));
        setForegroundGravity(17);
        View viewInflate = inflate(context, ResResolver.getLayoutId("aihelp_loading_image_view"), this);
        this.imageView = (AppCompatImageView) viewInflate.findViewById(ResResolver.getViewId("aihelp_image_view"));
        this.ivPlay = (AppCompatImageView) viewInflate.findViewById(ResResolver.getViewId("aihelp_iv_play"));
        this.maskView = viewInflate.findViewById(ResResolver.getViewId("aihelp_v_mask"));
        this.loadingView = (LoadingIndicatorView) viewInflate.findViewById(ResResolver.getViewId("aihelp_loading_view"));
        updateLoadingStatus(true);
    }

    public void resetStatus() {
        ViewGroup.LayoutParams layoutParams = getLayoutParams();
        layoutParams.width = Styles.dpToPx(getContext(), 100.0f);
        layoutParams.height = Styles.dpToPx(getContext(), 150.0f);
        setLayoutParams(layoutParams);
        updateLoadingStatus(true);
    }

    public void updateLoadingStatus(boolean z) {
        this.maskView.setVisibility(z ? 0 : 8);
        this.loadingView.setVisibility(z ? 0 : 8);
        if (this.isVideo) {
            this.ivPlay.setVisibility(z ? 8 : 0);
        }
        setLoading(z);
    }

    public void loadIntoImageView(Context context, final ConversationMsg conversationMsg) {
        if (!(context instanceof Activity) || ((Activity) context).isFinishing()) {
            return;
        }
        final String adjustedUrl = DomainSupportHelper.getAdjustedUrl(this.isVideo ? conversationMsg.getVideoThumbnail() : conversationMsg.getMsgContent());
        if (conversationMsg.getMsgStatus() == 1003 && (this.isVideo || !conversationMsg.isMessageFromServer())) {
            updateLoadingStatus(false);
        }
        if (conversationMsg.getImageSize() != null) {
            Picasso.get().load(adjustedUrl).fit().into(this.imageView);
            ViewGroup.LayoutParams layoutParams = getLayoutParams();
            ViewGroup.LayoutParams layoutParams2 = this.imageView.getLayoutParams();
            int i = conversationMsg.getImageSize()[0];
            layoutParams2.width = i;
            layoutParams.width = i;
            int i2 = conversationMsg.getImageSize()[1];
            layoutParams2.height = i2;
            layoutParams.height = i2;
            setLayoutParams(layoutParams);
            this.imageView.setLayoutParams(layoutParams2);
            updateLoadingStatus(false);
            return;
        }
        resetStatus();
        Picasso.get().load(adjustedUrl).into(new TargetAdapter() { // from class: net.aihelp.ui.widget.AIHelpLoadingImageView.1
            @Override // net.aihelp.core.ui.image.TargetAdapter, net.aihelp.core.ui.image.Target
            public void onBitmapLoaded(Bitmap bitmap, Picasso.LoadedFrom loadedFrom) {
                if (conversationMsg.getImageSize() == null) {
                    ViewGroup.LayoutParams layoutParams3 = AIHelpLoadingImageView.this.getLayoutParams();
                    float fMax = Math.max(bitmap.getWidth(), bitmap.getHeight()) / 700.0f;
                    if (fMax < 1.0f) {
                        fMax = 1.0f;
                    }
                    double d = fMax;
                    int width = bitmap.getWidth() / ((int) Math.ceil(d));
                    AIHelpLoadingImageView aIHelpLoadingImageView = AIHelpLoadingImageView.this;
                    int iMax = Math.max(width, aIHelpLoadingImageView.dip2px(aIHelpLoadingImageView.getContext(), 50.0d));
                    layoutParams3.width = iMax;
                    int height = bitmap.getHeight() / ((int) Math.ceil(d));
                    AIHelpLoadingImageView aIHelpLoadingImageView2 = AIHelpLoadingImageView.this;
                    int iMax2 = Math.max(height, aIHelpLoadingImageView2.dip2px(aIHelpLoadingImageView2.getContext(), 50.0d));
                    layoutParams3.height = iMax2;
                    conversationMsg.setImageSize(new int[]{iMax, iMax2});
                    AIHelpLoadingImageView.this.setLayoutParams(layoutParams3);
                }
                Picasso.get().load(adjustedUrl).fit().into(AIHelpLoadingImageView.this.imageView);
                AIHelpLoadingImageView.this.updateLoadingStatus(false);
            }
        });
    }

    public int dip2px(Context context, double d) {
        return (int) ((d * ((double) context.getResources().getDisplayMetrics().density)) + 0.5d);
    }

    public void showPlayButton(boolean z) {
        this.ivPlay.setVisibility(z ? 0 : 8);
    }
}
