package com.elex.chatservice.view.adapter;

import android.content.Context;
import android.graphics.Color;
import android.graphics.drawable.ShapeDrawable;
import android.graphics.drawable.shapes.RoundRectShape;
import android.util.TypedValue;
import android.view.View;
import android.view.animation.Animation;
import android.view.animation.AnimationSet;
import android.view.animation.TranslateAnimation;
import android.widget.CheckBox;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.nineoldandroids.view.ViewHelper;

/* JADX INFO: loaded from: classes3.dex */
public class CategoryViewHolder {
    private static final int DEFAULT_CORNER_RADIUS_DIP = 8;
    public TextView divideText;
    public CheckBox item_checkBox;
    public LinearLayout item_checkbox_layout;
    public LinearLayout item_divider_title_layout;
    public ImageView item_icon;
    public View item_leading_space;
    public RelativeLayout item_pic_layout;
    public TextView item_title;
    public ImageView list_item_arrow;
    public boolean showUreadAsText;
    public int unreadCount;
    public TextView unread_dot;
    public TextView unread_text;
    public boolean adjustSizeCompleted = false;
    private boolean enteredEditMode = false;
    protected final boolean enableAnimation = false;
    private final int DEFAULT_BADGE_COLOR = Color.parseColor("#CCFF0000");

    protected void adjustSizeExtend(Context context) {
    }

    public CategoryViewHolder(View view) {
        this.item_leading_space = view.findViewById(R.id.channel_leading_space);
        this.item_checkbox_layout = (LinearLayout) view.findViewById(R.id.channel_item_checkbox_layout);
        this.item_divider_title_layout = (LinearLayout) view.findViewById(R.id.divider_title_layout);
        this.unread_text = (TextView) view.findViewById(R.id.channel_unread_count);
        this.unread_dot = (TextView) view.findViewById(R.id.unread_dot);
        if (!ChatServiceController.isNewMailUIEnable) {
            this.item_pic_layout = (RelativeLayout) view.findViewById(R.id.channel_pic_layout);
        }
        this.item_icon = (ImageView) view.findViewById(R.id.channel_icon);
        this.item_title = (TextView) view.findViewById(R.id.channel_name);
        this.item_checkBox = (CheckBox) view.findViewById(R.id.channel_checkBox);
        this.list_item_arrow = (ImageView) view.findViewById(R.id.list_item_arrow);
        TextView textView = (TextView) view.findViewById(R.id.divideText);
        this.divideText = textView;
        if (textView != null) {
            textView.setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_REPORT));
        }
        if (ConfigManager.getInstance().needRTL()) {
            ViewHelper.setRotation(this.list_item_arrow, 180.0f);
        }
        this.item_checkBox.setClickable(false);
        this.item_checkBox.setFocusable(false);
    }

    /* JADX WARN: Removed duplicated region for block: B:20:0x0050  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void setContent(android.content.Context r1, com.elex.chatservice.model.ChannelListItem r2, boolean r3, android.graphics.drawable.Drawable r4, java.lang.String r5, java.lang.String r6, java.lang.String r7, boolean r8, int r9, int r10) {
        /*
            r0 = this;
            r0.adjustSize(r1)
            boolean r6 = r2 instanceof com.elex.chatservice.model.mail.MailData
            if (r6 == 0) goto Le
            boolean r6 = r2.isUnread()
            r0.unreadCount = r6
            goto L12
        Le:
            int r6 = r2.unreadCount
            r0.unreadCount = r6
        L12:
            r0.showUreadAsText = r3
            r0.showUnreadCountText(r2, r1)
            if (r4 == 0) goto L1e
            android.widget.ImageView r1 = r0.item_icon
            r1.setImageDrawable(r4)
        L1e:
            android.widget.LinearLayout r1 = r0.item_divider_title_layout
            if (r1 == 0) goto L50
            boolean r1 = r2 instanceof com.elex.chatservice.model.ChatChannel
            if (r1 == 0) goto L50
            r1 = r2
            com.elex.chatservice.model.ChatChannel r1 = (com.elex.chatservice.model.ChatChannel) r1
            boolean r3 = r1.isDialogChannel()
            if (r3 != 0) goto L39
            java.lang.String r3 = r1.channelID
            java.lang.String r4 = "mod"
            boolean r3 = r3.equals(r4)
            if (r3 == 0) goto L50
        L39:
            java.lang.String r1 = r1.channelID
            com.elex.chatservice.model.ChannelManager r3 = com.elex.chatservice.model.ChannelManager.getInstance()
            java.lang.String r3 = r3.getFirstChannelID()
            boolean r1 = r1.equals(r3)
            if (r1 == 0) goto L50
            android.widget.LinearLayout r1 = r0.item_divider_title_layout
            r3 = 0
            r1.setVisibility(r3)
            goto L59
        L50:
            android.widget.LinearLayout r1 = r0.item_divider_title_layout
            if (r1 == 0) goto L59
            r3 = 8
            r1.setVisibility(r3)
        L59:
            android.widget.TextView r1 = r0.item_title
            r1.setText(r5)
            boolean r1 = r2.isLock()
            boolean r3 = r2.hasReward()
            r0.showIcon(r1, r3, r2, r8)
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.adapter.CategoryViewHolder.setContent(android.content.Context, com.elex.chatservice.model.ChannelListItem, boolean, android.graphics.drawable.Drawable, java.lang.String, java.lang.String, java.lang.String, boolean, int, int):void");
    }

    protected void showIcon(boolean z, boolean z2, ChannelListItem channelListItem, boolean z3) {
        if (z3) {
            LinearLayout linearLayout = this.item_checkbox_layout;
            if (linearLayout != null) {
                linearLayout.setVisibility(0);
                this.item_leading_space.setVisibility(8);
                this.item_checkBox.setChecked(channelListItem.checked);
                return;
            } else {
                this.item_checkBox.setVisibility(0);
                this.item_checkBox.setChecked(channelListItem.checked);
                return;
            }
        }
        if (this.item_checkbox_layout != null) {
            if (this.enteredEditMode) {
                return;
            }
            hideCheckboxLayout();
            return;
        }
        this.item_checkBox.setVisibility(8);
    }

    private void playShowAnimation() {
        float width = this.item_icon.getWidth() / 2;
        this.enteredEditMode = true;
        AnimationSet animationSet = new AnimationSet(true);
        TranslateAnimation translateAnimation = new TranslateAnimation(0, -width, 0, 0.0f, 0, 0.0f, 0, 0.0f);
        translateAnimation.setDuration(600);
        animationSet.addAnimation(translateAnimation);
        this.item_checkBox.startAnimation(animationSet);
    }

    private void playHideAnimation() {
        float width = this.item_icon.getWidth() / 2;
        this.enteredEditMode = false;
        AnimationSet animationSet = new AnimationSet(true);
        TranslateAnimation translateAnimation = new TranslateAnimation(0, 0.0f, 0, -width, 0, 0.0f, 0, 0.0f);
        translateAnimation.setDuration(600);
        animationSet.addAnimation(translateAnimation);
        translateAnimation.setAnimationListener(new Animation.AnimationListener() { // from class: com.elex.chatservice.view.adapter.CategoryViewHolder.1
            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationRepeat(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationStart(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationEnd(Animation animation) {
                CategoryViewHolder.this.onHideAnimationEnd();
            }
        });
        this.item_checkBox.startAnimation(animationSet);
    }

    private void hideCheckboxLayout() {
        this.item_checkbox_layout.setVisibility(8);
        this.item_leading_space.setVisibility(0);
    }

    protected void onHideAnimationEnd() {
        hideCheckboxLayout();
    }

    protected void showUnreadCountText(ChannelListItem channelListItem, Context context) {
        this.unread_text.setVisibility(0);
        String string = Integer.toString(this.unreadCount);
        int i = this.unreadCount;
        if (i > 99) {
            string = "99+";
        } else if (i <= 0) {
            string = "";
        }
        if (channelListItem instanceof ChatChannel) {
            ChatChannel chatChannel = (ChatChannel) channelListItem;
            if ((chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE) || chatChannel.channelID.equals(MailManager.CHANNELID_MONSTER)) && this.unreadCount > 0) {
                this.unread_text.setText("");
                TextView textView = this.unread_dot;
                if (textView != null) {
                    textView.setVisibility(0);
                    return;
                }
                return;
            }
        }
        TextView textView2 = this.unread_dot;
        if (textView2 != null) {
            textView2.setVisibility(8);
        }
        this.unread_text.setText(string);
    }

    protected ShapeDrawable getDefaultBackground(Context context) {
        float fDipToPixels = dipToPixels(8, context);
        ShapeDrawable shapeDrawable = new ShapeDrawable(new RoundRectShape(new float[]{fDipToPixels, fDipToPixels, fDipToPixels, fDipToPixels, fDipToPixels, fDipToPixels, fDipToPixels, fDipToPixels}, null, null));
        shapeDrawable.getPaint().setColor(this.DEFAULT_BADGE_COLOR);
        return shapeDrawable;
    }

    private int dipToPixels(int i, Context context) {
        return (int) TypedValue.applyDimension(1, i, context.getResources().getDisplayMetrics());
    }

    protected void adjustSize(Context context) {
        if (!ChatServiceController.isNewMailUIEnable && ConfigManager.getInstance().scaleFontandUI && ConfigManager.scaleRatio > 0.0d && !this.adjustSizeCompleted) {
            adjustTextSize();
            float f = 50;
            int iDip2px = (int) (((double) ScaleUtil.dip2px(context, f)) * ConfigManager.scaleRatio * getScreenCorrectionFactor(context));
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, ViewHierarchyConstants.DIMENSION_WIDTH_KEY, Integer.valueOf(iDip2px));
            if (this instanceof MailViewHolder) {
                this.item_pic_layout.setLayoutParams(new RelativeLayout.LayoutParams(iDip2px, (int) (((double) ScaleUtil.dip2px(context, f)) * ConfigManager.scaleRatio * getScreenCorrectionFactor(context))));
            } else {
                this.item_pic_layout.setLayoutParams(new LinearLayout.LayoutParams((int) (((double) ScaleUtil.dip2px(context, f)) * ConfigManager.scaleRatio * getScreenCorrectionFactor(context)), (int) (((double) ScaleUtil.dip2px(context, f)) * ConfigManager.scaleRatio * getScreenCorrectionFactor(context))));
            }
            adjustSizeExtend(context);
            this.adjustSizeCompleted = true;
        }
    }

    private void adjustTextSize() {
        ScaleUtil.adjustTextSize(this.item_title, ConfigManager.scaleRatio * getFontScreenCorrectionFactor(ChatServiceController.getCurrentActivity()));
        ScaleUtil.adjustTextSize(this.unread_text, ConfigManager.scaleRatio * getFontScreenCorrectionFactor(ChatServiceController.getCurrentActivity()));
    }

    protected double getScreenCorrectionFactor(Context context) {
        return context.getResources().getDisplayMetrics().densityDpi == 480 ? 0.8d : 1.0d;
    }

    protected double getFontScreenCorrectionFactor(Context context) {
        return context.getResources().getDisplayMetrics().densityDpi >= 320 ? 0.8d : 1.0d;
    }
}
