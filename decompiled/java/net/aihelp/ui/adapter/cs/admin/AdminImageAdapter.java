package net.aihelp.ui.adapter.cs.admin;

import android.content.Context;
import android.text.TextUtils;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;
import net.aihelp.common.CustomConfig;
import net.aihelp.core.ui.adapter.ViewHolder;
import net.aihelp.core.util.viewer.ImageViewer;
import net.aihelp.data.model.cs.ConversationMsg;
import net.aihelp.ui.adapter.cs.BaseMsgAdapter;
import net.aihelp.ui.widget.AIHelpLoadingImageView;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;

/* JADX INFO: loaded from: classes6.dex */
public class AdminImageAdapter extends BaseMsgAdapter {
    public AdminImageAdapter(Context context) {
        super(context);
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public int getItemViewLayoutId() {
        return ResResolver.getLayoutId("aihelp_ada_msg_admin_image");
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public boolean isForViewType(ConversationMsg conversationMsg, int i) {
        return conversationMsg.getMsgType() == 8;
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public void convert(ViewHolder viewHolder, final ConversationMsg conversationMsg, int i) {
        Styles.loadIcon((ImageView) viewHolder.getView(getViewId("aihelp_iv_portrait")), CustomConfig.CustomerService.csManualSupportPortrait, CustomConfig.CustomerService.isPortraitVisible, "aihelp_svg_portrait_admin");
        TextView textView = (TextView) viewHolder.getView(getViewId("aihelp_tv_nickname"));
        if (CustomConfig.CustomerService.isNicknameVisible && !TextUtils.isEmpty(conversationMsg.getNickname())) {
            textView.setVisibility(0);
            textView.setText(conversationMsg.getNickname());
            textView.setTextSize(13.0f);
            textView.setTextColor(Styles.getColorWithAlpha(CustomConfig.CommonSetting.textColor, 0.8d));
        } else {
            textView.setVisibility(8);
        }
        final AIHelpLoadingImageView aIHelpLoadingImageView = (AIHelpLoadingImageView) viewHolder.getView(getViewId("aihelp_iv_holder"));
        aIHelpLoadingImageView.loadIntoImageView(this.mContext, conversationMsg);
        aIHelpLoadingImageView.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.admin.AdminImageAdapter.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (aIHelpLoadingImageView.isLoading()) {
                    return;
                }
                ImageViewer imageViewer = ImageViewer.getDefault(AdminImageAdapter.this.mContext);
                imageViewer.updateImageResource(conversationMsg.getMsgContent());
                imageViewer.show();
            }
        });
    }
}
