package net.aihelp.ui.cs;

import android.content.Intent;
import android.graphics.Color;
import android.os.Build;
import android.os.Bundle;
import android.os.Message;
import android.text.TextUtils;
import android.view.View;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
import androidx.appcompat.widget.AppCompatButton;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.regex.Pattern;
import net.aihelp.common.CustomConfig;
import net.aihelp.common.IntentValues;
import net.aihelp.common.UserProfile;
import net.aihelp.core.net.monitor.NetworkMonitor;
import net.aihelp.core.net.monitor.NetworkState;
import net.aihelp.core.net.mqtt.config.MqttConfig;
import net.aihelp.core.util.bus.EventBus;
import net.aihelp.core.util.luban.Luban;
import net.aihelp.core.util.luban.OnCompressListener;
import net.aihelp.core.util.permission.AIHelpPermissions;
import net.aihelp.core.util.permission.IPermissionCallback;
import net.aihelp.core.util.permission.Permission;
import net.aihelp.data.event.PageHoppingEvent;
import net.aihelp.data.event.PrepareMessageTimeStampEvent;
import net.aihelp.data.logic.ConversationPresenter;
import net.aihelp.data.model.cs.ConversationMsg;
import net.aihelp.ui.adapter.MessageListAdapter;
import net.aihelp.ui.helper.AttachmentPicker;
import net.aihelp.ui.helper.AttachmentPickerFile;
import net.aihelp.ui.helper.BitmapHelper;
import net.aihelp.ui.helper.ConversationHelper;
import net.aihelp.ui.helper.EvaluateNewHelper;
import net.aihelp.ui.helper.ResponseMqttHelper;
import net.aihelp.ui.helper.StatisticHelper;
import net.aihelp.ui.widget.AIHelpSwipeRefreshLayout;
import net.aihelp.utils.ListUtil;
import net.aihelp.utils.MediaUtils;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.SoftInputUtil;
import net.aihelp.utils.SpUtil;
import net.aihelp.utils.Styles;
import net.aihelp.utils.ToastUtil;
import org.json.JSONArray;

/* JADX INFO: loaded from: classes6.dex */
public class ConversationFragment extends BaseCSFragment<ConversationPresenter> implements AttachmentPicker.AttachmentPickerListener {
    private boolean isModeConversation;
    private boolean isTicketAlreadyFinished;
    private LinearLayout llInput;
    private LinearLayout llRate;
    private MediaUtils.LoadVideoImageTask loadVideoImageTask;
    private int mCurrentPage = 1;
    private AIHelpSwipeRefreshLayout mRefreshLayout;

    public static ConversationFragment newInstance(Bundle bundle) {
        ConversationFragment conversationFragment = new ConversationFragment();
        conversationFragment.setArguments(bundle);
        return conversationFragment;
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment, net.aihelp.core.ui.BaseFragment
    protected void initEventAndData(View view) {
        super.initEventAndData(view);
        this.llInput = (LinearLayout) get("aihelp_ll_input");
        this.llRate = (LinearLayout) get("aihelp_ll_rate");
        this.mRefreshLayout = (AIHelpSwipeRefreshLayout) get("aihelp_refresh_layout");
        this.etInput.setText(((ConversationPresenter) this.mPresenter).getInputDraft());
        Styles.reRenderTextView((TextView) get("aihelp_tv_invite_rate"), CustomConfig.CustomerService.csInviteEvaluate);
        AppCompatButton appCompatButton = (AppCompatButton) get("aihelp_btn_go_rate");
        appCompatButton.setText(ResResolver.getString("aihelp_rate_button"));
        appCompatButton.setBackground(Styles.getDrawable(Color.parseColor(CustomConfig.CommonSetting.interactElementTextColor), 8));
        this.mAdapter.setOnClickedListener(new MessageListAdapter.OnClickedListenerWrapper() { // from class: net.aihelp.ui.cs.ConversationFragment.1
            @Override // net.aihelp.ui.adapter.MessageListAdapter.OnClickedListenerWrapper, net.aihelp.ui.adapter.MessageListAdapter.OnTextClickedListener
            public void onUrlClicked(String str) {
                if (((ConversationPresenter) ConversationFragment.this.mPresenter).validateNetwork()) {
                    Bundle bundle = new Bundle();
                    bundle.putString(IntentValues.INTENT_URL, str);
                    EventBus.getDefault().post(new PageHoppingEvent(1009, bundle));
                }
            }

            @Override // net.aihelp.ui.adapter.MessageListAdapter.OnClickedListenerWrapper, net.aihelp.ui.adapter.MessageListAdapter.OnTextClickedListener
            public void onRetrySendingMessage(int i, ConversationMsg conversationMsg) {
                if (((ConversationPresenter) ConversationFragment.this.mPresenter).isNetworkAvailable() && MqttConfig.getInstance().isConnected()) {
                    if (ConversationFragment.this.isTicketAlreadyFinished) {
                        ToastUtil.INSTANCE.makeRawToast(ConversationFragment.this.getContext(), ResResolver.getString("aihelp_ticket_closed"));
                        return;
                    }
                    ConversationFragment.this.mAdapter.remove(i);
                    ConversationFragment.this.mAdapter.notifyItemChanged(i);
                    if (conversationMsg.getMsgType() == 2) {
                        conversationMsg.setTimeStamp(System.currentTimeMillis());
                        ConversationFragment.this.updateChatList(conversationMsg);
                        ConversationFragment.this.chatWithSupportWithTimeout(conversationMsg.getTimeStamp(), conversationMsg.getMsgContent());
                    }
                    if (conversationMsg.getMsgType() == 6) {
                        ConversationFragment.this.uploadImage(conversationMsg.getMsgContent());
                    }
                    if (conversationMsg.getMsgType() == 7) {
                        ConversationFragment.this.uploadVideo(conversationMsg.getMsgContent());
                        return;
                    }
                    return;
                }
                ToastUtil.INSTANCE.makeRawToast(ConversationFragment.this.getContext(), ResResolver.getString("aihelp_network_no_connect"));
            }
        });
        this.mRefreshLayout.setEnabled(CustomConfig.CustomerService.isHistoryChatEnable);
        this.mRefreshLayout.setColorSchemeColors(Styles.getColor(CustomConfig.CommonSetting.interactElementTextColor));
        if (CustomConfig.CustomerService.isHistoryChatEnable) {
            this.mRefreshLayout.setOnRefreshListener(new AIHelpSwipeRefreshLayout.OnRefreshListener() { // from class: net.aihelp.ui.cs.ConversationFragment.2
                @Override // net.aihelp.ui.widget.AIHelpSwipeRefreshLayout.OnRefreshListener
                public void onRefresh() {
                    ((ConversationPresenter) ConversationFragment.this.mPresenter).getLastConversation(ConversationFragment.this.mCurrentPage);
                }
            });
        }
        ImageView imageView = (ImageView) get("aihelp_iv_attach");
        imageView.setVisibility(0);
        imageView.setOnClickListener(this);
        Styles.reRenderImageView(imageView, "aihelp_svg_ic_attach", true);
        get("aihelp_btn_go_rate").setOnClickListener(this);
        ResponseMqttHelper.setHasUnreadMsg(false);
        if (this.isOperateHuman) {
            return;
        }
        ((ConversationPresenter) this.mPresenter).prepareMqttConnection(this.mqttCallback);
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected void getBundleAfterDataPrepared(Bundle bundle) {
        this.isModeConversation = 2 == bundle.getInt(IntentValues.SUPPORT_MODE);
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment, net.aihelp.core.ui.BaseFragment, androidx.fragment.app.Fragment
    public void onResume() {
        super.onResume();
        if (!MqttConfig.getInstance().isConnected() && this.isOperateHuman) {
            ((ConversationPresenter) this.mPresenter).prepareMqttConnection(this.mqttCallback);
        } else if (ResponseMqttHelper.isFormSubmitted()) {
            ResponseMqttHelper.setFormSubmitStatus(false);
            this.rvMsgList.scrollToPosition(this.mAdapter.getItemCount() - 1);
        }
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment, androidx.fragment.app.Fragment
    public void onDestroy() {
        if (this.mPresenter != 0 && this.mAdapter != null) {
            ((ConversationPresenter) this.mPresenter).saveInputDraftIfNeeded(this.etInput.getText().toString().trim());
            if (this.isOperateHuman || this.isModeConversation) {
                ((ConversationPresenter) this.mPresenter).logoutMqtt(true);
            }
        }
        MediaUtils.LoadVideoImageTask loadVideoImageTask = this.loadVideoImageTask;
        if (loadVideoImageTask != null) {
            loadVideoImageTask.setOnLoadVideoImageListener(null);
        }
        super.onDestroy();
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected int getLayout() {
        return ResResolver.getLayoutId("aihelp_fra_conversation");
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected int getLoadingTargetViewId() {
        return ResResolver.getViewId("aihelp_conversation_root");
    }

    @Override // androidx.fragment.app.Fragment
    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        AIHelpPermissions.getInstance().onRequestPermissionsResult(strArr, iArr);
    }

    /* JADX INFO: renamed from: net.aihelp.ui.cs.ConversationFragment$10, reason: invalid class name */
    static /* synthetic */ class AnonymousClass10 {
        static final /* synthetic */ int[] $SwitchMap$net$aihelp$core$util$permission$Permission$Result;

        static {
            int[] iArr = new int[Permission.Result.values().length];
            $SwitchMap$net$aihelp$core$util$permission$Permission$Result = iArr;
            try {
                iArr[Permission.Result.GRANTED.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$net$aihelp$core$util$permission$Permission$Result[Permission.Result.DENIED.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                $SwitchMap$net$aihelp$core$util$permission$Permission$Result[Permission.Result.RATIONAL.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                $SwitchMap$net$aihelp$core$util$permission$Permission$Result[Permission.Result.GO_SETTING.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
            try {
                $SwitchMap$net$aihelp$core$util$permission$Permission$Result[Permission.Result.NONE.ordinal()] = 5;
            } catch (NoSuchFieldError unused5) {
            }
        }
    }

    @Permission(requestCode = 1000)
    public void onPermissionRequested(Permission.Result result, final IPermissionCallback iPermissionCallback) {
        int i = AnonymousClass10.$SwitchMap$net$aihelp$core$util$permission$Permission$Result[result.ordinal()];
        if (i == 1) {
            AttachmentPicker.getInstance().setPickerHost(this).launchImagePicker(true);
            return;
        }
        if (i == 2) {
            ToastUtil.INSTANCE.showRawSnackBar(getActivity(), ResResolver.getString("aihelp_permission_denied"), 0);
            return;
        }
        if (i == 3) {
            ToastUtil.INSTANCE.showRawSnackBar(getActivity(), ResResolver.getString("aihelp_permission_denied"), ResResolver.getString("aihelp_yes"), 0, new View.OnClickListener() { // from class: net.aihelp.ui.cs.ConversationFragment.3
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    iPermissionCallback.onPermissionRational();
                }
            });
        } else if (i == 4) {
            ToastUtil.INSTANCE.showRawSnackBar(getActivity(), ResResolver.getString("aihelp_permission_ignored"), ResResolver.getString("aihelp_permission_settings"), 0, new View.OnClickListener() { // from class: net.aihelp.ui.cs.ConversationFragment.4
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    iPermissionCallback.onPermissionIgnored();
                }
            });
        } else {
            if (i != 5) {
                return;
            }
            AttachmentPicker.getInstance().setPickerHost(this).launchImagePicker(false);
        }
    }

    @Override // androidx.fragment.app.Fragment
    public void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        if (intent == null || i2 != -1) {
            return;
        }
        AttachmentPicker.getInstance().onAttachmentPickRequestResult(i, intent);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void chatWithSupportWithTimeout(long j, String str) {
        ((ConversationPresenter) this.mPresenter).chatWithSupport(j, str);
        sendDelayTimeoutMsg(j, 20L);
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment
    public void onMqttLogin(List<ConversationMsg> list) {
        if (this.mAdapter.getItemCount() > 0) {
            List<ConversationMsg> listIfDisconnectionEverHappened = getListIfDisconnectionEverHappened();
            if (!ListUtil.isListEmpty(listIfDisconnectionEverHappened)) {
                list.addAll(listIfDisconnectionEverHappened);
                Collections.sort(list, new Comparator<ConversationMsg>() { // from class: net.aihelp.ui.cs.ConversationFragment.5
                    @Override // java.util.Comparator
                    public int compare(ConversationMsg conversationMsg, ConversationMsg conversationMsg2) {
                        return Long.valueOf(conversationMsg.getTimeStamp()).compareTo(Long.valueOf(conversationMsg2.getTimeStamp()));
                    }
                });
                for (ConversationMsg conversationMsg : listIfDisconnectionEverHappened) {
                    if (conversationMsg.getMsgStatus() == 1001) {
                        if (conversationMsg.getMsgType() == 6) {
                            ((ConversationPresenter) this.mPresenter).uploadImage(new File(conversationMsg.getMsgContent()), conversationMsg.getTimeStamp());
                        } else if (conversationMsg.getMsgType() == 7) {
                            ((ConversationPresenter) this.mPresenter).uploadVideo(new File(conversationMsg.getMsgContent()), conversationMsg.getTimeStamp());
                        } else {
                            chatWithSupportWithTimeout(conversationMsg.getTimeStamp(), conversationMsg.getMsgContent());
                        }
                    }
                }
            }
        }
        this.mCurrentPage = 1;
        super.onMqttLogin(list);
        if (isVisible()) {
            if (ResponseMqttHelper.isTicketRejected() || ResponseMqttHelper.isTicketFinished()) {
                hideInputAfterConversationFinished();
            }
        }
    }

    private List<ConversationMsg> getListIfDisconnectionEverHappened() {
        ArrayList arrayList = new ArrayList();
        for (int size = this.mAdapter.getDataList().size() - 1; size >= 0; size--) {
            ConversationMsg conversationMsg = this.mAdapter.getDataList().get(size);
            if (conversationMsg.getMsgStatus() != 1003) {
                arrayList.add(0, conversationMsg);
            }
        }
        return arrayList;
    }

    public void hideInputAfterConversationFinished() {
        this.isTicketAlreadyFinished = true;
        this.llInput.postDelayed(new Runnable() { // from class: net.aihelp.ui.cs.ConversationFragment.6
            @Override // java.lang.Runnable
            public void run() {
                if ((ResponseMqttHelper.isTicketWaitForAskingResolveStatus() || ResponseMqttHelper.isTicketWaitForRating()) && !ResponseMqttHelper.isTicketRejected()) {
                    ConversationFragment.this.llInput.setVisibility(8);
                    ConversationFragment.this.llRate.setVisibility(0);
                } else {
                    ConversationFragment.this.llInput.setVisibility(8);
                    ConversationFragment.this.llRate.setVisibility(8);
                }
            }
        }, 0L);
        SoftInputUtil.hideSoftInput(getContext(), this.llInput);
    }

    @Override // net.aihelp.ui.helper.AttachmentPicker.AttachmentPickerListener
    public void onPickSuccess(AttachmentPickerFile attachmentPickerFile, Bundle bundle) {
        if (this.isTicketAlreadyFinished) {
            return;
        }
        String str = attachmentPickerFile.filePath;
        if (TextUtils.isEmpty(str)) {
            ToastUtil.INSTANCE.makeText(getContext(), "Failed to get file path.", false);
            return;
        }
        if (Pattern.compile("^/.+\\.(png|jpg|jpeg|PNG|JPG|JPEG)$").matcher(str).matches()) {
            uploadImage(str);
        }
        if (Pattern.compile("^/.+\\.(mp4|MP4)$").matcher(str).matches()) {
            uploadVideo(str);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void uploadVideo(final String str) {
        MediaUtils.LoadVideoImageTask loadVideoImageTask = new MediaUtils.LoadVideoImageTask();
        this.loadVideoImageTask = loadVideoImageTask;
        loadVideoImageTask.setOnLoadVideoImageListener(new MediaUtils.OnLoadVideoImageListener() { // from class: net.aihelp.ui.cs.ConversationFragment.7
            @Override // net.aihelp.utils.MediaUtils.OnLoadVideoImageListener
            public void onLoadImage(File file) {
                ConversationMsg conversationMsg = new ConversationMsg(7, 1001);
                conversationMsg.setMsgContent(str);
                ConversationFragment.this.updateChatList(conversationMsg);
                ((ConversationPresenter) ConversationFragment.this.mPresenter).uploadVideo(new File(str), conversationMsg.getTimeStamp());
                ConversationFragment.this.sendDelayTimeoutMsg(conversationMsg.getTimeStamp(), 150L);
            }
        });
        this.loadVideoImageTask.execute(str);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void uploadImage(final String str) {
        Luban.with(getContext()).load(str).setCompressListener(new OnCompressListener() { // from class: net.aihelp.ui.cs.ConversationFragment.8
            @Override // net.aihelp.core.util.luban.OnCompressListener
            public void onStart() {
            }

            @Override // net.aihelp.core.util.luban.OnCompressListener
            public void onSuccess(File file) {
                uploadAfterCompress(file);
            }

            @Override // net.aihelp.core.util.luban.OnCompressListener
            public void onError(Throwable th) {
                uploadAfterCompress(new File(str));
            }

            private void uploadAfterCompress(File file) {
                ConversationMsg conversationMsg = new ConversationMsg(6, 1001);
                conversationMsg.setImageSize(BitmapHelper.computeSize(file.getPath()));
                conversationMsg.setMsgContent(file.getPath());
                ConversationFragment.this.updateChatList(conversationMsg);
                ((ConversationPresenter) ConversationFragment.this.mPresenter).uploadImage(file, conversationMsg.getTimeStamp());
                ConversationFragment.this.sendDelayTimeoutMsg(conversationMsg.getTimeStamp(), 50L);
            }
        }).launch();
    }

    @Override // net.aihelp.ui.helper.AttachmentPicker.AttachmentPickerListener
    public void onPickFailure(int i, Long l) {
        if (i == -5) {
            ToastUtil.INSTANCE.makeRawToast(getContext(), "Failed to get specific resource");
            return;
        }
        if (i != -3) {
            return;
        }
        String string = ResResolver.getString("aihelp_media_upload_err_size");
        try {
            ToastUtil.INSTANCE.makeRawToast(getContext(), String.format(string, String.valueOf(l.longValue() / 1048576)));
        } catch (Exception e) {
            e.printStackTrace();
            ToastUtil.INSTANCE.makeRawToast(getContext(), string + ", < " + (l.longValue() / 1048576) + "M");
        }
    }

    public void withdrawMsg(long j) {
        for (int size = this.mAdapter.getDataList().size() - 1; size >= 0; size--) {
            if (this.mAdapter.getDataList().get(size).getTimeStamp() == j) {
                this.mAdapter.getDataList().remove(size);
                this.mAdapter.notifyDataSetChanged();
                ((ConversationPresenter) this.mPresenter).updateCachedUnreadMessageCount(true);
                return;
            }
        }
    }

    @Override // net.aihelp.core.ui.BaseFragment
    @NetworkMonitor
    public void onNetworkStateChanged(NetworkState networkState) {
        if (networkState == NetworkState.NONE) {
            this.mqttCallback.onMqttFailure(null);
        } else if (this.isModeConversation) {
            ((ConversationPresenter) this.mPresenter).prepareMqttConnection(this.mqttCallback);
        }
    }

    public void onLastConversationRetrieved(List<ConversationMsg> list) {
        this.mRefreshLayout.setRefreshing(false);
        if (list != null) {
            this.mCurrentPage++;
            this.mAdapter.insertHistoryConversation(list);
            RecyclerView.LayoutManager layoutManager = this.rvMsgList.getLayoutManager();
            if (layoutManager instanceof LinearLayoutManager) {
                this.rvMsgList.scrollToPosition((list.size() - 1) + ((LinearLayoutManager) layoutManager).findLastVisibleItemPosition());
                this.rvMsgList.smoothScrollBy(0, -100);
            }
        }
    }

    public void onFormSubmitted(String str) {
        this.mAdapter.update(ConversationHelper.getUserFormMsgList(str), false);
        this.rvMsgList.scrollToPosition(this.mAdapter.getItemCount() - 1);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void sendDelayTimeoutMsg(long j, long j2) {
        Message messageObtain = Message.obtain();
        messageObtain.obj = Long.valueOf(j);
        messageObtain.what = getMessageWhatFromTimeStamp(String.valueOf(j));
        this.mHandler.sendMessageDelayed(messageObtain, j2 * 1000);
    }

    @Override // net.aihelp.core.ui.BaseFragment
    protected void handleMsg(Message message) {
        updateMsgStatus(false, ((Long) message.obj).longValue());
    }

    private int getMessageWhatFromTimeStamp(String str) {
        return Integer.parseInt(str.substring((str.length() / 5) * 2));
    }

    public void updateMsgStatus(boolean z, long j) {
        this.mHandler.removeMessages(getMessageWhatFromTimeStamp(String.valueOf(j)));
        for (int size = this.mAdapter.getDataList().size() - 1; size >= 0; size--) {
            ConversationMsg conversationMsg = this.mAdapter.getDataList().get(size);
            if (conversationMsg.getTimeStamp() == j) {
                conversationMsg.setMsgStatus(z ? 1003 : 1002);
                this.mAdapter.notifyItemChanged(size);
                return;
            }
        }
    }

    @Override // net.aihelp.ui.cs.BaseCSFragment
    public void onEventComing(PrepareMessageTimeStampEvent prepareMessageTimeStampEvent) {
        super.onEventComing(prepareMessageTimeStampEvent);
        ((ConversationPresenter) this.mPresenter).updateCachedUnreadMessageCount(false);
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view.getId() == ResResolver.getViewId("aihelp_btn_send") && ((ConversationPresenter) this.mPresenter).validateNetwork()) {
            StatisticHelper.whenSendButtonClicked();
            String strTrim = this.etInput.getText().toString().trim();
            ((ConversationPresenter) this.mPresenter).clearInputDraft();
            ConversationMsg userTextMsg = ConversationHelper.getUserTextMsg(false, strTrim);
            updateChatList(userTextMsg);
            chatWithSupportWithTimeout(userTextMsg.getTimeStamp(), strTrim);
        }
        if (view.getId() == ResResolver.getViewId("aihelp_iv_attach") && ((ConversationPresenter) this.mPresenter).validateNetwork()) {
            String[] strArr = {"android.permission.READ_EXTERNAL_STORAGE"};
            if (Build.VERSION.SDK_INT >= 33) {
                strArr = new String[]{"android.permission.READ_MEDIA_IMAGES", "android.permission.READ_MEDIA_VIDEO"};
            }
            AIHelpPermissions.getInstance().setHost(this).setRequestCode(1000).setRequestPermission(strArr).request(getContext());
        }
        if (view.getId() == ResResolver.getViewId("aihelp_btn_go_rate")) {
            EvaluateNewHelper.getInstance().show(getContext(), new EvaluateNewHelper.OnConfirmEvaluateListener() { // from class: net.aihelp.ui.cs.ConversationFragment.9
                @Override // net.aihelp.ui.helper.EvaluateNewHelper.OnConfirmEvaluateListener
                public boolean onConfirmEvaluate(int i, String str, JSONArray jSONArray) {
                    if (!((ConversationPresenter) ConversationFragment.this.mPresenter).isNetworkAvailable() && !MqttConfig.getInstance().isConnected()) {
                        Toast.makeText(ConversationFragment.this.getContext(), ResResolver.getString("aihelp_network_no_connect"), 0).show();
                        return false;
                    }
                    ConversationFragment.this.bottomLayout.setVisibility(8);
                    if (ResponseMqttHelper.isTicketWaitForRating()) {
                        ((ConversationPresenter) ConversationFragment.this.mPresenter).evaluateSupport(i, str, jSONArray);
                    }
                    SpUtil.getInstance().put(UserProfile.USER_ID, 0);
                    ResponseMqttHelper.resetTicketStatusFlags();
                    ConversationFragment.this.mRefreshLayout.setEnabled(false);
                    return true;
                }
            });
        }
    }
}
