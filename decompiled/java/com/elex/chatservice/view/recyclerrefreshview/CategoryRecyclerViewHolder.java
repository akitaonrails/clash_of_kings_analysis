package com.elex.chatservice.view.recyclerrefreshview;

import android.content.Context;
import android.graphics.Color;
import android.graphics.drawable.ShapeDrawable;
import android.graphics.drawable.shapes.RoundRectShape;
import android.util.TypedValue;
import android.view.View;
import android.widget.CheckBox;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import androidx.recyclerview.widget.RecyclerView;
import com.elex.chatservice.R;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;

/* JADX INFO: loaded from: classes3.dex */
public class CategoryRecyclerViewHolder extends RecyclerView.ViewHolder {
    private static final int DEFAULT_CORNER_RADIUS_DIP = 8;
    private final int DEFAULT_BADGE_COLOR;
    public boolean adjustSizeCompleted;
    public FrameLayout base;
    public LinearLayout channel_content_layout;
    public TextView divideText;
    public CheckBox item_checkBox;
    public LinearLayout item_checkbox_layout;
    public LinearLayout item_divider_title_layout;
    public ImageView item_icon;
    public View item_leading_space;
    public TextView item_title;
    public ImageView list_item_arrow;
    public boolean showUreadAsText;
    public int unreadCount;
    public TextView unread_dot;
    public TextView unread_text;

    protected void adjustSizeExtend(Context context) {
    }

    public CategoryRecyclerViewHolder(View view) {
        super(view);
        this.adjustSizeCompleted = false;
        this.DEFAULT_BADGE_COLOR = Color.parseColor("#CCFF0000");
        this.channel_content_layout = (LinearLayout) view.findViewById(R.id.channel_content_layout);
        this.item_leading_space = view.findViewById(R.id.channel_leading_space);
        this.item_checkbox_layout = (LinearLayout) view.findViewById(R.id.channel_item_checkbox_layout);
        this.item_divider_title_layout = (LinearLayout) view.findViewById(R.id.divider_title_layout);
        this.unread_text = (TextView) view.findViewById(R.id.channel_unread_count);
        this.unread_dot = (TextView) view.findViewById(R.id.unread_dot);
        this.item_icon = (ImageView) view.findViewById(R.id.channel_icon);
        this.item_title = (TextView) view.findViewById(R.id.channel_name);
        this.item_checkBox = (CheckBox) view.findViewById(R.id.channel_checkBox);
        this.list_item_arrow = (ImageView) view.findViewById(R.id.list_item_arrow);
        TextView textView = (TextView) view.findViewById(R.id.divideText);
        this.divideText = textView;
        if (textView != null) {
            textView.setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_REPORT));
        }
        this.item_checkBox.setClickable(false);
        this.item_checkBox.setFocusable(false);
    }

    /* JADX WARN: Removed duplicated region for block: B:20:0x004f  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void setContent(android.content.Context r1, com.elex.chatservice.model.ChannelListItem r2, boolean r3, android.graphics.drawable.Drawable r4, java.lang.String r5, java.lang.String r6, java.lang.String r7, boolean r8, int r9) {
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
            if (r1 == 0) goto L4f
            boolean r1 = r2 instanceof com.elex.chatservice.model.ChatChannel
            if (r1 == 0) goto L4f
            com.elex.chatservice.model.ChatChannel r2 = (com.elex.chatservice.model.ChatChannel) r2
            boolean r1 = r2.isDialogChannel()
            if (r1 != 0) goto L38
            java.lang.String r1 = r2.channelID
            java.lang.String r3 = "mod"
            boolean r1 = r1.equals(r3)
            if (r1 == 0) goto L4f
        L38:
            java.lang.String r1 = r2.channelID
            com.elex.chatservice.model.ChannelManager r2 = com.elex.chatservice.model.ChannelManager.getInstance()
            java.lang.String r2 = r2.getFirstChannelID()
            boolean r1 = r1.equals(r2)
            if (r1 == 0) goto L4f
            android.widget.LinearLayout r1 = r0.item_divider_title_layout
            r2 = 0
            r1.setVisibility(r2)
            goto L58
        L4f:
            android.widget.LinearLayout r1 = r0.item_divider_title_layout
            if (r1 == 0) goto L58
            r2 = 8
            r1.setVisibility(r2)
        L58:
            android.widget.TextView r1 = r0.item_title
            r1.setText(r5)
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.recyclerrefreshview.CategoryRecyclerViewHolder.setContent(android.content.Context, com.elex.chatservice.model.ChannelListItem, boolean, android.graphics.drawable.Drawable, java.lang.String, java.lang.String, java.lang.String, boolean, int):void");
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
        if (!ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d || this.adjustSizeCompleted) {
            return;
        }
        double fontScreenCorrectionFactor = ScaleUtil.getFontScreenCorrectionFactor();
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "textSize", Float.valueOf(this.item_title.getTextSize()));
        ScaleUtil.adjustTextSize(this.item_title, ConfigManager.scaleRatio * fontScreenCorrectionFactor);
        ScaleUtil.adjustTextSize(this.unread_text, ConfigManager.scaleRatio * fontScreenCorrectionFactor);
        adjustSizeExtend(context);
        this.adjustSizeCompleted = true;
    }
}
