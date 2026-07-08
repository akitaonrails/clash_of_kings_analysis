package net.aihelp.ui.faq;

import net.aihelp.data.model.faq.FaqListEntity;

/* JADX INFO: loaded from: classes6.dex */
public interface IFaqSelectedListener {
    void onIntentToQuestionContent(String str, String str2);

    void onIntentToSubSectionOrQuestionList(String str, String str2);

    void onIntentToSubSectionOrQuestionList(FaqListEntity faqListEntity);
}
