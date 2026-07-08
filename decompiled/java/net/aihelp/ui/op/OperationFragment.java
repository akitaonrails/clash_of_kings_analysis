package net.aihelp.ui.op;

import android.R;
import android.content.res.ColorStateList;
import android.graphics.Color;
import android.graphics.Typeface;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.RelativeLayout;
import android.widget.TextView;
import androidx.viewpager2.widget.ViewPager2;
import java.util.List;
import net.aihelp.common.Const;
import net.aihelp.common.CustomConfig;
import net.aihelp.common.IntentValues;
import net.aihelp.core.ui.BaseFragment;
import net.aihelp.core.ui.loading.helper.VaryViewHelperController;
import net.aihelp.core.util.bus.EventBus;
import net.aihelp.data.event.OperatePagerEvent;
import net.aihelp.data.event.PageHoppingEvent;
import net.aihelp.data.event.SupportActionEvent;
import net.aihelp.data.event.UpdateTitleEvent;
import net.aihelp.data.localize.data.OperateHelper;
import net.aihelp.data.model.op.OperateSection;
import net.aihelp.ui.adapter.OperateViewPagerAdapter;
import net.aihelp.ui.helper.ResponseMqttHelper;
import net.aihelp.ui.helper.StatisticHelper;
import net.aihelp.ui.widget.tabs.TabLayout;
import net.aihelp.ui.widget.tabs.TabLayoutMediator;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;
import net.aihelp.utils.TLog;

/* JADX INFO: loaded from: classes6.dex */
public class OperationFragment extends BaseFragment {
    private String elvaTitle = ResResolver.getString("aihelp_op_cs");
    private boolean isContactUsAlwaysOnline;
    private boolean isNowInOperatePage;
    private OperateViewPagerAdapter mAdapter;
    private int mCurrentItem;
    private View operateView;

    @Override // net.aihelp.core.ui.BaseFragment
    protected int getLayout() {
        return 0;
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected void initEventAndData(View view) {
    }

    public static OperationFragment newInstance(Bundle bundle) {
        OperationFragment operationFragment = new OperationFragment();
        operationFragment.setArguments(bundle);
        return operationFragment;
    }

    @Override // androidx.fragment.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        StatisticHelper.whenOperationVisible();
    }

    @Override // net.aihelp.core.ui.BaseFragment, androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        View viewInflate = layoutInflater.inflate(ResResolver.getLayoutId("aihelp_fra_operate"), (ViewGroup) null);
        this.operateView = viewInflate;
        return viewInflate;
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected int getLoadingTargetViewId() {
        return ResResolver.getViewId("aihelp_operate_root");
    }

    @Override // net.aihelp.core.ui.BaseFragment, androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        View viewFindViewById = view.findViewById(getLoadingTargetViewId());
        if (viewFindViewById != null) {
            this.mVaryViewHelperController = new VaryViewHelperController(viewFindViewById);
        }
        createOperateView(view, OperateHelper.INSTANCE.getOperateSections());
    }

    private void createOperateView(View view, final List<OperateSection> list) {
        final TabLayout tabLayout = (TabLayout) view.findViewById(ResResolver.getViewId("aihelp_tab"));
        tabLayout.setBackgroundColor(Styles.getColorWithAlpha(CustomConfig.CommonSetting.navigationBarBackground, CustomConfig.CommonSetting.navigationBarAlpha));
        tabLayout.setVisibility(list.size() == 0 ? 8 : 0);
        tabLayout.setSelectedTabIndicatorColor(Color.parseColor(CustomConfig.CommonSetting.interactElementTextColor));
        ViewPager2 viewPager2 = (ViewPager2) view.findViewById(ResResolver.getViewId("aihelp_view_pager"));
        if (getActivity() == null) {
            TLog.e("OperationFragment getActivity() returns null!");
            return;
        }
        OperateViewPagerAdapter operateViewPagerAdapter = new OperateViewPagerAdapter(getActivity(), getArguments(), list);
        this.mAdapter = operateViewPagerAdapter;
        viewPager2.setAdapter(operateViewPagerAdapter);
        final Bundle arguments = getArguments();
        if (arguments != null) {
            this.isContactUsAlwaysOnline = getArguments().getBoolean(IntentValues.CONTACT_US_ALWAYS_ONLINE);
            this.mCurrentItem = getArguments().getInt(IntentValues.OPERATE_SELECT_INDEX);
            this.elvaTitle = getArguments().getString(IntentValues.OPERATE_SUPPORT_BOT_TITLE, ResResolver.getString("aihelp_op_cs"));
        }
        viewPager2.registerOnPageChangeCallback(new ViewPager2.OnPageChangeCallback() { // from class: net.aihelp.ui.op.OperationFragment.1
            @Override // androidx.viewpager2.widget.ViewPager2.OnPageChangeCallback
            public void onPageSelected(int i) {
                Log.e("TAG", "position -------- " + i);
                EventBus.getDefault().post(new UpdateTitleEvent(1, CustomConfig.CustomerService.csNavigationBarTitleIcon, CustomConfig.CustomerService.csNavigationTitle));
                boolean z = i < OperationFragment.this.mAdapter.getItemCount() - 1 ? !OperateHelper.INSTANCE.isSectionUnread(((OperateSection) list.get(i)).getId()) : true;
                for (int i2 = 0; i2 < tabLayout.getTabCount(); i2++) {
                    TabLayout.Tab tabAt = tabLayout.getTabAt(i2);
                    if (tabAt != null && (tabAt.getCustomView() instanceof RelativeLayout)) {
                        RelativeLayout relativeLayout = (RelativeLayout) tabAt.getCustomView();
                        ((TextView) relativeLayout.getChildAt(0)).setTypeface(tabAt.getPosition() == i ? Typeface.DEFAULT_BOLD : Typeface.DEFAULT);
                        if (i2 == i && z) {
                            relativeLayout.getChildAt(1).setVisibility(8);
                        }
                    }
                }
                if (arguments != null) {
                    EventBus.getDefault().post(new OperatePagerEvent(Boolean.valueOf(i == OperationFragment.this.mAdapter.getItemCount() - 1)));
                    if (i == OperationFragment.this.mAdapter.getItemCount() - 1) {
                        if (arguments.getBoolean(IntentValues.HUMAN_EMBEDDED_IN_OPERATION)) {
                            EventBus.getDefault().post(new SupportActionEvent(1002));
                            return;
                        } else if (!ResponseMqttHelper.isFormSubmitted()) {
                            ResponseMqttHelper.updateElvaSupportActionStatus(OperationFragment.this.isContactUsAlwaysOnline);
                            return;
                        } else {
                            EventBus.getDefault().post(new PageHoppingEvent(1008));
                            return;
                        }
                    }
                    EventBus.getDefault().post(new SupportActionEvent(1001, 1005));
                }
            }
        });
        new TabLayoutMediator(tabLayout, viewPager2, true, new TabLayoutMediator.TabConfigurationStrategy() { // from class: net.aihelp.ui.op.OperationFragment.2
            @Override // net.aihelp.ui.widget.tabs.TabLayoutMediator.TabConfigurationStrategy
            public void onConfigureTab(TabLayout.Tab tab, int i) {
                RelativeLayout relativeLayout = new RelativeLayout(OperationFragment.this.getContext());
                relativeLayout.setLayoutParams(new ViewGroup.MarginLayoutParams(-2, -1));
                TextView textView = new TextView(OperationFragment.this.getContext());
                RelativeLayout.LayoutParams layoutParams = new RelativeLayout.LayoutParams(-2, -2);
                layoutParams.addRule(13);
                textView.setLayoutParams(layoutParams);
                ColorStateList colorStateList = new ColorStateList(new int[][]{new int[]{R.attr.state_selected}, new int[0]}, new int[]{Color.parseColor(CustomConfig.CommonSetting.interactElementTextColor), Color.parseColor(CustomConfig.CommonSetting.textColor)});
                textView.setText(i == OperationFragment.this.mAdapter.getItemCount() - 1 ? OperationFragment.this.elvaTitle : ((OperateSection) list.get(i)).getTitle());
                textView.setTextSize(15.0f);
                textView.setSingleLine();
                textView.setEllipsize(TextUtils.TruncateAt.END);
                textView.setTextColor(colorStateList);
                textView.setGravity(17);
                relativeLayout.addView(textView);
                View view2 = new View(OperationFragment.this.getContext());
                view2.setVisibility(8);
                OperationFragment operationFragment = OperationFragment.this;
                int iDip2px = operationFragment.dip2px(operationFragment.getContext(), 7.0d);
                OperationFragment operationFragment2 = OperationFragment.this;
                RelativeLayout.LayoutParams layoutParams2 = new RelativeLayout.LayoutParams(iDip2px, operationFragment2.dip2px(operationFragment2.getContext(), 7.0d));
                layoutParams2.addRule(11);
                OperationFragment operationFragment3 = OperationFragment.this;
                layoutParams2.rightMargin = operationFragment3.dip2px(operationFragment3.getContext(), 10.0d);
                OperationFragment operationFragment4 = OperationFragment.this;
                layoutParams2.topMargin = operationFragment4.dip2px(operationFragment4.getContext(), 10.0d);
                view2.setLayoutParams(layoutParams2);
                view2.setBackgroundResource(ResResolver.getDrawableId("aihelp_bg_msg_unread"));
                relativeLayout.addView(view2);
                if (Const.sOperationUnreadListener != null && i < OperationFragment.this.mAdapter.getItemCount() - 1 && OperateHelper.INSTANCE.isSectionUnread(((OperateSection) list.get(i)).getId())) {
                    view2.setVisibility(0);
                }
                tab.setCustomView(relativeLayout);
            }
        }).attach();
        if (this.isNowInOperatePage) {
            return;
        }
        this.isNowInOperatePage = true;
        if (this.mCurrentItem >= this.mAdapter.getItemCount() - 1) {
            viewPager2.setCurrentItem(this.mAdapter.getItemCount() - 1, false);
            EventBus.getDefault().post(new OperatePagerEvent(true));
            ResponseMqttHelper.updateElvaSupportActionStatus(this.isContactUsAlwaysOnline);
            return;
        }
        viewPager2.setCurrentItem(this.mCurrentItem, false);
    }

    public boolean onBackPressed() {
        if (this.mAdapter.getElvaBotFragment() != null) {
            return this.mAdapter.getElvaBotFragment().onBackPressed();
        }
        return true;
    }
}
