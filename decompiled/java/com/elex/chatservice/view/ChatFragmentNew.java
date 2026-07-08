package com.elex.chatservice.view;

import android.animation.AnimatorInflater;
import android.animation.StateListAnimator;
import android.app.AlertDialog;
import android.content.Context;
import android.content.Intent;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.Point;
import android.graphics.drawable.AnimationDrawable;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.os.Bundle;
import android.os.PowerManager;
import android.text.Editable;
import android.text.InputFilter;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.TextWatcher;
import android.text.style.ForegroundColorSpan;
import android.util.Pair;
import android.util.SparseArray;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.MenuItem;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.view.Window;
import android.view.animation.AccelerateInterpolator;
import android.view.animation.DecelerateInterpolator;
import android.view.animation.ScaleAnimation;
import android.widget.AbsListView;
import android.widget.AdapterView;
import android.widget.AutoCompleteTextView;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.EditText;
import android.widget.ExpandableListView;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ListAdapter;
import android.widget.ListView;
import android.widget.RelativeLayout;
import android.widget.TextView;
import androidx.fragment.app.FragmentActivity;
import com.alibaba.fastjson.asm.Opcodes;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.CrossServiceChatManager;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.host.ITimeLine;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChannelView;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.InputDraft;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LocalConfig;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.CompatibleApiUtil;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.chatservice.util.FixedAspectRatioFrameLayout;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.PermissionManager;
import com.elex.chatservice.util.ResUtil;
import com.elex.chatservice.util.RoundImageView;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.verify.VerifiedManager;
import com.elex.chatservice.view.SlidingUpPanelLayout;
import com.elex.chatservice.view.actionbar.ActionBarFragment;
import com.elex.chatservice.view.adapter.CustomExpandableListAdapter;
import com.elex.chatservice.view.autoscroll.ScrollText;
import com.elex.chatservice.view.autoscroll.ScrollTextManager;
import com.elex.chatservice.view.emoj.EmojIcon;
import com.elex.chatservice.view.emoj.EmojPanel;
import com.elex.chatservice.view.listview.ListViewLoadListener;
import com.elex.chatservice.view.listview.PullDownToLoadMoreView;
import com.elex.chatservice.view.misc.messenger.AndroidUtilities;
import com.elex.chatservice.view.misc.messenger.AnimationCompat.AnimatorListenerAdapterProxy;
import com.elex.chatservice.view.misc.messenger.AnimationCompat.AnimatorSetProxy;
import com.elex.chatservice.view.misc.messenger.AnimationCompat.ObjectAnimatorProxy;
import com.elex.chatservice.view.misc.messenger.AnimationCompat.ViewProxy;
import com.elex.chatservice.view.misc.ui.Components.FrameLayoutFixed;
import com.elex.chatservice.view.misc.ui.Components.LayoutHelper;
import com.elex.chatservice.view.misc.ui.Components.SizeNotifierFrameLayout;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;
import java.util.Set;
import java.util.Timer;
import java.util.TimerTask;
import java.util.concurrent.CopyOnWriteArrayList;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ChatFragmentNew extends ActionBarFragment implements SensorEventListener {
    private static final String TAG = "ChatFragmentNew";
    private static int beforeCursorPos = 0;
    public static String chatStatus = "";
    public static String currentAtText = "";
    private static int currentCursorPos = 0;
    private static String currentInputText = "";
    protected static boolean dataChanged = false;
    public static boolean emojPanelChanged = false;
    public static boolean hasNewSystemAllianceMsg = false;
    public static boolean hasNewSystemCountryMsg = false;
    private static final int hornCheckBoxWidth = 70;
    public static boolean rememberPosition = false;
    private static String savedText = "";
    private static final int sendButtonBaseHeight = 61;
    private static final int sendButtonBaseWidth = 60;
    public static ChatChannel showingCustomChannel;
    private TextView addCustomChatBtn;
    private FixedAspectRatioFrameLayout addGlobalRandomChat_Container;
    private RoundImageView addGlobalRandomChat_langImage;
    private FrameLayout addGlobalRandomChat_layout;
    private TextView addLocalRandomChatBtn;
    private FixedAspectRatioFrameLayout addLocalRandomChat_Container;
    private RoundImageView addLocalRandomChat_langImage;
    private FrameLayout addLocalRandomChat_layout;
    protected Button addReply;
    private TextView add_tip;
    private TextView add_title;
    private View alliance_communication_layout;
    private RelativeLayout alliance_drag_layout;
    private TextView alliance_join_name;
    private TextView alliance_join_setting;
    private RelativeLayout alliance_msg_layout;
    private TextView alliance_name;
    private TextView alliance_null_sys_tip;
    private SlidingUpPanelLayout alliance_sliding_layout;
    private PullDownToLoadMoreView alliance_sys_list;
    private ListView alliance_sys_msg_listview;
    private ImageView alliance_sys_top_icon;
    private RelativeLayout alliance_sys_top_layout;
    private MenuItem attachScreenshotMenu;
    private int audioInterfaceState;
    private TextView battle_field_btn;
    private RelativeLayout battle_field_tip_layout;
    private TextView battle_field_tip_text;
    private ImageView battle_horn_close_btn;
    private ImageView battle_horn_image;
    private TextView battle_horn_name;
    private RelativeLayout battle_horn_scroll_layout;
    private ScrollText battle_horn_scroll_text;
    private Button buttonAlliance;
    private Button buttonCountry;
    private Button buttonCustom;
    private Button buttonJoinAlliance;
    protected LinearLayout buttonsLinearLayout;
    private ArrayList<Button> channelButton;
    private TextView country_channel_name;
    private RelativeLayout country_drag_layout;
    private ImageView country_exchange_btn;
    private RelativeLayout country_exchange_layout;
    private RelativeLayout country_msg_layout;
    private TextView country_null_sys_tip;
    private SlidingUpPanelLayout country_sliding_layout;
    private PullDownToLoadMoreView country_sys_list;
    private ListView country_sys_msg_listview;
    private ImageView country_sys_top_icon;
    private int currentChannelViewIndex;
    private RoundImageView customChannelHeadImage;
    private String customChannelId;
    private CustomExpandableListAdapter customChannelListAdapter;
    private TextView customChannelName;
    private TextView custom_channel_name;
    private RelativeLayout custom_channel_setting_layout;
    private ImageView custom_channel_settting_btn;
    private RelativeLayout custom_chat_tip_layout;
    private TextView custom_chat_tip_text;
    private ExpandableListView custom_expand_listview;
    private FrameLayout custom_head_layout;
    private ImageView custom_mod_image;
    private TextView custom_setting_confim;
    private LinearLayout custom_setting_layout;
    private LinearLayout custom_settting_btn_layout;
    private TextView dragon_chat_tip_text;
    private CheckBox emoj_checkbox;
    private EmojPanel emoj_panel;
    private TextView global_random_chat_tip_text;
    private FixedAspectRatioFrameLayout headImageContainer;
    private CheckBox horn_checkbox;
    private ImageView horn_close_btn;
    private ImageView horn_image;
    private TextView horn_name;
    private RelativeLayout horn_scroll_layout;
    private ScrollText horn_scroll_text;
    private LinearLayout hs__dragon_chat_tip_layout;
    private ImageView imageView1;
    protected ImageView imageView2;
    private FrameLayout inputFrameLayout;
    private boolean isHornUI;
    protected boolean isKeyBoardFirstShowed;
    private TextView joinCustomChatBtn;
    private String lastTimeString;
    protected int loadingHeaderHeight;
    private TextView local_random_chat_tip_text;
    private SensorManager mManager;
    private Timer mTimer;
    private TimerTask mTimerTask;
    private PowerManager.WakeLock mWakeLock;
    protected RelativeLayout messagesListFrameLayout;
    private RelativeLayout messagesListLayout;
    private TextView new_alliance_sys_message;
    private ImageView new_alliance_sys_sliding_btn;
    private TextView new_country_sys_message;
    private ImageView new_country_sys_sliding_btn;
    private FrameLayout noAllianceFrameLayout;
    private TextView noAllianceTipText;
    protected ViewTreeObserver.OnGlobalLayoutListener onGlobalLayoutListener;
    private FrameLayout popFrameLayout;
    private RelativeLayout random_chat_destory_tip_layout;
    private TextView random_chat_destory_tip_text;
    private LinearLayout random_chat_tip_layout;
    private TextView random_room_join_tip;
    private RelativeLayout random_room_join_tip_layout;
    private RecordCircle recordCircle;
    private RecordDot recordDot;
    private FrameLayout recordPanel;
    private long recordStartTime;
    private TextView recordTimeText;
    private Timer recordTimer;
    private TimerTask recordTimerTask;
    private LinearLayout relativeLayout1;
    protected AutoCompleteTextView replyField;
    private TextView retry_btn;
    private AnimatorSetProxy runningAnimation;
    private AnimatorSetProxy runningAnimation2;
    private AnimatorSetProxy runningAnimationAudio;
    private int runningAnimationType;
    private LinearLayout sendMessageLayout;
    private SizeNotifierFrameLayout sizeNotifierFrameLayout;
    private LinearLayout slideLayout;
    int targetButtonHeight;
    int targetButtonWidth;
    private TextWatcher textChangedListener;
    private ImageView tooltipArrow;
    private TextView tooltipLabel;
    private LinearLayout tooltipLayout;
    private Button voice_rec_button;
    private LinearLayout voice_rec_button_layout;
    private TextView wordCount;
    private int loadMoreCount = 0;
    private int curMaxInputLength = 500;
    private int countryExchangeFlag = 0;
    private Timer allianceSlideTimer = null;
    private Timer countrySlideTimer = null;
    private FilteredArrayAdapter<UserInfo> allianceAutoCompleteAdapter = null;
    private FilteredArrayAdapter<UserInfo> countryAutoCompleteAdapter = null;
    private CopyOnWriteArrayList<InputAtContent> allianceInputAtList = new CopyOnWriteArrayList<>();
    private CopyOnWriteArrayList<InputAtContent> countryInputAtList = new CopyOnWriteArrayList<>();
    private boolean isJoinAlliancePopupShowing = false;
    public boolean isKeyBoradShowing = false;
    public boolean isKeyBoradChange = false;
    private boolean isSelectMemberBtnEnable = false;
    private List<ChannelView> channelViews = null;
    private int customChannelType = -1;
    public boolean isSettingCustomChannel = false;
    private boolean customChannelChange = false;
    private List<ChatChannel> friendList = null;
    private List<ChatChannel> chatroomChannelList = null;
    private AnimationDrawable sys_new_tip_animation = null;
    private View.OnClickListener reJoinDragonObserver = null;
    protected boolean isJustCreated = true;
    protected int keyBoardChangeCount = 0;
    protected int oldChatFragmentHeight = -1;
    protected boolean isSystemBarResized = false;
    boolean inLastScreen = false;
    private boolean isAudioBtnDown = false;
    private final int COLOR_RECORD_BACK = -14737376;
    private final int COLOR_RECORD_DOT_BACK = -14737376;
    private final int COLOR_RECORD_CIRCLE_BACK = -12553144;
    private final int COLOR_RECORD_CIRCLE_PAINT = 218103808;
    private final int COLOR_RECORD_SLIDE_TEXT = -5860743;
    private final int COLOR_RECORD_TIME_TEXT = -5860743;
    private float startedDraggingX = -1.0f;
    private boolean recordingAudio = false;
    private boolean recordBtnUp = true;
    private float distCanMove = AndroidUtilities.dp(80.0f);
    private boolean hornTextHidden = false;
    private boolean battleHornTextHidden = false;
    private boolean lazyLoading = true;
    private boolean showed = false;
    private boolean randomTipShowed = false;
    private ListViewLoadListener mListViewLoadListener = new ListViewLoadListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.62
        @Override // com.elex.chatservice.view.listview.ListViewLoadListener
        public void refreshData() {
            if (ChatFragmentNew.this.isInMail()) {
                ChatFragmentNew.this.loadMoreMail();
            } else {
                ChatFragmentNew.this.loadMoreMsg();
            }
        }

        @Override // com.elex.chatservice.view.listview.ListViewLoadListener
        public boolean getIsListViewToTop() {
            if (ChatFragmentNew.this.getCurrentChannel() != null && ChatFragmentNew.this.getCurrentChannel().messagesListView != null) {
                ListView listView = ChatFragmentNew.this.getCurrentChannel().messagesListView;
                View childAt = listView.getChildAt(listView.getFirstVisiblePosition());
                if (childAt != null && childAt.getTop() == 0) {
                    return true;
                }
            }
            return false;
        }

        @Override // com.elex.chatservice.view.listview.ListViewLoadListener
        public boolean getIsListViewToBottom() {
            if (ChatFragmentNew.this.getCurrentChannel() != null && ChatFragmentNew.this.getCurrentChannel().messagesListView != null) {
                ListView listView = ChatFragmentNew.this.getCurrentChannel().messagesListView;
                View childAt = listView.getChildAt(listView.getChildCount() - 1);
                if (childAt != null && childAt.getBottom() <= listView.getHeight() && listView.getLastVisiblePosition() == listView.getAdapter().getCount() - 1) {
                    return true;
                }
            }
            return false;
        }
    };
    private AbsListView.OnScrollListener mOnScrollListener = new AbsListView.OnScrollListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.64
        @Override // android.widget.AbsListView.OnScrollListener
        public void onScrollStateChanged(AbsListView absListView, int i) {
            View childAt;
            if (i == 0 && ChatFragmentNew.this.getCurrentChannel() != null && ChatFragmentNew.this.getCurrentChannel().messagesListView != null && (childAt = ChatFragmentNew.this.getCurrentChannel().messagesListView.getChildAt(ChatFragmentNew.this.getCurrentChannel().messagesListView.getFirstVisiblePosition())) != null && childAt.getTop() == 0 && !ChatFragmentNew.this.getCurrentChannel().getLoadingStart()) {
                ChatFragmentNew.this.getCurrentChannel().pullDownToLoadListView.startTopScroll();
            }
            if (i == 2) {
                ChatServiceController.isListViewFling = true;
            } else {
                ChatServiceController.isListViewFling = false;
            }
        }

        @Override // android.widget.AbsListView.OnScrollListener
        public void onScroll(AbsListView absListView, int i, int i2, int i3) {
            if (ChatFragmentNew.this.getCurrentChannel() == null || ChatFragmentNew.this.getCurrentChannel().pullDownToLoadListView == null || ChatFragmentNew.this.getCurrentChannel().pullDownToLoadListView.getVisibility() != 0) {
                return;
            }
            if (ChatFragmentNew.this.getCurrentChannel().hasMoreData) {
                if (!ChatFragmentNew.this.getCurrentChannel().getLoadingStart()) {
                    ChatFragmentNew.this.getCurrentChannel().pullDownToLoadListView.setAllowPullDownRefersh(false);
                    return;
                } else {
                    ChatFragmentNew.this.getCurrentChannel().pullDownToLoadListView.setAllowPullDownRefersh(true);
                    return;
                }
            }
            ChatFragmentNew.this.getCurrentChannel().pullDownToLoadListView.setAllowPullDownRefersh(true);
        }
    };
    private final int TAB_COUNTRY = 0;
    private final int TAB_ALLIANCE = 1;
    private final int TAB_CUSTOM = 2;
    private final int TAB_MAIL = 3;
    private final int TAB_ALLIANCE_SYS = 4;
    private final int TAB_COUNTRY_SYS = 5;
    private final int TAB_BATTLE_FIELD = 6;
    private int repeatCount = 0;
    private int currentTab = -1;
    private Timer mNewSysAllianceTimer = null;
    private Timer mNewSysCountryTimer = null;
    private int previousTextCount = 0;

    /* JADX INFO: Access modifiers changed from: private */
    public void onRecordPanelShown(boolean z) {
    }

    @Override // android.hardware.SensorEventListener
    public void onAccuracyChanged(Sensor sensor, int i) {
    }

    public void onBackClicked() {
    }

    public boolean isSelectMemberBtnEnable() {
        return this.isSelectMemberBtnEnable;
    }

    public int getCustomChannelType() {
        return this.customChannelType;
    }

    public String getCustomChannelId() {
        return this.customChannelId;
    }

    public ChannelView getCurrentChannel() {
        return getCurrentChannelView();
    }

    public ChatFragmentNew() {
        this.isKeyBoardFirstShowed = false;
        this.isKeyBoardFirstShowed = false;
    }

    public boolean isInCountrySysView() {
        return (getCurrentChannel() == null || getCurrentChannel().chatChannel == null || !getCurrentChannel().chatChannel.isCountrySysChannel()) ? false : true;
    }

    public void afterSendMsgShowed() {
        if (getCurrentChannel() == null || getCurrentChannel().chatChannel == null) {
            return;
        }
        notifyDataSetChanged(ChatServiceController.getCurrentChannelType(), getCurrentChannel().chatChannel.channelID, true);
        scrollToLastLine();
    }

    public void showSendMsgCode(final String str) {
        if (this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.1
                @Override // java.lang.Runnable
                public void run() {
                    MenuController.showContentConfirm(LanguageManager.getLangByKey(str));
                }
            });
        }
    }

    private void initSavedInputAtList() {
        CopyOnWriteArrayList<InputAtContent> copyOnWriteArrayList = this.countryInputAtList;
        if (copyOnWriteArrayList == null) {
            this.countryInputAtList = new CopyOnWriteArrayList<>();
        } else {
            copyOnWriteArrayList.clear();
        }
        CopyOnWriteArrayList<InputAtContent> copyOnWriteArrayList2 = this.allianceInputAtList;
        if (copyOnWriteArrayList2 == null) {
            this.allianceInputAtList = new CopyOnWriteArrayList<>();
        } else {
            copyOnWriteArrayList2.clear();
        }
        ChatChannel countryChannel = ChannelManager.getInstance().getCountryChannel();
        if (countryChannel != null && countryChannel.draftAt != null) {
            Iterator<InputAtContent> it = countryChannel.draftAt.iterator();
            while (it.hasNext()) {
                this.countryInputAtList.add(it.next());
            }
        }
        ChatChannel allianceChannel = ChannelManager.getInstance().getAllianceChannel();
        if (allianceChannel == null || allianceChannel.draftAt == null) {
            return;
        }
        Iterator<InputAtContent> it2 = allianceChannel.draftAt.iterator();
        while (it2.hasNext()) {
            this.allianceInputAtList.add(it2.next());
        }
    }

    public void refreshMemberSelectBtn() {
        int i;
        boolean z = StringUtils.isNotEmpty(UserManager.getInstance().getCurrentMail().opponentUid) && StringUtils.isNotEmpty(UserManager.getInstance().getCurrentUserId()) && UserManager.getInstance().getCurrentUserId().equals(UserManager.getInstance().getCurrentMail().opponentUid);
        boolean z2 = StringUtils.isNotEmpty(UserManager.getInstance().getCurrentMail().opponentUid) && UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE);
        if ((!ChatServiceController.isInMailDialog() || z || z2) && !ChatServiceController.isCreateChatRoom && this.customChannelType == -1) {
            this.isSelectMemberBtnEnable = false;
            return;
        }
        try {
            if ((ChatServiceController.isInChatRoom() || (ChatServiceController.isInChat() && ((i = this.customChannelType) == 3 || i == 11))) && !ChannelManager.getInstance().getIsMemberFlag(UserManager.getInstance().getCurrentMail().opponentUid)) {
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
            getMemberSelectButton().setVisibility((!this.isSelectMemberBtnEnable || ChatServiceController.getCurrentChannelType() == 0 || ChatServiceController.getCurrentChannelType() == 7 || ChatServiceController.getCurrentChannelType() == 1 || !SwitchManager.isEnable(Constant.CHAT_CREATE_GROUP_ENABLE)) ? 8 : 0);
        }
    }

    @Override // androidx.fragment.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        if (ECGUtils.timeLineCommentOptEnable()) {
            initBlogUser();
        }
    }

    private void showMessageBox() {
        this.relativeLayout1.setVisibility(0);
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
        if (this.channelViews == null) {
            return;
        }
        for (int i = 0; i < this.channelViews.size(); i++) {
            ChannelView channelView = this.channelViews.get(i);
            if (channelView != null && (chatChannel = channelView.chatChannel) != null && channelView.messagesListView != null) {
                chatChannel.lastPosition.x = channelView.messagesListView.getFirstVisiblePosition();
                View childAt = channelView.messagesListView.getChildAt(0);
                chatChannel.lastPosition.y = childAt == null ? 0 : childAt.getTop() - channelView.messagesListView.getPaddingTop();
            }
        }
    }

    public void checkFirstGlobalLayout() throws Throwable {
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
        for (int i = 0; i < this.channelViews.size(); i++) {
            ChannelView channelView = this.channelViews.get(i);
            if (channelView != null && channelView.chatChannel != null && channelView.chatChannel.lastPosition.x == -1 && channelView.messagesListView != null && channelView.getMessagesAdapter() != null) {
                channelView.messagesListView.setSelection(channelView.getMessagesAdapter().getCount() - 1);
            }
        }
        this.usableHeight = iComputeUsableHeight;
    }

    @Override // androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.activity = (ChatActivity) getActivity();
        initChannelViews();
        return layoutInflater.inflate(ResUtil.getId(this, "layout", "cs__messages_fragment_new"), viewGroup, false);
    }

    private FrameLayout.LayoutParams getLayoutParams() {
        FrameLayout.LayoutParams layoutParams = new FrameLayout.LayoutParams(-1, -1);
        layoutParams.gravity = 17;
        return layoutParams;
    }

    public void refreshIsInLastScreen(final int i, final String str) {
        if (this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.2
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ChatChannel channel = ChannelManager.getInstance().getChannel(i, str);
                        if (channel != null && ChatFragmentNew.this.isSameChannel(i, channel.channelID)) {
                            try {
                                ChatFragmentNew chatFragmentNew = ChatFragmentNew.this;
                                chatFragmentNew.inLastScreen = chatFragmentNew.isInLastScreen();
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
            if (view != null) {
                view.measure(View.MeasureSpec.makeMeasureSpec(getCurrentChannel().messagesListView.getWidth(), 1073741824), View.MeasureSpec.makeMeasureSpec(0, 0));
                height += view.getMeasuredHeight() + getCurrentChannel().messagesListView.getDividerHeight();
            }
        }
        return ((double) height) <= ((double) getCurrentChannel().messagesListView.getHeight()) * 1.75d;
    }

    public void updateListPositionForNewMsg(int i, String str, boolean z) {
        if (isSameChannel(i, str)) {
            if (!z && (this.isKeyBoradShowing || this.inLastScreen)) {
                gotoLastLine();
            }
            this.inLastScreen = false;
        }
    }

    public void postNewAllianceSystemMsg() {
        if (!ChatServiceController.allianceSysChannelEnable || getCurrentChannel() == null || getCurrentChannel().tab == 4) {
            return;
        }
        if (getCurrentChannel().tab == 1) {
            hasNewSystemAllianceMsg = false;
            SlidingUpPanelLayout slidingUpPanelLayout = this.alliance_sliding_layout;
            if (slidingUpPanelLayout != null) {
                if (slidingUpPanelLayout.getPanelState() != SlidingUpPanelLayout.PanelState.COLLAPSED) {
                    this.alliance_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.COLLAPSED);
                    return;
                }
                Timer timer = this.allianceSlideTimer;
                if (timer != null) {
                    timer.cancel();
                    this.allianceSlideTimer.purge();
                }
                setSlideLayoutCollapsed();
                return;
            }
            return;
        }
        hasNewSystemAllianceMsg = true;
    }

    public void postNewCountrySystemMsg() {
        if (!ChatServiceController.countrySysChannelEnable || getCurrentChannel() == null || getCurrentChannel().tab == 5) {
            return;
        }
        if (getCurrentChannel().tab == 0) {
            hasNewSystemCountryMsg = false;
            SlidingUpPanelLayout slidingUpPanelLayout = this.country_sliding_layout;
            if (slidingUpPanelLayout != null) {
                if (slidingUpPanelLayout.getPanelState() != SlidingUpPanelLayout.PanelState.COLLAPSED) {
                    this.country_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.COLLAPSED);
                    return;
                }
                Timer timer = this.countrySlideTimer;
                if (timer != null) {
                    timer.cancel();
                    this.countrySlideTimer.purge();
                }
                setCountrySlideLayoutCollapsed();
                return;
            }
            return;
        }
        hasNewSystemCountryMsg = true;
    }

    public void smoothUpdateListPositionForNewMsg(int i, String str, boolean z) {
        if (!isSameChannel(i, str) || getCurrentChannel().messagesListView == null || getCurrentChannel().getMessagesAdapter() == null) {
            return;
        }
        if (!z && (this.isKeyBoradShowing || this.inLastScreen)) {
            scrollToLastLine();
        }
        this.inLastScreen = false;
    }

    public void updateListPositionForOldMsg(int i, String str, int i2, boolean z) {
        int iDip2px;
        if (!isSameChannel(i, str) || getCurrentChannel().getMessagesAdapter() == null) {
            return;
        }
        SDKLog.d(TAG, "updateListPositionForOldMsg 1");
        this.loadMoreCount = i2;
        ListView listView = getCurrentChannel().messagesListView;
        if (listView != null) {
            SDKLog.d(TAG, "updateListPositionForOldMsg 3");
            if (getCurrentChannel().chatChannel != null && !getCurrentChannel().chatChannel.isLoadingAllNew && !getCurrentChannel().chatChannel.isLoadingEarliestAtMeMsg) {
                SDKLog.d(TAG, "updateListPositionForOldMsg 4");
                int pullDownHeight = getCurrentChannel().pullDownToLoadListView.getPullDownHeight();
                if (z) {
                    SDKLog.d(TAG, "updateListPositionForOldMsg 5");
                    if (ChatServiceController.sendTimeTextHeight != 0) {
                        iDip2px = ChatServiceController.sendTimeTextHeight + ScaleUtil.dip2px(this.activity, 15.0f);
                    } else {
                        iDip2px = ScaleUtil.dip2px(this.activity, 44.0f);
                    }
                    pullDownHeight += iDip2px;
                }
                listView.setSelectionFromTop(this.loadMoreCount, pullDownHeight);
            } else {
                SDKLog.d(TAG, "updateListPositionForOldMsg 5");
                listView.setSelectionFromTop(0, 0);
            }
        }
        refreshToolTip();
        getCurrentChannel().pullDownToLoadListView.hideProgressBar();
        getCurrentChannel().stopTimerTask();
    }

    public void changeChatRoomName(String str) {
        if (str.equals("")) {
            return;
        }
        getTitleLabel().setText(str);
    }

    public void setEditText(String str) {
        AutoCompleteTextView autoCompleteTextView = this.replyField;
        if (autoCompleteTextView != null) {
            autoCompleteTextView.setText(str);
        }
    }

    public static void onMsgAdd(int i, String str, boolean z) {
        dataChanged = true;
        if (ChatServiceController.getChatFragment() != null) {
            ChatServiceController.getChatFragment().notifyDataSetChanged(i, str, z);
            dataChanged = false;
        }
    }

    public static void setNewAllianceSystemMsg() {
        SDKLog.d(TAG, "setNewAllianceSystemMsg");
        hasNewSystemAllianceMsg = true;
    }

    public static void setNewCountrySystemMsg() {
        SDKLog.d(TAG, "setNewCountrySystemMsg");
        hasNewSystemAllianceMsg = true;
    }

    public void notifyDataSetChanged(final int i, final String str, final boolean z) {
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.3
            @Override // java.lang.Runnable
            public void run() {
                ChannelView currentChannelView;
                ChatChannel channel;
                try {
                    if (ChatFragmentNew.this.isSameChannel(i, str) && (currentChannelView = ChatFragmentNew.this.getCurrentChannelView()) != null) {
                        MessagesAdapter messagesAdapter = currentChannelView.getMessagesAdapter();
                        if (messagesAdapter != null) {
                            if (z && (channel = ChannelManager.getInstance().getChannel(currentChannelView.channelType)) != null) {
                                channel.getTimeNeedShowMsgIndex();
                            }
                            messagesAdapter.notifyDataSetChanged();
                        }
                        ChatFragmentNew.this.refreshHasMoreData(currentChannelView);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void resetMoreDataStart(int i, String str) {
        if (StringUtils.isEmpty(str) && getCurrentChannel() != null && getCurrentChannel().chatChannel != null) {
            str = getCurrentChannel().chatChannel.channelID;
        }
        if (isSameChannel(i, str)) {
            getCurrentChannel().setLoadingStart(false);
        }
    }

    protected void gotoLastLine() {
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.4
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatFragmentNew.this.getCurrentChannel() == null || ChatFragmentNew.this.getCurrentChannel().messagesListView == null || ChatFragmentNew.this.getCurrentChannel().getMessagesAdapter() == null) {
                        return;
                    }
                    ChatFragmentNew.this.getCurrentChannel().messagesListView.setSelection(ChatFragmentNew.this.getCurrentChannel().getMessagesAdapter().getCount() - 1);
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
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.5
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatFragmentNew.this.getCurrentChannel() == null || ChatFragmentNew.this.getCurrentChannel().messagesListView == null || ChatFragmentNew.this.getCurrentChannel().getMessagesAdapter() == null) {
                        return;
                    }
                    ChatFragmentNew.this.getCurrentChannel().messagesListView.smoothScrollToPosition(ChatFragmentNew.this.getCurrentChannel().getMessagesAdapter().getCount() - 1);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    protected boolean isSameChannel(int i, String str) {
        if (getCurrentChannel() == null) {
            return false;
        }
        if (getCurrentChannel().channelType == 0 || getCurrentChannel().channelType == 10 || getCurrentChannel().channelType == 7 || getCurrentChannel().channelType == 1 || getCurrentChannel().channelType == 8) {
            return getCurrentChannel().channelType == i;
        }
        if (getCurrentChannel().chatChannel != null) {
            return (getCurrentChannel().channelType == i || getCurrentChannel().chatChannel.channelType == i) && StringUtils.isNotEmpty(str) && StringUtils.isNotEmpty(getCurrentChannel().chatChannel.channelID) && getCurrentChannel().chatChannel.channelID.equals(str);
        }
        return false;
    }

    private class RecordCircle extends View {
        private float amplitude;
        private float animateAmplitudeDiff;
        private float animateToAmplitude;
        private long lastUpdateTime;
        private Drawable micDrawable;
        private Paint paint;
        private Paint paintRecord;
        private float scale;

        public RecordCircle(Context context) {
            super(context);
            this.paint = new Paint(1);
            this.paintRecord = new Paint(1);
            this.paint.setColor(-12553144);
            this.paintRecord.setColor(218103808);
            this.micDrawable = getResources().getDrawable(R.drawable.voice_mic_pressed);
        }

        public void setAmplitude(double d) {
            float fMin = ((float) Math.min(100.0d, d)) / 100.0f;
            this.animateToAmplitude = fMin;
            this.animateAmplitudeDiff = (fMin - this.amplitude) / 150.0f;
            this.lastUpdateTime = System.currentTimeMillis();
            invalidate();
        }

        public float getScale() {
            return this.scale;
        }

        public void setScale(float f) {
            this.scale = f;
            invalidate();
        }

        @Override // android.view.View
        protected void onDraw(Canvas canvas) {
            float f;
            float f2;
            int measuredWidth = getMeasuredWidth() / 2;
            int measuredHeight = getMeasuredHeight() / 2;
            float f3 = this.scale;
            if (f3 <= 0.5f) {
                f2 = f3 / 0.5f;
                f = f2;
            } else {
                f = 1.0f;
                f2 = f3 <= 0.75f ? 1.0f - (((f3 - 0.5f) / 0.25f) * 0.1f) : (((f3 - 0.75f) / 0.25f) * 0.1f) + 0.9f;
            }
            long jCurrentTimeMillis = System.currentTimeMillis() - this.lastUpdateTime;
            float f4 = this.animateToAmplitude;
            float f5 = this.amplitude;
            if (f4 != f5) {
                float f6 = this.animateAmplitudeDiff;
                float f7 = f5 + (jCurrentTimeMillis * f6);
                this.amplitude = f7;
                if (f6 > 0.0f) {
                    if (f7 > f4) {
                        this.amplitude = f4;
                    }
                } else if (f7 < f4) {
                    this.amplitude = f4;
                }
                invalidate();
            }
            this.lastUpdateTime = System.currentTimeMillis();
            if (this.amplitude != 0.0f) {
                canvas.drawCircle(getMeasuredWidth() / 2.0f, getMeasuredHeight() / 2.0f, ((AndroidUtilities.dp(42.0f) * ((float) ChatFragmentNew.this.getAudioUIScale())) + (AndroidUtilities.dp(20.0f) * ((float) ChatFragmentNew.this.getAudioUIScale()) * this.amplitude)) * this.scale, this.paintRecord);
            }
            canvas.drawCircle(getMeasuredWidth() / 2.0f, getMeasuredHeight() / 2.0f, AndroidUtilities.dp(42.0f) * ((float) ChatFragmentNew.this.getAudioUIScale()) * f2, this.paint);
            int intrinsicWidth = ((int) (((double) this.micDrawable.getIntrinsicWidth()) * ChatFragmentNew.this.getAudioUIScale())) / 2;
            int intrinsicHeight = ((int) (((double) this.micDrawable.getIntrinsicHeight()) * ChatFragmentNew.this.getAudioUIScale())) / 2;
            this.micDrawable.setBounds(measuredWidth - intrinsicWidth, measuredHeight - intrinsicHeight, measuredWidth + intrinsicWidth, measuredHeight + intrinsicHeight);
            this.micDrawable.setAlpha((int) (f * 255.0f));
            this.micDrawable.draw(canvas);
        }
    }

    private class RecordDot extends View {
        private float alpha;
        private Drawable dotDrawable;
        private boolean isIncr;
        private long lastUpdateTime;

        public RecordDot(Context context) {
            super(context);
            this.dotDrawable = getResources().getDrawable(R.drawable.voice_rec);
        }

        public void resetAlpha() {
            this.alpha = 1.0f;
            this.lastUpdateTime = System.currentTimeMillis();
            this.isIncr = false;
            invalidate();
        }

        @Override // android.view.View
        protected void onDraw(Canvas canvas) {
            this.dotDrawable.setBounds(0, 0, AndroidUtilities.dp(11.0f), AndroidUtilities.dp(11.0f));
            this.dotDrawable.setAlpha(((int) (this.alpha * 70.0f)) + Opcodes.INVOKEINTERFACE);
            long jCurrentTimeMillis = System.currentTimeMillis() - this.lastUpdateTime;
            if (!this.isIncr) {
                float f = this.alpha - (jCurrentTimeMillis / 200.0f);
                this.alpha = f;
                if (f <= 0.0f) {
                    this.alpha = 0.0f;
                    this.isIncr = true;
                }
            } else {
                float f2 = this.alpha + (jCurrentTimeMillis / 200.0f);
                this.alpha = f2;
                if (f2 >= 1.0f) {
                    this.alpha = 1.0f;
                    this.isIncr = false;
                }
            }
            this.lastUpdateTime = System.currentTimeMillis();
            this.dotDrawable.draw(canvas);
            invalidate();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateAudioRecordIntefrace() {
        if (this.recordingAudio) {
            if (this.audioInterfaceState == 1) {
                return;
            }
            this.audioInterfaceState = 1;
            try {
                if (this.mWakeLock == null) {
                    PowerManager.WakeLock wakeLockNewWakeLock = ((PowerManager) this.activity.getSystemService("power")).newWakeLock(536870918, "audio record lock");
                    this.mWakeLock = wakeLockNewWakeLock;
                    wakeLockNewWakeLock.acquire();
                }
            } catch (Exception unused) {
            }
            AndroidUtilities.lockOrientation(this.activity);
            onRecordPanelShown(true);
            this.recordPanel.setVisibility(0);
            this.recordCircle.setVisibility(0);
            this.recordCircle.setAmplitude(0.0d);
            this.recordTimeText.setText("00:00");
            this.recordDot.resetAlpha();
            this.lastTimeString = null;
            FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) this.slideLayout.getLayoutParams();
            layoutParams.leftMargin = AndroidUtilities.dp(30.0f);
            this.slideLayout.setLayoutParams(layoutParams);
            ViewProxy.setAlpha(this.slideLayout, 1.0f);
            ViewProxy.setX(this.recordPanel, AndroidUtilities.displaySize.x);
            ViewProxy.setTranslationX(this.recordCircle, 0.0f);
            AnimatorSetProxy animatorSetProxy = this.runningAnimationAudio;
            if (animatorSetProxy != null) {
                animatorSetProxy.cancel();
            }
            AnimatorSetProxy animatorSetProxy2 = new AnimatorSetProxy();
            this.runningAnimationAudio = animatorSetProxy2;
            animatorSetProxy2.playTogether(ObjectAnimatorProxy.ofFloat(this.recordPanel, "translationX", 0.0f), ObjectAnimatorProxy.ofFloat(this.recordCircle, "scale", (float) getAudioUIScale()), ObjectAnimatorProxy.ofFloat(this.voice_rec_button_layout, "alpha", 0.0f));
            this.runningAnimationAudio.setDuration(300L);
            this.runningAnimationAudio.addListener(new AnimatorListenerAdapterProxy() { // from class: com.elex.chatservice.view.ChatFragmentNew.6
                @Override // com.elex.chatservice.view.misc.messenger.AnimationCompat.AnimatorListenerAdapterProxy
                public void onAnimationEnd(Object obj) {
                    if (ChatFragmentNew.this.runningAnimationAudio == null || !ChatFragmentNew.this.runningAnimationAudio.equals(obj)) {
                        return;
                    }
                    ViewProxy.setX(ChatFragmentNew.this.recordPanel, 0.0f);
                    ChatFragmentNew.this.runningAnimationAudio = null;
                }
            });
            this.runningAnimationAudio.setInterpolator(new DecelerateInterpolator());
            this.runningAnimationAudio.start();
            return;
        }
        PowerManager.WakeLock wakeLock = this.mWakeLock;
        if (wakeLock != null) {
            try {
                wakeLock.release();
                this.mWakeLock = null;
            } catch (Exception unused2) {
            }
        }
        AndroidUtilities.unlockOrientation(this.activity);
        if (this.audioInterfaceState == 0) {
            return;
        }
        this.audioInterfaceState = 0;
        AnimatorSetProxy animatorSetProxy3 = this.runningAnimationAudio;
        if (animatorSetProxy3 != null) {
            animatorSetProxy3.cancel();
        }
        AnimatorSetProxy animatorSetProxy4 = new AnimatorSetProxy();
        this.runningAnimationAudio = animatorSetProxy4;
        animatorSetProxy4.playTogether(ObjectAnimatorProxy.ofFloat(this.recordPanel, "translationX", AndroidUtilities.displaySize.x), ObjectAnimatorProxy.ofFloat(this.recordCircle, "scale", 0.0f), ObjectAnimatorProxy.ofFloat(this.voice_rec_button_layout, "alpha", 1.0f));
        this.runningAnimationAudio.setDuration(300L);
        this.runningAnimationAudio.addListener(new AnimatorListenerAdapterProxy() { // from class: com.elex.chatservice.view.ChatFragmentNew.7
            @Override // com.elex.chatservice.view.misc.messenger.AnimationCompat.AnimatorListenerAdapterProxy
            public void onAnimationEnd(Object obj) {
                if (ChatFragmentNew.this.runningAnimationAudio == null || !ChatFragmentNew.this.runningAnimationAudio.equals(obj)) {
                    return;
                }
                FrameLayout.LayoutParams layoutParams2 = (FrameLayout.LayoutParams) ChatFragmentNew.this.slideLayout.getLayoutParams();
                layoutParams2.leftMargin = AndroidUtilities.dp(30.0f);
                ChatFragmentNew.this.slideLayout.setLayoutParams(layoutParams2);
                ViewProxy.setAlpha(ChatFragmentNew.this.slideLayout, 1.0f);
                ChatFragmentNew.this.onRecordPanelShown(false);
                ChatFragmentNew.this.recordPanel.setVisibility(8);
                ChatFragmentNew.this.recordCircle.setVisibility(8);
                ChatFragmentNew.this.runningAnimationAudio = null;
            }
        });
        this.runningAnimationAudio.setInterpolator(new AccelerateInterpolator());
        this.runningAnimationAudio.start();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void startRecordTimer() {
        stopRecordTimer();
        this.recordTimer = new Timer(ThreadFactoryUtils.timerName("ChatFragmentNew-Record"));
        TimerTask timerTask = new TimerTask() { // from class: com.elex.chatservice.view.ChatFragmentNew.8
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                long jCurrentTimeMillis = System.currentTimeMillis() - ChatFragmentNew.this.recordStartTime;
                Long.valueOf(jCurrentTimeMillis).getClass();
                long j = jCurrentTimeMillis / 1000;
                Long lValueOf = Long.valueOf(j);
                lValueOf.getClass();
                Long lValueOf2 = Long.valueOf(j / 60);
                lValueOf.getClass();
                final String str = String.format("%02d:%02d", lValueOf2, Long.valueOf(j % 60));
                if (ChatFragmentNew.this.lastTimeString == null || !ChatFragmentNew.this.lastTimeString.equals(str)) {
                    ChatFragmentNew.this.lastTimeString = str;
                    lValueOf.getClass();
                    long j2 = j % 5;
                    if (ChatFragmentNew.this.recordTimeText == null || ChatFragmentNew.this.activity == null) {
                        return;
                    }
                    ChatFragmentNew.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.8.1
                        @Override // java.lang.Runnable
                        public void run() {
                            try {
                                ChatFragmentNew.this.recordTimeText.setText(str);
                            } catch (Exception e) {
                                LogUtil.printException(e);
                            }
                        }
                    });
                }
            }
        };
        this.recordTimerTask = timerTask;
        Timer timer = this.recordTimer;
        if (timer != null) {
            timer.schedule(timerTask, 500L, 100L);
            this.recordStartTime = System.currentTimeMillis();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void stopRecordTimer() {
        Timer timer = this.recordTimer;
        if (timer != null) {
            timer.cancel();
            this.recordTimer.purge();
            this.recordTimer = null;
        }
    }

    public void didReceivedNotification(String str, Object... objArr) {
        if (str.equals("NotificationCenter.recordProgressChanged")) {
            long jLongValue = ((Long) objArr[0]).longValue() / 1000;
            Long lValueOf = Long.valueOf(jLongValue);
            lValueOf.getClass();
            Long lValueOf2 = Long.valueOf(jLongValue / 60);
            lValueOf.getClass();
            String str2 = String.format("%02d:%02d", lValueOf2, Long.valueOf(jLongValue % 60));
            String str3 = this.lastTimeString;
            if (str3 == null || !str3.equals(str2)) {
                lValueOf.getClass();
                long j = jLongValue % 5;
                TextView textView = this.recordTimeText;
                if (textView != null) {
                    textView.setText(str2);
                }
            }
            RecordCircle recordCircle = this.recordCircle;
            if (recordCircle != null) {
                recordCircle.setAmplitude(((Double) objArr[1]).doubleValue());
                return;
            }
            return;
        }
        if (str.equals("NotificationCenter.recordStartError") || str.equals("NotificationCenter.recordStopped")) {
            if (this.recordingAudio) {
                exitRecordingUI();
            }
        } else {
            if (str.equals("NotificationCenter.recordStarted")) {
                if (this.recordingAudio) {
                    return;
                }
                this.recordingAudio = true;
                updateAudioRecordIntefrace();
                return;
            }
            str.equals("NotificationCenter.audioDidSent");
        }
    }

    public void exitRecordingUI() {
        this.recordingAudio = false;
        updateAudioRecordIntefrace();
    }

    public void refreshCustomChannelImage(ChatChannel chatChannel) {
        showingCustomChannel = chatChannel;
        if (this.activity != null && ChatServiceController.getCurrentChannelType() == 6 && this.isSettingCustomChannel) {
            ImageUtil.setChannelImage(this.activity, chatChannel, this.customChannelHeadImage);
            refreshSettingCustomChannelName(chatChannel);
        }
        if (showingCustomChannel != null) {
            this.add_tip.setText(LanguageManager.getLangByKey(LanguageKeys.CUSTOM_ADD_USER_TIP2));
        } else {
            this.add_tip.setText(LanguageManager.getLangByKey(LanguageKeys.CUSTOM_ADD_USER_TIP));
        }
    }

    private synchronized void prepareCustomChannelData() {
        UserInfo userInfo;
        if (this.activity != null && ChatServiceController.isInChat()) {
            SparseArray sparseArray = new SparseArray();
            this.friendList = new ArrayList();
            this.chatroomChannelList = new ArrayList();
            ArrayList arrayList = new ArrayList();
            ArrayList arrayList2 = new ArrayList();
            List<ChatChannel> allMessageChannel = ChannelManager.getInstance().getAllMessageChannel();
            List<ChatChannel> allModChannel = ChannelManager.getInstance().getAllModChannel();
            boolean z = this.customChannelType == -1 || StringUtils.isEmpty(this.customChannelId) || ChannelUtils.isRandomChat(this.customChannelType);
            if (allModChannel != null) {
                for (ChatChannel chatChannel : allModChannel) {
                    if (chatChannel != null) {
                        if ((chatChannel.channelType == 3 || chatChannel.channelType == 11) && !arrayList2.contains(chatChannel.channelID)) {
                            arrayList2.add(chatChannel.channelID);
                            this.chatroomChannelList.add(chatChannel);
                            if (!z && this.customChannelType == chatChannel.channelType && this.customChannelId.equals(chatChannel.channelID)) {
                                z = true;
                            }
                        } else if (chatChannel.isMessageChannel() || chatChannel.isModChannel()) {
                            if (!arrayList.contains(chatChannel.channelID)) {
                                arrayList.add(chatChannel.channelID);
                                this.friendList.add(chatChannel);
                                if (!z && this.customChannelType == chatChannel.channelType && this.customChannelId.equals(chatChannel.channelID)) {
                                    z = true;
                                }
                            }
                        }
                    }
                }
            }
            if (allMessageChannel != null) {
                for (ChatChannel chatChannel2 : allMessageChannel) {
                    if (chatChannel2 != null) {
                        if ((chatChannel2.channelType == 3 || chatChannel2.channelType == 11) && !arrayList2.contains(chatChannel2.channelID)) {
                            arrayList2.add(chatChannel2.channelID);
                            this.chatroomChannelList.add(chatChannel2);
                            if (!z && this.customChannelType == chatChannel2.channelType && this.customChannelId.equals(chatChannel2.channelID)) {
                                z = true;
                            }
                        } else if (chatChannel2.isMessageChannel() || chatChannel2.isModChannel()) {
                            if (!arrayList.contains(chatChannel2.channelID) && ((userInfo = chatChannel2.channelShowUserInfo) == null || !userInfo.isAccountDestroy())) {
                                arrayList.add(chatChannel2.channelID);
                                this.friendList.add(chatChannel2);
                                if (!z && this.customChannelType == chatChannel2.channelType && this.customChannelId.equals(chatChannel2.channelID)) {
                                    z = true;
                                }
                            }
                        }
                    }
                }
            }
            if (!z) {
                this.customChannelType = -1;
                this.customChannelId = "";
                LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                if (localConfig == null) {
                    localConfig = new LocalConfig();
                }
                localConfig.setCustomChannelType(-1);
                localConfig.setCustomChannelId("");
                ConfigManager.getInstance().setLocalConfig(localConfig);
            }
            Collections.sort(this.friendList);
            Collections.sort(this.chatroomChannelList);
            sparseArray.put(0, this.friendList);
            sparseArray.put(1, this.chatroomChannelList);
            CustomExpandableListAdapter customExpandableListAdapter = new CustomExpandableListAdapter(this.activity, sparseArray);
            this.customChannelListAdapter = customExpandableListAdapter;
            this.custom_expand_listview.setAdapter(customExpandableListAdapter);
            this.custom_expand_listview.expandGroup(0);
            this.custom_expand_listview.expandGroup(1);
            if (ChatServiceController.randomChatEnable) {
                this.custom_expand_listview.expandGroup(2);
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setSlideLayoutCollapsed() {
        ChatChannel allianceSysChannel = ChannelManager.getInstance().getAllianceSysChannel();
        MsgItem msgItem = (allianceSysChannel == null || allianceSysChannel.msgList == null || allianceSysChannel.msgList.size() <= 0) ? null : allianceSysChannel.msgList.get(allianceSysChannel.msgList.size() - 1);
        if (msgItem != null) {
            this.new_alliance_sys_message.setVisibility(0);
            ChatServiceController.getInstance().setText(this.activity, this.new_alliance_sys_message, msgItem.msg, msgItem);
        } else {
            this.new_alliance_sys_message.setVisibility(8);
        }
        this.allianceSlideTimer = new Timer(ThreadFactoryUtils.timerName("ChatFragmentNew-AllianceSlide"));
        this.allianceSlideTimer.schedule(new TimerTask() { // from class: com.elex.chatservice.view.ChatFragmentNew.9
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                if (ChatFragmentNew.this.activity != null) {
                    ChatFragmentNew.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.9.1
                        @Override // java.lang.Runnable
                        public void run() {
                            if (ChatFragmentNew.this.alliance_sliding_layout == null || ChatFragmentNew.this.alliance_sliding_layout.getPanelState() == SlidingUpPanelLayout.PanelState.HIDDEN) {
                                return;
                            }
                            ChatFragmentNew.this.alliance_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.HIDDEN);
                        }
                    });
                }
                ChatFragmentNew.this.allianceSlideTimer.cancel();
                ChatFragmentNew.this.allianceSlideTimer.purge();
            }
        }, 5000L);
    }

    public void setAllianceSlideLayoutExpandState() {
        this.new_alliance_sys_sliding_btn.setImageDrawable(this.activity.getResources().getDrawable(R.drawable.sliding_up));
        this.new_alliance_sys_message.setVisibility(8);
        setChannelViewIndex(3);
        Timer timer = this.allianceSlideTimer;
        if (timer != null) {
            timer.cancel();
            this.allianceSlideTimer.purge();
        }
        updateAllianceSlideDragLayoutHeight(SlidingUpPanelLayout.PanelState.COLLAPSED, SlidingUpPanelLayout.PanelState.EXPANDED, false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setCountrySlideLayoutCollapsed() {
        ChatChannel countrySysChannel = ChannelManager.getInstance().getCountrySysChannel();
        MsgItem msgItem = (countrySysChannel == null || countrySysChannel.msgList == null || countrySysChannel.msgList.size() <= 0) ? null : countrySysChannel.msgList.get(countrySysChannel.msgList.size() - 1);
        if (msgItem != null) {
            this.new_country_sys_message.setVisibility(0);
            ChatServiceController.getInstance().setText(this.activity, this.new_country_sys_message, msgItem.msg, msgItem);
        } else {
            this.new_country_sys_message.setVisibility(8);
        }
        this.countrySlideTimer = new Timer(ThreadFactoryUtils.timerName("ChatFragmentNew-CountrySlide"));
        this.countrySlideTimer.schedule(new TimerTask() { // from class: com.elex.chatservice.view.ChatFragmentNew.10
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                if (ChatFragmentNew.this.activity != null) {
                    ChatFragmentNew.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.10.1
                        @Override // java.lang.Runnable
                        public void run() {
                            if (ChatFragmentNew.this.country_sliding_layout == null || ChatFragmentNew.this.country_sliding_layout.getPanelState() == SlidingUpPanelLayout.PanelState.HIDDEN) {
                                return;
                            }
                            ChatFragmentNew.this.country_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.HIDDEN);
                        }
                    });
                }
                ChatFragmentNew.this.countrySlideTimer.cancel();
                ChatFragmentNew.this.countrySlideTimer.purge();
            }
        }, 5000L);
    }

    public void hideEmojPanel() {
        EmojPanel emojPanel = this.emoj_panel;
        if (emojPanel != null && emojPanel.getVisibility() != 8) {
            this.emoj_panel.setVisibility(8);
        }
        CheckBox checkBox = this.emoj_checkbox;
        if (checkBox == null || !checkBox.isChecked()) {
            return;
        }
        this.emoj_checkbox.setChecked(false);
    }

    public void hideEmojBtn() {
        this.emoj_checkbox.setVisibility(8);
        EmojPanel emojPanel = this.emoj_panel;
        if (emojPanel != null && emojPanel.getVisibility() != 8) {
            this.emoj_panel.setVisibility(8);
        }
        CheckBox checkBox = this.emoj_checkbox;
        if (checkBox == null || !checkBox.isChecked()) {
            return;
        }
        this.emoj_checkbox.setChecked(false);
    }

    public void setCountrySlideLayoutExpandState() {
        this.new_country_sys_sliding_btn.setImageDrawable(this.activity.getResources().getDrawable(R.drawable.sliding_up));
        this.new_country_sys_message.setVisibility(8);
        setChannelViewIndex(4);
        Timer timer = this.countrySlideTimer;
        if (timer != null) {
            timer.cancel();
            this.countrySlideTimer.purge();
        }
        updateCountrySlideDragLayoutHeight(SlidingUpPanelLayout.PanelState.COLLAPSED, SlidingUpPanelLayout.PanelState.EXPANDED, false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshAtListHighLight(String str) {
        if (currentAtText.equals(str)) {
            return;
        }
        currentAtText = str;
        SDKLog.d(TAG, "currentAtText:" + currentAtText);
        if (this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.11
                @Override // java.lang.Runnable
                public void run() {
                    if (ChatServiceController.isInAllianceOrSysAllianceChannel() && ChatFragmentNew.this.allianceAutoCompleteAdapter != null) {
                        ChatFragmentNew.this.allianceAutoCompleteAdapter.notifyDataSetChanged();
                    } else {
                        if (!ChatServiceController.isInCountryOrSysCountryChannel() || ChatFragmentNew.this.countryAutoCompleteAdapter == null) {
                            return;
                        }
                        ChatFragmentNew.this.countryAutoCompleteAdapter.notifyDataSetChanged();
                    }
                }
            });
        }
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment, androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) throws Throwable {
        List<ChatChannel> list;
        SDKLog.d(TAG, "chatfragmentnew onViewCreated");
        super.onViewCreated(view, bundle);
        if (!ChatServiceController.isInChat()) {
            refreshMemberSelectBtn();
        }
        if (ECGUtils.timeLineCommentOptEnable()) {
            showBlogIcon();
        } else if (!ChatServiceController.isInMailDialog() && getBlogButton() != null && ECGUtils.timeLineEnable() && ITimeLine.Factory.instance().hasUser()) {
            getBlogButton().setVisibility(0);
            getBlogButton().setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.12
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    ChatFragmentNew.this.startActivity(new Intent(ITimeLine.Factory.ACTION));
                }
            });
        }
        this.noAllianceFrameLayout = (FrameLayout) view.findViewById(R.id.hs__noAllianceLayout);
        this.relativeLayout1 = (LinearLayout) view.findViewById(R.id.relativeLayout1);
        this.buttonsLinearLayout = (LinearLayout) view.findViewById(R.id.buttonsLinearLayout);
        this.messagesListFrameLayout = (RelativeLayout) view.findViewById(R.id.hs__messagesListLayout);
        this.messagesListLayout = (RelativeLayout) view.findViewById(R.id.messagesListLayout);
        ImageUtil.setYRepeatingBG(this.activity, this.messagesListLayout, R.drawable.mail_list_bg);
        this.emoj_checkbox = (CheckBox) view.findViewById(R.id.emoj_checkbox);
        if (ChatServiceController.canUserEmojPanel()) {
            this.emoj_checkbox.setVisibility(0);
        } else {
            this.emoj_checkbox.setVisibility(8);
        }
        EmojPanel emojPanel = (EmojPanel) view.findViewById(R.id.emoj_panel);
        this.emoj_panel = emojPanel;
        emojPanel.setVisibility(8);
        this.emoj_panel.initEmoj(this.activity);
        this.emoj_panel.setEmojMenuListener(new EmojPanel.EmojMenuListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.13
            @Override // com.elex.chatservice.view.emoj.EmojPanel.EmojMenuListener
            public void onDeleteImageClicked() {
            }

            @Override // com.elex.chatservice.view.emoj.EmojPanel.EmojMenuListener
            public void onExpressionClicked(EmojIcon emojIcon) {
                if (emojIcon.getType() != EmojIcon.Type.BIG_EMOJ) {
                    ChatServiceController.sendMsg(emojIcon.getEmojId(), 303);
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "getEmojiText", emojIcon.getEmojiText(), "getIcon", Integer.valueOf(emojIcon.getIcon()));
                } else {
                    ChatServiceController.sendMsg(emojIcon.getEmojId(), 303);
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "getIdentityCode", emojIcon.getId(), "name", emojIcon.getName());
                }
            }
        });
        this.emoj_checkbox.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.14
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                if (VerifiedManager.checkVerified(compoundButton.getContext())) {
                    if (z) {
                        ChatFragmentNew.this.activity.hideSoftKeyBoard();
                        ChatFragmentNew.this.emoj_panel.setVisibility(0);
                    } else {
                        ChatFragmentNew.this.emoj_panel.setVisibility(8);
                    }
                }
            }
        });
        this.imageView1 = (ImageView) view.findViewById(R.id.imageView1);
        this.imageView2 = (ImageView) view.findViewById(R.id.imageView2);
        this.horn_checkbox = (CheckBox) view.findViewById(R.id.horn_checkbox);
        ScrollText scrollText = (ScrollText) view.findViewById(R.id.horn_scroll_text);
        this.horn_scroll_text = scrollText;
        scrollText.setChannelType(0);
        this.horn_name = (TextView) view.findViewById(R.id.horn_name);
        RelativeLayout relativeLayout = (RelativeLayout) view.findViewById(R.id.horn_scroll_layout);
        this.horn_scroll_layout = relativeLayout;
        relativeLayout.setVisibility(8);
        this.horn_close_btn = (ImageView) view.findViewById(R.id.horn_close_btn);
        this.battle_horn_image = (ImageView) view.findViewById(R.id.battle_horn_image);
        this.horn_image = (ImageView) view.findViewById(R.id.horn_image);
        ScrollText scrollText2 = (ScrollText) view.findViewById(R.id.battle_horn_scroll_text);
        this.battle_horn_scroll_text = scrollText2;
        scrollText2.setChannelType(7);
        this.battle_horn_name = (TextView) view.findViewById(R.id.battle_horn_name);
        RelativeLayout relativeLayout2 = (RelativeLayout) view.findViewById(R.id.battle_horn_scroll_layout);
        this.battle_horn_scroll_layout = relativeLayout2;
        relativeLayout2.setVisibility(8);
        this.battle_horn_close_btn = (ImageView) view.findViewById(R.id.battle_horn_close_btn);
        LinearLayout linearLayout = (LinearLayout) view.findViewById(R.id.hs__dragon_chat_tip_layout);
        this.hs__dragon_chat_tip_layout = linearLayout;
        linearLayout.setVisibility(8);
        TextView textView = (TextView) view.findViewById(R.id.dragon_chat_tip_text);
        this.dragon_chat_tip_text = textView;
        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_DRAGON_CHAT));
        this.custom_chat_tip_layout = (RelativeLayout) view.findViewById(R.id.custom_chat_tip_layout);
        this.addCustomChatBtn = (TextView) view.findViewById(R.id.addCustomChatBtn);
        TextView textView2 = (TextView) view.findViewById(R.id.custom_chat_tip_text);
        this.custom_chat_tip_text = textView2;
        textView2.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_CUSTOM_CHAT_ADD_TIP));
        this.random_chat_destory_tip_layout = (RelativeLayout) view.findViewById(R.id.random_chat_destory_tip_layout);
        this.joinCustomChatBtn = (TextView) view.findViewById(R.id.joinCustomChatBtn);
        TextView textView3 = (TextView) view.findViewById(R.id.random_chat_destory_tip_text);
        this.random_chat_destory_tip_text = textView3;
        textView3.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RANDOM_DESTORY));
        this.joinCustomChatBtn.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_GO_TO_SEE));
        this.joinCustomChatBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.15
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.showCustomChannelSetting();
                LogUtil.trackAction("click_add_custom_btn");
            }
        });
        this.random_chat_tip_layout = (LinearLayout) view.findViewById(R.id.random_chat_tip_layout);
        this.addLocalRandomChatBtn = (TextView) view.findViewById(R.id.addLocalRandomChatBtn);
        this.local_random_chat_tip_text = (TextView) view.findViewById(R.id.local_random_chat_tip_text);
        this.random_room_join_tip_layout = (RelativeLayout) view.findViewById(R.id.random_room_join_tip_layout);
        TextView textView4 = (TextView) view.findViewById(R.id.random_room_join_tip);
        this.random_room_join_tip = textView4;
        textView4.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RANDOM_ROOM_JOINING));
        TextView textView5 = (TextView) view.findViewById(R.id.retry_btn);
        this.retry_btn = textView5;
        textView5.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.16
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.showCustomChannelSetting();
            }
        });
        this.addLocalRandomChat_layout = (FrameLayout) view.findViewById(R.id.addLocalRandomChat_layout);
        this.addLocalRandomChat_Container = (FixedAspectRatioFrameLayout) view.findViewById(R.id.addLocalRandomChat_Container);
        RoundImageView roundImageView = (RoundImageView) view.findViewById(R.id.addLocalRandomChat_langImage);
        this.addLocalRandomChat_langImage = roundImageView;
        GradientDrawable gradientDrawable = (GradientDrawable) roundImageView.getBackground();
        if (gradientDrawable != null) {
            gradientDrawable.setColor(-587202560);
        }
        String str = ConfigManager.getInstance().gameLang;
        if (StringUtils.isEmpty(str)) {
            str = "en";
        }
        int headResId = SwitchManager.isDisable(Constant.CHAT_SHOW_USER_FLAGS) ? ImageUtil.getHeadResId(this.activity, "cok_default_flag") : ImageUtil.getHeadResId(this.activity, LanguageManager.getLangImage(str));
        Drawable drawable = headResId > 0 ? this.activity.getResources().getDrawable(headResId) : null;
        if (drawable != null) {
            this.addLocalRandomChat_layout.setVisibility(0);
            this.addLocalRandomChat_langImage.setImageDrawable(drawable);
        } else {
            this.addLocalRandomChat_layout.setVisibility(8);
        }
        this.addLocalRandomChat_langImage.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.17
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                WebSocketManager.getInstance().getRandomChatRoomId(ConfigManager.getInstance().gameLang);
                LogUtil.trackAction("enter_local_random_chat");
            }
        });
        this.addGlobalRandomChat_layout = (FrameLayout) view.findViewById(R.id.addGlobalRandomChat_layout);
        this.addGlobalRandomChat_Container = (FixedAspectRatioFrameLayout) view.findViewById(R.id.addGlobalRandomChat_Container);
        RoundImageView roundImageView2 = (RoundImageView) view.findViewById(R.id.addGlobalRandomChat_langImage);
        this.addGlobalRandomChat_langImage = roundImageView2;
        GradientDrawable gradientDrawable2 = (GradientDrawable) roundImageView2.getBackground();
        if (gradientDrawable2 != null) {
            gradientDrawable2.setColor(-587202560);
        }
        this.addGlobalRandomChat_langImage.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.18
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                WebSocketManager.getInstance().getRandomChatRoomId("");
                LogUtil.trackAction("enter_global_random_chat");
            }
        });
        this.global_random_chat_tip_text = (TextView) view.findViewById(R.id.global_random_chat_tip_text);
        this.battle_field_tip_layout = (RelativeLayout) view.findViewById(R.id.battle_field_tip_layout);
        this.battle_field_btn = (TextView) view.findViewById(R.id.battle_field_btn);
        this.battle_field_tip_text = (TextView) view.findViewById(R.id.battle_field_tip_text);
        if (ChatServiceController.getInstance().needShowBattleTipLayout()) {
            this.battle_field_btn.setVisibility(0);
            this.battle_field_btn.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_GO_TO_SEE));
            this.battle_field_tip_text.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_BATTLE_FIELD_ADD_TIP));
            this.battle_field_btn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.19
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    LogUtil.trackAction("click_to_battle_from_chat");
                    ChatServiceController.doHostAction("showBattleActivity", "", "", "", false);
                }
            });
        } else if (ChatServiceController.getInstance().needShowDragonObserverTipLayout()) {
            refreshDragonJoinStatus();
        }
        this.addCustomChatBtn.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_CUSTOM_CHAT_ADD));
        this.addCustomChatBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.20
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.showCustomChannelSetting();
                LogUtil.trackAction("click_add_custom_btn");
            }
        });
        String originalLangByKey = LanguageManager.getOriginalLangByKey(str);
        this.addLocalRandomChatBtn.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_SET_LOCAL_CHATROOM, originalLangByKey));
        this.addLocalRandomChatBtn.setVisibility(this.addLocalRandomChat_layout.getVisibility() == 0 ? 8 : 0);
        this.local_random_chat_tip_text.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_SET_LOCAL_CHATROOM, originalLangByKey));
        this.addLocalRandomChatBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.21
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                WebSocketManager.getInstance().getRandomChatRoomId(ConfigManager.getInstance().gameLang);
                LogUtil.trackAction("enter_local_random_chat");
            }
        });
        this.global_random_chat_tip_text.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_SET_GLOBAL_CHATROOM));
        this.custom_setting_layout = (LinearLayout) view.findViewById(R.id.custom_setting_layout);
        TextView textView6 = (TextView) view.findViewById(R.id.add_title);
        this.add_title = textView6;
        textView6.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_CUSTOM_CHAT_ADD));
        this.add_tip = (TextView) view.findViewById(R.id.add_tip);
        if (StringUtils.isNotEmpty(this.customChannelId)) {
            this.add_tip.setText(LanguageManager.getLangByKey(LanguageKeys.CUSTOM_ADD_USER_TIP2));
        } else {
            this.add_tip.setText(LanguageManager.getLangByKey(LanguageKeys.CUSTOM_ADD_USER_TIP));
        }
        RoundImageView roundImageView3 = (RoundImageView) view.findViewById(R.id.headImage);
        this.customChannelHeadImage = roundImageView3;
        roundImageView3.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.22
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.refreshCustomChannelImage(null);
                if (ChatFragmentNew.this.customChannelListAdapter != null) {
                    ChatFragmentNew.this.customChannelListAdapter.notifyDataSetChanged();
                }
            }
        });
        this.custom_setting_layout.setVisibility(8);
        this.customChannelName = (TextView) view.findViewById(R.id.name);
        this.custom_mod_image = (ImageView) view.findViewById(R.id.custom_mod_image);
        this.custom_head_layout = (FrameLayout) view.findViewById(R.id.member_head_layout);
        ExpandableListView expandableListView = (ExpandableListView) view.findViewById(R.id.custom_expand_listview);
        this.custom_expand_listview = expandableListView;
        expandableListView.setGroupIndicator(null);
        this.headImageContainer = (FixedAspectRatioFrameLayout) view.findViewById(R.id.headImageContainer);
        this.inputFrameLayout = (FrameLayout) view.findViewById(R.id.inputFrameLayout);
        FrameLayoutFixed frameLayoutFixed = new FrameLayoutFixed(this.activity);
        this.recordPanel = frameLayoutFixed;
        frameLayoutFixed.setVisibility(8);
        this.recordPanel.setBackgroundColor(-14737376);
        this.inputFrameLayout.addView(this.recordPanel, LayoutHelper.createFrame(-1, -1, 80));
        LinearLayout linearLayout2 = new LinearLayout(this.activity);
        this.slideLayout = linearLayout2;
        linearLayout2.setOrientation(0);
        this.recordPanel.addView(this.slideLayout, LayoutHelper.createFrame(-2, -2.0f, 17, 30.0f, 0.0f, 0.0f, 0.0f));
        ImageView imageView = new ImageView(this.activity);
        imageView.setImageResource(R.drawable.voice_slidearrow);
        this.slideLayout.addView(imageView, LayoutHelper.createLinear(-2, -2, 16, 0, 1, 0, 0));
        TextView textView7 = new TextView(this.activity);
        textView7.setText(LanguageManager.getLangByKey(LanguageKeys.AUDIO_SLIDE_TO_CANCEL));
        textView7.setTextColor(-5860743);
        textView7.setTextSize(1, 12.0f);
        ScaleUtil.adjustTextSize(textView7, getAudioUIScale());
        this.slideLayout.addView(textView7, LayoutHelper.createLinear(-2, -2, 16, 6, 0, 0, 0));
        LinearLayout linearLayout3 = new LinearLayout(this.activity);
        linearLayout3.setOrientation(0);
        linearLayout3.setPadding(AndroidUtilities.dp(13.0f), 0, 0, 0);
        linearLayout3.setBackgroundColor(-14737376);
        this.recordPanel.addView(linearLayout3, LayoutHelper.createFrame(-2, -2, 16));
        RecordDot recordDot = new RecordDot(this.activity);
        this.recordDot = recordDot;
        linearLayout3.addView(recordDot, LayoutHelper.createLinear(11, 11, 16, 0, 1, 0, 0));
        TextView textView8 = new TextView(this.activity);
        this.recordTimeText = textView8;
        textView8.setText("00:00");
        this.recordTimeText.setTextColor(-5860743);
        this.recordTimeText.setTextSize(1, 16.0f);
        ScaleUtil.adjustTextSize(this.recordTimeText, getAudioUIScale());
        linearLayout3.addView(this.recordTimeText, LayoutHelper.createLinear(-2, -2, 16, 6, 0, 0, 0));
        this.sendMessageLayout = (LinearLayout) view.findViewById(R.id.hs__sendMessageLayout);
        this.voice_rec_button_layout = (LinearLayout) view.findViewById(R.id.voice_rec_button_layout);
        this.voice_rec_button = (Button) view.findViewById(R.id.voice_rec_button);
        this.custom_channel_setting_layout = (RelativeLayout) view.findViewById(R.id.custom_channel_setting_layout);
        this.custom_channel_name = (TextView) view.findViewById(R.id.custom_channel_name);
        ImageView imageView2 = (ImageView) view.findViewById(R.id.custom_channel_settting_btn);
        this.custom_channel_settting_btn = imageView2;
        imageView2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.23
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.showCustomChannelSetting();
            }
        });
        this.alliance_drag_layout = (RelativeLayout) view.findViewById(R.id.alliance_drag_layout);
        SlidingUpPanelLayout slidingUpPanelLayout = (SlidingUpPanelLayout) view.findViewById(R.id.alliance_sliding_layout);
        this.alliance_sliding_layout = slidingUpPanelLayout;
        slidingUpPanelLayout.setDragViewId(R.id.alliance_dragView);
        this.alliance_sliding_layout.setScrollableViewResId(R.id.alliance_sys_msg_listview);
        this.new_alliance_sys_message = (TextView) view.findViewById(R.id.new_alliance_sys_message);
        TextView textView9 = (TextView) view.findViewById(R.id.alliance_null_sys_tip);
        this.alliance_null_sys_tip = textView9;
        textView9.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_SYS_MSG_NULL));
        this.new_alliance_sys_sliding_btn = (ImageView) view.findViewById(R.id.new_alliance_sys_sliding_btn);
        this.alliance_sliding_layout.addPanelSlideListener(new SlidingUpPanelLayout.PanelSlideListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.24
            @Override // com.elex.chatservice.view.SlidingUpPanelLayout.PanelSlideListener
            public void onPanelSlide(View view2, float f) {
            }

            @Override // com.elex.chatservice.view.SlidingUpPanelLayout.PanelSlideListener
            public void onPanelStateChanged(View view2, SlidingUpPanelLayout.PanelState panelState, SlidingUpPanelLayout.PanelState panelState2) {
                SDKLog.d(ChatFragmentNew.TAG, "alliance onPanelStateChanged previousState:" + panelState + "  newState:" + panelState2);
                if (panelState2 != SlidingUpPanelLayout.PanelState.HIDDEN) {
                    ChatFragmentNew.hasNewSystemAllianceMsg = false;
                }
                if (panelState == panelState2) {
                    return;
                }
                if (panelState2 == SlidingUpPanelLayout.PanelState.EXPANDED) {
                    ChatFragmentNew.this.new_alliance_sys_sliding_btn.setImageResource(R.drawable.sliding_up);
                    ChatFragmentNew.this.new_alliance_sys_message.setVisibility(8);
                    ChatFragmentNew.this.setChannelViewIndex(3);
                } else {
                    ChatFragmentNew.this.new_alliance_sys_sliding_btn.setImageResource(R.drawable.sliding_down);
                    ChatFragmentNew.this.setChannelViewIndex(1);
                }
                if (panelState2 == SlidingUpPanelLayout.PanelState.COLLAPSED) {
                    ChatFragmentNew.this.setSlideLayoutCollapsed();
                } else if (ChatFragmentNew.this.allianceSlideTimer != null) {
                    ChatFragmentNew.this.allianceSlideTimer.cancel();
                    ChatFragmentNew.this.allianceSlideTimer.purge();
                }
                ChatFragmentNew.this.updateAllianceSlideDragLayoutHeight(panelState, panelState2, false);
            }
        });
        this.alliance_sliding_layout.setFadeOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.25
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.alliance_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.HIDDEN);
            }
        });
        this.alliance_sys_top_layout = (RelativeLayout) view.findViewById(R.id.alliance_sys_top_layout);
        this.alliance_name = (TextView) view.findViewById(R.id.alliance_name);
        if (UserManager.getInstance().getCurrentUser() != null) {
            this.alliance_name.setText(UserManager.getInstance().getCurrentUser().asn);
        }
        ImageView imageView3 = (ImageView) view.findViewById(R.id.alliance_sys_top_icon);
        this.alliance_sys_top_icon = imageView3;
        imageView3.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.26
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.onContentAreaTouched();
                if (ChatFragmentNew.this.alliance_sliding_layout.getPanelState() != SlidingUpPanelLayout.PanelState.HIDDEN) {
                    ChatFragmentNew.this.alliance_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.HIDDEN);
                    LogUtil.trackAction("click_alliance_sys_btn_hidden");
                } else {
                    ChatFragmentNew.this.alliance_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.EXPANDED);
                    LogUtil.trackAction("click_alliance_sys_btn_expand");
                }
            }
        });
        this.alliance_msg_layout = (RelativeLayout) view.findViewById(R.id.alliance_msg_layout);
        ListView listView = (ListView) view.findViewById(R.id.alliance_sys_msg_listview);
        this.alliance_sys_msg_listview = listView;
        listView.setVerticalFadingEdgeEnabled(false);
        this.alliance_sys_msg_listview.setCacheColorHint(0);
        this.alliance_sys_msg_listview.setDivider(null);
        this.alliance_sys_msg_listview.setOnScrollListener(this.mOnScrollListener);
        this.alliance_sys_msg_listview.setTranscriptMode(0);
        this.alliance_sys_msg_listview.setKeepScreenOn(true);
        this.alliance_sliding_layout.setScrollableView(this.alliance_sys_msg_listview);
        PullDownToLoadMoreView pullDownToLoadMoreView = (PullDownToLoadMoreView) view.findViewById(R.id.alliance_sys_list);
        this.alliance_sys_list = pullDownToLoadMoreView;
        this.alliance_sliding_layout.setScrollableViewParent(pullDownToLoadMoreView);
        this.alliance_sys_list.setTopViewInitialize(true);
        this.alliance_sys_list.setAllowPullDownRefersh(false);
        this.alliance_sys_list.setBottomViewWithoutScroll(false);
        this.alliance_sys_list.setListViewLoadListener(this.mListViewLoadListener);
        this.alliance_sys_list.setListViewTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.27
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                ChatFragmentNew.this.onContentAreaTouched();
                SDKLog.d(ChatFragmentNew.TAG, "event:" + motionEvent.getAction());
                return false;
            }
        });
        this.country_drag_layout = (RelativeLayout) view.findViewById(R.id.country_drag_layout);
        SlidingUpPanelLayout slidingUpPanelLayout2 = (SlidingUpPanelLayout) view.findViewById(R.id.country_sliding_layout);
        this.country_sliding_layout = slidingUpPanelLayout2;
        slidingUpPanelLayout2.setDragViewId(R.id.country_dragView);
        this.country_sliding_layout.setScrollableViewResId(R.id.country_sys_msg_listview);
        this.new_country_sys_message = (TextView) view.findViewById(R.id.new_country_sys_message);
        TextView textView10 = (TextView) view.findViewById(R.id.country_null_sys_tip);
        this.country_null_sys_tip = textView10;
        textView10.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_SYS_MSG_NULL));
        this.new_country_sys_sliding_btn = (ImageView) view.findViewById(R.id.new_country_sys_sliding_btn);
        this.country_sliding_layout.addPanelSlideListener(new SlidingUpPanelLayout.PanelSlideListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.28
            @Override // com.elex.chatservice.view.SlidingUpPanelLayout.PanelSlideListener
            public void onPanelSlide(View view2, float f) {
            }

            @Override // com.elex.chatservice.view.SlidingUpPanelLayout.PanelSlideListener
            public void onPanelStateChanged(View view2, SlidingUpPanelLayout.PanelState panelState, SlidingUpPanelLayout.PanelState panelState2) {
                SDKLog.d(ChatFragmentNew.TAG, "country onPanelStateChanged previousState:" + panelState + "  newState:" + panelState2);
                if (panelState2 != SlidingUpPanelLayout.PanelState.HIDDEN) {
                    ChatFragmentNew.hasNewSystemCountryMsg = false;
                }
                if (panelState == panelState2) {
                    return;
                }
                if (panelState2 == SlidingUpPanelLayout.PanelState.EXPANDED) {
                    ChatFragmentNew.this.new_country_sys_sliding_btn.setImageResource(R.drawable.sliding_up);
                    ChatFragmentNew.this.new_country_sys_message.setVisibility(8);
                    ChatFragmentNew.this.setChannelViewIndex(4);
                } else {
                    ChatFragmentNew.this.new_country_sys_sliding_btn.setImageResource(R.drawable.sliding_down);
                    ChatFragmentNew.this.setChannelViewIndex(0);
                }
                if (panelState2 == SlidingUpPanelLayout.PanelState.COLLAPSED) {
                    ChatFragmentNew.this.setCountrySlideLayoutCollapsed();
                } else if (ChatFragmentNew.this.countrySlideTimer != null) {
                    ChatFragmentNew.this.countrySlideTimer.cancel();
                    ChatFragmentNew.this.countrySlideTimer.purge();
                }
                ChatFragmentNew.this.updateCountrySlideDragLayoutHeight(panelState, panelState2, false);
            }
        });
        this.country_sliding_layout.setFadeOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.29
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.country_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.HIDDEN);
            }
        });
        ImageView imageView4 = (ImageView) view.findViewById(R.id.country_sys_top_icon);
        this.country_sys_top_icon = imageView4;
        imageView4.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.30
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.onContentAreaTouched();
                if (ChatFragmentNew.this.country_sliding_layout.getPanelState() != SlidingUpPanelLayout.PanelState.HIDDEN) {
                    ChatFragmentNew.this.country_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.HIDDEN);
                    LogUtil.trackAction("click_country_sys_btn_hidden");
                } else {
                    ChatFragmentNew.this.country_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.EXPANDED);
                    LogUtil.trackAction("click_country_sys_btn_expand");
                }
            }
        });
        this.country_msg_layout = (RelativeLayout) view.findViewById(R.id.country_msg_layout);
        ListView listView2 = (ListView) view.findViewById(R.id.country_sys_msg_listview);
        this.country_sys_msg_listview = listView2;
        listView2.setVerticalFadingEdgeEnabled(false);
        this.country_sys_msg_listview.setCacheColorHint(0);
        this.country_sys_msg_listview.setDivider(null);
        this.country_sys_msg_listview.setOnScrollListener(this.mOnScrollListener);
        this.country_sys_msg_listview.setTranscriptMode(0);
        this.country_sys_msg_listview.setKeepScreenOn(true);
        this.country_sliding_layout.setScrollableView(this.country_sys_msg_listview);
        PullDownToLoadMoreView pullDownToLoadMoreView2 = (PullDownToLoadMoreView) view.findViewById(R.id.country_sys_list);
        this.country_sys_list = pullDownToLoadMoreView2;
        this.country_sliding_layout.setScrollableViewParent(pullDownToLoadMoreView2);
        this.country_sys_list.setTopViewInitialize(true);
        this.country_sys_list.setAllowPullDownRefersh(false);
        this.country_sys_list.setBottomViewWithoutScroll(false);
        this.country_sys_list.setListViewLoadListener(this.mListViewLoadListener);
        this.country_sys_list.setListViewTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.31
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                ChatFragmentNew.this.onContentAreaTouched();
                SDKLog.d(ChatFragmentNew.TAG, "event:" + motionEvent.getAction());
                return false;
            }
        });
        this.country_exchange_layout = (RelativeLayout) view.findViewById(R.id.country_exchange_layout);
        this.country_channel_name = (TextView) view.findViewById(R.id.country_channel_name);
        ImageView imageView5 = (ImageView) view.findViewById(R.id.country_exchange_btn);
        this.country_exchange_btn = imageView5;
        imageView5.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.32
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) throws Throwable {
                if (ChatFragmentNew.this.currentTab == 0) {
                    ChatFragmentNew.this.showTab(6);
                    ChatFragmentNew.this.countryExchangeFlag = 1;
                } else if (ChatFragmentNew.this.currentTab == 6) {
                    ChatFragmentNew.this.showTab(0);
                    ChatFragmentNew.this.countryExchangeFlag = 0;
                }
            }
        });
        this.custom_settting_btn_layout = (LinearLayout) view.findViewById(R.id.custom_settting_btn_layout);
        TextView textView11 = (TextView) view.findViewById(R.id.custom_setting_confim);
        this.custom_setting_confim = textView11;
        textView11.setText(LanguageManager.getLangByKey("confirm"));
        this.custom_setting_confim.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.33
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                boolean z;
                LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                if (localConfig == null) {
                    localConfig = new LocalConfig();
                    ConfigManager.getInstance().setLocalConfig(localConfig);
                }
                if (ChatFragmentNew.showingCustomChannel == null && (localConfig.getCustomChannelType() != -1 || StringUtils.isNotEmpty(localConfig.getCustomChannelId()) || StringUtils.isNotEmpty(localConfig.randomChannelId))) {
                    if (StringUtils.isNotEmpty(localConfig.randomChannelId)) {
                        WebSocketManager.getInstance().leaveCurrentRandomRoom();
                        z = true;
                    } else {
                        z = false;
                    }
                    localConfig.setCustomChannelType(-1);
                    localConfig.setCustomChannelId("");
                    localConfig.randomChannelId = "";
                    localConfig.randomChatMode = 0;
                    if (ChatFragmentNew.this.customChannelType != -1) {
                        LogUtil.trackAction("custom_channel_removed");
                        ChatServiceController.getInstance().postLatestCustomChatMessage(null);
                        ChatFragmentNew.this.customChannelChange = true;
                    }
                    ChatFragmentNew.this.refreshCustomChatChannel();
                    boolean z2 = (ChatFragmentNew.this.friendList != null && ChatFragmentNew.this.friendList.size() > 0) || (ChatFragmentNew.this.chatroomChannelList != null && ChatFragmentNew.this.chatroomChannelList.size() > 0);
                    RelativeLayout relativeLayout3 = ChatFragmentNew.this.custom_chat_tip_layout;
                    if (!z && ChatFragmentNew.this.getCurrentChannel().tab == 2 && StringUtils.isEmpty(ChatFragmentNew.this.customChannelId) && (z2 || (!z2 && !ChatServiceController.randomChatEnable))) {
                        i = 0;
                    }
                    relativeLayout3.setVisibility(i);
                    ChatFragmentNew.this.hideCustomChannelSetting(!z);
                    return;
                }
                if (ChatFragmentNew.showingCustomChannel != null) {
                    if (localConfig.getCustomChannelType() != ChatFragmentNew.showingCustomChannel.channelType || ((!ChatFragmentNew.showingCustomChannel.isRandomChatRoomChannel() && (StringUtils.isNotEmpty(localConfig.randomChannelId) || !localConfig.getCustomChannelId().equals(ChatFragmentNew.showingCustomChannel.channelID))) || (ChatFragmentNew.showingCustomChannel.isRandomChatRoomChannel() && localConfig.randomChatMode != ChatFragmentNew.showingCustomChannel.randomChatMode))) {
                        if (!ChatFragmentNew.showingCustomChannel.isRandomChatRoomChannel()) {
                            WebSocketManager.getInstance().leaveCurrentRandomRoom();
                            localConfig.setCustomChannelType(ChatFragmentNew.showingCustomChannel.channelType);
                            localConfig.setCustomChannelId(ChatFragmentNew.showingCustomChannel.channelID);
                            localConfig.randomChannelId = "";
                            localConfig.randomChatMode = 0;
                            ChatChannel channel = ChannelManager.getInstance().getChannel(ChatFragmentNew.showingCustomChannel.channelType, ChatFragmentNew.showingCustomChannel.channelID);
                            if (channel != null) {
                                ServiceInterface.sendChatLatestMessage(channel);
                            }
                            ChatFragmentNew.this.refreshCustomChatChannel();
                            ChatFragmentNew.this.custom_chat_tip_layout.setVisibility(StringUtils.isEmpty(ChatFragmentNew.this.customChannelId) ? 0 : 8);
                            ChatFragmentNew.this.hideCustomChannelSetting(true);
                        } else {
                            if (ChatFragmentNew.showingCustomChannel.randomChatMode == 1) {
                                WebSocketManager.getInstance().getRandomChatRoomId(ConfigManager.getInstance().gameLang);
                            } else if (ChatFragmentNew.showingCustomChannel.randomChatMode == 2) {
                                WebSocketManager.getInstance().getRandomChatRoomId("");
                            }
                            ChatFragmentNew.this.hideCustomChannelSetting(false);
                        }
                        if (ChatFragmentNew.this.customChannelType != -1 || ChatFragmentNew.showingCustomChannel.channelType == -1) {
                            if (ChatFragmentNew.this.customChannelType == -1 || ChatFragmentNew.showingCustomChannel.channelType == -1) {
                                return;
                            }
                            if (ChatFragmentNew.this.customChannelType == ChatFragmentNew.showingCustomChannel.channelType && ChatFragmentNew.this.customChannelId.equals(ChatFragmentNew.showingCustomChannel.channelID)) {
                                return;
                            }
                            LogUtil.trackAction("custom_channel_changed");
                            ChatFragmentNew.this.customChannelChange = true;
                            return;
                        }
                        LogUtil.trackAction("custom_channel_added");
                        ChatFragmentNew.this.customChannelChange = true;
                    }
                }
            }
        });
        this.alliance_communication_layout = view.findViewById(R.id.alliance_communication_layout);
        this.alliance_join_name = (TextView) view.findViewById(R.id.alliance_join_name);
        this.alliance_join_setting = (TextView) view.findViewById(R.id.alliance_join_setting);
        RecordCircle recordCircle = new RecordCircle(this.activity);
        this.recordCircle = recordCircle;
        recordCircle.setVisibility(8);
        FrameLayout frameLayout = (FrameLayout) view.findViewById(R.id.popFrameLayout);
        this.popFrameLayout = frameLayout;
        frameLayout.addView(this.recordCircle, LayoutHelper.createFrame((int) (getAudioUIScale() * 124.0d), (int) (getAudioUIScale() * 124.0d), 85, 0.0f, 0.0f, (int) (getAudioUIScale() * (-36.0d)), (int) (getAudioUIScale() * (-38.0d))));
        prepareCustomChannelData();
        List<ChatChannel> list2 = this.friendList;
        if ((list2 != null && list2.size() > 0) || ((list = this.chatroomChannelList) != null && list.size() > 0)) {
            this.addCustomChatBtn.setVisibility(0);
            this.custom_chat_tip_text.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_CUSTOM_CHAT_ADD_TIP));
        } else {
            this.addCustomChatBtn.setVisibility(8);
            if (!ChatServiceController.randomChatEnable) {
                this.custom_chat_tip_text.setText(LanguageManager.getLangByKey(LanguageKeys.CUSTOM_CHAT_ADD_TIP));
            } else {
                this.custom_chat_tip_text.setVisibility(8);
            }
        }
        List<ChannelView> list3 = this.channelViews;
        if (list3 != null && list3.size() >= 3) {
            ChannelView channelView = this.channelViews.get(2);
            if (channelView != null) {
                refreshCustomChannelName(channelView.chatChannel);
            } else {
                refreshCrossServiceAllianceSetting(channelView);
            }
        } else {
            refreshCrossServiceAllianceSetting(getCurrentChannelView());
        }
        this.voice_rec_button_layout.setOnTouchListener(new AnonymousClass34());
        if (!this.lazyLoading) {
            renderList();
        }
        this.replyField = (AutoCompleteTextView) view.findViewById(ResUtil.getId(this.activity, "id", "hs__messageText"));
        initAtAdapter(UserManager.getInstance().getCurrentCountryLoadUser(), 0);
        initAtAdapter(UserManager.getInstance().getAllianceAtMemberList(), 1);
        this.replyField.setAdapter(this.allianceAutoCompleteAdapter);
        this.replyField.setOnItemClickListener(new AdapterView.OnItemClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.35
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view2, int i, long j) {
                String str2;
                UserInfo userInfo = (UserInfo) adapterView.getAdapter().getItem(i);
                if (userInfo != null) {
                    String str3 = ChatFragmentNew.currentInputText;
                    String strSubstring = str3.substring(0, str3.lastIndexOf("@") + 1);
                    if (userInfo.isNpc() && ChatServiceController.isInCountryOrSysCountryChannel()) {
                        str2 = "Agatha";
                    } else {
                        str2 = userInfo.userName;
                    }
                    if (StringUtils.isNotEmpty(str2)) {
                        String str4 = "@" + str2 + " ";
                        CopyOnWriteArrayList<InputAtContent> curInputAtContent = ChatFragmentNew.this.getCurInputAtContent();
                        if (curInputAtContent != null) {
                            boolean z = false;
                            boolean z2 = false;
                            for (InputAtContent inputAtContent : curInputAtContent) {
                                if (!z && inputAtContent != null && StringUtils.isNotEmpty(inputAtContent.getAtNameText()) && inputAtContent.getAtNameText().equals(str4)) {
                                    if ((z2 && ChatServiceController.isInCountryOrSysCountryChannel()) || !ChatServiceController.isInCountryOrSysCountryChannel()) {
                                        z = true;
                                        break;
                                    } else {
                                        z = true;
                                        if (z2) {
                                        }
                                    }
                                } else if (z2 && inputAtContent.isNpcAt() && ChatServiceController.isInCountryOrSysCountryChannel()) {
                                    z2 = true;
                                    if (z) {
                                        break;
                                    }
                                }
                            }
                            if (!z) {
                                InputAtContent inputAtContent2 = new InputAtContent();
                                inputAtContent2.setUid(userInfo.uid);
                                inputAtContent2.setAtNameText(str4);
                                if (userInfo.isNpc()) {
                                    inputAtContent2.setLang(ConfigManager.getInstance().gameLang);
                                }
                                int length = strSubstring.length() - 1;
                                if (z2 && ChatServiceController.isInCountryOrSysCountryChannel()) {
                                    length -= LanguageManager.getNPCName().length() - 6;
                                }
                                inputAtContent2.setStartPos(length >= 0 ? length : 0);
                                curInputAtContent.add(inputAtContent2);
                            }
                        }
                        strSubstring = ((userInfo.isNpc() && ChatServiceController.isInCountryOrSysCountryChannel()) ? strSubstring + LanguageManager.getNPCName() : strSubstring + userInfo.userName) + " ";
                    }
                    ChatFragmentNew.currentAtText = "";
                    ChatFragmentNew.this.replyField.setText(strSubstring);
                    ChatFragmentNew.this.replyField.setSelection(strSubstring.length());
                }
            }
        });
        this.replyField.setOnKeyListener(new View.OnKeyListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.36
            @Override // android.view.View.OnKeyListener
            public boolean onKey(View view2, int i, KeyEvent keyEvent) {
                AutoCompleteTextView autoCompleteTextView;
                InputAtContent inputAtContent;
                CopyOnWriteArrayList curInputAtContent = ChatFragmentNew.this.getCurInputAtContent();
                if (i != 67 || keyEvent.getAction() != 0 || curInputAtContent == null || curInputAtContent.size() <= 0 || (autoCompleteTextView = (AutoCompleteTextView) view2) == null) {
                    return false;
                }
                int selectionStart = autoCompleteTextView.getSelectionStart();
                int selectionEnd = autoCompleteTextView.getSelectionEnd();
                String str2 = ChatFragmentNew.currentInputText;
                ArrayList arrayList = new ArrayList();
                if (curInputAtContent == null) {
                    return false;
                }
                int i2 = -1;
                if (selectionStart != selectionEnd) {
                    if (selectionStart >= selectionEnd) {
                        return false;
                    }
                    boolean z = false;
                    int i3 = -1;
                    for (int i4 = 0; i4 < curInputAtContent.size(); i4++) {
                        InputAtContent inputAtContent2 = (InputAtContent) curInputAtContent.get(i4);
                        if (inputAtContent2 != null && StringUtils.isNotEmpty(inputAtContent2.getAtNameText())) {
                            String atNameText = inputAtContent2.getAtNameText();
                            int startPos = inputAtContent2.getStartPos();
                            if (z) {
                                startPos += LanguageManager.getNPCName().length() - 6;
                            }
                            if (inputAtContent2.isNpcAt()) {
                                atNameText = "@" + LanguageManager.getNPCName() + " ";
                            }
                            int length = atNameText.length() + startPos;
                            if (startPos >= selectionEnd) {
                                break;
                            }
                            if ((startPos <= selectionStart && selectionStart < length) || ((startPos <= selectionEnd && selectionEnd < length) || (startPos >= selectionStart && length < selectionEnd))) {
                                arrayList.add(inputAtContent2);
                                i3 = i4;
                            }
                            if (!z && inputAtContent2.isNpcAt()) {
                                z = true;
                            }
                        }
                    }
                    if (i3 > -1) {
                        for (int i5 = i3 + 1; i5 < curInputAtContent.size(); i5++) {
                            InputAtContent inputAtContent3 = (InputAtContent) curInputAtContent.get(i5);
                            if (inputAtContent3 != null) {
                                inputAtContent3.setStartPos(inputAtContent3.getStartPos() - (selectionEnd - selectionStart));
                            }
                        }
                    }
                    curInputAtContent.removeAll(arrayList);
                    return false;
                }
                int i6 = 0;
                while (true) {
                    if (i6 >= curInputAtContent.size()) {
                        inputAtContent = null;
                        break;
                    }
                    inputAtContent = (InputAtContent) curInputAtContent.get(i6);
                    if (inputAtContent != null && StringUtils.isNotEmpty(inputAtContent.getAtNameText())) {
                        String atNameText2 = inputAtContent.getAtNameText();
                        if (inputAtContent.isNpcAt()) {
                            atNameText2 = "@" + LanguageManager.getNPCName() + " ";
                        }
                        int startPos2 = inputAtContent.getStartPos() + atNameText2.length();
                        if (startPos2 == selectionEnd) {
                            int startPos3 = inputAtContent.getStartPos();
                            if (startPos3 < 0) {
                                startPos3 = 0;
                            }
                            ChatFragmentNew.this.replyField.setText(str2.substring(0, startPos3) + str2.substring(startPos2));
                            ChatFragmentNew.this.replyField.setSelection(startPos3);
                            i2 = i6;
                        }
                    }
                    i6++;
                }
                if (inputAtContent != null && StringUtils.isNotEmpty(inputAtContent.getAtNameText())) {
                    for (int i7 = i2 + 1; i7 < curInputAtContent.size(); i7++) {
                        InputAtContent inputAtContent4 = (InputAtContent) curInputAtContent.get(i7);
                        if (inputAtContent4 != null) {
                            inputAtContent4.setStartPos(inputAtContent4.getStartPos() - inputAtContent.getAtNameText().length());
                        }
                    }
                } else {
                    for (int i8 = 0; i8 < curInputAtContent.size(); i8++) {
                        InputAtContent inputAtContent5 = (InputAtContent) curInputAtContent.get(i8);
                        if (inputAtContent5 != null && selectionEnd < inputAtContent5.getStartPos()) {
                            inputAtContent5.setStartPos(inputAtContent5.getStartPos() - 1);
                        }
                    }
                }
                curInputAtContent.remove(inputAtContent);
                return false;
            }
        });
        this.wordCount = (TextView) view.findViewById(ResUtil.getId(this.activity, "id", "wordCountTextView"));
        if (!ChatServiceController.isInMailDialog()) {
            if (StringUtils.isNotEmpty(chatStatus)) {
                getTitleLabel().setText(chatStatus);
            } else {
                getTitleLabel().setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_CHAT));
            }
        } else {
            getTitleLabel().setText(ChatServiceController.getInstance().getUserMailTitle());
        }
        if (ChatServiceController.isChatRestrictForLevel()) {
            this.replyField.setEnabled(false);
            this.replyField.setHint(LanguageManager.getLangByKey(LanguageKeys.CHAT_RESTRICT_TIP, "" + ChatServiceController.getChatRestrictLevel()));
        } else if (!SwitchManager.isEnable(Constant.CHAT_SEND_ENABLE)) {
            this.replyField.setEnabled(false);
            this.replyField.setHint(LanguageManager.getLangByKey(LanguageKeys.SERVER_CLOSE));
        } else {
            this.replyField.setEnabled(true);
            this.replyField.setHint("");
            if (ChatServiceController.needShowAllianceDialog) {
                this.replyField.setText(LanguageManager.getLangByKey(LanguageKeys.INPUT_ALLIANCE_DIALOG));
            } else {
                initSavedInputAtList();
                ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
                if (channel != null && StringUtils.isNotEmpty(channel.draft)) {
                    this.replyField.setText(channel.draft);
                    this.replyField.setSelection(channel.draft.length());
                    if (StringUtils.isNotEmpty(channel.draft)) {
                        this.replyField.setText(channel.draft);
                        this.replyField.setSelection(channel.draft.length());
                    }
                } else {
                    this.replyField.setText("");
                }
            }
        }
        this.addReply = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "hs__sendMessageBtn"));
        getMemberSelectButton().setVisibility((!this.isSelectMemberBtnEnable || ChatServiceController.getCurrentChannelType() == 0 || ChatServiceController.getCurrentChannelType() == 7 || ChatServiceController.getCurrentChannelType() == 1 || !SwitchManager.isEnable(Constant.CHAT_CREATE_GROUP_ENABLE)) ? 8 : 0);
        this.buttonCountry = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "buttonCountry"));
        this.buttonAlliance = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "buttonAllie"));
        this.buttonCustom = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "buttonFriend"));
        StateListAnimator stateListAnimatorLoadStateListAnimator = AnimatorInflater.loadStateListAnimator(getContext(), R.animator.selector_animator);
        StateListAnimator stateListAnimatorLoadStateListAnimator2 = AnimatorInflater.loadStateListAnimator(getContext(), R.animator.selector_animator);
        StateListAnimator stateListAnimatorLoadStateListAnimator3 = AnimatorInflater.loadStateListAnimator(getContext(), R.animator.selector_animator);
        this.buttonCountry.setStateListAnimator(stateListAnimatorLoadStateListAnimator);
        this.buttonAlliance.setStateListAnimator(stateListAnimatorLoadStateListAnimator2);
        this.buttonCustom.setStateListAnimator(stateListAnimatorLoadStateListAnimator3);
        if (ChatServiceController.isEatChickenBattle()) {
            this.buttonCountry.setText(LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD));
        } else {
            this.buttonCountry.setText(LanguageManager.getLangByKey("105300"));
        }
        this.buttonAlliance.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_ALLIANCE));
        this.buttonCustom.setText(LanguageManager.getLangByKey("132206"));
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonCountry, true);
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonAlliance, false);
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonCustom, false);
        this.tooltipLayout = (LinearLayout) view.findViewById(ResUtil.getId(this.activity, "id", "tooltipLayout"));
        this.tooltipLabel = (TextView) view.findViewById(ResUtil.getId(this.activity, "id", "tooltipLabel"));
        this.tooltipArrow = (ImageView) view.findViewById(ResUtil.getId(this.activity, "id", "tooltipArrow"));
        showToolTip(false);
        this.tooltipLayout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.37
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.onClickToolTip();
            }
        });
        ArrayList<Button> arrayList = new ArrayList<>();
        this.channelButton = arrayList;
        arrayList.add(this.buttonCountry);
        this.channelButton.add(this.buttonAlliance);
        this.channelButton.add(this.buttonCustom);
        Button button = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "joinAllianceBtn"));
        this.buttonJoinAlliance = button;
        button.setText(LanguageManager.getLangByKey(LanguageKeys.MENU_JOIN));
        this.buttonJoinAlliance.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.38
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatServiceController.doHostAction("joinAllianceBtnClick", "", "", "", true);
            }
        });
        this.horn_close_btn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.39
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.hideHornScrollText();
                ChatFragmentNew.this.hornTextHidden = true;
            }
        });
        this.battle_horn_close_btn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.40
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.hideHornScrollText();
                ChatFragmentNew.this.battleHornTextHidden = true;
            }
        });
        TextView textView12 = (TextView) view.findViewById(ResUtil.getId(this.activity, "id", "joinAllianceTipText"));
        this.noAllianceTipText = textView12;
        textView12.setText(LanguageManager.getLangByKey("E100068"));
        refreshSendButton();
        for (int i = 0; i < this.channelButton.size(); i++) {
            this.channelButton.get(i).setTag("" + i);
            this.channelButton.get(i).setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.41
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) throws Throwable {
                    int i2;
                    ChannelView channelView2;
                    try {
                        if (view2.getTag() != null && ChatFragmentNew.this.channelViews != null && ChatFragmentNew.this.channelViews.size() > 0) {
                            int i3 = Integer.parseInt(view2.getTag().toString());
                            if (i3 == 0 && (ChatServiceController.isEatChickenBattle() || ChatFragmentNew.this.countryExchangeFlag == 1)) {
                                i3 = 6;
                                i2 = 5;
                            } else {
                                i2 = i3;
                            }
                            ChatFragmentNew.this.showTab(i3);
                            if (i2 < ChatFragmentNew.this.channelViews.size() && (channelView2 = (ChannelView) ChatFragmentNew.this.channelViews.get(i2)) != null) {
                                channelView2.setLoadingStart(false);
                                if (channelView2.tab == 2) {
                                    if (!StringUtils.isNotEmpty(ChatFragmentNew.this.customChannelId)) {
                                        if ((ChatFragmentNew.this.friendList != null && ChatFragmentNew.this.friendList.size() > 0) || (ChatFragmentNew.this.chatroomChannelList != null && ChatFragmentNew.this.chatroomChannelList.size() > 0)) {
                                            LogUtil.trackAction("click_custom_channel_exist_false");
                                        } else {
                                            LogUtil.trackAction("click_custom_channe_empty");
                                        }
                                    } else {
                                        LogUtil.trackAction("click_custom_channel_exist_true");
                                    }
                                } else {
                                    LogUtil.trackAction("click_chat_tab" + channelView2.tab);
                                }
                                if (channelView2.tab != 0 && channelView2.tab != 5) {
                                    if (channelView2.tab != 1 && channelView2.tab != 4) {
                                        if (channelView2.tab == 2) {
                                            JniController.getInstance().excuteJNIVoidMethod("postCurChannel", new Object[]{6});
                                            return;
                                        } else {
                                            if (channelView2.tab == 6) {
                                                JniController.getInstance().excuteJNIVoidMethod("postCurChannel", new Object[]{7});
                                                return;
                                            }
                                            return;
                                        }
                                    }
                                    JniController.getInstance().excuteJNIVoidMethod("postCurChannel", new Object[]{1});
                                    return;
                                }
                                JniController.getInstance().excuteJNIVoidMethod("postCurChannel", new Object[]{0});
                            }
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            });
        }
        getMemberSelectButton().setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.42
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChatFragmentNew.this.hideSoftKeyBoard();
                ChatFragmentNew.this.hideEmojPanel();
                ServiceInterface.showChatRoomSettingActivity(ChatFragmentNew.this.activity);
            }
        });
        this.addReply.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.43
            /* JADX WARN: Removed duplicated region for block: B:30:0x0077  */
            /* JADX WARN: Removed duplicated region for block: B:32:0x0088  */
            /* JADX WARN: Removed duplicated region for block: B:44:0x00ab  */
            /* JADX WARN: Removed duplicated region for block: B:87:? A[RETURN, SYNTHETIC] */
            /* JADX WARN: Unsupported multi-entry loop pattern (BACK_EDGE: B:70:0x013c -> B:76:0x014d). Please report as a decompilation issue!!! */
            @Override // android.view.View.OnClickListener
            /*
                Code decompiled incorrectly, please refer to instructions dump.
                To view partially-correct add '--show-bad-code' argument
            */
            public void onClick(android.view.View r10) {
                /*
                    Method dump skipped, instruction units count: 334
                    To view this dump add '--comments-level debug' option
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.ChatFragmentNew.AnonymousClass43.onClick(android.view.View):void");
            }
        });
        this.replyField.setOnEditorActionListener(new TextView.OnEditorActionListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.44
            @Override // android.widget.TextView.OnEditorActionListener
            public boolean onEditorAction(TextView textView13, int i2, KeyEvent keyEvent) {
                if (i2 != 4) {
                    return false;
                }
                ChatFragmentNew.this.addReply.performClick();
                return false;
            }
        });
        this.replyField.setOnFocusChangeListener(new View.OnFocusChangeListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.45
            @Override // android.view.View.OnFocusChangeListener
            public void onFocusChange(View view2, boolean z) {
                String string;
                if (z && !VerifiedManager.checkVerified(view2.getContext())) {
                    if (ChatFragmentNew.this.activity == null || ChatFragmentNew.this.activity.isFinishing()) {
                        return;
                    }
                    ChatFragmentNew.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.45.1
                        @Override // java.lang.Runnable
                        public void run() {
                            if (ChatFragmentNew.this.activity != null) {
                                ChatFragmentNew.this.activity.hideSoftKeyBoard();
                            }
                            ChatFragmentNew.this.replyField.clearFocus();
                        }
                    });
                    return;
                }
                ChatFragmentNew.this.hideEmojPanel();
                EditText editText = (EditText) view2;
                if (editText != null) {
                    String string2 = "";
                    if (z) {
                        if (editText.getHint() == null) {
                            string = "";
                        } else {
                            string = editText.getHint().toString();
                        }
                        editText.setTag(string);
                        editText.setHint("");
                    } else {
                        if (editText.getTag() != null) {
                            string2 = editText.getTag().toString();
                        }
                        editText.setHint(string2);
                    }
                }
                if (ChatFragmentNew.this.getCurrentChannel() != null) {
                    if (ChatFragmentNew.this.getCurrentChannel().tab == 4 && ChatServiceController.allianceSysChannelEnable) {
                        if (ChatFragmentNew.this.alliance_sliding_layout == null || ChatFragmentNew.this.alliance_sliding_layout.getPanelState() == SlidingUpPanelLayout.PanelState.HIDDEN) {
                            return;
                        }
                        ChatFragmentNew.this.alliance_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.HIDDEN);
                        return;
                    }
                    if (ChatFragmentNew.this.getCurrentChannel().tab != 5 || !ChatServiceController.countrySysChannelEnable || ChatFragmentNew.this.country_sliding_layout == null || ChatFragmentNew.this.country_sliding_layout.getPanelState() == SlidingUpPanelLayout.PanelState.HIDDEN) {
                        return;
                    }
                    ChatFragmentNew.this.country_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.HIDDEN);
                }
            }
        });
        this.replyField.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.46
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                AutoCompleteTextView autoCompleteTextView = (AutoCompleteTextView) view2;
                if (autoCompleteTextView != null) {
                    CopyOnWriteArrayList curInputAtContent = ChatFragmentNew.this.getCurInputAtContent();
                    int selectionStart = autoCompleteTextView.getSelectionStart();
                    if (curInputAtContent != null) {
                        for (int i2 = 0; i2 < curInputAtContent.size(); i2++) {
                            InputAtContent inputAtContent = (InputAtContent) curInputAtContent.get(i2);
                            if (inputAtContent != null && StringUtils.isNotEmpty(inputAtContent.getAtNameText())) {
                                int startPos = inputAtContent.getStartPos();
                                if (startPos < 0) {
                                    startPos = 0;
                                }
                                String atNameText = inputAtContent.getAtNameText();
                                if (inputAtContent.isNpcAt()) {
                                    atNameText = "@" + LanguageManager.getNPCName() + " ";
                                }
                                if (startPos < selectionStart && selectionStart < atNameText.length() + startPos) {
                                    ChatFragmentNew.this.replyField.setSelection(startPos);
                                    return;
                                }
                            }
                        }
                    }
                }
            }
        });
        TextWatcher textWatcher = new TextWatcher() { // from class: com.elex.chatservice.view.ChatFragmentNew.47
            @Override // android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                if (ChatFragmentNew.this.replyField != null) {
                    ChatFragmentNew.this.replyField.post(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.47.1
                        @Override // java.lang.Runnable
                        public void run() {
                            ChatFragmentNew.this.refreshWordCount();
                            if (!ChatServiceController.isInCountryOrAllianceChannel() || ChatFragmentNew.this.replyField == null) {
                                return;
                            }
                            String unused = ChatFragmentNew.currentInputText = ChatFragmentNew.this.replyField.getText().toString();
                            int unused2 = ChatFragmentNew.currentCursorPos = ChatFragmentNew.this.replyField.getSelectionEnd();
                            CopyOnWriteArrayList curInputAtContent = ChatFragmentNew.this.getCurInputAtContent();
                            if (ChatFragmentNew.currentCursorPos <= ChatFragmentNew.beforeCursorPos || ChatFragmentNew.currentInputText.length() <= ChatFragmentNew.currentCursorPos || curInputAtContent == null) {
                                return;
                            }
                            for (int i2 = 0; i2 < curInputAtContent.size(); i2++) {
                                InputAtContent inputAtContent = (InputAtContent) curInputAtContent.get(i2);
                                if (inputAtContent != null && inputAtContent.getStartPos() > ChatFragmentNew.beforeCursorPos) {
                                    inputAtContent.setStartPos((inputAtContent.getStartPos() + ChatFragmentNew.currentCursorPos) - ChatFragmentNew.beforeCursorPos);
                                }
                            }
                        }
                    });
                }
            }

            @Override // android.text.TextWatcher
            public void beforeTextChanged(CharSequence charSequence, int i2, int i3, int i4) {
                int unused = ChatFragmentNew.beforeCursorPos = ChatFragmentNew.this.replyField.getSelectionEnd();
            }

            @Override // android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i2, int i3, int i4) {
                ChatFragmentNew.this.refreshSendButton();
            }
        };
        this.textChangedListener = textWatcher;
        this.replyField.addTextChangedListener(textWatcher);
        showMessageBox();
        this.horn_checkbox.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.48
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                ChatFragmentNew.this.refreshBottomUI(z);
                if (z) {
                    ConfigManager.isHornBtnEnable = true;
                } else {
                    ConfigManager.isHornBtnEnable = false;
                }
            }
        });
        this.onGlobalLayoutListener = new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.49
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() throws Throwable {
                ChatFragmentNew.this.checkFirstGlobalLayout();
                ChatFragmentNew.this.adjustHeight();
            }
        };
        this.messagesListFrameLayout.getViewTreeObserver().addOnGlobalLayoutListener(this.onGlobalLayoutListener);
        ((ChatActivity) getActivity()).fragment = this;
        if (!this.lazyLoading) {
            refreshToolTip();
            refreshHasMoreData(getCurrentChannel());
        }
        MsgItem nextText = ScrollTextManager.getInstance().getNextText(ChatServiceController.getCurrentChannelType());
        if (nextText != null) {
            showHornScrollText(nextText);
        } else {
            this.horn_scroll_layout.setVisibility(8);
            this.battle_horn_scroll_layout.setVisibility(8);
        }
        initSensorListener();
    }

    /* JADX INFO: renamed from: com.elex.chatservice.view.ChatFragmentNew$34, reason: invalid class name */
    class AnonymousClass34 implements View.OnTouchListener {
        AnonymousClass34() {
        }

        @Override // android.view.View.OnTouchListener
        public boolean onTouch(View view, MotionEvent motionEvent) {
            if (motionEvent.getAction() == 0) {
                ChatFragmentNew.this.hideEmojPanel();
                if (!PermissionManager.getInstance().checkXMRecordPermission()) {
                    return false;
                }
                ChatFragmentNew.this.recordBtnUp = false;
                new Timer(ThreadFactoryUtils.timerName("ChatFragmentNew-VoiceRecord")).schedule(new TimerTask() { // from class: com.elex.chatservice.view.ChatFragmentNew.34.1
                    @Override // java.util.TimerTask, java.lang.Runnable
                    public void run() {
                        SDKLog.d(ChatFragmentNew.TAG, "voice_rec_button_layout onTouch ACTION_DOWN");
                        if (ChatFragmentNew.this.activity != null) {
                            ChatFragmentNew.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.34.1.1
                                @Override // java.lang.Runnable
                                public void run() {
                                    if (ChatFragmentNew.this.recordBtnUp) {
                                        return;
                                    }
                                    ChatFragmentNew.this.startedDraggingX = -1.0f;
                                    ChatFragmentNew.this.gotoLastLine();
                                    ChatFragmentNew.this.startRecordTimer();
                                    if (!ChatFragmentNew.this.recordingAudio) {
                                        ChatFragmentNew.this.recordingAudio = true;
                                        ChatFragmentNew.this.updateAudioRecordIntefrace();
                                    }
                                    ChatFragmentNew.this.updateAudioRecordIntefrace();
                                    ChatFragmentNew.this.voice_rec_button_layout.getParent().requestDisallowInterceptTouchEvent(true);
                                }
                            });
                        }
                    }
                }, 300L);
            } else if (motionEvent.getAction() == 1 || motionEvent.getAction() == 3) {
                ChatFragmentNew.this.recordBtnUp = true;
                ChatFragmentNew.this.startedDraggingX = -1.0f;
                if (ChatFragmentNew.this.recordingAudio) {
                    ChatFragmentNew.this.stopRecordTimer();
                }
                ChatFragmentNew.this.exitRecordingUI();
            } else if (motionEvent.getAction() == 2 && ChatFragmentNew.this.recordingAudio) {
                float x = motionEvent.getX();
                if (x < (-ChatFragmentNew.this.distCanMove)) {
                    if (ChatFragmentNew.this.recordingAudio) {
                        LogUtil.trackPageView("Audio-cancelRecord");
                        ChatFragmentNew.this.stopRecordTimer();
                    }
                    ChatFragmentNew.this.exitRecordingUI();
                }
                float x2 = x + ViewProxy.getX(ChatFragmentNew.this.voice_rec_button_layout);
                FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) ChatFragmentNew.this.slideLayout.getLayoutParams();
                if (ChatFragmentNew.this.startedDraggingX != -1.0f) {
                    float f = x2 - ChatFragmentNew.this.startedDraggingX;
                    ViewProxy.setTranslationX(ChatFragmentNew.this.recordCircle, f);
                    layoutParams.leftMargin = AndroidUtilities.dp(30.0f) + ((int) f);
                    ChatFragmentNew.this.slideLayout.setLayoutParams(layoutParams);
                    float f2 = (f / ChatFragmentNew.this.distCanMove) + 1.0f;
                    if (f2 > 1.0f) {
                        f2 = 1.0f;
                    } else if (f2 < 0.0f) {
                        f2 = 0.0f;
                    }
                    ViewProxy.setAlpha(ChatFragmentNew.this.slideLayout, f2);
                }
                if (x2 <= ViewProxy.getX(ChatFragmentNew.this.slideLayout) + ChatFragmentNew.this.slideLayout.getWidth() + AndroidUtilities.dp(30.0f) && ChatFragmentNew.this.startedDraggingX == -1.0f) {
                    ChatFragmentNew.this.startedDraggingX = x2;
                    ChatFragmentNew.this.distCanMove = ((r0.recordPanel.getMeasuredWidth() - ChatFragmentNew.this.slideLayout.getMeasuredWidth()) - AndroidUtilities.dp(48.0f)) / 2.0f;
                    if (ChatFragmentNew.this.distCanMove <= 0.0f) {
                        ChatFragmentNew.this.distCanMove = AndroidUtilities.dp(80.0f);
                    } else if (ChatFragmentNew.this.distCanMove > AndroidUtilities.dp(80.0f)) {
                        ChatFragmentNew.this.distCanMove = AndroidUtilities.dp(80.0f);
                    }
                }
                if (layoutParams.leftMargin > AndroidUtilities.dp(30.0f)) {
                    layoutParams.leftMargin = AndroidUtilities.dp(30.0f);
                    ViewProxy.setTranslationX(ChatFragmentNew.this.recordCircle, 0.0f);
                    ChatFragmentNew.this.slideLayout.setLayoutParams(layoutParams);
                    ViewProxy.setAlpha(ChatFragmentNew.this.slideLayout, 1.0f);
                    ChatFragmentNew.this.startedDraggingX = -1.0f;
                }
            }
            view.onTouchEvent(motionEvent);
            return true;
        }
    }

    private void refreshCrossServiceAllianceSetting(ChannelView channelView) {
        if (channelView == null) {
            this.alliance_communication_layout.setVisibility(8);
        } else {
            refreshCrossServiceAllianceSetting(channelView.chatChannel);
        }
    }

    private void refreshCrossServiceAllianceSetting(final ChatChannel chatChannel) {
        if (isShowCrossServiceAllianceSetting(chatChannel)) {
            this.alliance_communication_layout.setVisibility(0);
            String creatorName = CrossServiceChatHelper.getCreatorName(chatChannel);
            SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(creatorName);
            spannableStringBuilder.setSpan(new ForegroundColorSpan(Color.parseColor("#ff7200")), 0, creatorName.length(), 33);
            spannableStringBuilder.append((CharSequence) LanguageManager.getLangByKey(LanguageKeys.JOIN_CROSS_SERVICE_GROUP));
            this.alliance_join_name.setText(spannableStringBuilder);
            this.alliance_join_setting.getPaint().setFlags(8);
            this.alliance_join_setting.getPaint().setAntiAlias(true);
            this.alliance_join_setting.setText(LanguageManager.getLangByKey(LanguageKeys.CROSSER_SERVICE_DEAL));
            this.alliance_join_setting.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.50
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    String allianceId = CrossServiceChatHelper.getAllianceId(chatChannel);
                    FragmentActivity activity = ChatFragmentNew.this.getActivity();
                    CrossServiceChatManager.getInstance();
                    CrossServiceChatManager.showCrossServiceSetting(activity, allianceId);
                }
            });
            return;
        }
        this.alliance_communication_layout.setVisibility(8);
    }

    private boolean isShowCrossServiceAllianceSetting(ChatChannel chatChannel) {
        if (chatChannel != null && CrossServiceChatHelper.isCrossServiceGroup(chatChannel)) {
            String crossServiceCreator = CrossServiceChatHelper.getCrossServiceCreator(chatChannel);
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            if (!TextUtils.isEmpty(crossServiceCreator) && !crossServiceCreator.equals(currentUserId)) {
                return true;
            }
        }
        return false;
    }

    public void notifyCustomChannelDataSetChanged() {
        CustomExpandableListAdapter customExpandableListAdapter = this.customChannelListAdapter;
        if (customExpandableListAdapter != null) {
            customExpandableListAdapter.notifyDataSetChanged();
        }
    }

    public void notifyAllianceMemberChanged() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        if (this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.51
                @Override // java.lang.Runnable
                public void run() {
                    ChatFragmentNew.this.initAtAdapter(UserManager.getInstance().getAllianceAtMemberList(), 1);
                    if (ChatFragmentNew.this.replyField == null || !ChatServiceController.isInAllianceOrSysAllianceChannel()) {
                        return;
                    }
                    ChatFragmentNew.this.replyField.setAdapter(ChatFragmentNew.this.allianceAutoCompleteAdapter);
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshDragonJoinStatus() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        if (WebSocketManager.isInDragonObserverRoom()) {
            this.battle_field_tip_layout.setVisibility(8);
            if (this.currentTab == 6) {
                this.relativeLayout1.setVisibility(0);
                return;
            }
            return;
        }
        if (WebSocketManager.joinDragonObserverRooming()) {
            this.battle_field_btn.setVisibility(8);
            this.battle_field_tip_text.setText(LanguageManager.getLangByKey(LanguageKeys.DRAGON_OBSERVER_JOIN_TIP));
        } else if (WebSocketManager.joinDragonObserverRoomFailed()) {
            this.battle_field_btn.setVisibility(0);
            this.battle_field_btn.setText(LanguageManager.getLangByKey(LanguageKeys.DRAGON_OBSERVER_JOIN_TIP_BTN));
            this.battle_field_btn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.52
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    WebSocketManager.getInstance().joinDragonObserverRoom();
                    ChatFragmentNew.this.refreshDragonJoinStatus();
                }
            });
            this.battle_field_tip_text.setText(LanguageManager.getLangByKey(LanguageKeys.DRAGON_OBSERVER_JOIN_FAILED_TIP));
        }
    }

    public void refreshDrgonObserverChannelView() {
        List<ChannelView> list;
        if (this.activity == null || !ChatServiceController.isInChat() || (list = this.channelViews) == null || list.size() != 6) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.53
            @Override // java.lang.Runnable
            public void run() {
                ChannelView channelView = (ChannelView) ChatFragmentNew.this.channelViews.get(5);
                if (channelView == null) {
                    return;
                }
                channelView.tab = 6;
                List arrayList = null;
                ChatChannel battleFieldChannel = ChatServiceController.getInstance().needShowBattleFieldChannel() ? ChannelManager.getInstance().getBattleFieldChannel() : null;
                if (battleFieldChannel != null) {
                    if (!battleFieldChannel.hasInitLoaded()) {
                        battleFieldChannel.loadMoreMsg();
                    }
                    battleFieldChannel.clearFirstNewMsg();
                    battleFieldChannel.setChannelView(channelView);
                    channelView.setVisibility(0);
                }
                channelView.chatChannel = battleFieldChannel;
                channelView.channelType = 7;
                channelView.tab = 6;
                if (channelView.chatChannel != null) {
                    arrayList = channelView.chatChannel.msgList;
                    channelView.setVisibility(0);
                } else {
                    channelView.setVisibility(8);
                }
                if (arrayList == null) {
                    arrayList = new ArrayList();
                }
                if (arrayList != null) {
                    channelView.setMessagesAdapter(new MessagesAdapter(ChatFragmentNew.this.activity, arrayList));
                }
                if (channelView.messagesListView != null) {
                    channelView.messagesListView.setAdapter((ListAdapter) channelView.getMessagesAdapter());
                }
                if (channelView.chatChannel != null && channelView.chatChannel.lastPosition.x != -1 && ChatFragmentNew.rememberPosition) {
                    channelView.messagesListView.setSelectionFromTop(channelView.chatChannel.lastPosition.x, channelView.chatChannel.lastPosition.y);
                } else if (channelView.getMessagesAdapter() != null) {
                    channelView.messagesListView.setSelection(channelView.getMessagesAdapter().getCount() - 1);
                }
            }
        });
    }

    public void refreshDragonObserverJoinStatus() {
        if (ChatServiceController.dragonObserverEnable && this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.54
                @Override // java.lang.Runnable
                public void run() {
                    ChatFragmentNew.this.refreshDragonJoinStatus();
                }
            });
        }
    }

    public void showHornScrollText(MsgItem msgItem) {
        if (MaskWordManager.isMaskWord(msgItem) || MaskWordManager.isCountryFilter(msgItem)) {
            return;
        }
        if (msgItem.isHornMessage() || msgItem.isStealFailedMessage() || CommonMessageHelper.isCommonHorn(msgItem)) {
            if (ChatServiceController.getCurrentChannelType() != 0 && ChatServiceController.getCurrentChannelType() != 7) {
                showHornScrollLayout(msgItem, false, false);
                return;
            }
            if (ChatServiceController.getCurrentChannelType() == 0) {
                if (msgItem.channelType == 0) {
                    this.hornTextHidden = false;
                    showHornScrollLayout(msgItem, true, false);
                    return;
                } else {
                    if (msgItem.canEnterScrollTextQueue()) {
                        ScrollTextManager.getInstance().clear(msgItem.channelType);
                        ScrollTextManager.getInstance().push(msgItem, msgItem.channelType);
                        return;
                    }
                    return;
                }
            }
            if (ChatServiceController.getCurrentChannelType() == 7) {
                if (msgItem.channelType == 7) {
                    this.battleHornTextHidden = false;
                    showHornScrollLayout(msgItem, false, true);
                } else if (msgItem.canEnterScrollTextQueue()) {
                    ScrollTextManager.getInstance().clear(msgItem.channelType);
                    ScrollTextManager.getInstance().push(msgItem, msgItem.channelType);
                }
            }
        }
    }

    private void showHornScrollLayout(MsgItem msgItem, boolean z, boolean z2) {
        RelativeLayout relativeLayout = this.horn_scroll_layout;
        if (relativeLayout != null) {
            if (z) {
                if (relativeLayout.getVisibility() != 0) {
                    this.horn_scroll_layout.setVisibility(0);
                }
                ScrollTextManager.getInstance().showScrollText(msgItem, this.horn_scroll_text, this.horn_name, this.horn_scroll_layout, 0);
            } else if (!z && relativeLayout.getVisibility() != 8) {
                this.horn_scroll_layout.setVisibility(8);
            }
        }
        RelativeLayout relativeLayout2 = this.battle_horn_scroll_layout;
        if (relativeLayout2 != null) {
            if (z2) {
                if (relativeLayout2.getVisibility() != 0) {
                    this.battle_horn_scroll_layout.setVisibility(0);
                }
                ScrollTextManager.getInstance().showScrollText(msgItem, this.battle_horn_scroll_text, this.battle_horn_name, this.battle_horn_scroll_layout, 7);
            } else {
                if (z2 || relativeLayout2.getVisibility() == 8) {
                    return;
                }
                this.battle_horn_scroll_layout.setVisibility(8);
            }
        }
    }

    private void refreshCustomChannelName(ChatChannel chatChannel) {
        if (chatChannel == null) {
            if (this.custom_channel_setting_layout.getVisibility() != 8) {
                this.custom_channel_setting_layout.setVisibility(8);
            }
        } else {
            if (this.custom_channel_setting_layout.getVisibility() != 0) {
                this.custom_channel_setting_layout.setVisibility(0);
            }
            if (chatChannel.channelType == 2) {
                String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
                if (StringUtils.isNotEmpty(actualUidFromChannelId) && StringUtils.isNumeric(actualUidFromChannelId)) {
                    UserManager.checkUser(actualUidFromChannelId, "", 0);
                    UserInfo user = UserManager.getInstance().getUser(actualUidFromChannelId);
                    if (user != null && StringUtils.isNotEmpty(user.userName)) {
                        actualUidFromChannelId = user.userName;
                    } else if (StringUtils.isNotEmpty(chatChannel.customName)) {
                        actualUidFromChannelId = chatChannel.customName;
                    }
                    if (StringUtils.isNotEmpty(actualUidFromChannelId)) {
                        if (chatChannel.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
                            actualUidFromChannelId = actualUidFromChannelId + "(MOD)";
                        } else if (chatChannel.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
                            actualUidFromChannelId = actualUidFromChannelId + "(" + LanguageManager.getLangByKey(LanguageKeys.MAIL_NAME_DRIFTING_BOTTLE) + ")";
                        }
                    }
                    this.custom_channel_name.setText(actualUidFromChannelId);
                } else if (StringUtils.isNotEmpty(chatChannel.customName)) {
                    this.custom_channel_name.setText(chatChannel.customName);
                } else {
                    this.custom_channel_name.setText(chatChannel.channelID);
                }
            } else if (chatChannel.channelType == 3 || ChannelUtils.isRandomChat(chatChannel.channelType)) {
                if (StringUtils.isNotEmpty(chatChannel.customName)) {
                    this.custom_channel_name.setText(chatChannel.customName);
                } else {
                    this.custom_channel_name.setText(chatChannel.channelID);
                }
            } else if (chatChannel.channelType == 11) {
                this.custom_channel_name.setText(chatChannel.getCustomName());
            }
        }
        refreshCrossServiceAllianceSetting(chatChannel);
    }

    private void refreshSettingCustomChannelName(ChatChannel chatChannel) {
        this.custom_mod_image.setVisibility(8);
        if (chatChannel == null) {
            if (this.customChannelName.getVisibility() != 4) {
                this.customChannelName.setVisibility(4);
                return;
            }
            return;
        }
        if (this.customChannelName.getVisibility() != 0) {
            this.customChannelName.setVisibility(0);
        }
        if (chatChannel.channelType == 2) {
            String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
            if (StringUtils.isNotEmpty(actualUidFromChannelId) && StringUtils.isNumeric(actualUidFromChannelId)) {
                UserManager.checkUser(actualUidFromChannelId, "", 0);
                UserInfo user = UserManager.getInstance().getUser(actualUidFromChannelId);
                if (user != null && StringUtils.isNotEmpty(user.userName)) {
                    actualUidFromChannelId = user.userName;
                    if (StringUtils.isNotEmpty(user.asn)) {
                        actualUidFromChannelId = "(" + user.asn + ")" + actualUidFromChannelId;
                    }
                } else if (StringUtils.isNotEmpty(chatChannel.customName)) {
                    actualUidFromChannelId = chatChannel.customName;
                }
                if (StringUtils.isNotEmpty(actualUidFromChannelId) && chatChannel.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
                    this.custom_mod_image.setVisibility(8);
                }
                this.customChannelName.setText(actualUidFromChannelId);
                return;
            }
            if (StringUtils.isNotEmpty(chatChannel.customName)) {
                this.customChannelName.setText(chatChannel.customName);
                return;
            } else {
                this.customChannelName.setText(actualUidFromChannelId);
                return;
            }
        }
        if (chatChannel.channelType == 3 || ChannelUtils.isRandomChat(chatChannel.channelType)) {
            if (StringUtils.isNotEmpty(chatChannel.customName)) {
                this.customChannelName.setText(chatChannel.customName);
                return;
            } else {
                this.customChannelName.setText(chatChannel.channelID);
                return;
            }
        }
        if (chatChannel.channelType == 11) {
            this.customChannelName.setText(chatChannel.getCustomName());
        }
    }

    public void hideHornScrollText() {
        if (ChatServiceController.getCurrentChannelType() == 0) {
            ScrollTextManager.getInstance().shutDownScrollText(this.horn_scroll_text, ChatServiceController.getCurrentChannelType());
        } else if (ChatServiceController.getCurrentChannelType() == 7) {
            ScrollTextManager.getInstance().shutDownScrollText(this.battle_horn_scroll_text, ChatServiceController.getCurrentChannelType());
        }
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
        int i;
        this.channelViews = new ArrayList();
        if (ChatServiceController.isInChat()) {
            LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
            if (localConfig != null) {
                if (StringUtils.isNotEmpty(localConfig.randomChannelId)) {
                    if (localConfig.randomChatMode == 1) {
                        this.customChannelType = 13;
                        this.customChannelId = localConfig.randomChannelId;
                    } else if (localConfig.randomChatMode == 2) {
                        this.customChannelType = 12;
                        this.customChannelId = localConfig.randomChannelId;
                    }
                } else {
                    this.customChannelType = localConfig.getCustomChannelType();
                    this.customChannelId = localConfig.getCustomChannelId();
                }
            }
            int i2 = ChatServiceController.getInstance().needCrossServerBattleChat() ? 6 : 5;
            for (int i3 = 0; i3 < i2; i3++) {
                ChannelView channelView = new ChannelView();
                channelView.tab = i3;
                if (i3 == 2) {
                    SDKLog.d(TAG, "customChannelType:" + this.customChannelType + "  customChannelId:" + this.customChannelId);
                    if (ChannelManager.isUserChannelType(this.customChannelType) && StringUtils.isNotEmpty(this.customChannelId)) {
                        channel = ChannelManager.getInstance().getChannel(this.customChannelType, this.customChannelId);
                    }
                    channelView.channelType = 6;
                } else if (i3 == 5) {
                    channel = ChatServiceController.getInstance().needShowBattleFieldChannel() ? ChannelManager.getInstance().getBattleFieldChannel() : null;
                    channelView.channelType = 7;
                    channelView.tab = 6;
                } else if (i3 == 3) {
                    ChatChannel allianceSysChannel = ChannelManager.getInstance().getAllianceSysChannel();
                    channelView.channelType = 8;
                    channelView.tab = 4;
                    channel = allianceSysChannel;
                } else if (i3 == 4) {
                    channel = ChannelManager.getInstance().getCountrySysChannel();
                    channelView.channelType = 10;
                    channelView.tab = 5;
                } else {
                    channel = ChannelManager.getInstance().getChannel(i3);
                    channelView.channelType = i3;
                }
                if (channel != null) {
                    if (!channel.hasInitLoaded()) {
                        channel.loadMoreMsg();
                    }
                    SDKLog.d(TAG, "i:" + i3 + "  chatChannel.channelId:" + channel.channelID + "  chatChannel.msgList:" + channel.msgList.size());
                    channel.clearFirstNewMsg();
                    channel.setChannelView(channelView);
                    if (i3 == 2) {
                        if (channel.isModChannel()) {
                            i = 23;
                        } else {
                            i = channel.isDriftingBottleChannel() ? 44 : 1;
                        }
                        ServiceInterface.setMailInfo(channel.channelID, channel.latestId, channel.getCustomName(), i);
                    }
                }
                channelView.chatChannel = channel;
                this.channelViews.add(channelView);
            }
            return;
        }
        if (ChatServiceController.isInMailDialog()) {
            ChannelView channelView2 = new ChannelView();
            channelView2.tab = 3;
            int currentChannelType = ChatServiceController.getCurrentChannelType();
            if (currentChannelType == 2 || currentChannelType == 3 || currentChannelType == 11) {
                ChatChannel channel = ChannelManager.getInstance().getChannel(currentChannelType);
                if (channel != null) {
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "chatChannel.channelID", channel.channelID);
                    channel.clearFirstNewMsg();
                    channel.setChannelView(channelView2);
                }
                channelView2.channelType = currentChannelType;
                channelView2.chatChannel = channel;
                if (channelView2.chatChannel != null && channelView2.chatChannel.msgList != null) {
                    dealMsgList(channelView2.chatChannel.msgList);
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "channelView.chatChannel.msgList size", Integer.valueOf(channelView2.chatChannel.msgList.size()));
                }
            }
            this.channelViews.add(channelView2);
        }
    }

    private void dealMsgList(List<MsgItem> list) {
        UserInfo user;
        if (list == null || list.isEmpty()) {
            return;
        }
        CopyOnWriteArrayList copyOnWriteArrayList = new CopyOnWriteArrayList();
        for (MsgItem msgItem : list) {
            if (msgItem != null && (user = msgItem.getUser()) != null && user.isAccountDestroy()) {
                copyOnWriteArrayList.add(msgItem);
            }
        }
        if (copyOnWriteArrayList.isEmpty()) {
            return;
        }
        list.removeAll(copyOnWriteArrayList);
    }

    public ChannelView getChannelView(int i) {
        List<ChannelView> list = this.channelViews;
        if (list == null || i < 0 || i >= list.size()) {
            return null;
        }
        return this.channelViews.get(i);
    }

    public void setChannelViewIndex(int i) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "set current channelView index", Integer.valueOf(i));
        if (i < 0 || i >= this.channelViews.size()) {
            return;
        }
        this.currentChannelViewIndex = i;
        ChannelView currentChannelView = getCurrentChannelView();
        if (currentChannelView != null) {
            refreshHasMoreData(currentChannelView);
        }
    }

    public ChannelView getCurrentChannelView() {
        int i;
        try {
            List<ChannelView> list = this.channelViews;
            if (list != null && (i = this.currentChannelViewIndex) >= 0 && i < list.size()) {
                return this.channelViews.get(this.currentChannelViewIndex);
            }
        } catch (Exception unused) {
        }
        return null;
    }

    public ChannelView getCountryChannelView() {
        try {
            if (ChatServiceController.getCurrentChannelType() == 0) {
                return this.channelViews.get(0);
            }
        } catch (Exception unused) {
        }
        return null;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showCustomChannelSetting() {
        ChannelView channelView;
        this.custom_setting_layout.setVisibility(0);
        this.activity.hideSoftKeyBoard();
        hideEmojPanel();
        this.replyField.clearFocus();
        this.isSettingCustomChannel = true;
        this.relativeLayout1.setVisibility(8);
        this.random_chat_destory_tip_layout.setVisibility(8);
        WebSocketManager.getInstance().setRandomChatRoomDestoryed(false);
        this.custom_settting_btn_layout.setVisibility(0);
        List<ChannelView> list = this.channelViews;
        if (list == null || list.size() < 3 || (channelView = this.channelViews.get(2)) == null) {
            return;
        }
        refreshCustomChannelImage(channelView.chatChannel);
        CustomExpandableListAdapter customExpandableListAdapter = this.customChannelListAdapter;
        if (customExpandableListAdapter != null) {
            customExpandableListAdapter.notifyDataSetWithSort();
        }
    }

    public void hideCustomChannelSetting(boolean z) {
        List<ChatChannel> list;
        this.custom_setting_layout.setVisibility(8);
        List<ChatChannel> list2 = this.friendList;
        boolean z2 = (list2 != null && list2.size() > 0) || ((list = this.chatroomChannelList) != null && list.size() > 0);
        this.custom_chat_tip_layout.setVisibility((getCurrentChannel().tab != 2 || WebSocketManager.getInstance().isJoiningRandomRoom() || !StringUtils.isEmpty(this.customChannelId) || (!z2 && (z2 || ChatServiceController.randomChatEnable))) ? 8 : 0);
        this.random_chat_tip_layout.setVisibility((getCurrentChannel().tab == 2 && !WebSocketManager.getInstance().isJoiningRandomRoom() && StringUtils.isEmpty(this.customChannelId) && !z2 && ChatServiceController.randomChatEnable) ? 0 : 8);
        this.isSettingCustomChannel = false;
        if (StringUtils.isEmpty(this.customChannelId)) {
            this.relativeLayout1.setVisibility(8);
        } else {
            this.relativeLayout1.setVisibility(0);
        }
        this.custom_settting_btn_layout.setVisibility(8);
        if (z) {
            this.custom_channel_setting_layout.setVisibility(StringUtils.isNotEmpty(this.customChannelId) ? 0 : 8);
        }
        this.horn_scroll_layout.setVisibility(8);
        this.battle_horn_scroll_layout.setVisibility(8);
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment
    protected void renderList() throws Throwable {
        if (this.channelViews == null) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        for (int i = 0; i < this.channelViews.size(); i++) {
            ChannelView channelView = this.channelViews.get(i);
            if (channelView != null) {
                List<MsgItem> arrayList = channelView.chatChannel != null ? channelView.chatChannel.msgList : null;
                if (arrayList == null) {
                    arrayList = new ArrayList<>();
                }
                if (arrayList != null) {
                    dealMsgList(arrayList);
                    if (channelView.chatChannel != null) {
                        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelView.chatChannel channelID:", channelView.chatChannel.channelID);
                    }
                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "msgList size", Integer.valueOf(arrayList.size()));
                    channelView.setMessagesAdapter(new MessagesAdapter(this.activity, arrayList));
                }
                if (i == 3) {
                    this.alliance_sys_msg_listview.setAdapter((ListAdapter) channelView.getMessagesAdapter());
                    channelView.pullDownToLoadListView = this.alliance_sys_list;
                    channelView.messagesListView = this.alliance_sys_msg_listview;
                } else if (i == 4) {
                    this.country_sys_msg_listview.setAdapter((ListAdapter) channelView.getMessagesAdapter());
                    channelView.pullDownToLoadListView = this.country_sys_list;
                    channelView.messagesListView = this.country_sys_msg_listview;
                } else {
                    PullDownToLoadMoreView pullDownToLoadMoreView = new PullDownToLoadMoreView(this.activity);
                    pullDownToLoadMoreView.setLayoutParams(new ViewGroup.LayoutParams(-1, -1));
                    pullDownToLoadMoreView.setTopViewInitialize(true);
                    pullDownToLoadMoreView.setAllowPullDownRefersh(false);
                    pullDownToLoadMoreView.setBottomViewWithoutScroll(false);
                    pullDownToLoadMoreView.setListViewLoadListener(this.mListViewLoadListener);
                    pullDownToLoadMoreView.setListViewTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.55
                        @Override // android.view.View.OnTouchListener
                        public boolean onTouch(View view, MotionEvent motionEvent) {
                            ChatFragmentNew.this.onContentAreaTouched();
                            return false;
                        }
                    });
                    ListView listView = new ListView(this.activity);
                    listView.setLayoutParams(new ViewGroup.LayoutParams(-1, -1));
                    listView.setVerticalFadingEdgeEnabled(false);
                    listView.setCacheColorHint(0);
                    listView.setDivider(null);
                    listView.setAdapter((ListAdapter) channelView.getMessagesAdapter());
                    listView.setOnScrollListener(this.mOnScrollListener);
                    listView.setTranscriptMode(0);
                    listView.setKeepScreenOn(true);
                    pullDownToLoadMoreView.addView(listView);
                    channelView.pullDownToLoadListView = pullDownToLoadMoreView;
                    channelView.messagesListView = listView;
                    LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "i", Integer.valueOf(i));
                    if (i == 1) {
                        if (ChatServiceController.allianceSysChannelEnable) {
                            this.alliance_msg_layout.removeAllViews();
                            this.alliance_msg_layout.addView(pullDownToLoadMoreView);
                        } else {
                            this.messagesListFrameLayout.addView(pullDownToLoadMoreView);
                        }
                    } else if (i == 0 && ChatServiceController.isInChat()) {
                        if (ChatServiceController.countrySysChannelEnable) {
                            this.country_msg_layout.removeAllViews();
                            this.country_msg_layout.addView(pullDownToLoadMoreView);
                        } else {
                            this.messagesListFrameLayout.addView(pullDownToLoadMoreView);
                        }
                    } else {
                        SDKLog.d(TAG, "messagesListFrameLayout.addView(pullDownToLoadListView)");
                        this.messagesListFrameLayout.addView(pullDownToLoadMoreView);
                    }
                }
                if (channelView.chatChannel != null && channelView.chatChannel.lastPosition.x != -1 && rememberPosition) {
                    channelView.messagesListView.setSelectionFromTop(channelView.chatChannel.lastPosition.x, channelView.chatChannel.lastPosition.y);
                } else if (channelView.getMessagesAdapter() != null) {
                    channelView.messagesListView.setSelection(channelView.getMessagesAdapter().getCount() - 1);
                }
            }
        }
        if (this.lazyLoading) {
            SDKLog.d(TAG, "lazyLoading refreshTab");
            refreshTab();
            this.lazyLoading = false;
        }
        this.activity.hideProgressBar();
    }

    protected void refreshTab() throws Throwable {
        if (ChatServiceController.getCurrentChannelType() == 1) {
            showTab(1);
        } else if (ChatServiceController.getCurrentChannelType() == 0 || ChatServiceController.getCurrentChannelType() == 7) {
            if (ChatServiceController.getInstance().needCrossServerBattleChat()) {
                showTab(6);
                this.countryExchangeFlag = 1;
            } else {
                showTab(0);
                this.countryExchangeFlag = 0;
            }
        } else if (ChatServiceController.getCurrentChannelType() == 6) {
            showTab(2);
        } else if (ChatServiceController.isInMailDialog()) {
            showTab(3);
        }
        refreshWordCount();
    }

    public void showNewSystemAnimation() {
        if (this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.56
                @Override // java.lang.Runnable
                public void run() {
                    SDKLog.d(ChatFragmentNew.TAG, "showNewSystemAnimation");
                    ChatFragmentNew.this.country_sys_top_icon.setImageResource(R.drawable.new_system_tip_anim);
                    ChatFragmentNew.this.startNewSystemAnimation();
                }
            });
        }
    }

    public void hideNewSystemAnimation() {
        if (this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.57
                @Override // java.lang.Runnable
                public void run() {
                    SDKLog.d(ChatFragmentNew.TAG, "hideNewSystemAnimation");
                    ChatFragmentNew.this.stopNewSystemAnimation();
                    ChatFragmentNew.this.country_sys_top_icon.setImageResource(R.drawable.alliance_sys_top_btn);
                }
            });
        }
    }

    public void startNewSystemAnimation() {
        SDKLog.d(TAG, "startNewSystemAnimation 0");
        Drawable drawable = this.country_sys_top_icon.getDrawable();
        if (drawable == null || !(drawable instanceof AnimationDrawable)) {
            return;
        }
        SDKLog.d(TAG, "startNewSystemAnimation 2");
        AnimationDrawable animationDrawable = (AnimationDrawable) this.country_sys_top_icon.getDrawable();
        this.sys_new_tip_animation = animationDrawable;
        if (animationDrawable == null || animationDrawable.isRunning()) {
            return;
        }
        this.sys_new_tip_animation.start();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public CopyOnWriteArrayList<InputAtContent> getCurInputAtContent() {
        if (ChatServiceController.isInCountryOrSysCountryChannel()) {
            if (this.countryInputAtList == null) {
                this.countryInputAtList = new CopyOnWriteArrayList<>();
            }
            return this.countryInputAtList;
        }
        if (!ChatServiceController.isInAllianceOrSysAllianceChannel()) {
            return null;
        }
        if (this.allianceInputAtList == null) {
            this.allianceInputAtList = new CopyOnWriteArrayList<>();
        }
        return this.allianceInputAtList;
    }

    public void stopNewSystemAnimation() {
        SDKLog.d(TAG, "stopNewSystemAnimation 0");
        Drawable drawable = this.country_sys_top_icon.getDrawable();
        if (drawable == null || !(drawable instanceof AnimationDrawable)) {
            return;
        }
        SDKLog.d(TAG, "stopNewSystemAnimation 2");
        AnimationDrawable animationDrawable = (AnimationDrawable) this.country_sys_top_icon.getDrawable();
        this.sys_new_tip_animation = animationDrawable;
        if (animationDrawable == null || !animationDrawable.isRunning()) {
            return;
        }
        this.sys_new_tip_animation.stop();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void initAtAdapter(List<UserInfo> list, int i) {
        FilteredArrayAdapter<UserInfo> filteredArrayAdapter = new FilteredArrayAdapter<UserInfo>(this.activity, R.layout.cs__autocomplete_item, list) { // from class: com.elex.chatservice.view.ChatFragmentNew.58
            /* JADX INFO: Access modifiers changed from: protected */
            @Override // com.elex.chatservice.view.FilteredArrayAdapter
            public boolean isFilterCondition(UserInfo userInfo, String str) {
                if (ChatServiceController.isInCountryOrAllianceChannel() && userInfo != null && !userInfo.uid.equals(UserManager.getInstance().getCurrentUserId()) && (StringUtils.isNotEmpty(userInfo.userName) || userInfo.isNpc())) {
                    CopyOnWriteArrayList<InputAtContent> curInputAtContent = ChatFragmentNew.this.getCurInputAtContent();
                    if (curInputAtContent != null) {
                        for (InputAtContent inputAtContent : curInputAtContent) {
                            if (inputAtContent != null && StringUtils.isNotEmpty(inputAtContent.getAtNameText())) {
                                if (inputAtContent.isNpcAt() && ChatServiceController.isInCountryOrSysCountryChannel()) {
                                    if (userInfo.isNpc()) {
                                        return false;
                                    }
                                } else {
                                    if (inputAtContent.getAtNameText().equals("@" + userInfo.userName + " ")) {
                                        return false;
                                    }
                                }
                            }
                        }
                    }
                    String lowerCase = str.toLowerCase();
                    if (StringUtils.isNotEmpty(lowerCase)) {
                        if (curInputAtContent != null && curInputAtContent.size() > 0) {
                            for (InputAtContent inputAtContent2 : curInputAtContent) {
                                if (inputAtContent2 != null && StringUtils.isNotEmpty(inputAtContent2.getAtNameText())) {
                                    if (!inputAtContent2.isNpcAt()) {
                                        lowerCase = lowerCase.replaceFirst(inputAtContent2.getAtNameText(), "");
                                    } else {
                                        lowerCase = lowerCase.replaceFirst("@" + LanguageManager.getNPCName() + " ", "");
                                    }
                                }
                            }
                        }
                        if (!lowerCase.contains("@")) {
                            return false;
                        }
                        String strSubstring = lowerCase.substring(lowerCase.lastIndexOf("@"));
                        if (strSubstring.length() >= 1) {
                            if (ChatServiceController.isInCountryOrSysCountryChannel() && userInfo.isNpc()) {
                                return true;
                            }
                            String strSubstring2 = strSubstring.substring(1);
                            ArrayList arrayList = new ArrayList();
                            if (ChatServiceController.isInAllianceOrSysAllianceChannel()) {
                                List<String> currentAllianceLoadUid = UserManager.getInstance().getCurrentAllianceLoadUid();
                                Set<String> allianceMemberUids = UserManager.getInstance().getAllianceMemberUids();
                                if (allianceMemberUids != null) {
                                    for (String str2 : currentAllianceLoadUid) {
                                        if (StringUtils.isNotEmpty(str2) && allianceMemberUids.contains(str2) && !str2.equals(UserManager.getInstance().getCurrentUserId())) {
                                            arrayList.add(str2);
                                        }
                                    }
                                }
                            }
                            if (strSubstring.equals("@") && StringUtils.isNotEmpty(userInfo.userName) && !userInfo.userName.equals(userInfo.uid)) {
                                if (ChatServiceController.isInAllianceOrSysAllianceChannel()) {
                                    if (arrayList.size() > 0) {
                                        ChatFragmentNew.this.refreshAtListHighLight("");
                                        if (arrayList.contains(userInfo.uid)) {
                                            return true;
                                        }
                                    }
                                } else if (ChatServiceController.isInCountryOrSysCountryChannel()) {
                                    ChatFragmentNew.this.refreshAtListHighLight("");
                                    return true;
                                }
                            } else if (strSubstring.startsWith("@") && StringUtils.isNotEmpty(userInfo.userName) && !userInfo.userName.equals(userInfo.uid) && (userInfo.userName.contains(strSubstring2) || ((StringUtils.isNotEmpty(userInfo.getLowcaseName()) && userInfo.getLowcaseName().contains(strSubstring2)) || (StringUtils.isNotEmpty(userInfo.getUppercaseName()) && userInfo.getUppercaseName().contains(strSubstring2))))) {
                                ChatFragmentNew.this.refreshAtListHighLight(strSubstring2);
                                return true;
                            }
                        }
                    }
                }
                return false;
            }
        };
        if (i == 0) {
            this.countryAutoCompleteAdapter = filteredArrayAdapter;
        } else if (i == 1) {
            this.allianceAutoCompleteAdapter = filteredArrayAdapter;
        }
    }

    private void showAutoTranslateSettingDialog() throws Throwable {
        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
        if (!ConfigManager.isAutoTranslateEnable() || this.showed) {
            return;
        }
        if (localConfig == null || !(localConfig == null || localConfig.isAutoTranslateSettingShowed())) {
            MenuController.showAutoTranslateSettingConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_TRANSLATE_SETTING));
            if (localConfig == null) {
                localConfig = new LocalConfig();
            }
            localConfig.setAutoTranslateSettingShowed(true);
            ConfigManager.getInstance().setLocalConfig(localConfig);
            ConfigManager.getInstance().saveLocalConfig();
        }
    }

    private void showRandomSettingTipDialog() throws Throwable {
        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
        if (!ChatServiceController.randomChatEnable || this.randomTipShowed) {
            return;
        }
        if (localConfig == null || !(localConfig == null || localConfig.isRandomChatTipShowed())) {
            MenuController.showOldContentConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_RANDOM_CHAT_SETTING_TIP));
            if (localConfig == null) {
                localConfig = new LocalConfig();
            }
            localConfig.setRandomChatTipShowed(true);
            ConfigManager.getInstance().setLocalConfig(localConfig);
            ConfigManager.getInstance().saveLocalConfig();
        }
    }

    protected void onNetworkConnectionChanged() {
        if (this.voice_rec_button_layout.getVisibility() == 0) {
            return;
        }
        refreshSendButton();
    }

    private boolean isWSConnectionAvailable() {
        ChatChannel channel;
        if (ChatServiceController.getCurrentChannelType() == 6) {
            channel = ChannelManager.getInstance().getChannel(this.customChannelType, this.customChannelId);
        } else {
            channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
        }
        if (channel == null) {
            return false;
        }
        if (WebSocketManager.isRecieveFromWebSocket(channel.channelType) || WebSocketManager.isSendFromWebSocket(channel.channelType) || channel.isNearbyChannel()) {
            return ConfigManager.isWebSocketNetWorkNormal();
        }
        return true;
    }

    protected void refreshAudioButton() {
        if (!isWSConnectionAvailable()) {
            this.voice_rec_button_layout.setEnabled(false);
            CompatibleApiUtil.getInstance().setButtonAlpha(this.voice_rec_button_layout, false);
        } else {
            this.voice_rec_button_layout.setEnabled(true);
            CompatibleApiUtil.getInstance().setButtonAlpha(this.voice_rec_button_layout, true);
        }
    }

    protected void refreshSendButton() {
        if (this.replyField.getText().length() == 0 || !isWSConnectionAvailable() || !SwitchManager.isEnable(Constant.CHAT_SEND_ENABLE)) {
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
        ListView listView;
        ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
        if (channel == null) {
            return;
        }
        if (!WebSocketManager.isRecieveFromWebSocket(channel.channelType) && !channel.isNearbyChannel()) {
            if (channel.canLoadAllNew()) {
                getCurrentChannel().setLoadingStart(true);
                this.loadMoreCount = 0;
                channel.isLoadingAllNew = true;
                channel.hasLoadingAllNew = true;
                ChannelManager.getInstance().loadAllNew(channel);
                refreshToolTip();
                return;
            }
            return;
        }
        if (channel.hasAtMeMsg()) {
            getCurrentChannel().setLoadingStart(true);
            this.loadMoreCount = 0;
            channel.isLoadingEarliestAtMeMsg = true;
            int iLoadLatestAtMsg = ChannelManager.getInstance().loadLatestAtMsg(channel);
            if (iLoadLatestAtMsg != -1 && (listView = getCurrentChannel().messagesListView) != null) {
                listView.setSelectionFromTop(iLoadLatestAtMsg, 0);
            }
            channel.isLoadingEarliestAtMeMsg = false;
            refreshToolTip();
            LogUtil.trackATplayers("at_receive_click");
            return;
        }
        if (channel.wsNewMsgCount > 20) {
            channel.wsNewMsgCount = 0;
            updateListPositionForOldMsg(channel.channelType, channel.channelID, 0, false);
        }
    }

    public void refreshToolTip() {
        ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
        if (channel == null || isInMail()) {
            showToolTip(false);
        } else if (!WebSocketManager.isRecieveFromWebSocket(channel.channelType) && !channel.isNearbyChannel()) {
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
        boolean zHasAtMeMsg = chatChannel.hasAtMeMsg();
        if (chatChannel != null && (zHasAtMeMsg || chatChannel.wsNewMsgCount > 20)) {
            if (zHasAtMeMsg) {
                this.tooltipLabel.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_AT_ME));
            } else {
                if (chatChannel.wsNewMsgCount < 200) {
                    str = chatChannel.wsNewMsgCount + "";
                } else {
                    str = "200+";
                }
                this.tooltipLabel.setText(LanguageManager.getLangByKey(LanguageKeys.NEW_MESSAGE_ALERT, str));
            }
            showToolTip(true);
            return;
        }
        showToolTip(false);
    }

    public void clearInput() {
        CopyOnWriteArrayList<InputAtContent> copyOnWriteArrayList;
        CopyOnWriteArrayList<InputAtContent> copyOnWriteArrayList2;
        this.replyField.setText("");
        if (ChatServiceController.isInAllianceOrSysAllianceChannel() && (copyOnWriteArrayList2 = this.allianceInputAtList) != null) {
            copyOnWriteArrayList2.clear();
        }
        if (!ChatServiceController.isInCountryOrSysCountryChannel() || (copyOnWriteArrayList = this.countryInputAtList) == null) {
            return;
        }
        copyOnWriteArrayList.clear();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshBottomUI(boolean z) {
        String str;
        String str2;
        String str3;
        if (!z) {
            ChatServiceController.isHornItemUsed = false;
        }
        boolean z2 = z && (ChatServiceController.getCurrentChannelType() == 0 || (ChatServiceController.getCurrentChannelType() == 7 && !ChatServiceController.isEatChickenBattle())) && ConfigManager.enableChatHorn;
        this.isHornUI = z2;
        if (z2) {
            hideEmojBtn();
            str = "btn_chat_send_horn";
            str2 = "bottom_bg";
            str3 = "line_brown";
        } else {
            if (ChatServiceController.canUserEmojPanel()) {
                this.emoj_checkbox.setVisibility(0);
            }
            if (ChatServiceController.getCurrentChannelType() == 7 && !ChatServiceController.isEatChickenBattle()) {
                str = "btn_battle_chat_send";
                str2 = "battle_bottom_bg";
                str3 = "line_battle_bottom";
            } else {
                str = "btn_chat_send";
                str2 = "chuzheng_frame02";
                str3 = "line_grey02";
            }
        }
        String str4 = this.isHornUI ? "text_field_horn" : "text_field_bg2";
        this.addReply.setBackgroundResource(ResUtil.getId(this.activity, "drawable", str));
        if (this.isHornUI) {
            this.relativeLayout1.setBackgroundColor(-13468);
        } else {
            this.relativeLayout1.setBackgroundResource(ResUtil.getId(this.activity, "drawable", str2));
        }
        this.replyField.setBackgroundResource(ResUtil.getId(this.activity, "drawable", str4));
        this.imageView1.setImageResource(ResUtil.getId(this.activity, "drawable", str3));
        setMaxInputLength(this.isHornUI);
        resetInputButton(false);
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
        ((RelativeLayout) window.findViewById(R.id.firstAllianceLayout)).setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.59
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                alertDialogCreate.cancel();
                ChatFragmentNew.this.isJoinAlliancePopupShowing = false;
                return false;
            }
        });
        Button button = (Button) window.findViewById(R.id.joinAllianceBtn);
        button.setText(LanguageManager.getLangByKey(LanguageKeys.MENU_JOIN));
        button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.60
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreate.cancel();
                ChatFragmentNew.this.isJoinAlliancePopupShowing = false;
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
        if ((i != 0 && i != 7 && i != 1 && i != 8 && i != 3 && i != 10 && i != 11) || (channel = ChannelManager.getInstance().getChannel(i)) == null || channel.msgList == null || channel.getChannelView() == null) {
            return null;
        }
        if (!WebSocketManager.isRecieveFromWebSocket(i) && !channel.isNearbyChannel()) {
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
        return (getCurrentChannel() == null || getCurrentChannel().getMessagesAdapter() == null) ? false : true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void loadMoreMsg() {
        ChatChannel channel;
        createTimerTask();
        if (!checkMessagesAdapter() || getCurrentChannel() == null || (channel = ChannelManager.getInstance().getChannel(getCurrentChannel().channelType)) == null) {
            return;
        }
        LoadMoreMsgParam loadMoreMsgParam = getLoadMoreMsgParam(channel.channelType);
        if (getCurrentChannel().getLoadingStart() || loadMoreMsgParam == null) {
            return;
        }
        LogUtil.trackPageView("LoadMoreMsg");
        getCurrentChannel().setLoadingStart(true);
        this.loadMoreCount = 0;
        channel.isLoadingAllNew = false;
        channel.isLoadingEarliestAtMeMsg = false;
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

    /* JADX INFO: Access modifiers changed from: private */
    public void loadMoreMail() {
        createTimerTask();
        if (checkMessagesAdapter() && !getCurrentChannel().getLoadingStart() && getCurrentChannel().hasMoreData) {
            LogUtil.trackPageView("LoadMoreMail");
            if (ChatServiceController.isNewMailListEnable) {
                ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
                if (channel != null) {
                    ChannelManager.getInstance().loadMoreMsgFromDB(channel, -1, -1, channel.getMinCreateTime(), true);
                    return;
                }
                return;
            }
            getCurrentChannel().setLoadingStart(true);
            this.loadMoreCount = 0;
            JniController.getInstance().excuteJNIVoidMethod("requestMoreMail", new Object[]{UserManager.getInstance().getCurrentMail().opponentUid, UserManager.getInstance().getCurrentMail().mailUid, Integer.valueOf(getCurrentChannel().getMessageCount())});
        }
    }

    public void refreshHasMoreData(ChannelView channelView) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        if (channelView == null) {
            return;
        }
        if (!isInMail()) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "非邮件");
            if (ChannelManager.getInstance().isGetingNewMsg) {
                channelView.hasMoreData = false;
                return;
            }
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "channelView.channelType", Integer.valueOf(channelView.channelType));
            if (channelView.channelType == -1 || ChannelUtils.isRandomChat(channelView.channelType)) {
                channelView.hasMoreData = false;
            } else {
                channelView.hasMoreData = getLoadMoreMsgParam(channelView.channelType) != null;
            }
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "channelView.hasMoreData", Boolean.valueOf(channelView.hasMoreData));
            return;
        }
        if (ChatServiceController.isNewMailListEnable) {
            if (channelView.chatChannel == null) {
                channelView.hasMoreData = false;
            } else {
                channelView.hasMoreData = DBManager.getInstance().getMsgsByTime(channelView.chatChannel.getChatTable(), channelView.chatChannel.getMinCreateTime(), 1).size() > 0;
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean isInMail() {
        return (getCurrentChannel().tab == 2 && this.customChannelType == 2) || getCurrentChannel().tab == 3;
    }

    public static void setConnectionStatus(final String str) {
        chatStatus = str;
        if (ChatServiceController.isInMailDialog() || ChatServiceController.getCurrentActivity() == null) {
            return;
        }
        ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.61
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

    private void createTimerTask() {
        final ChannelView currentChannelView = getCurrentChannelView();
        if (currentChannelView == null) {
            return;
        }
        currentChannelView.mTimer = new Timer(ThreadFactoryUtils.timerName("ChatFragmentNew-ChannelView"));
        currentChannelView.mTimerTask = new TimerTask() { // from class: com.elex.chatservice.view.ChatFragmentNew.63
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                if (ChatFragmentNew.this.activity == null) {
                    return;
                }
                ChatFragmentNew.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.63.1
                    @Override // java.lang.Runnable
                    public void run() {
                        try {
                            if (currentChannelView.pullDownToLoadListView == null || currentChannelView.chatChannel == null) {
                                return;
                            }
                            currentChannelView.pullDownToLoadListView.hideProgressBar();
                            ChatFragmentNew.this.resetMoreDataStart(currentChannelView.channelType, currentChannelView.chatChannel.channelID);
                        } catch (Exception e) {
                            LogUtil.printException(e);
                        }
                    }
                });
            }
        };
        if (currentChannelView.mTimer != null) {
            currentChannelView.mTimer.schedule(currentChannelView.mTimerTask, 5000L);
        }
    }

    public void onJoinAnnounceInvitationSuccess() {
        if (getCountryChannelView() != null) {
            getCountryChannelView().getMessagesAdapter().onJoinAnnounceInvitationSuccess();
        }
    }

    public int getToastPosY() {
        int[] iArr = {0, 0};
        this.messagesListFrameLayout.getLocationOnScreen(iArr);
        return iArr[1] + ScaleUtil.dip2px(this.activity, 5.0f);
    }

    private void stopNewSysAllianceTimer() {
        Timer timer = this.mNewSysAllianceTimer;
        if (timer != null) {
            timer.cancel();
            this.mNewSysAllianceTimer.purge();
        }
    }

    private void startNewSysAllianceTimer() {
        if (ChatServiceController.allianceSysChannelEnable && hasNewSystemAllianceMsg) {
            stopNewSysAllianceTimer();
            this.mNewSysAllianceTimer = new Timer(ThreadFactoryUtils.timerName("ChatFragmentNew-NewSysAlliance"));
            this.mNewSysAllianceTimer.schedule(new TimerTask() { // from class: com.elex.chatservice.view.ChatFragmentNew.65
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    if (ChatFragmentNew.this.alliance_sliding_layout == null || ChatFragmentNew.this.activity == null) {
                        return;
                    }
                    ChatFragmentNew.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.65.1
                        @Override // java.lang.Runnable
                        public void run() {
                            if (ChatFragmentNew.this.getCurrentChannel() == null || ChatFragmentNew.this.getCurrentChannel().tab != 1) {
                                return;
                            }
                            ChatFragmentNew.this.alliance_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.COLLAPSED);
                            if (ChatFragmentNew.this.alliance_sliding_layout.isFirstLayout()) {
                                return;
                            }
                            ChatFragmentNew.hasNewSystemAllianceMsg = false;
                            ChatFragmentNew.this.setSlideLayoutCollapsed();
                            ChatFragmentNew.this.updateAllianceSlideDragLayoutHeight(SlidingUpPanelLayout.PanelState.HIDDEN, SlidingUpPanelLayout.PanelState.COLLAPSED, true);
                        }
                    });
                }
            }, 2000L);
        }
    }

    private void stopNewSysCountryTimer() {
        Timer timer = this.mNewSysCountryTimer;
        if (timer != null) {
            timer.cancel();
            this.mNewSysCountryTimer.purge();
        }
    }

    private void startNewSysCountryTimer() {
        if (ChatServiceController.countrySysChannelEnable && hasNewSystemCountryMsg) {
            stopNewSysCountryTimer();
            this.mNewSysCountryTimer = new Timer(ThreadFactoryUtils.timerName("ChatFragmentNew-NewSysCountry"));
            this.mNewSysCountryTimer.schedule(new TimerTask() { // from class: com.elex.chatservice.view.ChatFragmentNew.66
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    if (ChatFragmentNew.this.country_sliding_layout == null || ChatFragmentNew.this.activity == null) {
                        return;
                    }
                    ChatFragmentNew.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.66.1
                        @Override // java.lang.Runnable
                        public void run() {
                            if (ChatFragmentNew.this.getCurrentChannel() == null || ChatFragmentNew.this.getCurrentChannel().tab != 0) {
                                return;
                            }
                            ChatFragmentNew.this.country_sliding_layout.setPanelState(SlidingUpPanelLayout.PanelState.COLLAPSED);
                            if (ChatFragmentNew.this.country_sliding_layout.isFirstLayout()) {
                                return;
                            }
                            ChatFragmentNew.hasNewSystemCountryMsg = false;
                            ChatFragmentNew.this.setCountrySlideLayoutCollapsed();
                            ChatFragmentNew.this.updateCountrySlideDragLayoutHeight(SlidingUpPanelLayout.PanelState.HIDDEN, SlidingUpPanelLayout.PanelState.COLLAPSED, true);
                        }
                    });
                }
            }, 2000L);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showTab(int i) throws Throwable {
        List<ChatChannel> list;
        int i2;
        MsgItem nextText;
        ChatChannel channel;
        SDKLog.d(TAG, "showTab tab:" + i);
        int i3 = this.currentTab;
        if (i3 < 3 || i3 == 6) {
            saveDraft();
        }
        int i4 = this.currentTab;
        if (i4 == 0 && i == 6) {
            LogUtil.trackAction("click_from_country_to_battle");
        } else if (i4 == 6 && i == 0) {
            LogUtil.trackAction("click_from_battle_to_country");
        }
        int i5 = this.currentTab;
        if (i5 != -1 && i5 != i) {
            this.activity.hideSoftKeyBoard();
            hideEmojPanel();
            this.replyField.clearFocus();
        }
        List<ChatChannel> list2 = this.friendList;
        boolean z = (list2 != null && list2.size() > 0) || ((list = this.chatroomChannelList) != null && list.size() > 0);
        this.currentTab = i;
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonCountry, i == 0 || i == 6);
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonAlliance, i == 1);
        CompatibleApiUtil.getInstance().setButtonAlpha(this.buttonCustom, i == 2);
        int i6 = this.currentTab;
        if (i6 == 3 || (i6 == 6 && ChatServiceController.canEnterDragonObserverRoom())) {
            this.buttonsLinearLayout.setVisibility(8);
        } else {
            this.buttonsLinearLayout.setVisibility(0);
            this.imageView2.setVisibility(0);
        }
        boolean z2 = UserManager.getInstance().getCurrentUser() != null ? !StringUtils.isEmpty(UserManager.getInstance().getCurrentUser().allianceId) : false;
        if (this.channelViews != null) {
            for (int i7 = 0; i7 < this.channelViews.size(); i7++) {
                ChannelView channelView = this.channelViews.get(i7);
                if (channelView != null) {
                    if (i == channelView.tab) {
                        if ((i == 1 && !z2) || ((i == 2 && (StringUtils.isEmpty(this.customChannelId) || (!z && !ChatServiceController.randomChatEnable))) || ((i == 0 && !ChatServiceController.isBattleChatEnable && ChatServiceController.isInDragonSencen()) || (i == 6 && ChatServiceController.canEnterDragonObserverRoom() && !WebSocketManager.isInDragonObserverRoom())))) {
                            channelView.setVisibility(8);
                        } else {
                            channelView.setVisibility(i == channelView.tab ? 0 : 8);
                        }
                        refreshCrossServiceAllianceSetting(channelView);
                    } else {
                        channelView.setVisibility(8);
                    }
                }
            }
            if (this.channelViews.size() > 3 && ChatServiceController.allianceSysChannelEnable) {
                ChannelView channelView2 = this.channelViews.get(3);
                if (channelView2 != null && channelView2.getVisibility() != 0) {
                    channelView2.setVisibility(0);
                }
                if (channelView2 != null && channelView2.chatChannel != null && channelView2.chatChannel.msgList != null && channelView2.chatChannel.msgList.size() > 0) {
                    this.alliance_null_sys_tip.setVisibility(8);
                } else {
                    this.alliance_null_sys_tip.setVisibility(0);
                }
            }
            if (this.channelViews.size() > 4 && ChatServiceController.countrySysChannelEnable) {
                ChannelView channelView3 = this.channelViews.get(4);
                if (channelView3 != null && channelView3.getVisibility() != 0) {
                    channelView3.setVisibility(0);
                }
                if (channelView3 != null && channelView3.chatChannel != null && channelView3.chatChannel.msgList != null && channelView3.chatChannel.msgList.size() > 0) {
                    this.country_null_sys_tip.setVisibility(8);
                } else {
                    this.country_null_sys_tip.setVisibility(0);
                }
            }
        }
        if (i == 0) {
            this.country_channel_name.setText(ChatServiceController.originalServerName);
        } else if (i == 6) {
            if (ChatServiceController.isInAncientSencen()) {
                this.country_channel_name.setText(LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD_ANCIENT));
            } else if (ChatServiceController.isInDragonSencen()) {
                this.country_channel_name.setText(LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD_DRAGON));
            } else if (ChatServiceController.serverType == 15) {
                this.country_channel_name.setText(LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD_DESPOT));
            } else if (ChatServiceController.serverType == 17) {
                this.country_channel_name.setText(LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD_EMPIRE));
            } else if (ChatServiceController.serverType == 9) {
                this.country_channel_name.setText(LanguageManager.getLangByKey(LanguageKeys.BATTLE_NEUTRAL));
            } else if (ChatServiceController.getInstance().isInKingdomBattleField()) {
                this.country_channel_name.setText(LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD_KINGDOM));
            } else if (ChatServiceController.getInstance().needShowBattleTipLayout()) {
                this.country_channel_name.setText(LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD));
            } else if (ChatServiceController.canEnterDragonObserverRoom()) {
                this.country_channel_name.setText(LanguageManager.getLangByKey(LanguageKeys.DRAGON_OBSERVER_CHAT_ROOM));
            } else if (ChatServiceController.isMysteriousSea() || ChatServiceController.isMysteriousSeaNew()) {
                this.country_channel_name.setText(LanguageManager.getLangByKey(LanguageKeys.KEY_MYSTERIOUS_SEA));
            } else if (ChatServiceController.isWorldChampionship()) {
                this.country_channel_name.setText(LanguageManager.getLangByKey(LanguageKeys.KEY_WORLD_CHAMPIONSHIP));
            }
        }
        this.alliance_sliding_layout.setVisibility((i == 1 && z2) ? 0 : 8);
        this.country_sliding_layout.setVisibility(i == 0 ? 0 : 8);
        this.country_sys_top_icon.setVisibility((i == 0 && ChatServiceController.countrySysChannelEnable) ? 0 : 8);
        this.horn_checkbox.setVisibility(((i == 0 || (i == 6 && !ChatServiceController.isEatChickenBattle())) && ConfigManager.enableChatHorn && SwitchManager.isEnable(Constant.CHAT_HORN_SHOW)) ? 0 : 8);
        this.custom_channel_setting_layout.setVisibility((i != 2 || this.isSettingCustomChannel || !StringUtils.isNotEmpty(this.customChannelId) || (!z && (z || !ChatServiceController.randomChatEnable))) ? 8 : 0);
        this.country_exchange_layout.setVisibility((ChatServiceController.isEatChickenBattle() || !((ChatServiceController.getInstance().needShowBattleFieldChannel() || ChatServiceController.countrySysChannelEnable) && (i == 0 || i == 6))) ? 8 : 0);
        this.country_exchange_btn.setVisibility((!ChatServiceController.getInstance().needShowBattleFieldChannel() || ChatServiceController.isEatChickenBattle() || ChatServiceController.canEnterDragonObserverRoom() || !(i == 0 || i == 6)) ? 8 : 0);
        this.alliance_sys_top_layout.setVisibility((i == 1 && z2 && ChatServiceController.allianceSysChannelEnable) ? 0 : 8);
        this.custom_setting_layout.setVisibility((i == 2 && this.isSettingCustomChannel) ? 0 : 8);
        this.noAllianceFrameLayout.setVisibility((i != 1 || z2) ? 8 : 0);
        this.custom_chat_tip_layout.setVisibility((i != 2 || !StringUtils.isEmpty(this.customChannelId) || WebSocketManager.getInstance().isRandomChatRoomDestoryed() || (!z && (z || ChatServiceController.randomChatEnable))) ? 8 : 0);
        this.random_chat_destory_tip_layout.setVisibility((i == 2 && StringUtils.isEmpty(this.customChannelId) && WebSocketManager.getInstance().isRandomChatRoomDestoryed() && ChatServiceController.randomChatEnable) ? 0 : 8);
        this.random_chat_tip_layout.setVisibility((i == 2 && StringUtils.isEmpty(this.customChannelId) && !WebSocketManager.getInstance().isRandomChatRoomDestoryed() && !z && ChatServiceController.randomChatEnable) ? 0 : 8);
        this.random_room_join_tip_layout.setVisibility(8);
        this.battle_field_tip_layout.setVisibility((i == 6 && (ChatServiceController.getInstance().needShowBattleTipLayout() || ChatServiceController.getInstance().needShowDragonObserverTipLayout())) ? 0 : 8);
        if (i == 6) {
            refreshDragonJoinStatus();
        }
        this.custom_settting_btn_layout.setVisibility((i == 2 && this.isSettingCustomChannel) ? 0 : 8);
        this.hs__dragon_chat_tip_layout.setVisibility((i == 0 && !ChatServiceController.isBattleChatEnable && ChatServiceController.isInDragonSencen()) ? 0 : 8);
        this.relativeLayout1.setVisibility((this.hs__dragon_chat_tip_layout.getVisibility() == 0 || (i == 1 && !z2) || ((i == 6 && (ChatServiceController.getInstance().needShowBattleTipLayout() || ChatServiceController.getInstance().needShowDragonObserverTipLayout())) || (i == 2 && (StringUtils.isEmpty(this.customChannelId) || this.isSettingCustomChannel || !(z || ChatServiceController.randomChatEnable))))) ? 8 : 0);
        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
        if (this.country_sys_top_icon.getVisibility() == 0) {
            ChatChannel countrySysChannel = ChannelManager.getInstance().getCountrySysChannel();
            if (countrySysChannel != null && countrySysChannel.hasUnreadCountrySysMsg()) {
                showNewSystemAnimation();
            } else {
                hideNewSystemAnimation();
            }
        }
        if (this.country_exchange_layout.getVisibility() == 0 && this.country_exchange_btn.getVisibility() == 0 && (localConfig == null || (localConfig != null && !localConfig.isBattleChannelShowed()))) {
            if (localConfig != null && !localConfig.isBattleChannelShowed()) {
                localConfig.setBattleChannelShowed(true);
                ConfigManager.getInstance().saveLocalConfig();
            } else if (localConfig == null) {
                localConfig = new LocalConfig();
                localConfig.setBattleChannelShowed(true);
                ConfigManager.getInstance().setLocalConfig(localConfig);
                ConfigManager.getInstance().saveLocalConfig();
            }
            ScaleAnimation scaleAnimation = new ScaleAnimation(0.5f, 1.0f, 0.5f, 1.0f, 1, 0.5f, 1, 0.5f);
            scaleAnimation.setDuration(500L);
            scaleAnimation.setRepeatCount(5);
            scaleAnimation.setRepeatMode(2);
            this.country_exchange_btn.startAnimation(scaleAnimation);
        }
        LocalConfig localConfig2 = localConfig;
        if (i == 1 && !z2 && ConfigManager.getInstance().isFirstJoinAlliance && !this.isJoinAlliancePopupShowing) {
            try {
                showJoinAlliancePopup();
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
        ChannelView channelView4 = null;
        if (i == 0 || i == 5) {
            ChatServiceController.setCurrentChannelType(0);
            this.replyField.setAdapter(this.countryAutoCompleteAdapter);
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
            } else if (!SwitchManager.isEnable(Constant.CHAT_SEND_ENABLE)) {
                this.replyField.setEnabled(false);
                this.replyField.setHint(LanguageManager.getLangByKey(LanguageKeys.SERVER_CLOSE));
            } else {
                this.replyField.setHint("");
                this.replyField.setEnabled(true);
                ChatChannel channel2 = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
                if (channel2 != null && StringUtils.isNotEmpty(channel2.draft)) {
                    this.replyField.setText(channel2.draft);
                    try {
                        this.replyField.setSelection(channel2.draft.length());
                    } catch (Exception e2) {
                        e2.printStackTrace();
                    }
                } else {
                    this.replyField.setText("");
                }
            }
        } else {
            if ((i != 6 || ChatServiceController.isEatChickenBattle()) && (localConfig2 == null || (localConfig2 != null && !localConfig2.isAudioUsed()))) {
                this.replyField.setHint(LanguageManager.getLangByKey(LanguageKeys.TIP_AUDIO_USE));
            } else {
                this.replyField.setHint("");
            }
            if (!SwitchManager.isEnable(Constant.CHAT_SEND_ENABLE)) {
                this.replyField.setEnabled(false);
                this.replyField.setHint(LanguageManager.getLangByKey(LanguageKeys.SERVER_CLOSE));
            } else {
                this.replyField.setEnabled(true);
            }
            if (i == 1 || i == 4) {
                ChatServiceController.setCurrentChannelType(1);
                this.replyField.setAdapter(this.allianceAutoCompleteAdapter);
            } else if (i == 2) {
                ChatServiceController.setCurrentChannelType(6);
            } else if (i == 6) {
                ChatServiceController.setCurrentChannelType(7);
                if (ChatServiceController.isHornItemUsed && ConfigManager.enableChatHorn) {
                    this.horn_checkbox.setChecked(true);
                    refreshBottomUI(true);
                    ConfigManager.isHornBtnEnable = true;
                } else {
                    this.horn_checkbox.setChecked(ConfigManager.isHornBtnEnable);
                    refreshBottomUI(ConfigManager.isHornBtnEnable);
                }
            }
            refreshBottomUI(false);
            if (i == 2) {
                channel = (ChannelManager.isUserChannelType(this.customChannelType) && StringUtils.isNotEmpty(this.customChannelId)) ? ChannelManager.getInstance().getChannel(this.customChannelType, this.customChannelId) : null;
                if (this.isSettingCustomChannel) {
                    refreshCustomChannelImage(channel);
                }
            } else {
                channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
            }
            if (channel != null && StringUtils.isNotEmpty(channel.draft)) {
                this.replyField.setText(channel.draft);
                this.replyField.setSelection(channel.draft.length());
            } else {
                this.replyField.setText("");
            }
        }
        refreshInputButton();
        List<ChannelView> list3 = this.channelViews;
        if (list3 == null || list3.size() <= 0) {
            return;
        }
        if (i == 3) {
            channelView4 = this.channelViews.get(0);
            setChannelViewIndex(0);
        } else if (i == 6) {
            if (this.channelViews.size() > 5) {
                channelView4 = this.channelViews.get(5);
                setChannelViewIndex(5);
            }
        } else if (i == 4) {
            if (this.channelViews.size() > 3) {
                channelView4 = this.channelViews.get(3);
                setChannelViewIndex(3);
            }
        } else if (i == 5) {
            if (this.channelViews.size() > 4) {
                channelView4 = this.channelViews.get(4);
                setChannelViewIndex(4);
            }
        } else if (i < this.channelViews.size()) {
            channelView4 = this.channelViews.get(i);
            setChannelViewIndex(i);
        }
        if (channelView4 != null && channelView4.getVisibility() == 0) {
            refreshToolTip();
            if (((i == 0 && !this.hornTextHidden) || (i == 6 && !this.battleHornTextHidden)) && (nextText = ScrollTextManager.getInstance().getNextText(ChatServiceController.getCurrentChannelType())) != null) {
                showHornScrollText(nextText);
            } else {
                this.horn_scroll_layout.setVisibility(8);
                this.battle_horn_scroll_layout.setVisibility(8);
            }
            if (i == 2 && (((i2 = this.customChannelType) == 2 || i2 == 3 || i2 == 11) && !this.isSettingCustomChannel)) {
                showRandomSettingTipDialog();
            }
            if (i == 1) {
                startNewSysAllianceTimer();
            } else if (i == 0) {
                startNewSysCountryTimer();
            } else {
                stopNewSysAllianceTimer();
                stopNewSysCountryTimer();
            }
            if (channelView4.chatChannel != null) {
                channelView4.chatChannel.getTimeNeedShowMsgIndex();
                channelView4.chatChannel.markAsRead();
            }
            if (i != 2) {
                showAutoTranslateSettingDialog();
                return;
            }
            return;
        }
        showToolTip(false);
        this.horn_scroll_layout.setVisibility(8);
        this.battle_horn_scroll_layout.setVisibility(8);
    }

    public void updateAudioHint() {
        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
        if (ChatServiceController.getCurrentChannelType() != 0 && ((ChatServiceController.getCurrentChannelType() != 6 || ChatServiceController.isEatChickenBattle()) && (localConfig == null || (localConfig != null && !localConfig.isAudioUsed())))) {
            this.replyField.setHint(LanguageManager.getLangByKey(LanguageKeys.TIP_AUDIO_USE));
        } else {
            this.replyField.setHint("");
        }
    }

    private void updateHornLayoutHeight(RelativeLayout relativeLayout) {
        if (relativeLayout != null) {
            int iDip2px = (int) ((((double) ScaleUtil.dip2px(this.activity, 40.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor()) + ((double) ScaleUtil.dip2px(6.0f)));
            int iDip2px2 = ScaleUtil.dip2px(10.0f);
            FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) relativeLayout.getLayoutParams();
            if (ChatServiceController.getInstance().needShowBattleFieldChannel()) {
                if (layoutParams.topMargin != iDip2px) {
                    layoutParams.topMargin = iDip2px;
                    relativeLayout.setLayoutParams(layoutParams);
                    return;
                }
                return;
            }
            if (layoutParams.topMargin != iDip2px2) {
                layoutParams.topMargin = iDip2px2;
                relativeLayout.setLayoutParams(layoutParams);
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateAllianceSlideDragLayoutHeight(SlidingUpPanelLayout.PanelState panelState, SlidingUpPanelLayout.PanelState panelState2, boolean z) {
        if (this.alliance_sliding_layout == null || this.activity == null) {
            return;
        }
        if (z || (!((panelState != SlidingUpPanelLayout.PanelState.COLLAPSED && panelState != SlidingUpPanelLayout.PanelState.HIDDEN) || panelState2 == SlidingUpPanelLayout.PanelState.COLLAPSED || panelState2 == SlidingUpPanelLayout.PanelState.HIDDEN || panelState2 == SlidingUpPanelLayout.PanelState.DRAGGING) || (!(panelState == SlidingUpPanelLayout.PanelState.COLLAPSED || panelState == SlidingUpPanelLayout.PanelState.HIDDEN || (panelState2 != SlidingUpPanelLayout.PanelState.COLLAPSED && panelState2 != SlidingUpPanelLayout.PanelState.HIDDEN)) || (panelState == SlidingUpPanelLayout.PanelState.DRAGGING && panelState2 == SlidingUpPanelLayout.PanelState.EXPANDED)))) {
            int iDip2px = (int) (((double) ScaleUtil.dip2px(this.activity, 36.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
            SDKLog.d(TAG, "length:" + iDip2px);
            if (panelState2 == SlidingUpPanelLayout.PanelState.COLLAPSED) {
                this.new_alliance_sys_message.setVisibility(0);
                int height = this.new_alliance_sys_message.getHeight();
                int height2 = this.new_alliance_sys_sliding_btn.getHeight();
                LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) this.alliance_drag_layout.getLayoutParams();
                int iDip2px2 = iDip2px + height + ScaleUtil.dip2px(23.0f) + height2;
                layoutParams.height = iDip2px2;
                this.alliance_drag_layout.setLayoutParams(layoutParams);
                this.alliance_sliding_layout.setPanelHeight(iDip2px2);
                return;
            }
            this.new_alliance_sys_message.setVisibility(8);
            LinearLayout.LayoutParams layoutParams2 = (LinearLayout.LayoutParams) this.alliance_drag_layout.getLayoutParams();
            layoutParams2.height = ((int) (((double) ScaleUtil.dip2px(20.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor())) + this.new_alliance_sys_sliding_btn.getHeight();
            this.alliance_drag_layout.setLayoutParams(layoutParams2);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateCountrySlideDragLayoutHeight(SlidingUpPanelLayout.PanelState panelState, SlidingUpPanelLayout.PanelState panelState2, boolean z) {
        if (this.country_sliding_layout == null || this.activity == null) {
            return;
        }
        if (z || (!((panelState != SlidingUpPanelLayout.PanelState.COLLAPSED && panelState != SlidingUpPanelLayout.PanelState.HIDDEN) || panelState2 == SlidingUpPanelLayout.PanelState.COLLAPSED || panelState2 == SlidingUpPanelLayout.PanelState.HIDDEN || panelState2 == SlidingUpPanelLayout.PanelState.DRAGGING) || (!(panelState == SlidingUpPanelLayout.PanelState.COLLAPSED || panelState == SlidingUpPanelLayout.PanelState.HIDDEN || (panelState2 != SlidingUpPanelLayout.PanelState.COLLAPSED && panelState2 != SlidingUpPanelLayout.PanelState.HIDDEN)) || (panelState == SlidingUpPanelLayout.PanelState.DRAGGING && panelState2 == SlidingUpPanelLayout.PanelState.EXPANDED)))) {
            int iDip2px = (int) (((double) ScaleUtil.dip2px(this.activity, 36.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
            if (panelState2 == SlidingUpPanelLayout.PanelState.COLLAPSED) {
                this.new_country_sys_message.setVisibility(0);
                int height = this.new_country_sys_message.getHeight();
                int height2 = this.new_country_sys_sliding_btn.getHeight();
                LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) this.country_drag_layout.getLayoutParams();
                int iDip2px2 = iDip2px + height + ScaleUtil.dip2px(23.0f) + height2;
                layoutParams.height = iDip2px2;
                this.country_drag_layout.setLayoutParams(layoutParams);
                this.country_sliding_layout.setPanelHeight(iDip2px2);
                return;
            }
            this.new_country_sys_message.setVisibility(8);
            LinearLayout.LayoutParams layoutParams2 = (LinearLayout.LayoutParams) this.country_drag_layout.getLayoutParams();
            layoutParams2.height = ((int) (((double) ScaleUtil.dip2px(20.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor())) + this.new_country_sys_sliding_btn.getHeight();
            this.country_drag_layout.setLayoutParams(layoutParams2);
        }
    }

    private void resetInputButton(boolean z) {
        if (z) {
            this.sendMessageLayout.setVisibility(canShowRecordButton() ? 8 : 0);
            this.voice_rec_button_layout.setVisibility(canShowRecordButton() ? 0 : 8);
        }
        ViewProxy.setAlpha(this.voice_rec_button_layout, 1.0f);
        ViewProxy.setScaleX(this.voice_rec_button_layout, 1.0f);
        ViewProxy.setScaleY(this.voice_rec_button_layout, 1.0f);
        ViewProxy.setAlpha(this.sendMessageLayout, 1.0f);
        ViewProxy.setScaleX(this.sendMessageLayout, 1.0f);
        ViewProxy.setScaleY(this.sendMessageLayout, 1.0f);
    }

    public void saveDraft() {
        CopyOnWriteArrayList<InputAtContent> copyOnWriteArrayList;
        CopyOnWriteArrayList<InputAtContent> copyOnWriteArrayList2;
        AutoCompleteTextView autoCompleteTextView = this.replyField;
        if (autoCompleteTextView == null) {
            return;
        }
        String string = autoCompleteTextView.getText().toString();
        ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
        if (channel == null || string == null) {
            return;
        }
        if (channel.inputDraft == null) {
            channel.inputDraft = new InputDraft();
        }
        channel.draft = string;
        if (StringUtils.isNotEmpty(channel.draft)) {
            if (channel.draftAt == null) {
                channel.draftAt = new ArrayList();
            } else {
                channel.draftAt.clear();
            }
            if (channel.isAllianceOrAllianceSysChannel() && (copyOnWriteArrayList2 = this.allianceInputAtList) != null && copyOnWriteArrayList2.size() > 0) {
                Iterator<InputAtContent> it = this.allianceInputAtList.iterator();
                while (it.hasNext()) {
                    channel.draftAt.add(it.next());
                }
            } else if (channel.isCountryOrCountrySysChannel() && (copyOnWriteArrayList = this.countryInputAtList) != null && copyOnWriteArrayList.size() > 0) {
                Iterator<InputAtContent> it2 = this.countryInputAtList.iterator();
                while (it2.hasNext()) {
                    channel.draftAt.add(it2.next());
                }
            }
        }
        channel.inputDraft.setDraft(channel.draft);
        channel.inputDraft.setInputAt(channel.draftAt);
        channel.draftTime = TimeManager.getInstance().getCurrentTimeMS();
        DBManager.getInstance().updateChannel(channel);
    }

    @Override // androidx.fragment.app.Fragment
    public void onPause() {
        SDKLog.d(TAG, "onPause saveDraft");
        saveDraft();
        super.onPause();
    }

    private boolean canShowRecordButton() {
        int i;
        return ConfigManager.isXMEnabled && ConfigManager.isXMAudioEnabled && (i = this.currentTab) != 0 && (i != 6 || ChatServiceController.isEatChickenBattle()) && !this.isHornUI;
    }

    private void refreshInputButton() {
        if (canShowRecordButton()) {
            checkSendButton(true);
        } else {
            resetInputButton(true);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshWordCount() {
        AutoCompleteTextView autoCompleteTextView = this.replyField;
        if (autoCompleteTextView == null || this.wordCount == null) {
            return;
        }
        if ((this.previousTextCount == 0 && autoCompleteTextView.getText().length() > 0) || (this.previousTextCount > 0 && this.replyField.getText().length() == 0)) {
            this.previousTextCount = this.replyField.getText().length();
            refreshInputButton();
        }
        if (this.replyField.getLineCount() >= 2) {
            this.wordCount.setVisibility(0);
        } else {
            this.wordCount.setVisibility(8);
        }
        this.wordCount.setText(this.replyField.getText().length() + "/" + this.curMaxInputLength);
    }

    private void checkSendButton(boolean z) {
        if (this.replyField.getText().length() <= 0) {
            if (z) {
                if (this.runningAnimationType == 2) {
                    return;
                }
                AnimatorSetProxy animatorSetProxy = this.runningAnimation;
                if (animatorSetProxy != null) {
                    animatorSetProxy.cancel();
                    this.runningAnimation = null;
                }
                AnimatorSetProxy animatorSetProxy2 = this.runningAnimation2;
                if (animatorSetProxy2 != null) {
                    animatorSetProxy2.cancel();
                    this.runningAnimation2 = null;
                }
                this.voice_rec_button_layout.setVisibility(0);
                AnimatorSetProxy animatorSetProxy3 = new AnimatorSetProxy();
                this.runningAnimation = animatorSetProxy3;
                this.runningAnimationType = 2;
                animatorSetProxy3.playTogether(ObjectAnimatorProxy.ofFloat(this.sendMessageLayout, "scaleX", 0.1f), ObjectAnimatorProxy.ofFloat(this.sendMessageLayout, "scaleY", 0.1f), ObjectAnimatorProxy.ofFloat(this.sendMessageLayout, "alpha", 0.0f), ObjectAnimatorProxy.ofFloat(this.voice_rec_button_layout, "scaleX", 1.0f), ObjectAnimatorProxy.ofFloat(this.voice_rec_button_layout, "scaleY", 1.0f), ObjectAnimatorProxy.ofFloat(this.voice_rec_button_layout, "alpha", 1.0f));
                this.runningAnimation.setDuration(150L);
                this.runningAnimation.addListener(new AnimatorListenerAdapterProxy() { // from class: com.elex.chatservice.view.ChatFragmentNew.68
                    @Override // com.elex.chatservice.view.misc.messenger.AnimationCompat.AnimatorListenerAdapterProxy
                    public void onAnimationEnd(Object obj) {
                        if (ChatFragmentNew.this.runningAnimation == null || !ChatFragmentNew.this.runningAnimation.equals(obj)) {
                            return;
                        }
                        ChatFragmentNew.this.sendMessageLayout.setVisibility(8);
                        ChatFragmentNew.this.sendMessageLayout.clearAnimation();
                        ChatFragmentNew.this.voice_rec_button_layout.setVisibility(0);
                        ChatFragmentNew.this.runningAnimation = null;
                        ChatFragmentNew.this.runningAnimationType = 0;
                    }
                });
                this.runningAnimation.start();
                return;
            }
            ViewProxy.setScaleX(this.sendMessageLayout, 0.1f);
            ViewProxy.setScaleY(this.sendMessageLayout, 0.1f);
            ViewProxy.setAlpha(this.sendMessageLayout, 0.0f);
            ViewProxy.setScaleX(this.voice_rec_button_layout, 1.0f);
            ViewProxy.setScaleY(this.voice_rec_button_layout, 1.0f);
            ViewProxy.setAlpha(this.voice_rec_button_layout, 1.0f);
            this.sendMessageLayout.setVisibility(8);
            this.sendMessageLayout.clearAnimation();
            this.voice_rec_button_layout.setVisibility(0);
            return;
        }
        if (this.voice_rec_button_layout.getVisibility() == 0) {
            if (z) {
                if (this.runningAnimationType == 1) {
                    return;
                }
                AnimatorSetProxy animatorSetProxy4 = this.runningAnimation;
                if (animatorSetProxy4 != null) {
                    animatorSetProxy4.cancel();
                    this.runningAnimation = null;
                }
                AnimatorSetProxy animatorSetProxy5 = this.runningAnimation2;
                if (animatorSetProxy5 != null) {
                    animatorSetProxy5.cancel();
                    this.runningAnimation2 = null;
                }
                this.sendMessageLayout.setVisibility(0);
                AnimatorSetProxy animatorSetProxy6 = new AnimatorSetProxy();
                this.runningAnimation = animatorSetProxy6;
                this.runningAnimationType = 1;
                animatorSetProxy6.playTogether(ObjectAnimatorProxy.ofFloat(this.voice_rec_button_layout, "scaleX", 0.1f), ObjectAnimatorProxy.ofFloat(this.voice_rec_button_layout, "scaleY", 0.1f), ObjectAnimatorProxy.ofFloat(this.voice_rec_button_layout, "alpha", 0.0f), ObjectAnimatorProxy.ofFloat(this.sendMessageLayout, "scaleX", 1.0f), ObjectAnimatorProxy.ofFloat(this.sendMessageLayout, "scaleY", 1.0f), ObjectAnimatorProxy.ofFloat(this.sendMessageLayout, "alpha", 1.0f));
                this.runningAnimation.setDuration(150L);
                this.runningAnimation.addListener(new AnimatorListenerAdapterProxy() { // from class: com.elex.chatservice.view.ChatFragmentNew.67
                    @Override // com.elex.chatservice.view.misc.messenger.AnimationCompat.AnimatorListenerAdapterProxy
                    public void onAnimationEnd(Object obj) {
                        if (ChatFragmentNew.this.runningAnimation == null || !ChatFragmentNew.this.runningAnimation.equals(obj)) {
                            return;
                        }
                        ChatFragmentNew.this.sendMessageLayout.setVisibility(0);
                        ChatFragmentNew.this.voice_rec_button_layout.setVisibility(8);
                        ChatFragmentNew.this.voice_rec_button_layout.clearAnimation();
                        ChatFragmentNew.this.runningAnimation = null;
                        ChatFragmentNew.this.runningAnimationType = 0;
                    }
                });
                this.runningAnimation.start();
                return;
            }
            ViewProxy.setScaleX(this.voice_rec_button_layout, 0.1f);
            ViewProxy.setScaleY(this.voice_rec_button_layout, 0.1f);
            ViewProxy.setAlpha(this.voice_rec_button_layout, 0.0f);
            ViewProxy.setScaleX(this.sendMessageLayout, 1.0f);
            ViewProxy.setScaleY(this.sendMessageLayout, 1.0f);
            ViewProxy.setAlpha(this.sendMessageLayout, 1.0f);
            this.sendMessageLayout.setVisibility(0);
            this.voice_rec_button_layout.setVisibility(8);
            this.voice_rec_button_layout.clearAnimation();
        }
    }

    @Override // androidx.fragment.app.Fragment
    public void onStop() {
        super.onStop();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public double getAudioUIScale() {
        if (ConfigManager.getInstance().needScaleInputPanel()) {
            return ConfigManager.scaleRatio;
        }
        return 1.0d;
    }

    public void adjustHeight() {
        if (!ConfigManager.getInstance().scaleFontandUI) {
            Button button = this.addReply;
            if (button == null || button.getWidth() == 0 || this.adjustSizeCompleted) {
                return;
            }
            this.adjustSizeCompleted = true;
            return;
        }
        Button button2 = this.addReply;
        if (button2 == null || button2.getWidth() == 0 || this.adjustSizeCompleted) {
            return;
        }
        int identifier = getResources().getIdentifier("status_bar_height", "dimen", "android");
        if (identifier > 0) {
            AndroidUtilities.statusBarHeight = getResources().getDimensionPixelSize(identifier);
        }
        int width = this.addReply.getWidth();
        int iFloor = (int) Math.floor(ScaleUtil.getScreenWidth() / 14);
        if (ConfigManager.getInstance().needScaleInputPanel() && iFloor > width) {
            this.targetButtonWidth = iFloor;
        } else {
            this.targetButtonWidth = width;
        }
        int i = this.targetButtonWidth;
        double d = ((double) i) / ((double) width);
        this.targetButtonHeight = (int) (((double) i) * 1.0166666666666666d);
        LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) this.relativeLayout1.getLayoutParams();
        layoutParams.height = this.targetButtonHeight + ScaleUtil.dip2px(5.0f);
        this.relativeLayout1.setLayoutParams(layoutParams);
        LinearLayout.LayoutParams layoutParams2 = (LinearLayout.LayoutParams) this.horn_checkbox.getLayoutParams();
        layoutParams2.width = this.targetButtonHeight;
        layoutParams2.height = this.targetButtonHeight;
        this.horn_checkbox.setLayoutParams(layoutParams2);
        LinearLayout.LayoutParams layoutParams3 = (LinearLayout.LayoutParams) this.emoj_checkbox.getLayoutParams();
        layoutParams3.width = this.targetButtonHeight;
        layoutParams3.height = this.targetButtonHeight;
        this.emoj_checkbox.setLayoutParams(layoutParams3);
        LinearLayout.LayoutParams layoutParams4 = (LinearLayout.LayoutParams) this.addReply.getLayoutParams();
        layoutParams4.width = this.targetButtonWidth;
        layoutParams4.height = this.targetButtonHeight;
        this.addReply.setLayoutParams(layoutParams4);
        LinearLayout.LayoutParams layoutParams5 = (LinearLayout.LayoutParams) this.buttonCountry.getLayoutParams();
        layoutParams5.height = (int) (ConfigManager.scaleRatioButton * 79.0d);
        this.buttonCountry.setLayoutParams(layoutParams5);
        LinearLayout.LayoutParams layoutParams6 = (LinearLayout.LayoutParams) this.voice_rec_button.getLayoutParams();
        layoutParams6.width = this.targetButtonWidth;
        layoutParams6.height = this.targetButtonHeight;
        this.voice_rec_button.setLayoutParams(layoutParams6);
        LinearLayout.LayoutParams layoutParams7 = (LinearLayout.LayoutParams) this.buttonAlliance.getLayoutParams();
        layoutParams7.height = (int) (ConfigManager.scaleRatioButton * 79.0d);
        this.buttonAlliance.setLayoutParams(layoutParams7);
        LinearLayout.LayoutParams layoutParams8 = (LinearLayout.LayoutParams) this.buttonCustom.getLayoutParams();
        layoutParams8.height = (int) (ConfigManager.scaleRatioButton * 79.0d);
        this.buttonCustom.setLayoutParams(layoutParams8);
        LinearLayout.LayoutParams layoutParams9 = new LinearLayout.LayoutParams((int) (ConfigManager.scaleRatio * 13.0d), (int) (ConfigManager.scaleRatio * 17.0d), 1.0f);
        layoutParams9.gravity = 16;
        this.tooltipArrow.setLayoutParams(layoutParams9);
        ScaleUtil.adjustTextSize(this.addReply, ConfigManager.scaleRatio);
        if (ConfigManager.getInstance().needScaleInputPanel()) {
            ScaleUtil.adjustTextSize(this.replyField, ConfigManager.scaleRatio * d * 0.9d);
        } else {
            ScaleUtil.adjustTextSize(this.replyField, ConfigManager.scaleRatio);
        }
        int iDip2px = (int) (((double) ScaleUtil.dip2px(this.activity, 65.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
        FrameLayout frameLayout = this.custom_head_layout;
        if (frameLayout != null) {
            FrameLayout.LayoutParams layoutParams10 = (FrameLayout.LayoutParams) frameLayout.getLayoutParams();
            layoutParams10.width = iDip2px;
            layoutParams10.height = iDip2px;
            this.custom_head_layout.setLayoutParams(layoutParams10);
        }
        int iDip2px2 = (int) (((double) ScaleUtil.dip2px(this.activity, 50.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
        FixedAspectRatioFrameLayout fixedAspectRatioFrameLayout = this.headImageContainer;
        if (fixedAspectRatioFrameLayout != null) {
            FrameLayout.LayoutParams layoutParams11 = (FrameLayout.LayoutParams) fixedAspectRatioFrameLayout.getLayoutParams();
            layoutParams11.width = iDip2px2;
            layoutParams11.height = iDip2px2;
            this.headImageContainer.setLayoutParams(layoutParams11);
        }
        FrameLayout frameLayout2 = this.addLocalRandomChat_layout;
        if (frameLayout2 != null) {
            LinearLayout.LayoutParams layoutParams12 = (LinearLayout.LayoutParams) frameLayout2.getLayoutParams();
            layoutParams12.width = iDip2px;
            layoutParams12.height = iDip2px;
            this.addLocalRandomChat_layout.setLayoutParams(layoutParams12);
        }
        FixedAspectRatioFrameLayout fixedAspectRatioFrameLayout2 = this.addLocalRandomChat_Container;
        if (fixedAspectRatioFrameLayout2 != null) {
            FrameLayout.LayoutParams layoutParams13 = (FrameLayout.LayoutParams) fixedAspectRatioFrameLayout2.getLayoutParams();
            layoutParams13.width = iDip2px2;
            layoutParams13.height = iDip2px2;
            this.addLocalRandomChat_Container.setLayoutParams(layoutParams13);
        }
        FrameLayout frameLayout3 = this.addGlobalRandomChat_layout;
        if (frameLayout3 != null) {
            LinearLayout.LayoutParams layoutParams14 = (LinearLayout.LayoutParams) frameLayout3.getLayoutParams();
            layoutParams14.width = iDip2px;
            layoutParams14.height = iDip2px;
            this.addGlobalRandomChat_layout.setLayoutParams(layoutParams14);
        }
        FixedAspectRatioFrameLayout fixedAspectRatioFrameLayout3 = this.addGlobalRandomChat_Container;
        if (fixedAspectRatioFrameLayout3 != null) {
            FrameLayout.LayoutParams layoutParams15 = (FrameLayout.LayoutParams) fixedAspectRatioFrameLayout3.getLayoutParams();
            layoutParams15.width = iDip2px2;
            layoutParams15.height = iDip2px2;
            this.addGlobalRandomChat_Container.setLayoutParams(layoutParams15);
        }
        int iDip2px3 = (int) (((double) ScaleUtil.dip2px(this.activity, 36.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
        RelativeLayout relativeLayout = this.custom_channel_setting_layout;
        if (relativeLayout != null) {
            FrameLayout.LayoutParams layoutParams16 = (FrameLayout.LayoutParams) relativeLayout.getLayoutParams();
            layoutParams16.height = iDip2px3;
            this.custom_channel_setting_layout.setLayoutParams(layoutParams16);
        }
        RelativeLayout relativeLayout2 = this.country_exchange_layout;
        if (relativeLayout2 != null) {
            FrameLayout.LayoutParams layoutParams17 = (FrameLayout.LayoutParams) relativeLayout2.getLayoutParams();
            layoutParams17.height = iDip2px3;
            this.country_exchange_layout.setLayoutParams(layoutParams17);
        }
        RelativeLayout relativeLayout3 = this.alliance_sys_top_layout;
        if (relativeLayout3 != null) {
            FrameLayout.LayoutParams layoutParams18 = (FrameLayout.LayoutParams) relativeLayout3.getLayoutParams();
            layoutParams18.height = iDip2px3;
            this.alliance_sys_top_layout.setLayoutParams(layoutParams18);
        }
        if (this.alliance_drag_layout != null) {
            this.new_alliance_sys_message.setVisibility(0);
            LinearLayout.LayoutParams layoutParams19 = (LinearLayout.LayoutParams) this.alliance_drag_layout.getLayoutParams();
            int height = this.new_alliance_sys_message.getHeight() + iDip2px + ((int) (((double) ScaleUtil.dip2px(23.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor())) + this.new_alliance_sys_sliding_btn.getHeight();
            layoutParams19.height = height;
            this.alliance_drag_layout.setLayoutParams(layoutParams19);
            this.alliance_sliding_layout.setPanelHeight(height);
        }
        if (this.country_drag_layout != null) {
            this.new_country_sys_message.setVisibility(0);
            LinearLayout.LayoutParams layoutParams20 = (LinearLayout.LayoutParams) this.country_drag_layout.getLayoutParams();
            int height2 = iDip2px + this.new_country_sys_message.getHeight() + ((int) (((double) ScaleUtil.dip2px(23.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor())) + this.new_country_sys_sliding_btn.getHeight();
            layoutParams20.height = height2;
            this.country_drag_layout.setLayoutParams(layoutParams20);
            this.country_sliding_layout.setPanelHeight(height2);
        }
        int iDip2px4 = (int) (((double) ScaleUtil.dip2px(this.activity, 40.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
        TextView textView = this.add_title;
        if (textView != null) {
            LinearLayout.LayoutParams layoutParams21 = (LinearLayout.LayoutParams) textView.getLayoutParams();
            layoutParams21.height = iDip2px4;
            this.add_title.setLayoutParams(layoutParams21);
        }
        int iDip2px5 = (int) (((double) ScaleUtil.dip2px(this.activity, 35.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
        ImageView imageView = this.custom_channel_settting_btn;
        if (imageView != null) {
            RelativeLayout.LayoutParams layoutParams22 = (RelativeLayout.LayoutParams) imageView.getLayoutParams();
            layoutParams22.width = iDip2px5;
            layoutParams22.height = iDip2px5;
            if (ConfigManager.getInstance().needRTL()) {
                layoutParams22.removeRule(11);
                layoutParams22.addRule(9);
            }
            this.custom_channel_settting_btn.setLayoutParams(layoutParams22);
        }
        ImageView imageView2 = this.alliance_sys_top_icon;
        if (imageView2 != null) {
            RelativeLayout.LayoutParams layoutParams23 = (RelativeLayout.LayoutParams) imageView2.getLayoutParams();
            layoutParams23.width = iDip2px5;
            layoutParams23.height = iDip2px5;
            if (ConfigManager.getInstance().needRTL()) {
                layoutParams23.removeRule(11);
                layoutParams23.addRule(9);
            }
            this.alliance_sys_top_icon.setLayoutParams(layoutParams23);
        }
        ImageView imageView3 = this.country_sys_top_icon;
        if (imageView3 != null) {
            RelativeLayout.LayoutParams layoutParams24 = (RelativeLayout.LayoutParams) imageView3.getLayoutParams();
            layoutParams24.width = iDip2px5;
            layoutParams24.height = iDip2px5;
            if (ConfigManager.getInstance().needRTL()) {
                layoutParams24.removeRule(11);
                layoutParams24.addRule(9);
            }
            this.country_sys_top_icon.setLayoutParams(layoutParams24);
        }
        int iDip2px6 = (int) (((double) ScaleUtil.dip2px(this.activity, 25.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
        ImageView imageView4 = this.country_exchange_btn;
        if (imageView4 != null) {
            LinearLayout.LayoutParams layoutParams25 = (LinearLayout.LayoutParams) imageView4.getLayoutParams();
            layoutParams25.width = iDip2px6;
            layoutParams25.height = iDip2px6;
            this.country_exchange_btn.setLayoutParams(layoutParams25);
        }
        int iDip2px7 = (int) (((double) ScaleUtil.dip2px(this.activity, 24.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
        ImageView imageView5 = this.battle_horn_close_btn;
        if (imageView5 != null) {
            RelativeLayout.LayoutParams layoutParams26 = (RelativeLayout.LayoutParams) imageView5.getLayoutParams();
            layoutParams26.width = iDip2px7;
            layoutParams26.height = iDip2px7;
            this.battle_horn_close_btn.setLayoutParams(layoutParams26);
        }
        ImageView imageView6 = this.horn_close_btn;
        if (imageView6 != null) {
            RelativeLayout.LayoutParams layoutParams27 = (RelativeLayout.LayoutParams) imageView6.getLayoutParams();
            layoutParams27.width = iDip2px7;
            layoutParams27.height = iDip2px7;
            this.horn_close_btn.setLayoutParams(layoutParams27);
        }
        ImageView imageView7 = this.battle_horn_image;
        if (imageView7 != null) {
            LinearLayout.LayoutParams layoutParams28 = (LinearLayout.LayoutParams) imageView7.getLayoutParams();
            layoutParams28.width = iDip2px7;
            layoutParams28.height = iDip2px7;
            this.battle_horn_image.setLayoutParams(layoutParams28);
        }
        ImageView imageView8 = this.horn_image;
        if (imageView8 != null) {
            LinearLayout.LayoutParams layoutParams29 = (LinearLayout.LayoutParams) imageView8.getLayoutParams();
            layoutParams29.width = iDip2px7;
            layoutParams29.height = iDip2px7;
            this.horn_image.setLayoutParams(layoutParams29);
        }
        int iDip2px8 = (int) (((double) ScaleUtil.dip2px(this.activity, 75.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
        LinearLayout linearLayout = this.tooltipLayout;
        if (linearLayout != null) {
            RelativeLayout.LayoutParams layoutParams30 = (RelativeLayout.LayoutParams) linearLayout.getLayoutParams();
            layoutParams30.topMargin = iDip2px8;
            this.tooltipLayout.setLayoutParams(layoutParams30);
        }
        ScaleUtil.adjustTextSize(this.wordCount, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.buttonCountry, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.buttonAlliance, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.buttonCustom, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.new_alliance_sys_message, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.new_country_sys_message, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.alliance_null_sys_tip, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.country_null_sys_tip, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.buttonJoinAlliance, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.noAllianceTipText, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.dragon_chat_tip_text, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.custom_chat_tip_text, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.addCustomChatBtn, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.tooltipLabel, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.horn_scroll_text, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.horn_name, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.battle_horn_name, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.battle_horn_scroll_text, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.add_title, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.add_tip, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.customChannelName, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.custom_channel_name, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.custom_setting_confim, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.country_channel_name, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.alliance_name, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.battle_field_tip_text, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.battle_field_btn, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.addLocalRandomChatBtn, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.local_random_chat_tip_text, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.global_random_chat_tip_text, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.random_room_join_tip, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.retry_btn, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.joinCustomChatBtn, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.random_chat_destory_tip_text, ConfigManager.scaleRatio);
        this.adjustSizeCompleted = true;
        resetInputButton(true);
        if (this.lazyLoading) {
            this.activity.showProgressBar();
            onBecomeVisible();
        }
    }

    private void refreshCustomChatChannel(ChatChannel chatChannel) {
        List<ChannelView> list;
        ChannelView channelView;
        List arrayList;
        int i;
        if (this.activity == null || !ChatServiceController.isInChat() || (list = this.channelViews) == null || list.size() < 3 || (channelView = this.channelViews.get(2)) == null) {
            return;
        }
        channelView.tab = 2;
        if (chatChannel != null) {
            if (!chatChannel.hasInitLoaded()) {
                chatChannel.loadMoreMsg();
            }
            chatChannel.clearFirstNewMsg();
            chatChannel.setChannelView(channelView);
            if (chatChannel.isModChannel()) {
                i = 23;
            } else if (chatChannel.isDriftingBottleChannel()) {
                i = 44;
            } else {
                if (chatChannel.isRandomChatRoomChannel()) {
                    if (this.random_chat_tip_layout.getVisibility() != 8) {
                        this.random_chat_tip_layout.setVisibility(8);
                    }
                    if (this.custom_chat_tip_layout.getVisibility() != 8) {
                        this.custom_chat_tip_layout.setVisibility(8);
                    }
                    if (this.random_chat_destory_tip_layout.getVisibility() != 8) {
                        this.random_chat_destory_tip_layout.setVisibility(8);
                    }
                    if (this.relativeLayout1.getVisibility() != 0) {
                        this.relativeLayout1.setVisibility(0);
                    }
                }
                i = 1;
            }
            if (!chatChannel.isRandomChatRoomChannel()) {
                ServiceInterface.setMailInfo(chatChannel.channelID, chatChannel.latestId, chatChannel.getCustomName(), i);
            }
        } else {
            ServiceInterface.setMailInfo("", "", "", -1);
        }
        channelView.channelType = 6;
        channelView.chatChannel = chatChannel;
        if (channelView.chatChannel != null) {
            arrayList = channelView.chatChannel.msgList;
            channelView.setVisibility(0);
        } else {
            channelView.setVisibility(8);
            arrayList = null;
        }
        if (arrayList == null) {
            arrayList = new ArrayList();
        }
        if (arrayList != null) {
            channelView.setMessagesAdapter(new MessagesAdapter(this.activity, arrayList));
        }
        if (channelView.messagesListView != null) {
            channelView.messagesListView.setAdapter((ListAdapter) channelView.getMessagesAdapter());
        }
        if (channelView.chatChannel != null && channelView.chatChannel.lastPosition.x != -1 && rememberPosition) {
            channelView.messagesListView.setSelectionFromTop(channelView.chatChannel.lastPosition.x, channelView.chatChannel.lastPosition.y);
        } else if (channelView.getMessagesAdapter() != null && channelView.messagesListView != null) {
            channelView.messagesListView.setSelection(channelView.getMessagesAdapter().getCount() - 1);
        }
        refreshCustomChannelName(chatChannel);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshCustomChatChannel(int i, String str) {
        ChatChannel channel = ChannelManager.getInstance().getChannel(i, str);
        refreshCustomChatChannel(channel);
        if (channel != null && StringUtils.isNotEmpty(channel.draft)) {
            this.replyField.setText(channel.draft);
            this.replyField.setSelection(channel.draft.length());
        } else {
            this.replyField.setText("");
        }
    }

    public void refreshCustomChatChannel() {
        if (this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.69
                @Override // java.lang.Runnable
                public void run() {
                    LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                    if (localConfig != null) {
                        if (StringUtils.isNotEmpty(localConfig.randomChannelId)) {
                            if (localConfig.randomChatMode == 1) {
                                ChatFragmentNew.this.customChannelType = 13;
                                ChatFragmentNew.this.customChannelId = localConfig.randomChannelId;
                            } else if (localConfig.randomChatMode == 2) {
                                ChatFragmentNew.this.customChannelType = 12;
                                ChatFragmentNew.this.customChannelId = localConfig.randomChannelId;
                            }
                        } else {
                            ChatFragmentNew.this.customChannelType = localConfig.getCustomChannelType();
                            ChatFragmentNew.this.customChannelId = localConfig.getCustomChannelId();
                        }
                    }
                    ChatFragmentNew chatFragmentNew = ChatFragmentNew.this;
                    chatFragmentNew.refreshCustomChatChannel(chatFragmentNew.customChannelType, ChatFragmentNew.this.customChannelId);
                }
            });
        }
    }

    public void showRedPackageConfirm(final MsgItem msgItem) {
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.70
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ChatFragmentNew.this.activity.showRedPackagePopup(msgItem);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void refreshRandomDestoryTip() {
        if (getCurrentChannel() == null || this.activity == null) {
            return;
        }
        refreshCustomChatChannel();
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.71
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ChatFragmentNew.this.hideSoftKeyBoard();
                    ChatFragmentNew.this.hideEmojPanel();
                    int i = 8;
                    ChatFragmentNew.this.relativeLayout1.setVisibility(8);
                    boolean z = (ChatFragmentNew.this.friendList != null && ChatFragmentNew.this.friendList.size() > 0) || (ChatFragmentNew.this.chatroomChannelList != null && ChatFragmentNew.this.chatroomChannelList.size() > 0);
                    boolean zIsRandomChatRoomDestoryed = WebSocketManager.getInstance().isRandomChatRoomDestoryed();
                    ChatFragmentNew.this.custom_chat_tip_layout.setVisibility((zIsRandomChatRoomDestoryed || ChatFragmentNew.this.getCurrentChannel().tab != 2 || !StringUtils.isEmpty(ChatFragmentNew.this.customChannelId) || (!z && (z || ChatServiceController.randomChatEnable))) ? 8 : 0);
                    ChatFragmentNew.this.random_chat_tip_layout.setVisibility((!zIsRandomChatRoomDestoryed && ChatFragmentNew.this.getCurrentChannel().tab == 2 && StringUtils.isEmpty(ChatFragmentNew.this.customChannelId) && !z && ChatServiceController.randomChatEnable) ? 0 : 8);
                    RelativeLayout relativeLayout = ChatFragmentNew.this.random_chat_destory_tip_layout;
                    if (ChatFragmentNew.this.getCurrentChannel().tab == 2 && StringUtils.isEmpty(ChatFragmentNew.this.customChannelId) && zIsRandomChatRoomDestoryed) {
                        i = 0;
                    }
                    relativeLayout.setVisibility(i);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void refreshRandomTip() {
        if (getCurrentChannel() == null || this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.72
            @Override // java.lang.Runnable
            public void run() {
                try {
                    int i = 0;
                    boolean z = (ChatFragmentNew.this.friendList != null && ChatFragmentNew.this.friendList.size() > 0) || (ChatFragmentNew.this.chatroomChannelList != null && ChatFragmentNew.this.chatroomChannelList.size() > 0);
                    ChatFragmentNew.this.custom_channel_setting_layout.setVisibility((ChatFragmentNew.this.getCurrentChannel().tab != 2 || ChatFragmentNew.this.isSettingCustomChannel || !StringUtils.isNotEmpty(ChatFragmentNew.this.customChannelId) || (!z && (z || !ChatServiceController.randomChatEnable))) ? 8 : 0);
                    ChatFragmentNew.this.custom_chat_tip_layout.setVisibility((ChatFragmentNew.this.getCurrentChannel().tab == 2 && StringUtils.isEmpty(ChatFragmentNew.this.customChannelId) && (z || (!z && !ChatServiceController.randomChatEnable))) ? 0 : 8);
                    LinearLayout linearLayout = ChatFragmentNew.this.random_chat_tip_layout;
                    if (ChatFragmentNew.this.getCurrentChannel().tab != 2 || !StringUtils.isEmpty(ChatFragmentNew.this.customChannelId) || z || !ChatServiceController.randomChatEnable) {
                        i = 8;
                    }
                    linearLayout.setVisibility(i);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void onEmojPanelChanged() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        emojPanelChanged = true;
        refreshEmojPanel();
    }

    private void refreshEmojPanel() {
        if (this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.73
                @Override // java.lang.Runnable
                public void run() {
                    if (ChatFragmentNew.this.emoj_panel != null) {
                        ChatFragmentNew.this.emoj_panel.initEmoj(ChatFragmentNew.this.activity);
                    }
                    ChatFragmentNew.emojPanelChanged = false;
                }
            });
        }
    }

    public void refreshRandomJoinTip(final boolean z, final boolean z2) {
        if (getCurrentChannel() == null || this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.74
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ChatFragmentNew.this.custom_channel_setting_layout.setVisibility(8);
                    if (z) {
                        ChatFragmentNew.this.random_chat_tip_layout.setVisibility(8);
                        ChatFragmentNew.this.custom_chat_tip_layout.setVisibility(8);
                        ChatFragmentNew.this.random_chat_destory_tip_layout.setVisibility(8);
                        if (ChatFragmentNew.this.getCurrentChannel() != null) {
                            ChatFragmentNew.this.getCurrentChannel().setVisibility(8);
                        }
                    } else {
                        if (ChatFragmentNew.this.getCurrentChannel() != null) {
                            ChatFragmentNew.this.getCurrentChannel().setVisibility(0);
                        }
                        boolean z3 = (ChatFragmentNew.this.friendList != null && ChatFragmentNew.this.friendList.size() > 0) || (ChatFragmentNew.this.chatroomChannelList != null && ChatFragmentNew.this.chatroomChannelList.size() > 0);
                        ChatFragmentNew.this.custom_channel_setting_layout.setVisibility((ChatFragmentNew.this.getCurrentChannel().tab != 2 || ChatFragmentNew.this.isSettingCustomChannel || !StringUtils.isNotEmpty(ChatFragmentNew.this.customChannelId) || (!z3 && (z3 || !ChatServiceController.randomChatEnable))) ? 8 : 0);
                    }
                    ChatFragmentNew.this.random_room_join_tip_layout.setVisibility(z ? 0 : 8);
                    if (z2) {
                        ChatFragmentNew.this.retry_btn.setVisibility(8);
                        ChatFragmentNew.this.random_room_join_tip.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RANDOM_ROOM_JOINING));
                    } else {
                        ChatFragmentNew.this.retry_btn.setVisibility(0);
                        ChatFragmentNew.this.random_room_join_tip.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RANDOM_ROOM_JOIN_FAILED));
                    }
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
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatFragmentNew.75
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ChatFragmentNew.this.activity.hideRedPackagePopup();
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

    protected void onContentAreaTouched() {
        hideSoftKeyBoard();
        hideEmojPanel();
        this.replyField.clearFocus();
    }

    @Override // androidx.fragment.app.Fragment
    public void onSaveInstanceState(Bundle bundle) throws Throwable {
        super.onSaveInstanceState(bundle);
        if (this.customChannelChange) {
            ConfigManager.getInstance().saveLocalConfig();
            this.customChannelChange = false;
        }
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment, androidx.fragment.app.Fragment
    public void onDestroy() throws Throwable {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        if (this.customChannelChange) {
            ConfigManager.getInstance().saveLocalConfig();
            this.customChannelChange = false;
        }
        ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
        if (channel != null) {
            channel.hideSpecialMsg();
        }
        if (ChatServiceController.getCurrentChannelType() == 1) {
            ChatServiceController.getInstance().setGameMusiceEnable(true);
        }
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
            if (getRealtimeRightBtn() != null) {
                getRealtimeRightBtn().setOnClickListener(null);
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
        Button button2 = this.addReply;
        if (button2 != null) {
            button2.setOnClickListener(null);
            this.addReply = null;
        }
        AutoCompleteTextView autoCompleteTextView = this.replyField;
        if (autoCompleteTextView != null) {
            autoCompleteTextView.setOnEditorActionListener(null);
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
        this.buttonCountry = null;
        this.buttonAlliance = null;
        this.buttonCustom = null;
        this.tooltipLayout = null;
        this.tooltipLabel = null;
        this.tooltipArrow = null;
        this.buttonJoinAlliance = null;
        this.noAllianceTipText = null;
        this.hs__dragon_chat_tip_layout = null;
        this.dragon_chat_tip_text = null;
        SensorManager sensorManager = this.mManager;
        if (sensorManager != null) {
            sensorManager.unregisterListener(this);
            this.mManager = null;
        }
        ((ChatActivity) getActivity()).fragment = null;
        super.onDestroy();
    }

    private void initSensorListener() {
        SensorManager sensorManager = (SensorManager) this.activity.getSystemService("sensor");
        this.mManager = sensorManager;
        sensorManager.registerListener(this, sensorManager.getDefaultSensor(8), 3);
    }

    @Override // android.hardware.SensorEventListener
    public void onSensorChanged(SensorEvent sensorEvent) {
        if (sensorEvent.values == null || sensorEvent.sensor.getType() != 8) {
            return;
        }
        boolean z = ConfigManager.playAudioBySpeaker;
        if (r0[0] == 0.0d) {
            SDKLog.d(TAG, "hands up");
            ConfigManager.playAudioBySpeaker = false;
        } else {
            SDKLog.d(TAG, "hands moved");
            ConfigManager.playAudioBySpeaker = true;
        }
        boolean z2 = ConfigManager.playAudioBySpeaker;
    }

    @Override // androidx.fragment.app.Fragment
    public void onResume() {
        SDKLog.d(TAG, "onResume");
        super.onResume();
        if (ChatServiceController.getCurrentChannelType() == 3 || ChatServiceController.getCurrentChannelType() == 11) {
            String str = UserManager.getInstance().getCurrentMail().opponentName;
            if (StringUtils.isNotEmpty(str) && str.length() > 30) {
                str = str.substring(0, 30) + "...";
            }
            getTitleLabel().setText(str);
        } else if (ChatServiceController.getCurrentChannelType() == 6) {
            if (ChannelUtils.isRandomChat(this.customChannelType) && StringUtils.isNotEmpty(this.customChannelId)) {
                ChatChannel channel = ChannelManager.getInstance().getChannel(this.customChannelType, this.customChannelId);
                if (channel != null) {
                    this.custom_channel_name.setText(channel.customName);
                }
            } else {
                this.custom_channel_name.setText(UserManager.getInstance().getCurrentMail().opponentName);
            }
        }
        ChatChannel channel2 = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
        if (channel2 != null && StringUtils.isNotEmpty(channel2.draft)) {
            this.activity.showSoftKeyBoard(this.replyField);
            this.replyField.requestFocus();
        }
        if (dataChanged && getCurrentChannel() != null && getCurrentChannel().chatChannel != null) {
            SDKLog.d(TAG, "onResume chatfragment onMsgAdd");
            notifyDataSetChanged(ChatServiceController.getCurrentChannelType(), getCurrentChannel().chatChannel.channelID, true);
        }
        if (emojPanelChanged) {
            refreshEmojPanel();
        }
    }

    private boolean hasCurrentUser() {
        return (UserManager.getInstance().getCurrentUserId() == null || UserManager.getInstance().getCurrentUser() == null || UserManager.getInstance().getCurrentUser().userName == null) ? false : true;
    }

    private void initBlogUser() {
        if (ECGUtils.timeLineEnable() && hasCurrentUser()) {
            ITimeLine.Factory.instance().createUser(getContext().getApplicationContext(), UserManager.getInstance().getCurrentUserId(), UserManager.getInstance().getCurrentUser().serverId + "", UserManager.getInstance().getCurrentUser().userName, new ITimeLine.Listener() { // from class: com.elex.chatservice.view.ChatFragmentNew.76
                @Override // com.elex.chatservice.host.ITimeLine.Listener
                public void onFailed() {
                }

                @Override // com.elex.chatservice.host.ITimeLine.Listener
                public void onSuccess() {
                    ChatFragmentNew.this.showBlogIcon();
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showBlogIcon() {
        if (ChatServiceController.isInMailDialog() || !ECGUtils.timeLineEnable() || !ITimeLine.Factory.instance().hasUser() || getBlogButton() == null) {
            return;
        }
        getBlogButton().setVisibility(0);
        getBlogButton().setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatFragmentNew.77
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ChatFragmentNew.this.startActivity(new Intent(ITimeLine.Factory.ACTION));
            }
        });
    }
}
