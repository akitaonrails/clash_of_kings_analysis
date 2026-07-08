package net.aihelp.ui.adapter.cs.admin;

import android.content.Context;
import android.graphics.Color;
import android.text.TextUtils;
import android.view.View;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import androidx.appcompat.widget.AppCompatImageButton;
import net.aihelp.common.CustomConfig;
import net.aihelp.core.ui.adapter.ViewHolder;
import net.aihelp.core.util.concurrent.ApiExecutorFactory;
import net.aihelp.data.localize.data.FaqHelper;
import net.aihelp.data.model.cs.ConversationMsg;
import net.aihelp.data.model.cs.ElvaBotMsg;
import net.aihelp.data.model.faq.FaqContentEntity;
import net.aihelp.ui.adapter.cs.BaseMsgAdapter;
import net.aihelp.utils.DomainSupportHelper;
import net.aihelp.utils.FastClickValidator;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;

/* JADX INFO: loaded from: classes6.dex */
public class AdminFaqAdapter extends BaseMsgAdapter {
    public AdminFaqAdapter(Context context) {
        super(context);
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public int getItemViewLayoutId() {
        return ResResolver.getLayoutId("aihelp_ada_msg_faq");
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public boolean isForViewType(ConversationMsg conversationMsg, int i) {
        return conversationMsg.getMsgType() == 5;
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public void convert(ViewHolder viewHolder, ConversationMsg conversationMsg, int i) {
        String adjustedUrl;
        int iIndexOf;
        if (conversationMsg instanceof ElvaBotMsg) {
            final ElvaBotMsg elvaBotMsg = (ElvaBotMsg) conversationMsg;
            if (elvaBotMsg.isHasUrl() && (iIndexOf = TextUtils.indexOf((adjustedUrl = DomainSupportHelper.getAdjustedUrl(elvaBotMsg.getBotUrl().getUrlAddress())), "?id=")) != -1) {
                final String strReplace = adjustedUrl.substring(iIndexOf + 4).replace("&isCustom=1", "");
                elvaBotMsg.setFaqContentId(strReplace);
                ApiExecutorFactory.getHandlerExecutor().runAsync(new Runnable() { // from class: net.aihelp.ui.adapter.cs.admin.AdminFaqAdapter.1
                    @Override // java.lang.Runnable
                    public void run() {
                        FaqContentEntity faqById = FaqHelper.INSTANCE.getFaqById(strReplace);
                        if (faqById != null) {
                            elvaBotMsg.setFaqMainId(faqById.getFaqMainId());
                        }
                    }
                });
            }
            LinearLayout linearLayout = (LinearLayout) viewHolder.getView(getViewId("aihelp_admin_message_container"));
            linearLayout.setBackground(getAdminBackgroundDrawable(this.isCurrentRtl));
            linearLayout.removeAllViews();
            linearLayout.addView(getFAQLayout(elvaBotMsg, this.mWrapper));
            Styles.loadIcon((ImageView) viewHolder.getView(getViewId("aihelp_iv_portrait")), CustomConfig.CustomerService.csManualSupportPortrait, CustomConfig.CustomerService.isPortraitVisible, "aihelp_svg_portrait_robot");
            viewHolder.setVisible(getViewId("aihelp_rl_helpful"), CustomConfig.CommonSetting.isEvaluationForBotEnable && elvaBotMsg.getMsgStatus() == 100);
            AppCompatImageButton appCompatImageButton = (AppCompatImageButton) viewHolder.getView(getViewId("aihelp_iv_faq_unhelpful"));
            Styles.reRenderImageView(appCompatImageButton, "aihelp_svg_ic_un_helpful");
            appCompatImageButton.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.admin.AdminFaqAdapter.2
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (AdminFaqAdapter.this.mWrapper == null || !FastClickValidator.validate()) {
                        return;
                    }
                    AdminFaqAdapter.this.mWrapper.onFaqHelpfulClicked(false, elvaBotMsg);
                }
            });
            AppCompatImageButton appCompatImageButton2 = (AppCompatImageButton) viewHolder.getView(getViewId("aihelp_iv_faq_helpful"));
            Styles.reRenderImageView(appCompatImageButton2, "aihelp_svg_ic_helpful");
            appCompatImageButton2.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.admin.AdminFaqAdapter.3
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (AdminFaqAdapter.this.mWrapper == null || !FastClickValidator.validate()) {
                        return;
                    }
                    AdminFaqAdapter.this.mWrapper.onFaqHelpfulClicked(true, elvaBotMsg);
                }
            });
            LinearLayout linearLayout2 = (LinearLayout) viewHolder.getView(getViewId("aihelp_ll_feedback"));
            linearLayout2.setVisibility((!CustomConfig.CommonSetting.isEvaluationForBotEnable || elvaBotMsg.getMsgStatus() == 100) ? 8 : 0);
            linearLayout2.setBackgroundDrawable(Styles.getDrawable(Styles.getColorWithAlpha(CustomConfig.CommonSetting.upperBackgroundColor, CustomConfig.CommonSetting.upperBackgroundAlpha), 8));
            TextView textView = (TextView) viewHolder.getView(getViewId("aihelp_tv_thanks"));
            if (elvaBotMsg.getMsgStatus() == 300 || elvaBotMsg.getMsgStatus() == 400) {
                Styles.reRenderTextView(textView, CustomConfig.CommonSetting.commonNegativeFeedbackHint, 0.35f);
            } else {
                Styles.reRenderTextView(textView, CustomConfig.CommonSetting.commonPositiveFeedbackHint, 0.35f);
            }
            TextView textView2 = (TextView) viewHolder.getView(getViewId("aihelp_tv_advice"));
            textView2.setText(ResResolver.getString("aihelp_faq_feedback_suggest"));
            viewHolder.setVisible(getViewId("aihelp_tv_advice"), CustomConfig.CommonSetting.isFaqUnhelpfulFeedbackEnable && (elvaBotMsg.getMsgStatus() == 300 || elvaBotMsg.getMsgStatus() == 400));
            if (elvaBotMsg.getMsgStatus() == 300) {
                textView2.setEnabled(true);
                textView2.setTextColor(Color.parseColor(CustomConfig.CommonSetting.interactElementTextColor));
            } else if (elvaBotMsg.getMsgStatus() == 400) {
                textView2.setEnabled(false);
                textView2.setTextColor(Color.parseColor(CustomConfig.CommonSetting.textColor));
                textView2.setAlpha(0.5f);
            }
            textView2.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.admin.AdminFaqAdapter.4
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (!FastClickValidator.validate() || AdminFaqAdapter.this.mWrapper == null) {
                        return;
                    }
                    AdminFaqAdapter.this.mWrapper.onFaqFeedbackClicked(elvaBotMsg);
                }
            });
        }
    }
}
