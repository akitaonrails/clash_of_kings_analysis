package net.aihelp.ui.adapter.cs.admin;

import android.content.Context;
import android.graphics.Color;
import android.text.TextUtils;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import net.aihelp.common.CustomConfig;
import net.aihelp.core.ui.adapter.ViewHolder;
import net.aihelp.data.model.cs.ConversationMsg;
import net.aihelp.data.model.cs.ElvaBotMsg;
import net.aihelp.ui.adapter.cs.BaseMsgAdapter;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;

/* JADX INFO: loaded from: classes6.dex */
public class AdminRichTextAdapter extends BaseMsgAdapter {
    private void convertElvaBotTextMsg(ViewGroup viewGroup, ElvaBotMsg elvaBotMsg) {
    }

    public AdminRichTextAdapter(Context context) {
        super(context);
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public int getItemViewLayoutId() {
        return ResResolver.getLayoutId("aihelp_ada_msg_admin");
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public boolean isForViewType(ConversationMsg conversationMsg, int i) {
        return conversationMsg.getMsgType() == 10;
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public void convert(ViewHolder viewHolder, ConversationMsg conversationMsg, int i) {
        LinearLayout linearLayout = (LinearLayout) viewHolder.getView(getViewId("aihelp_admin_message_container"));
        linearLayout.setBackground(getAdminBackgroundDrawable(this.isCurrentRtl));
        linearLayout.removeAllViews();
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
        convertSupportTextMsg(viewHolder, linearLayout, conversationMsg);
    }

    private void convertSupportTextMsg(ViewHolder viewHolder, ViewGroup viewGroup, ConversationMsg conversationMsg) {
        viewHolder.setVisible(getViewId("aihelp_tv_nickname"), CustomConfig.CustomerService.isNicknameVisible && !TextUtils.isEmpty(conversationMsg.getNickname()));
        viewHolder.setText(getViewId("aihelp_tv_nickname"), conversationMsg.getNickname());
        viewHolder.setTextColor(getViewId("aihelp_tv_nickname"), Color.parseColor(CustomConfig.CommonSetting.textColor));
        viewGroup.addView(getRichTextMsg(conversationMsg.getMsgContent()));
    }
}
