package net.aihelp.ui.adapter.cs.user;

import android.content.Context;
import android.view.View;
import android.widget.ImageView;
import net.aihelp.common.CustomConfig;
import net.aihelp.core.ui.adapter.ViewHolder;
import net.aihelp.core.util.viewer.ImageViewer;
import net.aihelp.data.model.cs.ConversationMsg;
import net.aihelp.ui.adapter.cs.BaseMsgAdapter;
import net.aihelp.ui.widget.AIHelpLoadingImageView;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;

/* JADX INFO: loaded from: classes6.dex */
public class UserImageAdapter extends BaseMsgAdapter {
    public UserImageAdapter(Context context) {
        super(context);
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public int getItemViewLayoutId() {
        return ResResolver.getLayoutId("aihelp_ada_msg_user_image");
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public boolean isForViewType(ConversationMsg conversationMsg, int i) {
        return conversationMsg.getMsgType() == 6;
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public void convert(ViewHolder viewHolder, final ConversationMsg conversationMsg, final int i) {
        Styles.loadIcon((ImageView) viewHolder.getView(getViewId("aihelp_iv_portrait")), CustomConfig.CustomerService.csUserPortrait, CustomConfig.CustomerService.isPortraitVisible, "aihelp_svg_portrait_user");
        viewHolder.setVisible(getViewId("aihelp_iv_msg_retry"), false);
        final AIHelpLoadingImageView aIHelpLoadingImageView = (AIHelpLoadingImageView) viewHolder.getView(getViewId("aihelp_iv_holder"));
        aIHelpLoadingImageView.loadIntoImageView(this.mContext, conversationMsg);
        if (conversationMsg.getMsgStatus() == 1002) {
            viewHolder.setVisible(getViewId("aihelp_iv_msg_retry"), true);
            viewHolder.setOnClickListener(getViewId("aihelp_iv_msg_retry"), new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.user.UserImageAdapter.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (UserImageAdapter.this.mWrapper != null) {
                        UserImageAdapter.this.mWrapper.onRetrySendingMessage(i, conversationMsg);
                    }
                }
            });
        } else {
            aIHelpLoadingImageView.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.user.UserImageAdapter.2
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (aIHelpLoadingImageView.isLoading()) {
                        return;
                    }
                    ImageViewer imageViewer = ImageViewer.getDefault(UserImageAdapter.this.mContext);
                    imageViewer.updateImageResource(conversationMsg.getMsgContent());
                    imageViewer.show();
                }
            });
        }
    }
}
