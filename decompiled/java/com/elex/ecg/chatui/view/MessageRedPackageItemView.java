package com.elex.ecg.chatui.view;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.util.AttributeSet;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;
import androidx.core.view.ViewCompat;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.chad.library.adapter.base.BaseViewHolder;
import com.elex.chatservice.chatui.mamager.RedPackageManager;
import com.elex.ecg.chatui.helper.MessageClick;
import com.elex.ecg.chatui.helper.RedPackageUIHelper;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.view.MessageItemView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.viewmodel.impl.message.RedPackageMessageItem;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class MessageRedPackageItemView extends MessageItemView {
    private View mContentContainer;
    private TextView mRedPackageContent;
    private ImageView mRedPackageIcon;
    private TextView mRedPackageTitle;

    public MessageRedPackageItemView(Context context) {
        super(context);
    }

    public MessageRedPackageItemView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public MessageRedPackageItemView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView, android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mContentContainer = findViewById(R.id.ecg_chatui_chat_message_content_container);
        this.mRedPackageTitle = (TextView) findViewById(R.id.ecg_chatui_chat_message_red_package_title);
        this.mRedPackageIcon = (ImageView) findViewById(R.id.ecg_chatui_chat_message_red_package_image);
        this.mRedPackageContent = (TextView) findViewById(R.id.ecg_chatui_chat_message_red_package_content);
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView
    public <T extends IMessageView> void setMessageContent(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, T t) {
        if (t == null || !(t instanceof RedPackageMessageItem)) {
            return;
        }
        setRedPackageContent(baseQuickAdapter, baseViewHolder, (RedPackageMessageItem) t);
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView
    protected <T extends IMessageView> void setSendState(T t) {
        if (this.mSendProgress != null) {
            this.mSendProgress.setVisibility(8);
        }
        if (this.mSendFailView != null) {
            this.mSendFailView.setVisibility(8);
        }
    }

    @Override // com.elex.ecg.chatui.view.MessageItemView
    protected <T extends IMessageView> void setErrorTip(T t) {
        if (this.mErrorTipView != null) {
            this.mErrorTipView.setVisibility(8);
        }
    }

    private void setRedPackageContent(BaseQuickAdapter baseQuickAdapter, BaseViewHolder baseViewHolder, RedPackageMessageItem redPackageMessageItem) {
        View.OnClickListener messageClick;
        this.mRedPackageTitle.setText(RedPackageUIHelper.getTitle(getContext(), this.mRedPackageTitle, redPackageMessageItem));
        int redPackageState = RedPackageUIHelper.getRedPackageState(redPackageMessageItem);
        if (RedPackageManager.isNewUIEnable() && redPackageState == 3) {
            messageClick = new View.OnClickListener() { // from class: com.elex.ecg.chatui.view.MessageRedPackageItemView.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    RedPackageUIHelper.showStatusTipDialog(MessageRedPackageItemView.this.getContext());
                }
            };
        } else {
            messageClick = new MessageClick(baseQuickAdapter, baseViewHolder, this, redPackageMessageItem.getMessage());
        }
        this.mContentContainer.setOnClickListener(new MessageItemView.MessageClickWrap(baseQuickAdapter, baseViewHolder, messageClick));
        int backgroundResId = RedPackageUIHelper.getBackgroundResId(redPackageMessageItem.isReceive(), redPackageState);
        View view = this.mContentContainer;
        if (view != null) {
            ViewCompat.setBackground(view, SkinCompatResources.getDrawable(getContext(), backgroundResId));
        }
        Drawable icon = RedPackageUIHelper.getIcon(redPackageMessageItem, redPackageState);
        ImageView imageView = this.mRedPackageIcon;
        if (imageView != null) {
            imageView.setImageDrawable(icon);
        }
        int colorResId = RedPackageUIHelper.getColorResId(redPackageState);
        TextView textView = this.mRedPackageTitle;
        if (textView != null) {
            textView.setTextColor(SkinCompatResources.getColor(getContext(), colorResId));
        }
        String redPackageTip = RedPackageUIHelper.getRedPackageTip(redPackageState);
        TextView textView2 = this.mRedPackageContent;
        if (textView2 != null) {
            textView2.setText(redPackageTip);
        }
    }
}
