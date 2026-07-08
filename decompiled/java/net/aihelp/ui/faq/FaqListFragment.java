package net.aihelp.ui.faq;

import android.os.Bundle;
import android.view.View;
import android.widget.RelativeLayout;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import java.util.Iterator;
import java.util.List;
import net.aihelp.common.CustomConfig;
import net.aihelp.common.IntentValues;
import net.aihelp.data.logic.FaqPresenter;
import net.aihelp.data.model.faq.FaqListEntity;
import net.aihelp.ui.adapter.faq.FaqCardLayoutAdapter;
import net.aihelp.ui.wrapper.FaqSelectedListenerWrapper;
import net.aihelp.utils.ListUtil;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;

/* JADX INFO: loaded from: classes6.dex */
public class FaqListFragment extends BaseFaqFragment<FaqPresenter> {
    private String currentSectionId;
    private int intentMode;
    private FaqCardLayoutAdapter mAdapter;

    public static FaqListFragment newInstance(Bundle bundle) {
        FaqListFragment faqListFragment = new FaqListFragment();
        faqListFragment.setArguments(bundle);
        return faqListFragment;
    }

    @Override // net.aihelp.ui.faq.BaseFaqFragment, net.aihelp.core.ui.BaseFragment
    protected void getBundleBeforeDataPrepared(Bundle bundle) {
        super.getBundleBeforeDataPrepared(bundle);
        this.currentSectionId = bundle.getString(IntentValues.SECTION_ID);
        this.intentMode = bundle.getInt(IntentValues.SUPPORT_MODE, -1);
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected void initEventAndData(View view) {
        ((RelativeLayout) get("aihelp_rl_search")).setBackgroundColor(Styles.getColorWithAlpha(CustomConfig.CommonSetting.upperBackgroundColor, CustomConfig.CommonSetting.upperBackgroundAlpha));
        RecyclerView recyclerView = (RecyclerView) get("aihelp_rv_faq_search");
        recyclerView.setLayoutManager(new LinearLayoutManager(getContext()));
        FaqCardLayoutAdapter faqCardLayoutAdapter = new FaqCardLayoutAdapter(getContext(), true);
        this.mAdapter = faqCardLayoutAdapter;
        faqCardLayoutAdapter.setup(getMergedBundle(), getFaqFlowListener());
        this.mAdapter.setOnFaqSelectedListener(new FaqSelectedListenerWrapper() { // from class: net.aihelp.ui.faq.FaqListFragment.1
            final Bundle bundle;

            {
                this.bundle = FaqListFragment.this.getMergedBundle();
            }

            @Override // net.aihelp.ui.wrapper.FaqSelectedListenerWrapper, net.aihelp.ui.faq.IFaqSelectedListener
            public void onIntentToSubSectionOrQuestionList(FaqListEntity faqListEntity) {
                this.bundle.putString(IntentValues.SECTION_ID, faqListEntity.getId());
                this.bundle.putString(IntentValues.SECTION_NAME, faqListEntity.getTitle());
                this.bundle.putString(IntentValues.SECTION_ICON, faqListEntity.getIconUrl());
                FaqListFragment.this.getFaqFlowListener().onIntentToQuestionList(this.bundle);
            }

            @Override // net.aihelp.ui.wrapper.FaqSelectedListenerWrapper, net.aihelp.ui.faq.IFaqSelectedListener
            public void onIntentToQuestionContent(String str, String str2) {
                this.bundle.putString(IntentValues.SECTION_ID, FaqListFragment.this.currentSectionId);
                this.bundle.putString(IntentValues.FAQ_MAIN_ID, str);
                FaqListFragment.this.getFaqFlowListener().onIntentToQuestionContent(this.bundle);
            }
        });
        recyclerView.setAdapter(this.mAdapter);
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected void getBundleAfterDataPrepared(Bundle bundle) {
        ((FaqPresenter) this.mPresenter).goFetchFAQDataSource(bundle.getString(IntentValues.SECTION_ID));
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected int getLayout() {
        return ResResolver.getLayoutId("aihelp_fra_search_faq");
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected int getLoadingTargetViewId() {
        return ResResolver.getViewId("aihelp_rv_faq_search");
    }

    @Override // net.aihelp.ui.faq.BaseFaqFragment
    public void refreshList(List<FaqListEntity> list) {
        if (this.intentMode == -1) {
            Iterator<FaqListEntity> it = list.iterator();
            while (it.hasNext()) {
                if (it.next().isHidden()) {
                    it.remove();
                }
            }
        }
        if (!ListUtil.isListEmpty(list)) {
            this.mAdapter.update(list);
        } else {
            showEmpty(new int[0]);
        }
    }
}
