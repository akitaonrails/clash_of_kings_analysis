package net.aihelp.ui.helper;

import android.content.Context;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextUtils;
import androidx.fragment.app.Fragment;
import androidx.fragment.app.FragmentManager;
import java.util.concurrent.atomic.AtomicBoolean;
import net.aihelp.common.IntentValues;
import net.aihelp.core.net.mqtt.config.MqttConfig;
import net.aihelp.ui.cs.ConversationFragment;
import net.aihelp.ui.cs.ElvaBotFragment;
import net.aihelp.ui.cs.IntentUrlFragment;
import net.aihelp.ui.faq.FaqContentFragment;
import net.aihelp.ui.faq.FaqHomeFragment;
import net.aihelp.ui.faq.FaqListFragment;
import net.aihelp.ui.faq.FaqSearchFragment;
import net.aihelp.ui.op.OperateContentFragment;
import net.aihelp.ui.op.OperationFragment;
import net.aihelp.ui.wrapper.FaqEventListenerWrapper;
import net.aihelp.utils.ResResolver;

/* JADX INFO: loaded from: classes6.dex */
public class SupportHelper extends FaqEventListenerWrapper {
    private final Bundle bundle;
    private final FragmentManager childFragmentManager;
    private final Context context;
    private final AtomicBoolean isSupportStarted = new AtomicBoolean();
    private int supportMode;

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, android.text.TextWatcher
    public void afterTextChanged(Editable editable) {
    }

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, android.text.TextWatcher
    public void beforeTextChanged(CharSequence charSequence, int i, int i2, int i3) {
    }

    public SupportHelper(Context context, FragmentManager fragmentManager, Bundle bundle) {
        this.context = context;
        this.childFragmentManager = fragmentManager;
        this.bundle = bundle;
    }

    public void start() {
        if (this.isSupportStarted.get()) {
            return;
        }
        int i = this.bundle.getInt(IntentValues.SUPPORT_MODE, 0);
        this.supportMode = i;
        switch (i) {
            case 1:
                startElva(this.bundle, false);
                break;
            case 2:
                startConversation(this.bundle, false);
                break;
            case 3:
                onIntentToShowSection(this.bundle);
                break;
            case 4:
                onIntentToQuestionContent(this.bundle);
                break;
            case 5:
                onIntentToOperate(this.bundle);
                break;
            case 6:
                onIntentToFillForm(this.bundle, false);
                break;
            default:
                onIntentToSectionRoot(this.bundle, false);
                break;
        }
        this.isSupportStarted.set(true);
    }

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, net.aihelp.ui.faq.IFaqEventListener
    public void onIntentToElvaBot(Bundle bundle) {
        startElva(bundle, true);
    }

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, net.aihelp.ui.faq.IFaqEventListener
    public void onIntentToConversation(Bundle bundle) {
        startConversation(bundle, true);
    }

    public void onIntentToSectionRoot(Bundle bundle, boolean z) {
        FaqHomeFragment faqHomeFragmentNewInstance = FaqHomeFragment.newInstance(bundle);
        FragmentHelper.startFragment(this.childFragmentManager, ResResolver.getViewId("aihelp_support_fragment_container"), faqHomeFragmentNewInstance, null, z ? faqHomeFragmentNewInstance.getClass().getName() : null, false, false);
    }

    private void onIntentToShowSection(Bundle bundle) {
        if (TextUtils.isEmpty(bundle.getString(IntentValues.SECTION_ID, ""))) {
            onIntentToSectionRoot(bundle, false);
        } else {
            onIntentToQuestionList(bundle);
        }
    }

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, net.aihelp.ui.faq.IFaqEventListener
    public void onIntentToSectionList(Bundle bundle) {
        FaqHomeFragment faqHomeFragmentNewInstance = FaqHomeFragment.newInstance(bundle);
        if (bundle.getString(IntentValues.SECTION_ID) == null) {
            FragmentHelper.startFragment(this.childFragmentManager, ResResolver.getViewId("aihelp_faq_root"), faqHomeFragmentNewInstance, null, null, false, false);
        } else {
            FragmentHelper.startFragment(this.childFragmentManager, ResResolver.getViewId("aihelp_support_fragment_container"), faqHomeFragmentNewInstance, null, bundle.getString(IntentValues.SECTION_ID), false, false);
        }
    }

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, net.aihelp.ui.faq.IFaqEventListener
    public void onIntentToQuestionList(Bundle bundle) {
        bundle.getString(IntentValues.SECTION_ID);
        FaqListFragment faqListFragmentNewInstance = FaqListFragment.newInstance(bundle);
        FragmentHelper.startFragment(this.childFragmentManager, ResResolver.getViewId("aihelp_support_fragment_container"), faqListFragmentNewInstance, "", getBackStackName(faqListFragmentNewInstance.getClass().getName()), false, false);
    }

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, net.aihelp.ui.faq.IFaqEventListener
    public void onIntentToQuestionContent(Bundle bundle) {
        bundle.getString(IntentValues.FAQ_MAIN_ID);
        FaqContentFragment faqContentFragmentNewInstance = FaqContentFragment.newInstance(bundle);
        FragmentHelper.startFragment(this.childFragmentManager, ResResolver.getViewId("aihelp_support_fragment_container"), faqContentFragmentNewInstance, "", getBackStackName(faqContentFragmentNewInstance.getClass().getName()), true, false);
    }

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, net.aihelp.ui.faq.IFaqEventListener
    public void onIntentToSearch(Bundle bundle) {
        this.context.getResources().getConfiguration();
        int viewId = ResResolver.getViewId("aihelp_support_fragment_container");
        FaqSearchFragment faqSearchFragmentNewInstance = FaqSearchFragment.newInstance(bundle);
        FragmentHelper.startFragment(this.childFragmentManager, viewId, faqSearchFragmentNewInstance, "tag_faq_search", faqSearchFragmentNewInstance.getClass().getName(), false, false);
    }

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, android.text.TextWatcher
    public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
        FaqSearchFragment faqSearchFragment = (FaqSearchFragment) this.childFragmentManager.findFragmentByTag("tag_faq_search");
        if (faqSearchFragment != null) {
            faqSearchFragment.onQuery(String.valueOf(charSequence).trim());
        }
    }

    private Fragment getTopMostFaqFragment() {
        return FragmentHelper.getTopMostFragment(this.childFragmentManager);
    }

    private String getBackStackName(String str) {
        int i = this.supportMode;
        return i == 3 ? str.equals(FaqContentFragment.class.getName()) ? str : "" : i == 4 ? "" : str;
    }

    public void startElva(Bundle bundle, boolean z) {
        if (MqttConfig.getInstance().isConnected()) {
            return;
        }
        ElvaBotFragment elvaBotFragmentNewInstance = ElvaBotFragment.newInstance(bundle);
        String name = z ? elvaBotFragmentNewInstance.getClass().getName() : null;
        FragmentHelper.startFragment(this.childFragmentManager, ResResolver.getViewId("aihelp_support_fragment_container"), elvaBotFragmentNewInstance, name, name, false, false);
    }

    public void startConversation(Bundle bundle, boolean z) {
        ConversationFragment conversationFragmentNewInstance = ConversationFragment.newInstance(bundle);
        String name = z ? conversationFragmentNewInstance.getClass().getName() : null;
        FragmentHelper.startFragment(this.childFragmentManager, ResResolver.getViewId("aihelp_support_fragment_container"), conversationFragmentNewInstance, name, name, false, false);
    }

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, net.aihelp.ui.faq.IFaqEventListener
    public void onIntentToFillForm(Bundle bundle, boolean z) {
        IntentUrlFragment intentUrlFragmentNewInstance = IntentUrlFragment.newInstance(bundle);
        String name = z ? intentUrlFragmentNewInstance.getClass().getName() : null;
        FragmentHelper.startFragment(this.childFragmentManager, ResResolver.getViewId("aihelp_support_fragment_container"), intentUrlFragmentNewInstance, name, name, false, false);
    }

    private void onIntentToOperate(Bundle bundle) {
        FragmentHelper.startFragment(this.childFragmentManager, ResResolver.getViewId("aihelp_support_fragment_container"), OperationFragment.newInstance(bundle), null, null, false, false);
    }

    @Override // net.aihelp.ui.wrapper.FaqEventListenerWrapper, net.aihelp.ui.faq.IFaqEventListener
    public void onIntentToOperateContent(Bundle bundle) {
        OperateContentFragment operateContentFragmentNewInstance = OperateContentFragment.newInstance(bundle);
        FragmentHelper.startFragment(this.childFragmentManager, ResResolver.getViewId("aihelp_support_fragment_container"), operateContentFragmentNewInstance, "fraOperateContent", operateContentFragmentNewInstance.getClass().getName(), true, false);
    }
}
