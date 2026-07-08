package net.aihelp.ui.op;

import android.os.Bundle;
import android.view.View;
import androidx.activity.result.ActivityResultCaller;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import net.aihelp.common.CustomConfig;
import net.aihelp.common.IntentValues;
import net.aihelp.core.ui.BaseFragment;
import net.aihelp.data.localize.data.OperateHelper;
import net.aihelp.ui.SupportFragment;
import net.aihelp.ui.adapter.OperateListAdapter;
import net.aihelp.ui.faq.IFaqEventListener;
import net.aihelp.ui.faq.IFaqParentView;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;

/* JADX INFO: loaded from: classes6.dex */
public class OperateListFragment extends BaseFragment {
    private RecyclerView opList;
    private OperateListAdapter operateAdapter;

    public static OperateListFragment getInstance(Bundle bundle) {
        OperateListFragment operateListFragment = new OperateListFragment();
        operateListFragment.setArguments(bundle);
        return operateListFragment;
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected void initEventAndData(View view) {
        RecyclerView recyclerView = (RecyclerView) get("aihelp_rv_operate");
        this.opList = recyclerView;
        recyclerView.setLayoutManager(new LinearLayoutManager(getContext()));
        this.opList.setBackgroundColor(Styles.getColorWithAlpha(CustomConfig.CommonSetting.upperBackgroundColor, CustomConfig.CommonSetting.upperBackgroundAlpha));
        OperateListAdapter operateListAdapter = new OperateListAdapter(getContext(), new OperateListAdapter.OnOperationFaqClickedListener() { // from class: net.aihelp.ui.op.OperateListFragment.1
            @Override // net.aihelp.ui.adapter.OperateListAdapter.OnOperationFaqClickedListener
            public void onOperationFaqClicked(String str) {
                Bundle arguments = OperateListFragment.this.getArguments();
                if (arguments == null) {
                    arguments = new Bundle();
                }
                arguments.putString(IntentValues.FAQ_MAIN_ID, str);
                if (OperateListFragment.this.getFaqFlowListener() != null) {
                    OperateListFragment.this.getFaqFlowListener().onIntentToOperateContent(arguments);
                }
            }
        });
        this.operateAdapter = operateListAdapter;
        this.opList.setAdapter(operateListAdapter);
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected void getBundleAfterDataPrepared(Bundle bundle) {
        if (bundle != null) {
            this.operateAdapter.update(OperateHelper.INSTANCE.getOperateArticles(bundle.getString(IntentValues.OPERATE_SECTION_ID)), true);
        }
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected int getLayout() {
        return ResResolver.getLayoutId("aihelp_fra_operate_list");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IFaqEventListener getFaqFlowListener() {
        for (ActivityResultCaller activityResultCaller : getFragmentManager().getFragments()) {
            if (activityResultCaller instanceof SupportFragment) {
                return ((IFaqParentView) activityResultCaller).getFaqEventListener();
            }
        }
        return null;
    }
}
