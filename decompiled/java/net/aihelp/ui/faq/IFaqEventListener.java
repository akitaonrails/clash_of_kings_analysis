package net.aihelp.ui.faq;

import android.os.Bundle;
import android.text.TextWatcher;

/* JADX INFO: loaded from: classes6.dex */
public interface IFaqEventListener extends TextWatcher {
    void onIntentToConversation(Bundle bundle);

    void onIntentToElvaBot(Bundle bundle);

    void onIntentToFillForm(Bundle bundle, boolean z);

    void onIntentToOperateContent(Bundle bundle);

    void onIntentToQuestionContent(Bundle bundle);

    void onIntentToQuestionList(Bundle bundle);

    void onIntentToSearch(Bundle bundle);

    void onIntentToSectionList(Bundle bundle);
}
