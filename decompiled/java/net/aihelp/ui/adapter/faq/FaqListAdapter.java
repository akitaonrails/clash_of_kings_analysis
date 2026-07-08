package net.aihelp.ui.adapter.faq;

import android.content.Context;
import android.graphics.Color;
import android.text.SpannableString;
import android.text.TextUtils;
import android.text.style.ForegroundColorSpan;
import android.view.View;
import android.widget.TextView;
import net.aihelp.common.CustomConfig;
import net.aihelp.core.ui.adapter.CommonAdapter;
import net.aihelp.core.ui.adapter.ViewHolder;
import net.aihelp.data.model.faq.FaqListEntity;
import net.aihelp.ui.wrapper.FaqSelectedListenerWrapper;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;

/* JADX INFO: loaded from: classes6.dex */
public class FaqListAdapter extends CommonAdapter<FaqListEntity> {
    private FaqSelectedListenerWrapper mListener;

    public FaqListAdapter(Context context) {
        super(context);
    }

    @Override // net.aihelp.core.ui.adapter.CommonAdapter
    protected int itemLayoutId() {
        return ResResolver.getLayoutId("aihelp_ada_faq_linear_list");
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // net.aihelp.core.ui.adapter.CommonAdapter
    public void convert(ViewHolder viewHolder, final FaqListEntity faqListEntity, int i) {
        int displayType = faqListEntity.getDisplayType();
        if (displayType == 1) {
            convertRootListView(viewHolder, faqListEntity);
        } else if (displayType == 2 || displayType == 3) {
            convertSubListView(viewHolder, faqListEntity);
        } else if (displayType == 4) {
            convertSearchMatchingFaqTitles(viewHolder, faqListEntity);
        }
        viewHolder.itemView.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.faq.FaqListAdapter.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (FaqListAdapter.this.mListener != null) {
                    int displayType2 = faqListEntity.getDisplayType();
                    if (displayType2 == 1 || displayType2 == 2) {
                        FaqListAdapter.this.mListener.onIntentToSubSectionOrQuestionList(faqListEntity.getId(), faqListEntity.getTitle());
                    } else if (displayType2 == 3 || displayType2 == 4) {
                        FaqListAdapter.this.mListener.onIntentToQuestionContent(faqListEntity.getId(), faqListEntity.getQuery());
                    }
                }
            }
        });
    }

    private void convertRootListView(ViewHolder viewHolder, FaqListEntity faqListEntity) {
        Styles.reRenderTextView((TextView) viewHolder.getView(ResResolver.getViewId("aihelp_tv_title")), faqListEntity.getTitle());
    }

    private void convertSubListView(ViewHolder viewHolder, FaqListEntity faqListEntity) {
        viewHolder.setVisible(ResResolver.getViewId("aihelp_iv_title"), false);
        Styles.reRenderTextView((TextView) viewHolder.getView(ResResolver.getViewId("aihelp_tv_title")), faqListEntity.getTitle());
    }

    private void convertSearchMatchingFaqTitles(ViewHolder viewHolder, FaqListEntity faqListEntity) {
        try {
            viewHolder.setVisible(ResResolver.getViewId("aihelp_iv_title"), false);
            TextView textView = (TextView) viewHolder.getView(ResResolver.getViewId("aihelp_tv_title"));
            textView.setTextColor(Color.parseColor(CustomConfig.CommonSetting.textColor));
            textView.setTextSize(15.0f);
            String query = faqListEntity.getQuery();
            String title = faqListEntity.getTitle();
            if (!TextUtils.isEmpty(query)) {
                String lowerCase = query.toLowerCase();
                String lowerCase2 = title.toLowerCase();
                int color = Color.parseColor(CustomConfig.CommonSetting.highlightedColor);
                SpannableString spannableString = new SpannableString(title);
                for (int iIndexOf = TextUtils.indexOf(lowerCase2, lowerCase, 0); iIndexOf >= 0; iIndexOf = TextUtils.indexOf(lowerCase2, lowerCase, iIndexOf + lowerCase.length())) {
                    spannableString.setSpan(new ForegroundColorSpan(color), iIndexOf, Math.min(lowerCase.length() + iIndexOf, lowerCase2.length()), 33);
                }
                textView.setText(spannableString);
                return;
            }
            textView.setText(title);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void setOnFaqSelectedListener(FaqSelectedListenerWrapper faqSelectedListenerWrapper) {
        this.mListener = faqSelectedListenerWrapper;
    }
}
