package com.elex.chatservice.view.allianceshare;

import android.content.Intent;
import android.graphics.Point;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.widget.AbsListView;
import android.widget.Button;
import android.widget.EditText;
import android.widget.ListAdapter;
import android.widget.ListView;
import android.widget.RelativeLayout;
import android.widget.TextView;
import androidx.fragment.app.FragmentActivity;
import com.bumptech.glide.Glide;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.AllianceShareActivity;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import com.elex.chatservice.view.allianceshare.adapter.AllianceShareListAdapter;
import com.elex.chatservice.view.allianceshare.model.AllianceShareComment;
import com.elex.chatservice.view.allianceshare.model.ImageItem;
import com.elex.chatservice.view.allianceshare.util.AllianceShareManager;
import com.elex.timeline.manager.TimeLineDot;
import com.facebook.internal.security.CertificateUtil;
import com.lee.pullrefresh.ui.PullToRefreshBase;
import com.lee.pullrefresh.ui.PullToRefreshListView;
import io.branch.referral.BranchViewHandler;
import java.util.Timer;
import java.util.TimerTask;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceShareListActivity extends MyActionBarActivity {
    private static boolean dataChanged = false;
    private static int lastScrollX = -1;
    private static int lastScrollY = -1;
    private static final int sendButtonBaseHeight = 50;
    private static final int sendButtonBaseWidth = 51;
    private PullToRefreshListView allianceShareListView;
    private EditText comment_edit;
    private RelativeLayout comment_input_layout;
    private int initTime;
    private ListView mListView;
    private Timer mTimer;
    private TimerTask mTimerTask;
    private TextView nullAllianceShareTip;
    private Button sendCommentBtn;
    private Timer timer;
    public AllianceShareListAdapter adapter = null;
    private String currentNoticeUid = "";
    private String currentAtUid = "";
    private String currentFid = "";
    private PopupWindows deleltePopupMenu = null;
    private boolean adjustSizeCompleted = false;
    private int inputEditTopPos = 0;
    private int currentAllianceSharePosition = -1;
    private int currentListItemHeight = 0;
    private int currentCommentOffset = 0;
    public boolean onEnter = false;

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        ChatServiceController.toggleFullScreen(false, true, this);
        super.onCreate(bundle);
        ((LayoutInflater) getSystemService("layout_inflater")).inflate(R.layout.cs__alliance_share_list_fragment, (ViewGroup) this.fragment_holder, true);
        ChatServiceController.setCurrentChannelType(5);
        this.titleLabel.setText(LanguageManager.getLangByKey(LanguageKeys.ALLIANCE_SHARE));
        showRightBtn(this.allianceShareBtn);
        this.allianceShareListView = (PullToRefreshListView) findViewById(R.id.allianceShareListView);
        this.comment_input_layout = (RelativeLayout) findViewById(R.id.comment_input_layout);
        this.comment_edit = (EditText) findViewById(R.id.comment_edit);
        this.sendCommentBtn = (Button) findViewById(R.id.sendCommentBtn);
        TextView textView = (TextView) findViewById(R.id.nullAllianceShareTip);
        this.nullAllianceShareTip = textView;
        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_NO_ALLIANCE_SHARE));
        this.nullAllianceShareTip.setVisibility(8);
        this.allianceShareListView.setLanguage(LanguageManager.getLangByKey(LanguageKeys.TIP_LOADING));
        this.allianceShareListView.setLoadTextCorlor(-2046294);
        this.allianceShareListView.setPullLoadEnabled(false);
        this.allianceShareListView.setPullRefreshEnabled(false);
        refreshScrollLoadEnabled();
        ListView refreshableView = this.allianceShareListView.getRefreshableView();
        this.mListView = refreshableView;
        refreshableView.setCacheColorHint(0);
        this.mListView.setDivider(getResources().getDrawable(R.drawable.share_list_divier));
        this.allianceShareListView.setOnScrollListener(new AbsListView.OnScrollListener() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.1
            @Override // android.widget.AbsListView.OnScrollListener
            public void onScroll(AbsListView absListView, int i, int i2, int i3) {
            }

            @Override // android.widget.AbsListView.OnScrollListener
            public void onScrollStateChanged(AbsListView absListView, int i) {
                if (i == 2) {
                    Glide.with((FragmentActivity) AllianceShareListActivity.this).pauseRequests();
                } else {
                    Glide.with((FragmentActivity) AllianceShareListActivity.this).resumeRequests();
                }
            }
        });
        this.comment_input_layout.setVisibility(4);
        this.comment_input_layout.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.2
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                int[] iArr = {0, 0};
                AllianceShareListActivity.this.comment_input_layout.getLocationInWindow(iArr);
                if (AllianceShareListActivity.this.inputEditTopPos != 0 || iArr[1] >= ScaleUtil.getScreenHeight() + BranchViewHandler.BRANCH_VIEW_ERR_ALREADY_SHOWING) {
                    return;
                }
                AllianceShareListActivity.this.inputEditTopPos = ScaleUtil.getScreenHeight() - iArr[1];
                if (AllianceShareListActivity.this.currentListItemHeight == 0 || AllianceShareListActivity.this.currentAllianceSharePosition == -1) {
                    return;
                }
                final int height = (AllianceShareListActivity.this.mListView.getHeight() - (AllianceShareListActivity.this.currentListItemHeight + AllianceShareListActivity.this.inputEditTopPos)) + AllianceShareListActivity.this.currentCommentOffset;
                AllianceShareListActivity.this.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.2.1
                    @Override // java.lang.Runnable
                    public void run() {
                        AllianceShareListActivity.this.mListView.setSelectionFromTop(AllianceShareListActivity.this.currentAllianceSharePosition, height);
                        AllianceShareListActivity.this.currentListItemHeight = 0;
                        AllianceShareListActivity.this.currentAllianceSharePosition = -1;
                    }
                });
            }
        });
        this.comment_edit.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.3
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                AllianceShareListActivity.this.hidePopupMenu();
                return false;
            }
        });
        this.sendCommentBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (AllianceShareListActivity.this.comment_edit.getText().length() > 0) {
                    System.out.println("评论了: " + AllianceShareListActivity.this.comment_edit.getText().toString());
                    JniController.getInstance().excuteJNIVoidMethod("sendAllianceCircleCommand", new Object[]{"", 102, AllianceShareListActivity.this.comment_edit.getText().toString(), "", AllianceShareListActivity.this.currentFid, AllianceShareListActivity.this.currentAtUid, AllianceShareListActivity.this.currentNoticeUid, "alliance"});
                }
                AllianceShareListActivity.this.resetState();
            }
        });
        this.allianceShareListView.setOnRefreshListener(new PullToRefreshBase.OnRefreshListener<ListView>() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.5
            @Override // com.lee.pullrefresh.ui.PullToRefreshBase.OnRefreshListener
            public void onPullDownToRefresh(PullToRefreshBase<ListView> pullToRefreshBase) {
            }

            @Override // com.lee.pullrefresh.ui.PullToRefreshBase.OnRefreshListener
            public void onPullUpToRefresh(PullToRefreshBase<ListView> pullToRefreshBase) {
                if (AllianceShareListActivity.this.adapter != null) {
                    AllianceShareListActivity.this.adapter.isLoadingMore = true;
                }
                AllianceShareManager.getInstance().loadMoreHistoryAllianceShare();
            }
        });
        this.fragmentLayout.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.6
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                AllianceShareListActivity.this.adjustHeight();
            }
        });
        createList();
        renderList();
        int currentTime = TimeManager.getInstance().getCurrentTime();
        this.initTime = currentTime;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, "initTime", Integer.valueOf(currentTime));
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        if (i == 65500 && AllianceShareManager.getInstance().getSelectedImageSize() < 9 && i2 == -1 && StringUtils.isNotEmpty(AllianceShareActivity.currentPhotoPath)) {
            ImageItem imageItem = new ImageItem();
            imageItem.sourcePath = AllianceShareActivity.currentPhotoPath;
            AllianceShareManager.getInstance().putSelectedImage(imageItem.sourcePath, imageItem);
            ServiceInterface.showPublishAllianceShareActivity(this, true);
        }
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        int currentTime = TimeManager.getInstance().getCurrentTime() - this.initTime;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, TimeLineDot.STARY_TIME, Integer.valueOf(currentTime));
        LogUtil.trackAllianceShareStayTime(currentTime);
        AllianceShareManager.getInstance().goOffline();
        resetCurrentCommentInfo();
        stopLoadTimer();
        this.nullAllianceShareTip.setVisibility(8);
        this.onEnter = false;
        if (AllianceShareManager.localNewestAllianceShareTime >= AllianceShareManager.remoteNewestAllianceShareTime) {
            JniController.getInstance().excuteJNIVoidMethod("postNewAllianceShare", null);
        }
        super.onDestroy();
    }

    public void refreshAllianceShareNotice() {
        AllianceShareListAdapter allianceShareListAdapter = this.adapter;
        if (allianceShareListAdapter != null) {
            allianceShareListAdapter.notifyDataSetChangedOnUI();
        }
    }

    public void onLoadMoreComplete() {
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.7
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (AllianceShareListActivity.this.allianceShareListView != null) {
                        AllianceShareListActivity.this.allianceShareListView.onPullDownRefreshComplete();
                        AllianceShareListActivity.this.allianceShareListView.onPullUpRefreshComplete();
                    }
                    if (AllianceShareListActivity.this.adapter != null) {
                        AllianceShareListActivity.this.adapter.isLoadingMore = false;
                        AllianceShareListActivity.this.adapter.notifyDataSetChangedOnUI();
                    }
                    AllianceShareListActivity.this.hideProgressBar();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    protected void createList() {
        this.adapter = new AllianceShareListAdapter(this);
    }

    public static void onAllianceShareDataChanged() {
        dataChanged = true;
        if (ChatServiceController.getAllianceShareListActivity() != null) {
            try {
                ChatServiceController.getAllianceShareListActivity().refreshLoadState();
                ChatServiceController.getAllianceShareListActivity().notifyDataSetChanged();
                dataChanged = false;
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
    }

    private void refreshLoadState() {
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.8
            @Override // java.lang.Runnable
            public void run() {
                AllianceShareListActivity.this.nullAllianceShareTip.setVisibility(8);
                AllianceShareListActivity.this.stopLoadTimer();
                AllianceShareListActivity.this.refreshScrollLoadEnabled();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void stopLoadTimer() {
        hideProgressBar();
        Timer timer = this.timer;
        if (timer != null) {
            timer.cancel();
            this.timer.purge();
            this.timer = null;
        }
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
        AllianceShareManager.getInstance().goOnline();
        refreshScrollLoadEnabled();
        if (!AllianceShareManager.getInstance().isAllianceShareDataExist() && !this.onEnter) {
            showProgressBar();
            this.timer = new Timer();
            this.timer.schedule(new TimerTask() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.9
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    AllianceShareListActivity.this.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.9.1
                        @Override // java.lang.Runnable
                        public void run() {
                            AllianceShareListActivity.this.nullAllianceShareTip.setVisibility(0);
                            AllianceShareListActivity.this.stopLoadTimer();
                        }
                    });
                }
            }, 10000L);
        }
        if (dataChanged) {
            this.nullAllianceShareTip.setVisibility(8);
            System.out.println("alliancesharelistfragment onResume 2");
            notifyDataSetChanged();
            dataChanged = false;
        }
        this.onEnter = true;
    }

    protected void renderList() {
        System.out.println("alliance adapter renderList");
        AllianceShareListAdapter allianceShareListAdapter = this.adapter;
        if (allianceShareListAdapter != null) {
            this.mListView.setAdapter((ListAdapter) allianceShareListAdapter);
        }
        restorePosition();
        hideProgressBar();
    }

    protected void restorePosition() {
        int i = lastScrollX;
        int i2 = lastScrollY;
        if (i != -1) {
            this.mListView.setSelectionFromTop(i, i2);
        }
        lastScrollY = -1;
        lastScrollX = -1;
    }

    public void saveState() {
        if (getCurrentPos() != null) {
            lastScrollX = getCurrentPos().x;
            lastScrollY = getCurrentPos().y;
        }
    }

    protected Point getCurrentPos() {
        ListView listView = this.mListView;
        if (listView == null) {
            return null;
        }
        int firstVisiblePosition = listView.getFirstVisiblePosition();
        View childAt = this.mListView.getChildAt(0);
        System.out.println("v.height");
        return new Point(firstVisiblePosition, childAt != null ? childAt.getTop() - this.mListView.getPaddingTop() : 0);
    }

    public void notifyDataSetChanged() {
        try {
            AllianceShareListAdapter allianceShareListAdapter = this.adapter;
            if (allianceShareListAdapter != null) {
                allianceShareListAdapter.notifyDataSetChangedOnUI();
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    private void resetCurrentCommentInfo() {
        this.currentNoticeUid = "";
        this.currentAtUid = "";
        this.currentFid = "";
    }

    public void createTimerTask() {
        stopTimerTask();
        this.mTimer = new Timer();
        TimerTask timerTask = new TimerTask() { // from class: com.elex.chatservice.view.allianceshare.AllianceShareListActivity.10
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                AllianceShareListActivity.this.onLoadMoreComplete();
            }
        };
        this.mTimerTask = timerTask;
        Timer timer = this.mTimer;
        if (timer != null) {
            timer.schedule(timerTask, 5000L);
        }
    }

    private void stopTimerTask() {
        Timer timer = this.mTimer;
        if (timer != null) {
            timer.cancel();
            this.mTimer.purge();
            this.mTimer = null;
        }
    }

    public void adjustHeight() {
        if (!ConfigManager.getInstance().scaleFontandUI) {
            if (this.sendCommentBtn.getWidth() == 0 || this.adjustSizeCompleted) {
                return;
            }
            this.adjustSizeCompleted = true;
            return;
        }
        if (this.adjustSizeCompleted || this.sendCommentBtn.getWidth() == 0) {
            return;
        }
        RelativeLayout.LayoutParams layoutParams = (RelativeLayout.LayoutParams) this.sendCommentBtn.getLayoutParams();
        layoutParams.width = (int) (ConfigManager.scaleRatioButton * 51.0d);
        layoutParams.height = (int) (ConfigManager.scaleRatioButton * 50.0d);
        this.sendCommentBtn.setLayoutParams(layoutParams);
        RelativeLayout.LayoutParams layoutParams2 = (RelativeLayout.LayoutParams) this.comment_edit.getLayoutParams();
        layoutParams2.height = (int) (ConfigManager.scaleRatioButton * 50.0d);
        this.comment_edit.setLayoutParams(layoutParams2);
        ScaleUtil.adjustTextSize(this.comment_edit, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.nullAllianceShareTip, ConfigManager.scaleRatio);
        this.adjustSizeCompleted = true;
    }

    public void resetState() {
        hideSoftKeyBoard();
        hidePopupMenu();
        hideCommentInputLayout();
        AllianceShareListAdapter allianceShareListAdapter = this.adapter;
        if (allianceShareListAdapter != null) {
            allianceShareListAdapter.hideCommentLikeMenu();
        }
    }

    public void showCommentInputLayout(int i, int i2, String str, String str2, String str3, String str4) {
        View childAt;
        if (this.isSoftKeyBoardVisibile) {
            this.comment_input_layout.setVisibility(4);
            hideSoftKeyBoard();
            return;
        }
        this.comment_input_layout.setVisibility(0);
        this.comment_edit.setText("");
        this.comment_edit.requestFocus();
        this.currentAllianceSharePosition = i;
        this.currentCommentOffset = i2;
        showSoftKeyBoard(this.comment_edit);
        int firstVisiblePosition = i - this.mListView.getFirstVisiblePosition();
        if (firstVisiblePosition < this.adapter.getCount() && firstVisiblePosition >= 0 && (childAt = this.mListView.getChildAt(firstVisiblePosition)) != null) {
            if (this.inputEditTopPos != 0) {
                this.currentListItemHeight = 0;
                this.mListView.setSelectionFromTop(i, (this.mListView.getHeight() - (childAt.getHeight() + this.inputEditTopPos)) + i2);
            } else {
                this.currentListItemHeight = childAt.getHeight();
            }
        }
        this.currentNoticeUid = str3;
        this.currentAtUid = str2;
        this.currentFid = str;
        if (StringUtils.isEmpty(str4)) {
            this.comment_edit.setHint(LanguageManager.getLangByKey(LanguageKeys.BTN_COMMENT));
            return;
        }
        this.comment_edit.setHint(LanguageManager.getLangByKey(LanguageKeys.BTN_REPLY) + str4 + CertificateUtil.DELIMITER);
    }

    public void hideCommentInputLayout() {
        RelativeLayout relativeLayout = this.comment_input_layout;
        if (relativeLayout != null && relativeLayout.getVisibility() != 4) {
            this.comment_input_layout.setVisibility(4);
        }
        resetCurrentCommentInfo();
    }

    public void showAllianceShareCommentDeletePopupWindow(View view, AllianceShareComment allianceShareComment, String str) {
        PopupWindows popupWindows = new PopupWindows(this, allianceShareComment, str);
        this.deleltePopupMenu = popupWindows;
        popupWindows.showAtLocation(view, 80, 0, 0);
    }

    public void hideAllianceShareCommentDeletePopupWindow() {
        PopupWindows popupWindows = this.deleltePopupMenu;
        if (popupWindows == null || !popupWindows.isShowing()) {
            return;
        }
        this.deleltePopupMenu.dismiss();
    }

    public void refreshScrollLoadEnabled() {
        if (!AllianceShareManager.getInstance().isAllianceShareDataExist() || this.allianceShareListView.isScrollLoadEnabled()) {
            return;
        }
        this.allianceShareListView.setScrollLoadEnabled(true);
    }

    public void showLoadFooter(boolean z) {
        this.allianceShareListView.showFooterLayout(z);
    }
}
