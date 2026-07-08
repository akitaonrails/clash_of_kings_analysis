package net.aihelp.ui.cs;

import android.animation.ObjectAnimator;
import android.os.Bundle;
import android.os.Message;
import android.text.TextUtils;
import android.view.View;
import android.view.animation.LinearInterpolator;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;
import androidx.appcompat.widget.AppCompatImageView;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import java.util.List;
import net.aihelp.common.CustomConfig;
import net.aihelp.common.IntentValues;
import net.aihelp.core.net.monitor.NetworkState;
import net.aihelp.core.net.mqtt.config.MqttConfig;
import net.aihelp.core.ui.dialog.AlertDialog;
import net.aihelp.core.util.bus.EventBus;
import net.aihelp.core.util.concurrent.ApiExecutor;
import net.aihelp.core.util.concurrent.ApiExecutorFactory;
import net.aihelp.data.event.PageHoppingEvent;
import net.aihelp.data.event.SupportActionEvent;
import net.aihelp.data.localize.data.FaqHelper;
import net.aihelp.data.logic.ElvaBotPresenter;
import net.aihelp.data.model.cs.ConversationMsg;
import net.aihelp.data.model.cs.ElvaBotMsg;
import net.aihelp.data.model.cs.storyline.BotOrderInfo;
import net.aihelp.data.model.faq.FaqContentEntity;
import net.aihelp.data.model.faq.FaqListEntity;
import net.aihelp.ui.adapter.MessageListAdapter;
import net.aihelp.ui.adapter.faq.FaqAlertAdapter;
import net.aihelp.ui.cs.ElvaFaqBottomSheetEvent;
import net.aihelp.ui.helper.ConversationHelper;
import net.aihelp.ui.helper.EvaluateNewHelper;
import net.aihelp.ui.helper.LogoutMqttHelper;
import net.aihelp.ui.helper.ResponseMqttHelper;
import net.aihelp.ui.helper.SendingBillHelper;
import net.aihelp.ui.helper.StatisticHelper;
import net.aihelp.ui.wrapper.TextWatcherWrapper;
import net.aihelp.utils.DomainSupportHelper;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.SoftInputUtil;
import net.aihelp.utils.TLog;
import net.aihelp.utils.ToastUtil;

/* JADX INFO: loaded from: classes6.dex */
public class ElvaBotFragment extends BaseCSFragment<ElvaBotPresenter> {
    private AppCompatImageView ivChecking;
    private LinearLayout llChecking;
    private FaqAlertAdapter mFaqAlertAdapter;
    private int resolveType = -1;
    private RecyclerView rvFaqHintList;

    public static ElvaBotFragment newInstance(Bundle bundle) {
        ElvaBotFragment elvaBotFragment = new ElvaBotFragment();
        elvaBotFragment.setArguments(bundle);
        return elvaBotFragment;
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment, net.aihelp.core.ui.BaseFragment, androidx.fragment.app.Fragment
    public void onResume() {
        super.onResume();
        if (this.isOperateBot) {
            if (MqttConfig.getInstance().isConnected()) {
                return;
            }
            ((ElvaBotPresenter) this.mPresenter).prepareMqttConnection(this.mqttCallback);
        } else if (ResponseMqttHelper.isFormSubmitted()) {
            EventBus.getDefault().post(new PageHoppingEvent(1008));
        } else {
            ResponseMqttHelper.updateElvaSupportActionStatus(this.isAlwaysShowSupportInElva);
        }
    }

    public void onFormSubmitted() {
        if (isVisible()) {
            EventBus.getDefault().post(new PageHoppingEvent(1008));
        }
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment, net.aihelp.core.ui.BaseFragment
    protected void initEventAndData(View view) {
        super.initEventAndData(view);
        StatisticHelper.whenBotVisible();
        this.llChecking = (LinearLayout) get("aihelp_ll_net_checking");
        this.ivChecking = (AppCompatImageView) get("aihelp_iv_checking");
        RecyclerView recyclerView = (RecyclerView) get("aihelp_rv_faq_alert");
        this.rvFaqHintList = recyclerView;
        recyclerView.setLayoutManager(new LinearLayoutManager(getContext()));
        FaqAlertAdapter faqAlertAdapter = new FaqAlertAdapter(getContext(), new View.OnClickListener() { // from class: net.aihelp.ui.cs.ElvaBotFragment.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ElvaBotFragment.this.mFaqAlertAdapter.clear();
                ElvaBotFragment.this.whenUserSay(((TextView) view2).getText().toString());
                StatisticHelper.whenSendButtonClicked();
            }
        });
        this.mFaqAlertAdapter = faqAlertAdapter;
        this.rvFaqHintList.setAdapter(faqAlertAdapter);
        this.mAdapter.setOnClickedListener(new MessageListAdapter.OnClickedListenerWrapper() { // from class: net.aihelp.ui.cs.ElvaBotFragment.2
            @Override // net.aihelp.ui.adapter.MessageListAdapter.OnClickedListenerWrapper, net.aihelp.ui.adapter.MessageListAdapter.OnTextClickedListener
            public void onActionClicked(String str) {
                ElvaBotFragment.this.whenUserSay(str);
            }

            @Override // net.aihelp.ui.adapter.MessageListAdapter.OnClickedListenerWrapper, net.aihelp.ui.adapter.MessageListAdapter.OnTextClickedListener
            public void onUrlClicked(String str) {
                if (((ElvaBotPresenter) ElvaBotFragment.this.mPresenter).validateNetwork()) {
                    Bundle bundle = new Bundle();
                    bundle.putString(IntentValues.INTENT_URL, str);
                    EventBus.getDefault().post(new PageHoppingEvent(1009, bundle));
                }
            }

            @Override // net.aihelp.ui.adapter.MessageListAdapter.OnClickedListenerWrapper, net.aihelp.ui.adapter.MessageListAdapter.OnTextClickedListener
            public void onFormUrlClicked(long j, String str) {
                if (!MqttConfig.getInstance().isConnected()) {
                    ((ElvaBotPresenter) ElvaBotFragment.this.mPresenter).prepareMqttConnection(ElvaBotFragment.this.mqttCallback);
                }
                if (((ElvaBotPresenter) ElvaBotFragment.this.mPresenter).validateNetwork()) {
                    Bundle bundle = new Bundle();
                    bundle.putString(IntentValues.INTENT_URL, str);
                    EventBus.getDefault().post(new PageHoppingEvent(1009, bundle));
                    LogoutMqttHelper.updateType(LogoutMqttHelper.LOGOUT_TYPE_FORM_GOTO_PAGE);
                    StatisticHelper.whenFormEventHappened(j, 2);
                }
            }

            @Override // net.aihelp.ui.adapter.MessageListAdapter.OnClickedListenerWrapper, net.aihelp.ui.adapter.MessageListAdapter.OnTextClickedListener
            public void onOrderInfoClicked(BotOrderInfo botOrderInfo) {
                if (((ElvaBotPresenter) ElvaBotFragment.this.mPresenter).validateNetwork()) {
                    SendingBillHelper.getInstance().readyToSelectBill(ElvaBotFragment.this.getContext(), botOrderInfo);
                }
            }

            @Override // net.aihelp.ui.adapter.MessageListAdapter.OnClickedListenerWrapper, net.aihelp.ui.adapter.MessageListAdapter.OnTextClickedListener
            public void onFaqHelpfulClicked(boolean z, ElvaBotMsg elvaBotMsg) {
                String str;
                if (((ElvaBotPresenter) ElvaBotFragment.this.mPresenter).validateNetwork()) {
                    ((ElvaBotPresenter) ElvaBotFragment.this.mPresenter).markWhetherFaqHelpful(z, elvaBotMsg);
                    if (z) {
                        str = "1";
                    } else {
                        str = "2";
                    }
                    LogoutMqttHelper.updateType(str);
                }
            }

            @Override // net.aihelp.ui.adapter.MessageListAdapter.OnClickedListenerWrapper, net.aihelp.ui.adapter.MessageListAdapter.OnTextClickedListener
            public void onFaqFeedbackClicked(ElvaBotMsg elvaBotMsg) {
                ElvaBotFragment.this.showAdviceAlert(elvaBotMsg);
            }

            @Override // net.aihelp.ui.adapter.MessageListAdapter.OnClickedListenerWrapper, net.aihelp.ui.adapter.MessageListAdapter.OnTextClickedListener
            public void onFaqClicked(final ElvaBotMsg elvaBotMsg) {
                if (!((ElvaBotPresenter) ElvaBotFragment.this.mPresenter).validateNetwork() || elvaBotMsg == null || elvaBotMsg.getBotUrl() == null) {
                    return;
                }
                String adjustedUrl = DomainSupportHelper.getAdjustedUrl(elvaBotMsg.getBotUrl().getUrlAddress());
                int iIndexOf = TextUtils.indexOf(adjustedUrl, "?id=");
                if (iIndexOf != -1) {
                    final String strReplace = adjustedUrl.substring(iIndexOf + 4).replace("&isCustom=1", "");
                    ApiExecutorFactory.getHandlerExecutor().runAsync(new Runnable() { // from class: net.aihelp.ui.cs.ElvaBotFragment.2.1
                        @Override // java.lang.Runnable
                        public void run() {
                            FaqContentEntity faqById = FaqHelper.INSTANCE.getFaqById(strReplace);
                            if (faqById != null) {
                                elvaBotMsg.setFaqMainId(faqById.getFaqMainId());
                                elvaBotMsg.setFaqContentId(strReplace);
                            }
                        }
                    });
                }
                ElvaFaqBottomSheetEvent elvaFaqBottomSheetEvent = new ElvaFaqBottomSheetEvent(ElvaBotFragment.this, elvaBotMsg);
                elvaFaqBottomSheetEvent.setOnBotFaqInteractionCallback(new ElvaFaqBottomSheetEvent.OnBotFaqInteractionCallback() { // from class: net.aihelp.ui.cs.ElvaBotFragment.2.2
                    @Override // net.aihelp.ui.cs.ElvaFaqBottomSheetEvent.OnBotFaqInteractionCallback
                    public void onEvaluatedFaq(boolean z) {
                        ((ElvaBotPresenter) ElvaBotFragment.this.mPresenter).markWhetherFaqHelpful(z, elvaBotMsg);
                    }

                    @Override // net.aihelp.ui.cs.ElvaFaqBottomSheetEvent.OnBotFaqInteractionCallback
                    public void onDialogDismissed() {
                        ElvaBotFragment.this.mAdapter.notifyDataSetChanged();
                    }
                });
                elvaFaqBottomSheetEvent.show(adjustedUrl);
            }
        });
        if (this.isOperateBot) {
            return;
        }
        ((ElvaBotPresenter) this.mPresenter).prepareMqttConnection(this.mqttCallback);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showAdviceAlert(final ElvaBotMsg elvaBotMsg) {
        final AlertDialog alertDialogCreate = new AlertDialog.Builder(getContext()).setContentView(ResResolver.getLayoutId("aihelp_dia_advice")).setCancelableOntheOutside(true).setWidthByDevice().create();
        final EditText editText = (EditText) alertDialogCreate.getView(ResResolver.getViewId("aihelp_et_feedback"));
        TextView textView = (TextView) alertDialogCreate.getView(ResResolver.getViewId("aihelp_tv_title"));
        TextView textView2 = (TextView) alertDialogCreate.getView(ResResolver.getViewId("aihelp_tv_cancel"));
        final TextView textView3 = (TextView) alertDialogCreate.getView(ResResolver.getViewId("aihelp_tv_confirm"));
        editText.setHint(ResResolver.getString("aihelp_chat_hint"));
        textView.setText(ResResolver.getString("aihelp_faq_feedback"));
        textView2.setText(ResResolver.getString("aihelp_no"));
        textView3.setText(ResResolver.getString("aihelp_yes"));
        editText.addTextChangedListener(new TextWatcherWrapper() { // from class: net.aihelp.ui.cs.ElvaBotFragment.3
            @Override // net.aihelp.ui.wrapper.TextWatcherWrapper, android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                textView3.setEnabled(!TextUtils.isEmpty(charSequence.toString().trim()));
                textView3.setAlpha(TextUtils.isEmpty(charSequence.toString().trim()) ? 0.5f : 1.0f);
            }
        });
        alertDialogCreate.setOnClickListener(ResResolver.getViewId("aihelp_tv_cancel"), new View.OnClickListener() { // from class: net.aihelp.ui.cs.ElvaBotFragment.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreate.dismiss();
            }
        });
        alertDialogCreate.setOnClickListener(ResResolver.getViewId("aihelp_tv_confirm"), new View.OnClickListener() { // from class: net.aihelp.ui.cs.ElvaBotFragment.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (!TextUtils.isEmpty(editText.getText().toString().trim())) {
                    ((ElvaBotPresenter) ElvaBotFragment.this.mPresenter).postFeedbackOnFaq(elvaBotMsg, editText.getText().toString().trim());
                    alertDialogCreate.dismiss();
                    SoftInputUtil.hideSoftInput(ElvaBotFragment.this.getContext(), editText);
                    ElvaBotFragment.this.updateFAQFeedback(String.valueOf(elvaBotMsg.getTimeStamp()), 400, elvaBotMsg.getFaqTicketId());
                    return;
                }
                ToastUtil.INSTANCE.makeRawToast(ElvaBotFragment.this.getContext(), ResResolver.getString("aihelp_faq_feedback"));
            }
        });
        alertDialogCreate.show();
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment
    protected void onTextChange(final CharSequence charSequence) {
        if (TextUtils.isEmpty(charSequence.toString().trim())) {
            this.rvFaqHintList.setVisibility(8);
            this.mFaqAlertAdapter.clear();
        } else {
            final ApiExecutor handlerExecutor = ApiExecutorFactory.getHandlerExecutor();
            handlerExecutor.runAsync(new Runnable() { // from class: net.aihelp.ui.cs.ElvaBotFragment.6
                @Override // java.lang.Runnable
                public void run() {
                    final List<FaqListEntity> matchedFaqListForAlert = ((ElvaBotPresenter) ElvaBotFragment.this.mPresenter).getMatchedFaqListForAlert(String.valueOf(charSequence));
                    handlerExecutor.runOnUiThread(new Runnable() { // from class: net.aihelp.ui.cs.ElvaBotFragment.6.1
                        @Override // java.lang.Runnable
                        public void run() {
                            ElvaBotFragment.this.rvFaqHintList.setVisibility(matchedFaqListForAlert.size() > 0 ? 0 : 8);
                            ElvaBotFragment.this.mFaqAlertAdapter.update(matchedFaqListForAlert, true);
                        }
                    });
                }
            });
        }
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected int getLayout() {
        return ResResolver.getLayoutId("aihelp_fra_elva_bot");
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected int getLoadingTargetViewId() {
        return ResResolver.getViewId("aihelp_elva_root");
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view.getId() == ResResolver.getViewId("aihelp_btn_send")) {
            StatisticHelper.whenSendButtonClicked();
            whenUserSay(this.etInput.getText().toString());
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void whenUserSay(String str) {
        updateChatList(ConversationHelper.getUserTextMsg(true, str));
        Message messageObtain = Message.obtain();
        messageObtain.obj = str;
        this.mHandler.sendMessage(messageObtain);
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected void handleMsg(Message message) {
        String str = (String) message.obj;
        final ElvaBotMsg botReply = ConversationHelper.getBotReply(str);
        if (!botReply.isBotStupid() || !((ElvaBotPresenter) this.mPresenter).isNetworkAvailable()) {
            this.rvMsgList.postDelayed(new Runnable() { // from class: net.aihelp.ui.cs.ElvaBotFragment.7
                @Override // java.lang.Runnable
                public void run() {
                    ElvaBotFragment.this.updateChatList(botReply);
                }
            }, 800L);
        } else {
            ((ElvaBotPresenter) this.mPresenter).askForAnswer(str);
        }
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment
    public void updateChatList(ConversationMsg conversationMsg) {
        super.updateChatList(conversationMsg);
        if (conversationMsg instanceof ElvaBotMsg) {
            ((ElvaBotPresenter) this.mPresenter).handleBotMsg((ElvaBotMsg) conversationMsg);
        }
    }

    public void updateFAQFeedback(String str, boolean z, String str2) {
        for (int i = 0; i < this.mAdapter.getDataList().size(); i++) {
            ConversationMsg conversationMsg = this.mAdapter.getDataList().get(i);
            if (conversationMsg.getMsgType() == 5 && String.valueOf(conversationMsg.getTimeStamp()).equals(str)) {
                conversationMsg.setMsgStatus(z ? 200 : 300);
                conversationMsg.setFaqTicketId(str2);
                this.mAdapter.notifyItemChanged(i);
            }
        }
    }

    public void updateFAQFeedback(String str, int i, String str2) {
        for (int i2 = 0; i2 < this.mAdapter.getDataList().size(); i2++) {
            ConversationMsg conversationMsg = this.mAdapter.getDataList().get(i2);
            if (conversationMsg.getMsgType() == 5 && String.valueOf(conversationMsg.getTimeStamp()).equals(str)) {
                conversationMsg.setMsgStatus(i);
                conversationMsg.setFaqTicketId(str2);
                this.mAdapter.notifyItemChanged(i2);
            }
        }
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment
    public void onMqttLogin(List<ConversationMsg> list) {
        super.onMqttLogin(list);
        if (isVisible()) {
            if (ResponseMqttHelper.isTicketActive() || ResponseMqttHelper.isTicketRejected()) {
                EventBus.getDefault().post(new PageHoppingEvent(1008));
            }
        }
    }

    public void markSupportActionUnread() {
        ResponseMqttHelper.setHasUnreadMsg(true);
        if (isVisible()) {
            EventBus.getDefault().post(new SupportActionEvent(1001, 1007));
        }
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment
    public void updateNetCheckingStatus(boolean z) {
        LinearLayout linearLayout = this.llChecking;
        if (linearLayout == null || this.ivChecking == null) {
            return;
        }
        if (z) {
            ((TextView) get("aihelp_tv_net_checking")).setText(ResResolver.getString("aihelp_network_checking"));
            this.llChecking.setVisibility(0);
            ObjectAnimator objectAnimatorOfFloat = ObjectAnimator.ofFloat(this.ivChecking, "rotation", 0.0f, 360.0f);
            objectAnimatorOfFloat.setDuration(1000L);
            objectAnimatorOfFloat.setInterpolator(new LinearInterpolator());
            objectAnimatorOfFloat.setRepeatCount(-1);
            objectAnimatorOfFloat.start();
            return;
        }
        linearLayout.setVisibility(8);
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment
    public boolean isNetCheckingInProgress() {
        LinearLayout linearLayout = this.llChecking;
        return linearLayout != null && linearLayout.getVisibility() == 0;
    }

    public boolean onBackPressed() {
        if (isNetCheckingInProgress()) {
            showNetworkInterruptDialog();
            return false;
        }
        if (!CustomConfig.CustomerService.isBotResolveQueryEnable || ResponseMqttHelper.isTicketActive() || this.mAdapter == null || this.mAdapter.getItemCount() <= 1) {
            return true;
        }
        EvaluateNewHelper.getInstance().askAboutIssueResolvedStatus(getContext(), null, new EvaluateNewHelper.OnConfirmResolveStatusListener() { // from class: net.aihelp.ui.cs.ElvaBotFragment.8
            @Override // net.aihelp.ui.helper.EvaluateNewHelper.OnConfirmResolveStatusListener
            public void onConfirmResolve(boolean z) {
                ElvaBotFragment.this.resolveType = z ? 1 : 2;
                CustomConfig.CustomerService.isBotResolveQueryEnable = false;
                if (ElvaBotFragment.this.getActivity() != null) {
                    ElvaBotFragment.this.getActivity().onBackPressed();
                }
            }
        });
        return false;
    }

    private void showNetworkInterruptDialog() {
        if (getActivity() != null) {
            final AlertDialog alertDialogCreate = new AlertDialog.Builder(getContext()).setContentView(ResResolver.getLayoutId("aihelp_dia_interrupt_net_check")).setWidthByDevice().create();
            TextView textView = (TextView) alertDialogCreate.getView(ResResolver.getViewId("aihelp_tv_title"));
            TextView textView2 = (TextView) alertDialogCreate.getView(ResResolver.getViewId("aihelp_tv_cancel"));
            TextView textView3 = (TextView) alertDialogCreate.getView(ResResolver.getViewId("aihelp_tv_confirm"));
            textView.setText(ResResolver.getString("aihelp_network_check_in_progress"));
            textView2.setText(ResResolver.getString("aihelp_no"));
            textView3.setText(ResResolver.getString("aihelp_yes"));
            alertDialogCreate.setOnClickListener(ResResolver.getViewId("aihelp_tv_cancel"), new View.OnClickListener() { // from class: net.aihelp.ui.cs.ElvaBotFragment.9
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    alertDialogCreate.dismiss();
                }
            });
            alertDialogCreate.setOnClickListener(ResResolver.getViewId("aihelp_tv_confirm"), new View.OnClickListener() { // from class: net.aihelp.ui.cs.ElvaBotFragment.10
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    alertDialogCreate.dismiss();
                    if (ElvaBotFragment.this.llChecking != null) {
                        ElvaBotFragment.this.llChecking.setVisibility(8);
                    }
                    if (ElvaBotFragment.this.getActivity() != null) {
                        ElvaBotFragment.this.getActivity().onBackPressed();
                    }
                }
            });
            if (getActivity() != null && !getActivity().isFinishing()) {
                alertDialogCreate.show();
            } else {
                TLog.e("Activity finished when network dialog is about to show.");
            }
        }
    }

    @Override // net.aihelp.core.ui.BaseFragment
    public void onNetworkStateChanged(NetworkState networkState) {
        if (isVisible()) {
            if (networkState == NetworkState.NONE) {
                this.mqttCallback.onMqttFailure(null);
            } else {
                ((ElvaBotPresenter) this.mPresenter).prepareMqttConnection(this.mqttCallback);
            }
        }
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment, androidx.fragment.app.Fragment
    public void onDestroy() {
        if (this.mPresenter != 0) {
            ((ElvaBotPresenter) this.mPresenter).logoutMqtt(false, this.resolveType);
        }
        super.onDestroy();
    }
}
