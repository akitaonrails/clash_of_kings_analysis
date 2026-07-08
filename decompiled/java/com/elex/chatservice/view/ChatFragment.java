package com.elex.chatservice.view;

import android.app.AlertDialog;
import android.graphics.Point;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.text.Editable;
import android.text.InputFilter;
import android.text.TextUtils;
import android.text.TextWatcher;
import android.util.Pair;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.MenuItem;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.view.Window;
import android.widget.AbsListView;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ListAdapter;
import android.widget.ListView;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.amazonaws.services.s3.internal.Constants;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChannelView;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.CompatibleApiUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ResUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.ActionBarFragment;
import com.elex.chatservice.view.autoscroll.ScrollText;
import com.elex.chatservice.view.autoscroll.ScrollTextManager;
import com.elex.chatservice.view.listview.ListViewLoadListener;
import com.elex.chatservice.view.listview.PullDownToLoadMoreView;
import com.nineoldandroids.view.ViewHelper;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Timer;
import java.util.TimerTask;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ChatFragment extends ActionBarFragment {
    public static final int CHANNEL_COUNT = 3;
    private static final String TAG = "ChatFragment";
    public static String chatStatus = "";
    protected static boolean dataChanged = false;
    public static String gmailAccount = "";
    private static final int hornCheckBoxWidth = 70;
    public static boolean rememberPosition = false;
    private static String savedText = "";
    private static final int sendButtonBaseHeight = 84;
    private static final int sendButtonBaseWidth = 173;
    protected Button addReply;
    private MenuItem attachScreenshotMenu;
    private Button buttonAlliance;
    private Button buttonCountry;
    private Button buttonJoinAlliance;
    protected LinearLayout buttonsLinearLayout;
    private ArrayList<Button> channelButton;
    private ArrayList<ChannelView> channelViews;
    private int currentChannelViewIndex;
    private TextView dragon_chat_tip_text;
    private CheckBox horn_checkbox;
    private ImageView horn_close_btn;
    private TextView horn_name;
    private RelativeLayout horn_scroll_layout;
    private ScrollText horn_scroll_text;
    private LinearLayout hs__dragon_chat_tip_layout;
    private ImageView imageView1;
    protected ImageView imageView2;
    protected boolean isKeyBoardFirstShowed;
    protected int loadingHeaderHeight;
    private Timer mTimer;
    private TimerTask mTimerTask;
    private RelativeLayout messageBox;
    protected RelativeLayout messagesListFrameLayout;
    private FrameLayout noAllianceFrameLayout;
    private TextView noAllianceTipText;
    protected ViewTreeObserver.OnGlobalLayoutListener onGlobalLayoutListener;
    private RelativeLayout relativeLayout1;
    protected EditText replyField;
    private TextWatcher textChangedListener;
    private ImageView tooltipArrow;
    private TextView tooltipLabel;
    private LinearLayout tooltipLayout;
    private TextView wordCount;
    private int oldAdapterCount = 0;
    private int loadMoreCount = 0;
    private int curMaxInputLength = 500;
    private boolean isJoinAlliancePopupShowing = false;
    public boolean isKeyBoradShowing = false;
    public boolean isKeyBoradChange = false;
    private boolean isSelectMemberBtnEnable = false;
    protected boolean isJustCreated = true;
    protected int keyBoardChangeCount = 0;
    protected int oldChatFragmentHeight = -1;
    protected boolean isSystemBarResized = false;
    boolean inLastScreen = false;
    protected boolean isOverrided = false;
    private boolean lazyLoading = true;
    private ListViewLoadListener mListViewLoadListener = new ListViewLoadListener() { // from class: com.elex.chatservice.view.ChatFragment.24
        @Override // com.elex.chatservice.view.listview.ListViewLoadListener
        public void refreshData() {
            if (ChatFragment.this.isInMail()) {
                ChatFragment.this.loadMoreMail();
            } else {
                ChatFragment.this.loadMoreMsg();
            }
        }

        @Override // com.elex.chatservice.view.listview.ListViewLoadListener
        public boolean getIsListViewToTop() {
            if (ChatFragment.this.getCurrentChannel() != null && ChatFragment.this.getCurrentChannel().messagesListView != null) {
                ListView listView = ChatFragment.this.getCurrentChannel().messagesListView;
                View childAt = listView.getChildAt(listView.getFirstVisiblePosition());
                if (childAt != null && childAt.getTop() == 0) {
                    return true;
                }
            }
            return false;
        }

        @Override // com.elex.chatservice.view.listview.ListViewLoadListener
        public boolean getIsListViewToBottom() {
            if (ChatFragment.this.getCurrentChannel() != null && ChatFragment.this.getCurrentChannel().messagesListView != null) {
                ListView listView = ChatFragment.this.getCurrentChannel().messagesListView;
                View childAt = listView.getChildAt(listView.getChildCount() - 1);
                if (childAt != null && childAt.getBottom() <= listView.getHeight() && listView.getLastVisiblePosition() == listView.getAdapter().getCount() - 1) {
                    return true;
                }
            }
            return false;
        }
    };
    private boolean hasMoreData = true;
    private AbsListView.OnScrollListener mOnScrollListener = new AbsListView.OnScrollListener() { // from class: com.elex.chatservice.view.ChatFragment.26
        @Override // android.widget.AbsListView.OnScrollListener
        public void onScrollStateChanged(AbsListView absListView, int i) {
            View childAt;
            if (i == 0 && ChatFragment.this.getCurrentChannel() != null && ChatFragment.this.getCurrentChannel().messagesListView != null && (childAt = ChatFragment.this.getCurrentChannel().messagesListView.getChildAt(ChatFragment.this.getCurrentChannel().messagesListView.getFirstVisiblePosition())) != null && childAt.getTop() == 0 && !ChatFragment.this.getCurrentChannel().getLoadingStart()) {
                ChatFragment.this.getCurrentChannel().pullDownToLoadListView.startTopScroll();
            }
            if (i == 2) {
                ChatServiceController.isListViewFling = true;
            } else {
                ChatServiceController.isListViewFling = false;
            }
        }

        @Override // android.widget.AbsListView.OnScrollListener
        public void onScroll(AbsListView absListView, int i, int i2, int i3) {
            if (ChatFragment.this.getCurrentChannel() == null || ChatFragment.this.getCurrentChannel().pullDownToLoadListView == null || ChatFragment.this.getCurrentChannel().pullDownToLoadListView.getVisibility() != 0) {
                return;
            }
            if (ChatFragment.this.hasMoreData()) {
                if (!ChatFragment.this.getCurrentChannel().getLoadingStart()) {
                    ChatFragment.this.getCurrentChannel().pullDownToLoadListView.setAllowPullDownRefersh(false);
                    return;
                } else {
                    ChatFragment.this.getCurrentChannel().pullDownToLoadListView.setAllowPullDownRefersh(true);
                    return;
                }
            }
            ChatFragment.this.getCurrentChannel().pullDownToLoadListView.setAllowPullDownRefersh(true);
        }
    };
    private final int TAB_COUNTRY = 0;
    private final int TAB_ALLIANCE = 1;
    private final int TAB_MAIL = 2;
    int mIndex = 0;

    public int getChannelViewCount() {
        return 3;
    }

    public void onBackClicked() {
    }

    protected void onNetworkConnectionChanged() {
    }

    public boolean isSelectMemberBtnEnable() {
        return this.isSelectMemberBtnEnable;
    }

    public ChannelView getCurrentChannel() {
        return getCurrentChannelView();
    }

    public ChatFragment() {
        this.isKeyBoardFirstShowed = false;
        this.isKeyBoardFirstShowed = false;
        initChannelViews();
    }

    public void refreshMemberSelectBtn() {
        if (!ChatServiceController.isInMailDialog() || ChatServiceController.isCreateChatRoom) {
            return;
        }
        try {
            if (ChatServiceController.isInChatRoom() && !ChannelManager.getInstance().getIsMemberFlag(UserManager.getInstance().getCurrentMail().opponentUid)) {
                this.isSelectMemberBtnEnable = false;
                return;
            }
            ArrayList<String> selectMemberUidArr = UserManager.getInstance().getSelectMemberUidArr();
            if (selectMemberUidArr == null) {
                this.isSelectMemberBtnEnable = false;
                return;
            }
            UserManager.getInstance().getChatRoomMemberInfoMap();
            this.isSelectMemberBtnEnable = true;
            if (selectMemberUidArr == null || selectMemberUidArr.size() <= 0 || !(selectMemberUidArr == null || selectMemberUidArr.size() <= 0 || selectMemberUidArr.contains(UserManager.getInstance().getCurrentUserId()))) {
                this.isSelectMemberBtnEnable = false;
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public void setSelectMemberBtnState() {
        if (getMemberSelectButton() != null) {
            getMemberSelectButton().setVisibility(this.isSelectMemberBtnEnable ? 0 : 8);
        }
    }

    @Override // androidx.fragment.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
    }

    private void showMessageBox() {
        this.messageBox.setVisibility(0);
        this.buttonsLinearLayout.setVisibility(0);
        refreshWordCount();
        MenuItem menuItem = this.attachScreenshotMenu;
        if (menuItem != null) {
            menuItem.setVisible(true);
        }
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment
    public void saveState() {
        ChatChannel chatChannel;
        for (int i = 0; i < getChannelViewCount(); i++) {
            ChannelView channelView = getChannelView(i);
            if (channelView != null && (chatChannel = channelView.chatChannel) != null && channelView.messagesListView != null) {
                chatChannel.lastPosition.x = channelView.messagesListView.getFirstVisiblePosition();
                View childAt = channelView.messagesListView.getChildAt(0);
                chatChannel.lastPosition.y = childAt == null ? 0 : childAt.getTop() - channelView.messagesListView.getPaddingTop();
            }
        }
    }

    public void checkFirstGlobalLayout() {
        if (this.isJustCreated) {
            this.isJustCreated = false;
            refreshTab();
        }
        if (this.oldChatFragmentHeight == -1 && computeUsableHeight() > 0) {
            this.oldChatFragmentHeight = computeUsableHeight();
        } else if (this.oldChatFragmentHeight > computeUsableHeight()) {
            this.oldChatFragmentHeight = computeUsableHeight();
            if (this.isKeyBoardFirstShowed) {
                this.isKeyBoradShowing = true;
            }
            if (!rememberPosition) {
                gotoLastLine();
            } else {
                rememberPosition = false;
            }
        } else if (this.oldChatFragmentHeight == computeUsableHeight()) {
            if (this.isKeyBoradChange) {
                this.keyBoardChangeCount++;
            }
            if (this.keyBoardChangeCount == 2) {
                this.isKeyBoradChange = false;
            }
        } else if (this.oldChatFragmentHeight < computeUsableHeight()) {
            this.keyBoardChangeCount = 0;
            this.isKeyBoradChange = true;
            this.oldChatFragmentHeight = computeUsableHeight();
            this.isKeyBoradShowing = false;
            this.isKeyBoardFirstShowed = true;
        }
        int iComputeUsableHeight = computeUsableHeight();
        if (this.usableHeight == -1 && iComputeUsableHeight > 0) {
            this.usableHeight = iComputeUsableHeight;
        }
        if (this.usableHeight == -1 || this.usableHeight <= iComputeUsableHeight) {
            return;
        }
        if (!this.isSystemBarResized) {
            this.isSystemBarResized = true;
            return;
        }
        for (int i = 0; i < getChannelViewCount(); i++) {
            if (getChannelView(i).chatChannel != null && getChannelView(i).chatChannel.lastPosition.x == -1 && getChannelView(i).messagesListView != null && getChannelView(i).getMessagesAdapter() != null) {
                getChannelView(i).messagesListView.setSelection(getChannelView(i).getMessagesAdapter().getCount() - 1);
            }
        }
        this.usableHeight = iComputeUsableHeight;
    }

    @Override // androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.activity = (ChatActivity) getActivity();
        return layoutInflater.inflate(ResUtil.getId(this, "layout", "cs__messages_fragment"), viewGroup, false);
    }

    private FrameLayout.LayoutParams getLayoutParams() {
        FrameLayout.LayoutParams layoutParams = new FrameLayout.LayoutParams(-1, -1);
        layoutParams.gravity = 17;
        return layoutParams;
    }

    public void refreshIsInLastScreen(final int i) {
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatFragment.this.isSameChannel(i)) {
                        try {
                            ChatFragment chatFragment = ChatFragment.this;
                            chatFragment.inLastScreen = chatFragment.isInLastScreen();
                        } catch (Exception e) {
                            LogUtil.printException(e);
                        }
                    }
                } catch (Exception e2) {
                    LogUtil.printException(e2);
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean isInLastScreen() {
        View childAt;
        if (getCurrentChannel() == null || getCurrentChannel().getMessagesAdapter() == null || getCurrentChannel().getMessagesAdapter().getCount() == 0 || getCurrentChannel().messagesListView == null || (childAt = getCurrentChannel().messagesListView.getChildAt(0)) == null) {
            return true;
        }
        int height = childAt.getHeight() + (childAt.getTop() - getCurrentChannel().messagesListView.getPaddingTop());
        if (getCurrentChannel().getMessagesAdapter().getCount() - getCurrentChannel().messagesListView.getFirstVisiblePosition() > 20) {
            return false;
        }
        for (int firstVisiblePosition = getCurrentChannel().messagesListView.getFirstVisiblePosition() + 1; firstVisiblePosition < getCurrentChannel().getMessagesAdapter().getCount(); firstVisiblePosition++) {
            View view = getCurrentChannel().getMessagesAdapter().getView(firstVisiblePosition, null, getCurrentChannel().messagesListView);
            view.measure(View.MeasureSpec.makeMeasureSpec(getCurrentChannel().messagesListView.getWidth(), 1073741824), View.MeasureSpec.makeMeasureSpec(0, 0));
            height += view.getMeasuredHeight() + getCurrentChannel().messagesListView.getDividerHeight();
        }
        return ((double) height) <= ((double) getCurrentChannel().messagesListView.getHeight()) * 1.75d;
    }

    public void updateListPositionForNewMsg(int i, boolean z) {
        if (!isSameChannel(i) || getCurrentChannel().messagesListView == null || getCurrentChannel().getMessagesAdapter() == null) {
            return;
        }
        if (!z && (this.isKeyBoradShowing || this.inLastScreen)) {
            gotoLastLine();
        }
        this.inLastScreen = false;
    }

    public void smoothUpdateListPositionForNewMsg(int i, boolean z) {
        if (!isSameChannel(i) || getCurrentChannel().messagesListView == null || getCurrentChannel().getMessagesAdapter() == null) {
            return;
        }
        if (!z && (this.isKeyBoradShowing || this.inLastScreen)) {
            scrollToLastLine();
        }
        this.inLastScreen = false;
    }

    public View getItemView(int i) {
        ListView listView;
        if (getCurrentChannel() == null || i < 0 || (listView = getCurrentChannel().messagesListView) == null || i > listView.getChildCount()) {
            return null;
        }
        SDKLog.d(TAG, "getItemView count:" + listView.getChildCount());
        return listView.getChildAt(i);
    }

    public void updateListPositionForOldMsg(int i, int i2, final boolean z) {
        final ListView listView = getCurrentChannel().messagesListView;
        if (!isSameChannel(i) || listView == null || getCurrentChannel().getMessagesAdapter() == null) {
            return;
        }
        this.loadMoreCount = i2;
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.2
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (!ChatFragment.this.getCurrentChannel().chatChannel.isLoadingAllNew) {
                        int pullDownHeight = ChatFragment.this.getCurrentChannel().pullDownToLoadListView.getPullDownHeight();
                        if (z) {
                            pullDownHeight += ChatServiceController.sendTimeTextHeight != 0 ? ChatServiceController.sendTimeTextHeight + ScaleUtil.dip2px(ChatFragment.this.activity, 15.0f) : ScaleUtil.dip2px(ChatFragment.this.activity, 44.0f);
                        }
                        listView.setSelectionFromTop(ChatFragment.this.loadMoreCount, pullDownHeight);
                    } else {
                        listView.setSelectionFromTop(0, 0);
                    }
                    ChatFragment.this.refreshToolTip();
                    ChatFragment.this.getCurrentChannel().pullDownToLoadListView.hideProgressBar();
                    ChatFragment.this.stopTimerTask();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void changeChatRoomName(String str) {
        if (str.equals("")) {
            return;
        }
        getTitleLabel().setText(str);
    }

    public void setEditText(String str) {
        EditText editText = this.replyField;
        if (editText != null) {
            editText.setText(str);
        }
    }

    public static void onMsgAdd(int i, String str, boolean z) {
        dataChanged = true;
        SDKLog.d(TAG, "chatfragment onMsgAdd");
        if (ChatServiceController.getChatFragment() != null) {
            ChatServiceController.getChatFragment().notifyDataSetChanged(i, str, z);
            dataChanged = false;
        }
    }

    public void notifyDataSetChanged(final int i, String str, final boolean z) {
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.3
            @Override // java.lang.Runnable
            public void run() {
                ChannelView currentChannelView;
                ChatChannel channel;
                try {
                    if (ChatFragment.this.isSameChannel(i) && (currentChannelView = ChatFragment.this.getCurrentChannelView()) != null) {
                        MessagesAdapter messagesAdapter = currentChannelView.getMessagesAdapter();
                        if (messagesAdapter != null) {
                            if (z && (channel = ChannelManager.getInstance().getChannel(currentChannelView.channelType)) != null) {
                                channel.getTimeNeedShowMsgIndex();
                            }
                            messagesAdapter.notifyDataSetChanged();
                        }
                        ChatFragment.this.refreshHasMoreData();
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void refreshListItem(MsgItem msgItem) {
        try {
            MessagesAdapter messagesAdapter = getChannelView(ChannelManager.channelType2tab(msgItem.channelType)).getMessagesAdapter();
            final ListView listView = getChannelView(ChannelManager.channelType2tab(msgItem.channelType)).messagesListView;
            if (messagesAdapter == null || listView == null) {
                return;
            }
            int firstVisiblePosition = listView.getFirstVisiblePosition();
            int lastVisiblePosition = listView.getLastVisiblePosition();
            for (int i = firstVisiblePosition; i <= lastVisiblePosition; i++) {
                if (msgItem == listView.getItemAtPosition(i)) {
                    listView.getAdapter().getView(i, listView.getChildAt(i - firstVisiblePosition), listView);
                    this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.4
                        @Override // java.lang.Runnable
                        public void run() {
                            listView.invalidateViews();
                        }
                    });
                    return;
                }
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public void afterSendMsgShowed(int i) {
        if (getCurrentChannel() == null || getCurrentChannel().chatChannel == null) {
            return;
        }
        notifyDataSetChanged(ChatServiceController.getCurrentChannelType(), getCurrentChannel().chatChannel.channelID, true);
        scrollToLastLine();
    }

    public void resetMoreDataStart(int i) {
        if (isSameChannel(i)) {
            getCurrentChannel().setLoadingStart(false);
        }
    }

    protected void gotoLastLine() {
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.5
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatFragment.this.getCurrentChannel() == null || ChatFragment.this.getCurrentChannel().messagesListView == null || ChatFragment.this.getCurrentChannel().getMessagesAdapter() == null) {
                        return;
                    }
                    ChatFragment.this.getCurrentChannel().messagesListView.setSelection(ChatFragment.this.getCurrentChannel().getMessagesAdapter().getCount() - 1);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    protected void scrollToLastLine() {
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.6
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatFragment.this.getCurrentChannel() == null || ChatFragment.this.getCurrentChannel().messagesListView == null || ChatFragment.this.getCurrentChannel().getMessagesAdapter() == null) {
                        return;
                    }
                    ChatFragment.this.getCurrentChannel().messagesListView.smoothScrollToPosition(ChatFragment.this.getCurrentChannel().getMessagesAdapter().getCount() - 1);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    protected boolean isSameChannel(int i) {
        if (getCurrentChannel() == null) {
            return false;
        }
        if (getCurrentChannel().channelType == 0 || getCurrentChannel().channelType == 1) {
            return getCurrentChannel().channelType == i;
        }
        if (getCurrentChannel().chatChannel != null) {
            return (getCurrentChannel().channelType == i || getCurrentChannel().chatChannel.channelType == i) && StringUtils.isNotEmpty(UserManager.getInstance().getCurrentMail().opponentUid) && StringUtils.isNotEmpty(getCurrentChannel().chatChannel.channelID) && getCurrentChannel().chatChannel.channelID.equals(UserManager.getInstance().getCurrentMail().opponentUid);
        }
        return false;
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment, androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        MsgItem nextText;
        super.onViewCreated(view, bundle);
        if (this.isOverrided) {
            return;
        }
        refreshMemberSelectBtn();
        this.noAllianceFrameLayout = (FrameLayout) view.findViewById(R.id.hs__noAllianceLayout);
        this.relativeLayout1 = (RelativeLayout) view.findViewById(R.id.relativeLayout1);
        this.buttonsLinearLayout = (LinearLayout) view.findViewById(R.id.buttonsLinearLayout);
        this.messagesListFrameLayout = (RelativeLayout) view.findViewById(R.id.hs__messagesListLayout);
        this.imageView1 = (ImageView) view.findViewById(R.id.imageView1);
        this.imageView2 = (ImageView) view.findViewById(R.id.imageView2);
        this.horn_checkbox = (CheckBox) view.findViewById(R.id.horn_checkbox);
        this.horn_scroll_text = (ScrollText) view.findViewById(R.id.horn_scroll_text);
        this.horn_name = (TextView) view.findViewById(R.id.horn_name);
        RelativeLayout relativeLayout = (RelativeLayout) view.findViewById(R.id.horn_scroll_layout);
        this.horn_scroll_layout = relativeLayout;
        relativeLayout.setVisibility(8);
        this.horn_close_btn = (ImageView) view.findViewById(R.id.horn_close_btn);
        this.hs__dragon_chat_tip_layout = (LinearLayout) view.findViewById(R.id.hs__dragon_chat_tip_layout);
        TextView textView = (TextView) view.findViewById(R.id.dragon_chat_tip_text);
        this.dragon_chat_tip_text = textView;
        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_DRAGON_CHAT));
        if (!this.lazyLoading) {
            renderList();
        }
        this.replyField = (EditText) view.findViewById(ResUtil.getId(this.activity, "id", "hs__messageText"));
        this.wordCount = (TextView) view.findViewById(ResUtil.getId(this.activity, "id", "wordCountTextView"));
        if (!ChatServiceController.isInMailDialog()) {
            if (StringUtils.isNotEmpty(chatStatus)) {
                getTitleLabel().setText(chatStatus);
            } else {
                getTitleLabel().setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_CHAT));
            }
        } else {
            String langByKey = UserManager.getInstance().getCurrentMail().opponentName;
            if (ChatServiceController.getCurrentChannelType() == 2) {
                String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(UserManager.getInstance().getCurrentMail().opponentUid);
                if (StringUtils.isNotEmpty(actualUidFromChannelId)) {
                    if (actualUidFromChannelId.equals(UserManager.getInstance().getCurrentUserId())) {
                        langByKey = LanguageManager.getLangByKey(LanguageKeys.TIP_ALLIANCE);
                    } else {
                        UserInfo user = UserManager.getInstance().getUser(actualUidFromChannelId);
                        if (user != null && StringUtils.isNotEmpty(user.userName)) {
                            langByKey = user.userName;
                        }
                    }
                }
            }
            if (ChatServiceController.isInChatRoom() && langByKey.length() > 16) {
                langByKey = LanguageManager.getLangByKey(LanguageKeys.TITLE_CHATROOM);
                if (langByKey.equals("")) {
                    langByKey = "Group";
                }
            }
            if (UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
                langByKey = langByKey + "(MOD)";
            }
            getTitleLabel().setText(langByKey);
        }
        if (ChatServiceController.isChatRestrictForLevel()) {
            this.replyField.setEnabled(false);
            this.replyField.setHint(LanguageManager.getLangByKey(LanguageKeys.CHAT_RESTRICT_TIP, "" + ChatServiceController.getChatRestrictLevel()));
        } else {
            this.replyField.setEnabled(true);
            this.replyField.setHint("");
            if (ChatServiceController.needShowAllianceDialog) {
                this.replyField.setText(LanguageManager.getLangByKey(LanguageKeys.INPUT_ALLIANCE_DIALOG));
            } else {
                ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
                if (channel != null && StringUtils.isNotEmpty(channel.draft)) {
                    this.replyField.setText(channel.draft);
                } else {
                    this.replyField.setText("");
                }
            }
        }
        Button button = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "hs__sendMessageBtn"));
        this.addReply = button;
        button.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_SEND));
        this.messageBox = (RelativeLayout) view.findViewById(ResUtil.getId(this.activity, "id", "relativeLayout1"));
        getMemberSelectButton().setVisibility(this.isSelectMemberBtnEnable ? 0 : 8);
        this.buttonCountry = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "buttonCountry"));
        this.buttonAlliance = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "buttonAllie"));
        if (ChatServiceController.isInCrossFightServer()) {
            this.buttonCountry.setText(LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD));
        } else {
            this.buttonCountry.setText(LanguageManager.getLangByKey("105300"));
        }
        this.buttonAlliance.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_ALLIANCE));
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonCountry, true);
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonAlliance, false);
        this.tooltipLayout = (LinearLayout) view.findViewById(ResUtil.getId(this.activity, "id", "tooltipLayout"));
        this.tooltipLabel = (TextView) view.findViewById(ResUtil.getId(this.activity, "id", "tooltipLabel"));
        this.tooltipArrow = (ImageView) view.findViewById(ResUtil.getId(this.activity, "id", "tooltipArrow"));
        showToolTip(false);
        this.tooltipLayout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragment.7
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragment.this.onClickToolTip();
            }
        });
        ArrayList<Button> arrayList = new ArrayList<>();
        this.channelButton = arrayList;
        arrayList.add(this.buttonCountry);
        this.channelButton.add(this.buttonAlliance);
        Button button2 = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "joinAllianceBtn"));
        this.buttonJoinAlliance = button2;
        button2.setText(LanguageManager.getLangByKey(LanguageKeys.MENU_JOIN));
        this.buttonJoinAlliance.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragment.8
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatServiceController.doHostAction("joinAllianceBtnClick", "", "", "", true);
            }
        });
        this.horn_close_btn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragment.9
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragment.this.hideHornScrollText();
            }
        });
        TextView textView2 = (TextView) view.findViewById(ResUtil.getId(this.activity, "id", "joinAllianceTipText"));
        this.noAllianceTipText = textView2;
        textView2.setText(LanguageManager.getLangByKey("E100068"));
        refreshSendButton();
        for (int i = 0; i < this.channelButton.size(); i++) {
            this.channelButton.get(i).setTag(getChannelView(i));
            this.channelButton.get(i).setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragment.10
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    ChannelView channelView = (ChannelView) view2.getTag();
                    channelView.setLoadingStart(false);
                    ChatFragment.this.showTab(channelView.tab);
                    if (channelView.tab == 0) {
                        JniController.getInstance().excuteJNIVoidMethod("postCurChannel", new Object[]{0});
                    } else if (channelView.tab == 1) {
                        JniController.getInstance().excuteJNIVoidMethod("postCurChannel", new Object[]{1});
                    }
                    if (channelView.tab == 1) {
                        UserManager.getInstance().getCurrentUser().allianceId.equals("");
                    }
                }
            });
        }
        getMemberSelectButton().setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragment.11
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragment.this.hideSoftKeyBoard();
                ServiceInterface.showChatRoomSettingActivity(ChatFragment.this.activity);
            }
        });
        this.addReply.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragment.12
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                String strTrim = ChatFragment.this.replyField.getText().toString().trim();
                if (TextUtils.isEmpty(strTrim)) {
                    return;
                }
                if (ChatFragment.this.horn_checkbox.isChecked() && ChatServiceController.getCurrentChannelType() == 0) {
                    if (((Integer) JniController.getInstance().excuteJNIMethod("getHornBanedTime", null)).intValue() == 0) {
                        Integer num = (Integer) JniController.getInstance().excuteJNIMethod("isHornEnough", null);
                        int iIntValue = num.intValue();
                        String langByKey2 = LanguageManager.getLangByKey(LanguageKeys.TIP_HORN);
                        if (iIntValue == 0) {
                            if (ConfigManager.isFirstUserHorn) {
                                MenuController.showSendHornMessageConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_USEITEM, langByKey2), strTrim);
                                return;
                            } else {
                                ChatServiceController.sendMsg(strTrim, true, false, null);
                                return;
                            }
                        }
                        if (iIntValue > 0) {
                            if (ConfigManager.isFirstUserCornForHorn) {
                                MenuController.showSendHornWithCornConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_ITEM_NOT_ENOUGH, langByKey2), strTrim, iIntValue);
                                return;
                            } else if (((Boolean) JniController.getInstance().excuteJNIMethod("isCornEnough", new Object[]{num})).booleanValue()) {
                                ChatServiceController.sendMsg(strTrim, true, true, null);
                                return;
                            } else {
                                MenuController.showCornNotEnoughConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CORN_NOT_ENOUGH));
                                return;
                            }
                        }
                        return;
                    }
                    return;
                }
                ChatServiceController.sendMsg(strTrim, false, false, null);
            }
        });
        this.replyField.setOnEditorActionListener(new TextView.OnEditorActionListener() { // from class: com.elex.chatservice.view.ChatFragment.13
            @Override // android.widget.TextView.OnEditorActionListener
            public boolean onEditorAction(TextView textView3, int i2, KeyEvent keyEvent) {
                if (i2 != 4) {
                    return false;
                }
                ChatFragment.this.addReply.performClick();
                return false;
            }
        });
        this.replyField.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragment.14
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                if (ChatServiceController.isChatRestrict()) {
                    MenuController.showChatRestrictConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_RESTRICT));
                }
            }
        });
        TextWatcher textWatcher = new TextWatcher() { // from class: com.elex.chatservice.view.ChatFragment.15
            @Override // android.text.TextWatcher
            public void beforeTextChanged(CharSequence charSequence, int i2, int i3, int i4) {
            }

            @Override // android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                ChatFragment.this.replyField.post(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.15.1
                    @Override // java.lang.Runnable
                    public void run() {
                        ChatFragment.this.refreshWordCount();
                    }
                });
            }

            @Override // android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i2, int i3, int i4) {
                ChatFragment.this.refreshSendButton();
            }
        };
        this.textChangedListener = textWatcher;
        this.replyField.addTextChangedListener(textWatcher);
        getShowFriendButton().setVisibility(ChatServiceController.isInMailDialog() ? 8 : 0);
        getShowFriendButton().setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragment.16
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatServiceController.doHostAction("showFriend", "", "", "", false);
            }
        });
        showMessageBox();
        this.horn_checkbox.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.chatservice.view.ChatFragment.17
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                ChatFragment.this.refreshBottomUI(z);
                if (z) {
                    ConfigManager.isHornBtnEnable = true;
                } else {
                    ConfigManager.isHornBtnEnable = false;
                }
            }
        });
        this.onGlobalLayoutListener = new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.ChatFragment.18
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                ChatFragment.this.checkFirstGlobalLayout();
                ChatFragment.this.adjustHeight();
            }
        };
        this.messagesListFrameLayout.getViewTreeObserver().addOnGlobalLayoutListener(this.onGlobalLayoutListener);
        ((ChatActivity) getActivity()).fragment = this;
        if (!this.lazyLoading) {
            refreshToolTip();
            refreshHasMoreData();
        }
        if (ScrollTextManager.getInstance().getScrollQueueLength(0) <= 0 || (nextText = ScrollTextManager.getInstance().getNextText(0)) == null) {
            return;
        }
        showHornScrollText(nextText);
    }

    public void showHornScrollText(MsgItem msgItem) {
        RelativeLayout relativeLayout;
        if ((msgItem.isHornMessage() || CommonMessageHelper.isCommonHorn(msgItem)) && (relativeLayout = this.horn_scroll_layout) != null) {
            relativeLayout.setVisibility(0);
            ScrollTextManager.getInstance().showScrollText(msgItem, this.horn_scroll_text, this.horn_name, this.horn_scroll_layout, 0);
        }
    }

    public void hideHornScrollText() {
        ScrollTextManager.getInstance().shutDownScrollText(this.horn_scroll_text, 0);
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment
    protected void onBecomeVisible() {
        if (this.inited) {
            return;
        }
        this.timerDelay = 500;
        startTimer();
    }

    private void initChannelViews() {
        this.channelViews = new ArrayList<>();
        for (int i = 0; i < 3; i++) {
            ChannelView channelView = new ChannelView();
            channelView.tab = i;
            this.channelViews.add(channelView);
        }
    }

    public ChannelView getChannelView(int i) {
        return this.channelViews.get(i);
    }

    public void setChannelViewIndex(int i) {
        if (i < 0 || i >= this.channelViews.size()) {
            return;
        }
        this.currentChannelViewIndex = i;
    }

    public ChannelView getCurrentChannelView() {
        int i;
        try {
            ArrayList<ChannelView> arrayList = this.channelViews;
            if (arrayList != null && (i = this.currentChannelViewIndex) >= 0 && i < arrayList.size()) {
                return this.channelViews.get(this.currentChannelViewIndex);
            }
        } catch (Exception unused) {
        }
        return null;
    }

    public ChannelView getCountryChannelView() {
        try {
            return getChannelView(0);
        } catch (Exception unused) {
            return null;
        }
    }

    public void resetChannelView() {
        for (int i = 0; i < 3; i++) {
            if (getChannelView(i) != null) {
                if (getChannelView(i).chatChannel != null) {
                    getChannelView(i).chatChannel.setChannelView(null);
                }
                getChannelView(i).init();
            }
        }
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment
    protected void renderList() {
        ChatChannel channel;
        for (int i = 0; i < getChannelViewCount(); i++) {
            final ChannelView channelView = getChannelView(i);
            if (i < 2) {
                channel = ChannelManager.getInstance().getChannel(i, "");
                channelView.channelType = i;
            } else if (ChatServiceController.isInMailDialog()) {
                String str = UserManager.getInstance().getCurrentMail().opponentUid;
                if (ChatServiceController.isModContactMode() && !str.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
                    str = str + DBDefinition.CHANNEL_ID_POSTFIX_MOD;
                }
                channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType(), str);
                channelView.channelType = ChatServiceController.getCurrentChannelType();
            }
            if (channel != null) {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "chatChannel", channel, "msgList.size()", Integer.valueOf(channel.msgList.size()));
                channel.clearFirstNewMsg();
                channel.setChannelView(channelView);
            }
            channelView.chatChannel = channel;
            PullDownToLoadMoreView pullDownToLoadMoreView = new PullDownToLoadMoreView(this.activity);
            pullDownToLoadMoreView.setLayoutParams(new ViewGroup.LayoutParams(-1, -1));
            pullDownToLoadMoreView.setTopViewInitialize(true);
            pullDownToLoadMoreView.setAllowPullDownRefersh(false);
            pullDownToLoadMoreView.setBottomViewWithoutScroll(false);
            pullDownToLoadMoreView.setListViewLoadListener(this.mListViewLoadListener);
            pullDownToLoadMoreView.setListViewTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.ChatFragment.19
                @Override // android.view.View.OnTouchListener
                public boolean onTouch(View view, MotionEvent motionEvent) {
                    ChatFragment.this.onContentAreaTouched();
                    return false;
                }
            });
            ListView listView = new ListView(this.activity);
            listView.setLayoutParams(new ViewGroup.LayoutParams(-1, -1));
            listView.setVerticalFadingEdgeEnabled(false);
            listView.setCacheColorHint(0);
            listView.setDivider(null);
            if (channel != null && channel.msgList != null) {
                channelView.setMessagesAdapter(new MessagesAdapter(this.activity, channel.msgList));
            } else {
                channelView.setMessagesAdapter(new MessagesAdapter(this.activity, new ArrayList()));
            }
            listView.setAdapter((ListAdapter) channelView.getMessagesAdapter());
            listView.setOnScrollListener(this.mOnScrollListener);
            listView.setTranscriptMode(0);
            listView.setKeepScreenOn(true);
            pullDownToLoadMoreView.addView(listView);
            channelView.pullDownToLoadListView = pullDownToLoadMoreView;
            channelView.messagesListView = listView;
            listView.post(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.20
                @Override // java.lang.Runnable
                public void run() {
                    ChannelView channelView2 = channelView;
                    if (channelView2 != null) {
                        ListView listView2 = channelView2.messagesListView;
                    }
                }
            });
            if (channel != null) {
                if (channel.lastPosition.x != -1 && rememberPosition) {
                    channelView.messagesListView.setSelectionFromTop(channel.lastPosition.x, channel.lastPosition.y);
                } else {
                    channelView.messagesListView.setSelection(channelView.getMessagesAdapter().getCount() - 1);
                }
            }
            this.messagesListFrameLayout.addView(pullDownToLoadMoreView);
        }
        if (this.lazyLoading) {
            refreshTab();
        }
        this.activity.hideProgressBar();
    }

    protected void refreshTab() {
        if (ChatServiceController.getCurrentChannelType() == 1) {
            showTab(1);
        } else if (ChatServiceController.getCurrentChannelType() == 0) {
            showTab(0);
        } else if (ChatServiceController.isInMailDialog()) {
            showTab(2);
        }
        refreshWordCount();
    }

    protected void refreshSendButton() {
        if (this.replyField.getText().length() == 0) {
            this.addReply.setEnabled(false);
            CompatibleApiUtil.getInstance().setButtonAlpha(this.addReply, false);
        } else {
            this.addReply.setEnabled(true);
            CompatibleApiUtil.getInstance().setButtonAlpha(this.addReply, true);
        }
    }

    public void showToolTip(boolean z) {
        this.tooltipLayout.setVisibility(z ? 0 : 8);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onClickToolTip() {
        ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
        if (channel == null) {
            return;
        }
        if (!WebSocketManager.isRecieveFromWebSocket(channel.channelType)) {
            if (channel.canLoadAllNew()) {
                getCurrentChannel().setLoadingStart(true);
                this.oldAdapterCount = getCurrentChannel().getMessagesAdapter().getCount();
                this.loadMoreCount = 0;
                channel.isLoadingAllNew = true;
                channel.hasLoadingAllNew = true;
                ChannelManager.getInstance().loadAllNew(channel);
                refreshToolTip();
                return;
            }
            return;
        }
        if (channel.wsNewMsgCount > 20) {
            channel.wsNewMsgCount = 0;
            updateListPositionForOldMsg(channel.channelType, 0, false);
        }
    }

    public void refreshToolTip() {
        ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
        if (channel == null || isInMail()) {
            return;
        }
        if (!WebSocketManager.isRecieveFromWebSocket(channel.channelType)) {
            refreshToolTipInGameServer(channel);
        } else {
            refreshToolTipInWSServer(channel);
        }
    }

    private void refreshToolTipInGameServer(ChatChannel chatChannel) {
        String str;
        if (chatChannel != null && chatChannel.canLoadAllNew()) {
            if (chatChannel.getNewMsgCount() < 200) {
                str = chatChannel.getNewMsgCount() + "";
            } else {
                str = "200+";
            }
            this.tooltipLabel.setText(LanguageManager.getLangByKey(LanguageKeys.NEW_MESSAGE_ALERT, str));
            showToolTip(true);
            return;
        }
        showToolTip(false);
    }

    private void refreshToolTipInWSServer(ChatChannel chatChannel) {
        String str;
        if (chatChannel != null && chatChannel.wsNewMsgCount > 20) {
            if (chatChannel.wsNewMsgCount < 200) {
                str = chatChannel.wsNewMsgCount + "";
            } else {
                str = "200+";
            }
            this.tooltipLabel.setText(LanguageManager.getLangByKey(LanguageKeys.NEW_MESSAGE_ALERT, str));
            showToolTip(true);
            return;
        }
        showToolTip(false);
    }

    public void clearInput() {
        this.replyField.setText("");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshBottomUI(boolean z) {
        if (!z) {
            ChatServiceController.isHornItemUsed = false;
        }
        boolean z2 = z && ChatServiceController.getCurrentChannelType() == 0 && ConfigManager.enableChatHorn;
        String str = z2 ? "btn_green3" : "btn_yellow";
        String str2 = z2 ? "bottom_bg" : "chuzheng_frame02";
        String str3 = z2 ? "input" : "text_field_bg2";
        this.addReply.setBackgroundResource(ResUtil.getId(this.activity, "drawable", str));
        this.relativeLayout1.setBackgroundResource(ResUtil.getId(this.activity, "drawable", str2));
        this.replyField.setBackgroundResource(ResUtil.getId(this.activity, "drawable", str3));
        this.imageView1.setVisibility(z2 ? 8 : 0);
        setMaxInputLength(z2);
    }

    private void setMaxInputLength(boolean z) {
        this.curMaxInputLength = (!z || ConfigManager.maxHornInputLength <= 0) ? 500 : ConfigManager.maxHornInputLength;
        this.replyField.setFilters(new InputFilter[]{new InputFilter.LengthFilter(this.curMaxInputLength)});
    }

    @Override // androidx.fragment.app.Fragment
    public void onStart() {
        super.onStart();
    }

    private void showJoinAlliancePopup() {
        final AlertDialog alertDialogCreate = new AlertDialog.Builder(this.activity).create();
        alertDialogCreate.setCancelable(true);
        alertDialogCreate.setCanceledOnTouchOutside(true);
        alertDialogCreate.show();
        this.isJoinAlliancePopupShowing = true;
        Window window = alertDialogCreate.getWindow();
        window.setBackgroundDrawable(new ColorDrawable());
        window.setContentView(R.layout.cs__first_alliance_popup);
        window.setLayout(-1, -1);
        TextView textView = (TextView) window.findViewById(R.id.first_join_title);
        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_JOIN_ALLIANCE));
        TextView textView2 = (TextView) window.findViewById(R.id.first_join_title_tip);
        textView2.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_JOIN_ALLIANCE_TITLE, "200"));
        TextView textView3 = (TextView) window.findViewById(R.id.first_join_alliance_text1);
        textView3.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_FIRST_JOIN_ALLIANCE_1));
        TextView textView4 = (TextView) window.findViewById(R.id.first_join_alliance_text2);
        textView4.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_FIRST_JOIN_ALLIANCE_2));
        TextView textView5 = (TextView) window.findViewById(R.id.first_join_alliance_text3);
        textView5.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_FIRST_JOIN_ALLIANCE_3));
        TextView textView6 = (TextView) window.findViewById(R.id.first_join_alliance_text4);
        textView6.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_FIRST_JOIN_ALLIANCE_4));
        ((RelativeLayout) window.findViewById(R.id.firstAllianceLayout)).setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.ChatFragment.21
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                alertDialogCreate.cancel();
                ChatFragment.this.isJoinAlliancePopupShowing = false;
                return false;
            }
        });
        Button button = (Button) window.findViewById(R.id.joinAllianceBtn);
        button.setText(LanguageManager.getLangByKey(LanguageKeys.MENU_JOIN));
        button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragment.22
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreate.cancel();
                ChatFragment.this.isJoinAlliancePopupShowing = false;
                ChatServiceController.doHostAction("joinAllianceBtnClick", "", "", "", true);
            }
        });
        if (!ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d) {
            return;
        }
        ScaleUtil.adjustTextSize(button, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(textView2, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(textView3, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(textView4, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(textView5, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(textView6, ConfigManager.scaleRatio);
    }

    public class LoadMoreMsgParam {
        public boolean fetchFromServer;
        public int requestMaxSeqId;
        public long requestMaxTime;
        public int requestMinSeqId;
        public long requestMinTime;
        public boolean useTime = false;

        public LoadMoreMsgParam(int i, int i2, boolean z) {
            this.requestMinSeqId = i;
            this.requestMaxSeqId = i2;
            this.fetchFromServer = z;
        }

        public LoadMoreMsgParam(long j, long j2, boolean z) {
            this.requestMinTime = j;
            this.requestMaxTime = j2;
            this.fetchFromServer = z;
        }

        public int getRequestCount() {
            return (this.requestMaxSeqId - this.requestMinSeqId) + 1;
        }
    }

    private LoadMoreMsgParam getLoadMoreMsgParam(int i) {
        ChatChannel channel;
        if ((i != 0 && i != 1 && i != 3 && i != 11) || (channel = ChannelManager.getInstance().getChannel(i)) == null || channel.msgList == null || channel.getChannelView() == null) {
            return null;
        }
        if (!WebSocketManager.isRecieveFromWebSocket(i)) {
            return getLoadMoreMsgParamByTime(channel);
        }
        return getLoadMoreMsgParamByTime(channel);
    }

    private LoadMoreMsgParam getLoadMoreMsgParamByTime(ChatChannel chatChannel) throws Throwable {
        Pair<Long, Long> historyTimeRange = DBManager.getInstance().getHistoryTimeRange(chatChannel.getChatTable(), chatChannel.getMinCreateTime(), 20);
        if (historyTimeRange != null) {
            return new LoadMoreMsgParam(((Long) historyTimeRange.first).longValue(), ((Long) historyTimeRange.second).longValue(), false);
        }
        return null;
    }

    private LoadMoreMsgParam getLoadMoreMsgParamBySeqId(ChatChannel chatChannel) throws Throwable {
        int minSeqId = chatChannel.getMinSeqId();
        if (minSeqId <= 1) {
            return null;
        }
        int loadMoreMaxSeqId = DBManager.getInstance().getLoadMoreMaxSeqId(chatChannel.getChatTable(), minSeqId);
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "desireMaxSeqId", Integer.valueOf(loadMoreMaxSeqId), "viewMinSeqId", Integer.valueOf(minSeqId));
        int i = loadMoreMaxSeqId - 19;
        if (i <= 1) {
            i = 1;
        }
        if (DBManager.getInstance().isMsgExists(chatChannel.getChatTable(), loadMoreMaxSeqId, -1L)) {
            return new LoadMoreMsgParam(i, loadMoreMaxSeqId, false);
        }
        Point intersection = getIntersection(new Point(chatChannel.serverMinSeqId, chatChannel.serverMaxSeqId), new Point(i, loadMoreMaxSeqId));
        if (intersection != null) {
            return new LoadMoreMsgParam(intersection.x, intersection.y, true);
        }
        Point historySeqIdRange = DBManager.getInstance().getHistorySeqIdRange(chatChannel.getChatTable(), loadMoreMaxSeqId, 20);
        if (historySeqIdRange != null) {
            return new LoadMoreMsgParam(historySeqIdRange.x, historySeqIdRange.y, false);
        }
        return null;
    }

    public static Point getIntersection(Point point, Point point2) {
        int i;
        int i2;
        int[] iArr = {point.x, point.y, point2.x, point2.y};
        Arrays.sort(iArr);
        int i3 = 0;
        while (true) {
            if (i3 >= 4) {
                i = -1;
                break;
            }
            if (iArr[i3] >= point.x && iArr[i3] <= point.y && iArr[i3] >= point2.x && iArr[i3] <= point2.y) {
                i = iArr[i3];
                break;
            }
            i3++;
        }
        int i4 = 3;
        while (true) {
            if (i4 < 0) {
                i2 = -1;
                break;
            }
            if (iArr[i4] >= point.x && iArr[i4] <= point.y && iArr[i4] >= point2.x && iArr[i4] <= point2.y) {
                i2 = iArr[i4];
                break;
            }
            i4--;
        }
        if (i == -1 || i2 == -1) {
            return null;
        }
        return new Point(i, i2);
    }

    private boolean checkMessagesAdapter() {
        if (getCurrentChannel() != null && getCurrentChannel().getMessagesAdapter() != null) {
            return true;
        }
        StringBuilder sb = new StringBuilder("checkMessagesAdapter() fail: currentChannel = ");
        sb.append(getCurrentChannel());
        sb.append(" messagesAdapter = ");
        sb.append(getCurrentChannel() == null ? Constants.NULL_VERSION_ID : getCurrentChannel().getMessagesAdapter());
        sb.append(" currentChatType = ");
        sb.append(ChatServiceController.getCurrentChannelType());
        sb.append(" chatActivity = ");
        sb.append(ChatServiceController.getChatActivity());
        sb.append(" chatFragment = ");
        sb.append(ChatServiceController.getChatFragment());
        LogUtil.trackMessage(sb.toString());
        return false;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void loadMoreMsg() {
        ChatChannel channel;
        createTimerTask();
        if (checkMessagesAdapter() && (channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType())) != null) {
            LoadMoreMsgParam loadMoreMsgParam = getLoadMoreMsgParam(channel.channelType);
            if (getCurrentChannel().getLoadingStart() || loadMoreMsgParam == null) {
                return;
            }
            LogUtil.trackPageView("LoadMoreMsg");
            getCurrentChannel().setLoadingStart(true);
            this.oldAdapterCount = getCurrentChannel().getMessagesAdapter().getCount();
            this.loadMoreCount = 0;
            channel.isLoadingAllNew = false;
            if (loadMoreMsgParam.fetchFromServer) {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "从server加载消息");
                JniController.getInstance().excuteJNIVoidMethod("getMsgBySeqId", new Object[]{Integer.valueOf(loadMoreMsgParam.requestMinSeqId), Integer.valueOf(loadMoreMsgParam.requestMaxSeqId), Integer.valueOf(channel.channelType), channel.channelID});
                return;
            }
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "从db加载消息");
            if (!loadMoreMsgParam.useTime) {
                ChannelManager.getInstance().loadMoreMsgFromDB(channel, loadMoreMsgParam.requestMinSeqId, loadMoreMsgParam.requestMaxSeqId, -1, false);
            } else {
                ChannelManager.getInstance().loadMoreMsgFromDB(channel, -1, -1, channel.getMinCreateTime(), true);
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void loadMoreMail() {
        createTimerTask();
        if (checkMessagesAdapter() && !getCurrentChannel().getLoadingStart() && hasMoreData()) {
            LogUtil.trackPageView("LoadMoreMail");
            if (ChatServiceController.isNewMailListEnable) {
                ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
                ChannelManager.getInstance().loadMoreMsgFromDB(channel, -1, -1, channel.getMinCreateTime(), true);
            } else {
                getCurrentChannel().setLoadingStart(true);
                this.oldAdapterCount = getCurrentChannel().getMessagesAdapter().getCount();
                this.loadMoreCount = 0;
                JniController.getInstance().excuteJNIVoidMethod("requestMoreMail", new Object[]{UserManager.getInstance().getCurrentMail().opponentUid, UserManager.getInstance().getCurrentMail().mailUid, Integer.valueOf(this.oldAdapterCount)});
            }
        }
    }

    public void refreshHasMoreData() {
        if (!isInMail()) {
            if (ChannelManager.getInstance().isGetingNewMsg) {
                this.hasMoreData = false;
                return;
            } else {
                this.hasMoreData = getLoadMoreMsgParam(ChatServiceController.getCurrentChannelType()) != null;
                return;
            }
        }
        if (ChatServiceController.isNewMailListEnable) {
            ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
            if (channel == null) {
                this.hasMoreData = false;
            } else {
                this.hasMoreData = DBManager.getInstance().getMsgsByTime(channel.getChatTable(), channel.getMinCreateTime(), 1).size() > 0;
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean isInMail() {
        return getCurrentChannel().tab == 2 && !ChatServiceController.isInChatRoom();
    }

    public static void setConnectionStatus(final String str) {
        chatStatus = str;
        if (ChatServiceController.isInMailDialog() || ChatServiceController.getChatFragment() == null) {
            return;
        }
        ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.23
            @Override // java.lang.Runnable
            public void run() {
                if (ChatServiceController.getChatFragment() != null) {
                    if (StringUtils.isNotEmpty(str)) {
                        ChatServiceController.getChatFragment().getTitleLabel().setText(str);
                    } else {
                        ChatServiceController.getChatFragment().getTitleLabel().setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_CHAT));
                    }
                    ChatServiceController.getChatFragment().onNetworkConnectionChanged();
                }
            }
        });
    }

    public boolean hasMoreData() {
        if (isInMail()) {
            if (ChatServiceController.isNewMailListEnable) {
                return this.hasMoreData;
            }
            return !ChannelManager.getInstance().getNoMoreDataFlag(getCurrentChannel().tab);
        }
        return this.hasMoreData;
    }

    private void createTimerTask() {
        stopTimerTask();
        this.mTimer = new Timer(ThreadFactoryUtils.timerName(TAG));
        TimerTask timerTask = new TimerTask() { // from class: com.elex.chatservice.view.ChatFragment.25
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                if (ChatFragment.this.activity == null) {
                    return;
                }
                ChatFragment.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.25.1
                    @Override // java.lang.Runnable
                    public void run() {
                        try {
                            if (ChatFragment.this.getCurrentChannel().pullDownToLoadListView != null) {
                                ChatFragment.this.getCurrentChannel().pullDownToLoadListView.hideProgressBar();
                                ChatFragment.this.resetMoreDataStart(ChatFragment.this.getCurrentChannel().channelType);
                            }
                        } catch (Exception e) {
                            LogUtil.printException(e);
                        }
                    }
                });
            }
        };
        this.mTimerTask = timerTask;
        Timer timer = this.mTimer;
        if (timer != null) {
            timer.schedule(timerTask, 5000L);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void stopTimerTask() {
        Timer timer = this.mTimer;
        if (timer != null) {
            timer.cancel();
            this.mTimer.purge();
            this.mTimer = null;
        }
    }

    public void onJoinAnnounceInvitationSuccess() {
        if (getCountryChannelView() == null || getCountryChannelView().getMessagesAdapter() == null) {
            return;
        }
        getCountryChannelView().getMessagesAdapter().onJoinAnnounceInvitationSuccess();
    }

    public int getToastPosY() {
        int[] iArr = {0, 0};
        this.messagesListFrameLayout.getLocationOnScreen(iArr);
        return iArr[1] + ScaleUtil.dip2px(this.activity, 5.0f);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showTab(int i) {
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonCountry, i == 0);
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonAlliance, i == 1);
        if (i == 2) {
            this.buttonsLinearLayout.setVisibility(8);
        } else {
            this.buttonsLinearLayout.setVisibility(0);
            this.imageView2.setVisibility(0);
        }
        boolean z = UserManager.getInstance().getCurrentUser() != null ? !UserManager.getInstance().getCurrentUser().allianceId.equals("") : false;
        int i2 = 0;
        while (i2 < getChannelViewCount()) {
            if (getChannelView(i2).pullDownToLoadListView != null) {
                getChannelView(i2).pullDownToLoadListView.setVisibility(i == i2 ? 0 : 8);
                if ((i2 == 1 && !z) || (i2 == 0 && ChatServiceController.isInDragonSencen())) {
                    getChannelView(i2).pullDownToLoadListView.setVisibility(8);
                }
            }
            i2++;
        }
        this.horn_checkbox.setVisibility((i == 0 && ConfigManager.enableChatHorn) ? 0 : 8);
        this.noAllianceFrameLayout.setVisibility((i != 1 || z) ? 8 : 0);
        this.hs__dragon_chat_tip_layout.setVisibility((i == 0 && ChatServiceController.isInDragonSencen()) ? 0 : 8);
        this.relativeLayout1.setVisibility((i != 1 || z) ? 0 : 8);
        if (i == 1 && !z && ConfigManager.getInstance().isFirstJoinAlliance && !this.isJoinAlliancePopupShowing) {
            try {
                showJoinAlliancePopup();
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
        if (i == 0) {
            ChatServiceController.setCurrentChannelType(0);
            if (ChatServiceController.isHornItemUsed && ConfigManager.enableChatHorn) {
                this.horn_checkbox.setChecked(true);
                refreshBottomUI(true);
                ConfigManager.isHornBtnEnable = true;
            } else {
                this.horn_checkbox.setChecked(ConfigManager.isHornBtnEnable);
                refreshBottomUI(ConfigManager.isHornBtnEnable);
            }
            if (ChatServiceController.isChatRestrictForLevel()) {
                this.replyField.setEnabled(false);
                this.replyField.setHint(LanguageManager.getLangByKey(LanguageKeys.CHAT_RESTRICT_TIP, "" + ChatServiceController.getChatRestrictLevel()));
            }
        } else {
            this.replyField.setEnabled(true);
            this.replyField.setHint("");
            ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
            if (channel != null && StringUtils.isNotEmpty(channel.draft)) {
                this.replyField.setText(channel.draft);
            } else {
                this.replyField.setText("");
            }
            if (i == 1) {
                ChatServiceController.setCurrentChannelType(1);
                refreshBottomUI(false);
            } else {
                refreshBottomUI(false);
            }
        }
        setChannelViewIndex(i);
        if (checkMessagesAdapter()) {
            this.oldAdapterCount = getCurrentChannel().getMessagesAdapter().getCount();
            refreshToolTip();
            refreshHasMoreData();
            if (getCurrentChannel().chatChannel != null) {
                getCurrentChannel().chatChannel.getTimeNeedShowMsgIndex();
                getCurrentChannel().chatChannel.markAsRead();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshWordCount() {
        EditText editText = this.replyField;
        if (editText == null || this.wordCount == null) {
            return;
        }
        if (editText.getLineCount() > 2) {
            this.wordCount.setVisibility(0);
        } else {
            this.wordCount.setVisibility(8);
        }
        this.wordCount.setText(this.replyField.getText().length() + "/" + this.curMaxInputLength);
    }

    @Override // androidx.fragment.app.Fragment
    public void onStop() {
        super.onStop();
    }

    public void adjustHeight() {
        if (!ConfigManager.getInstance().scaleFontandUI) {
            if (this.addReply.getWidth() == 0 || this.adjustSizeCompleted) {
                return;
            }
            this.adjustSizeCompleted = true;
            return;
        }
        if (this.addReply.getWidth() == 0 || this.adjustSizeCompleted) {
            return;
        }
        float width = (float) ((((double) this.addReply.getWidth()) * 0.48554913294797686d) / 70.0d);
        ViewHelper.setScaleX(this.horn_checkbox, width > 1.0f ? 1.0f : width);
        CheckBox checkBox = this.horn_checkbox;
        if (width > 1.0f) {
            width = 1.0f;
        }
        ViewHelper.setScaleY(checkBox, width);
        this.addReply.setLayoutParams(new LinearLayout.LayoutParams(this.addReply.getWidth(), (int) (((double) this.addReply.getWidth()) * 0.48554913294797686d)));
        LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) this.buttonCountry.getLayoutParams();
        layoutParams.height = (int) (ConfigManager.scaleRatioButton * 79.0d);
        this.buttonCountry.setLayoutParams(layoutParams);
        LinearLayout.LayoutParams layoutParams2 = (LinearLayout.LayoutParams) this.buttonAlliance.getLayoutParams();
        layoutParams2.height = (int) (ConfigManager.scaleRatioButton * 79.0d);
        this.buttonAlliance.setLayoutParams(layoutParams2);
        LinearLayout.LayoutParams layoutParams3 = new LinearLayout.LayoutParams((int) (ConfigManager.scaleRatio * 13.0d), (int) (ConfigManager.scaleRatio * 17.0d), 1.0f);
        layoutParams3.gravity = 16;
        this.tooltipArrow.setLayoutParams(layoutParams3);
        ScaleUtil.adjustTextSize(this.addReply, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.replyField, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.wordCount, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.buttonCountry, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.buttonAlliance, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.buttonJoinAlliance, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.noAllianceTipText, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.dragon_chat_tip_text, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.tooltipLabel, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.horn_scroll_text, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.horn_name, ConfigManager.scaleRatio);
        this.adjustSizeCompleted = true;
        if (this.lazyLoading) {
            this.activity.showProgressBar();
            onBecomeVisible();
        }
    }

    public void showRedPackageConfirm(final MsgItem msgItem) {
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.27
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ChatFragment.this.activity.showRedPackagePopup(msgItem);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void hideRedPackageConfirm() {
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragment.28
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ChatFragment.this.activity.hideRedPackagePopup();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public MsgItem getCurrentRedPackageItem() {
        if (this.activity != null) {
            return this.activity.getRedPackagePopItem();
        }
        return null;
    }

    @Override // androidx.fragment.app.Fragment
    public void onResume() {
        super.onResume();
        if (ChatServiceController.getCurrentChannelType() == 3 || ChatServiceController.getCurrentChannelType() == 11) {
            getTitleLabel().setText(UserManager.getInstance().getCurrentMail().opponentName);
        }
        if (!dataChanged || getCurrentChannel() == null || getCurrentChannel().chatChannel == null) {
            return;
        }
        SDKLog.d(TAG, "chatfragment onMsgAdd");
        notifyDataSetChanged(ChatServiceController.getCurrentChannelType(), getCurrentChannel().chatChannel.channelID, true);
    }

    protected void onContentAreaTouched() {
        hideSoftKeyBoard();
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment, androidx.fragment.app.Fragment
    public void onDestroy() {
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "onDestroy");
        dataChanged = false;
        if (ChatServiceController.getCurrentChannelType() == 1) {
            ChatServiceController.getInstance().setGameMusiceEnable(true);
        }
        ChatServiceController.contactMode = 0;
        ChatServiceController.needShowAllianceDialog = false;
        LinearLayout linearLayout = this.tooltipLayout;
        if (linearLayout != null) {
            linearLayout.setOnClickListener(null);
        }
        Button button = this.buttonJoinAlliance;
        if (button != null) {
            button.setOnClickListener(null);
        }
        if (this.channelButton != null) {
            for (int i = 0; i < this.channelButton.size(); i++) {
                this.channelButton.get(i).setTag(null);
                this.channelButton.get(i).setOnClickListener(null);
            }
            this.channelButton.clear();
            this.channelButton = null;
        }
        try {
            getMemberSelectButton().setOnClickListener(null);
            if (getShowFriendButton() != null) {
                getShowFriendButton().setOnClickListener(null);
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
        Button button2 = this.addReply;
        if (button2 != null) {
            button2.setOnClickListener(null);
            this.addReply = null;
        }
        EditText editText = this.replyField;
        if (editText != null) {
            editText.setOnEditorActionListener(null);
            this.replyField.removeTextChangedListener(this.textChangedListener);
            this.replyField = null;
        }
        this.textChangedListener = null;
        CheckBox checkBox = this.horn_checkbox;
        if (checkBox != null) {
            checkBox.setOnCheckedChangeListener(null);
            this.horn_checkbox = null;
        }
        if (this.messagesListFrameLayout != null) {
            if (this.messagesListFrameLayout.getViewTreeObserver() != null) {
                this.messagesListFrameLayout.getViewTreeObserver().removeOnGlobalLayoutListener(this.onGlobalLayoutListener);
            }
            this.messagesListFrameLayout.removeAllViews();
            this.messagesListFrameLayout = null;
        }
        this.onGlobalLayoutListener = null;
        this.mOnScrollListener = null;
        this.mListViewLoadListener = null;
        this.noAllianceFrameLayout = null;
        this.relativeLayout1 = null;
        this.buttonsLinearLayout = null;
        this.imageView1 = null;
        this.imageView2 = null;
        this.wordCount = null;
        this.messageBox = null;
        this.buttonCountry = null;
        this.buttonAlliance = null;
        this.tooltipLayout = null;
        this.tooltipLabel = null;
        this.tooltipArrow = null;
        this.buttonJoinAlliance = null;
        this.noAllianceTipText = null;
        this.hs__dragon_chat_tip_layout = null;
        this.dragon_chat_tip_text = null;
        ((ChatActivity) getActivity()).fragment = null;
        super.onDestroy();
    }
}
