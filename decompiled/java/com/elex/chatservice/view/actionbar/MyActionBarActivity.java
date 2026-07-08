package com.elex.chatservice.view.actionbar;

import android.graphics.drawable.AnimationDrawable;
import android.graphics.drawable.Drawable;
import android.os.Bundle;
import android.os.PowerManager;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.view.animation.Animation;
import android.view.animation.AnimationUtils;
import android.view.animation.AnticipateInterpolator;
import android.view.animation.RotateAnimation;
import android.view.inputmethod.InputMethodManager;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import android.widget.TextView;
import androidx.fragment.app.Fragment;
import androidx.fragment.app.FragmentActivity;
import androidx.fragment.app.FragmentTransaction;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.RedPackageManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.FlyMutiRewardInfo;
import com.elex.chatservice.model.FlyRewardInfo;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LocalConfig;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.CompatibleApiUtil;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.PermissionManager;
import com.elex.chatservice.util.ResUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.ICocos2dxScreenLockListener;
import com.elex.chatservice.view.allianceshare.PopupWindows;
import com.nineoldandroids.animation.Animator;
import com.nineoldandroids.animation.AnimatorSet;
import com.nineoldandroids.animation.ObjectAnimator;
import com.nineoldandroids.view.ViewHelper;
import java.util.List;
import java.util.Timer;
import java.util.TimerTask;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Marker;

/* JADX INFO: loaded from: classes3.dex */
public abstract class MyActionBarActivity extends FragmentActivity {
    private static final String TAG = "MyActionBarActivity";
    public static boolean isReturnFromScreenLock = false;
    public static ICocos2dxScreenLockListener previousActivity;
    public RelativeLayout actionbarLayout;
    private FrameLayout actionbar_layout;
    public ProgressBar activityProgressBar;
    public Button allianceShareBtn;
    public Button allianceShareSend;
    public Button backButton;
    public Button blogButton;
    protected Bundle bundle;
    public Button editButton;
    public ActionBarFragment fragment;
    protected Class<?> fragmentClass;
    protected int fragmentHolderId;
    protected RelativeLayout fragmentLayout;
    public FrameLayout fragment_holder;
    public Button imageChooseComfirmButton;
    public Button imageDelButton;
    private LayoutInflater inflater;
    public TextView loading_textview;
    private View mContentView;
    private ImageView mail_pull1;
    private ImageView mail_pull2;
    private Animation mail_state_anim2;
    private FrameLayout mail_state_layout;
    public FrameLayout nearby_btn_layout;
    private ImageView nearby_unread_bg;
    private TextView nearby_unread_num;
    private AnimatorSet networkErrorAnimSet;
    private FrameLayout network_state_layout;
    private ImageView network_state_view;
    private ViewTreeObserver.OnGlobalLayoutListener onGlobalLayoutListener;
    public Button optionButton;
    public LinearLayout realtime_btn;
    private ImageView realtime_btn_image;
    public TextView realtime_btn_text;
    private ImageView red_package_HeaderPicContainer;
    private View red_package_background_layout;
    private TextView red_package_detail;
    private ImageView red_package_open_btn;
    private FrameLayout red_package_root_layout;
    private ImageView red_package_senderHeaderPic;
    private TextView red_package_sendername;
    private TextView red_package_sendertip;
    private LinearLayout red_package_unhandlelayout;
    private TextView red_package_warning;
    private LinearLayout red_package_warning_layout;
    public Button returnButton;
    private Timer rewardTimer;
    private TimerTask rewardTimerTask;
    public FrameLayout reward_fly_layout;
    public LinearLayout reward_loading_layout;
    private long screenLockTime;
    public Button showFriend;
    public TextView showNearbyMsgBtn;
    public Button showNearbyPeopleBtn;
    public TextView titleLabel;
    public Button writeButton;
    private MsgItem redPackageItem = null;
    private PopupWindows popupMenu = null;
    private AnimationDrawable network_state_animation = null;
    private boolean adjustSizeCompleted = false;
    private boolean adjustRedPackageSizeCompleted = false;
    protected boolean isExiting = false;
    private boolean isScreenLocked = false;
    public boolean isSoftKeyBoardVisibile = false;

    protected void showBackground() {
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        getWindow().getDecorView().setLayoutDirection(0);
        ChatServiceController.setCurrentActivity(this);
        ServiceInterface.pushActivity(this);
        this.inflater = (LayoutInflater) getSystemService("layout_inflater");
        setContentView(R.layout.cs__chat_activity);
        getWindow().setBackgroundDrawable(null);
        if (ConfigManager.getInstance().scaleFontandUI) {
            ConfigManager.calcScale(this);
        }
        this.actionbar_layout = (FrameLayout) findViewById(R.id.actionbar_layout);
        this.backButton = (Button) findViewById(R.id.cs__actionbar_backButton);
        this.titleLabel = (TextView) findViewById(R.id.cs__actionbar_titleLabel);
        this.optionButton = (Button) findViewById(R.id.cs__actionbar_optionButton);
        this.editButton = (Button) findViewById(R.id.cs__actionbar_editButton);
        this.blogButton = (Button) findViewById(R.id.cs__actionbar_blogButton);
        this.writeButton = (Button) findViewById(R.id.cs__actionbar_writeButton);
        this.returnButton = (Button) findViewById(R.id.cs__actionbar_returnButton);
        this.showFriend = (Button) findViewById(R.id.cs__actionbar_showFriendButton);
        this.showNearbyPeopleBtn = (Button) findViewById(R.id.cs__actionbar_showNearbyButton);
        this.showNearbyMsgBtn = (TextView) findViewById(R.id.cs__actionbar_showNearbyMsgButton);
        this.allianceShareBtn = (Button) findViewById(R.id.cs__actionbar_allianceCircleButton);
        this.imageChooseComfirmButton = (Button) findViewById(R.id.cs__actionbar_imageChooseComfirmButton);
        this.imageDelButton = (Button) findViewById(R.id.cs__actionbar_imageDelButton);
        this.allianceShareSend = (Button) findViewById(R.id.cs__actionbar_allianceShareSendButton);
        this.actionbarLayout = (RelativeLayout) findViewById(R.id.cs__actionbar_layout);
        this.fragmentLayout = (RelativeLayout) findViewById(R.id.cs__activity_fragment_layout);
        this.network_state_view = (ImageView) findViewById(R.id.network_state_view);
        this.network_state_layout = (FrameLayout) findViewById(R.id.network_state_layout);
        this.nearby_btn_layout = (FrameLayout) findViewById(R.id.nearby_btn_layout);
        this.nearby_unread_bg = (ImageView) findViewById(R.id.nearby_unread_bg);
        this.nearby_unread_num = (TextView) findViewById(R.id.nearby_unread_num);
        this.realtime_btn = (LinearLayout) findViewById(R.id.realtime_btn);
        this.realtime_btn_image = (ImageView) findViewById(R.id.realtime_btn_image);
        this.realtime_btn_text = (TextView) findViewById(R.id.realtime_btn_text);
        this.mail_state_layout = (FrameLayout) findViewById(R.id.mail_state_layout);
        this.mail_pull1 = (ImageView) findViewById(R.id.mail_pull1);
        this.mail_pull2 = (ImageView) findViewById(R.id.mail_pull2);
        Button button = this.allianceShareBtn;
        if (button != null) {
            button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (MyActionBarActivity.this.popupMenu == null) {
                        MyActionBarActivity.this.popupMenu = new PopupWindows(MyActionBarActivity.this);
                    }
                    if (MyActionBarActivity.this.popupMenu.isShowing()) {
                        return;
                    }
                    MyActionBarActivity.this.popupMenu.showAtLocation(view, 80, 0, 0);
                }
            });
        }
        FrameLayout frameLayout = this.red_package_root_layout;
        if (frameLayout != null) {
            frameLayout.setVisibility(8);
        }
        Button button2 = this.backButton;
        if (button2 != null) {
            button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.2
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    MyActionBarActivity.this.onBackButtonClick();
                }
            });
        }
        int i = R.id.cs__activity_fragment_holder;
        this.fragmentHolderId = i;
        FrameLayout frameLayout2 = (FrameLayout) findViewById(i);
        this.fragment_holder = frameLayout2;
        View view = this.mContentView;
        if (view != null) {
            frameLayout2.addView(view);
        }
        this.activityProgressBar = (ProgressBar) findViewById(R.id.cs__activity_progress_bar);
        hideProgressBar();
        LinearLayout linearLayout = (LinearLayout) findViewById(R.id.reward_loading_layout);
        this.reward_loading_layout = linearLayout;
        ViewHelper.setAlpha(linearLayout, 0.4f);
        hideRewardLoadingPopup();
        this.loading_textview = (TextView) findViewById(R.id.loading_textview);
        this.reward_fly_layout = (FrameLayout) findViewById(R.id.reward_fly_layout);
        Class<?> cls = this.fragmentClass;
        if (cls != null) {
            showFragment(cls.getName());
        }
        showBackground();
        ScaleUtil.initialize(this);
        this.onGlobalLayoutListener = new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.3
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                MyActionBarActivity.this.adjustSize();
            }
        };
        this.actionbar_layout.getViewTreeObserver().addOnGlobalLayoutListener(this.onGlobalLayoutListener);
    }

    public void showRightBtn(View view) {
        this.optionButton.setVisibility(8);
        this.returnButton.setVisibility(8);
        this.editButton.setVisibility(8);
        this.blogButton.setVisibility(8);
        this.writeButton.setVisibility(8);
        this.showFriend.setVisibility(8);
        this.showNearbyPeopleBtn.setVisibility(8);
        this.nearby_btn_layout.setVisibility(8);
        this.realtime_btn.setVisibility(8);
        this.imageDelButton.setVisibility(8);
        this.imageChooseComfirmButton.setVisibility(8);
        this.allianceShareBtn.setVisibility(8);
        this.allianceShareSend.setVisibility(8);
        if (view != null) {
            view.setVisibility(0);
        }
    }

    public void refreshNearbyUnreadCount() {
        ChatChannel nearbyChannel;
        this.nearby_unread_bg.setVisibility(8);
        this.nearby_unread_num.setVisibility(8);
        if (!MailManager.nearbyEnable || ChatServiceController.getNearByListActivity() == null || (nearbyChannel = ChannelManager.getInstance().getNearbyChannel()) == null || nearbyChannel.unreadCount <= 0) {
            return;
        }
        this.nearby_unread_bg.setVisibility(0);
        this.nearby_unread_num.setVisibility(0);
        this.nearby_unread_num.setText("" + nearbyChannel.unreadCount);
    }

    public void hidePopupMenu() {
        PopupWindows popupWindows = this.popupMenu;
        if (popupWindows == null || !popupWindows.isShowing()) {
            return;
        }
        this.popupMenu.dismiss();
    }

    private void stopRewardTimer() {
        TimerTask timerTask = this.rewardTimerTask;
        if (timerTask != null) {
            timerTask.cancel();
        }
        Timer timer = this.rewardTimer;
        if (timer != null) {
            timer.cancel();
            this.rewardTimer.purge();
            this.rewardTimer = null;
        }
    }

    public void showRewardLoadingPopup() {
        this.reward_loading_layout.setVisibility(0);
        stopRewardTimer();
        this.rewardTimer = new Timer(ThreadFactoryUtils.timerName(TAG));
        TimerTask timerTask = new TimerTask() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.4
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                if (ChatServiceController.getCurrentActivity() != null) {
                    ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.4.1
                        @Override // java.lang.Runnable
                        public void run() {
                            MyActionBarActivity.this.hideRewardLoadingPopup();
                        }
                    });
                }
            }
        };
        this.rewardTimerTask = timerTask;
        this.rewardTimer.schedule(timerTask, 5000L);
    }

    public void hideRewardLoadingPopup() {
        LinearLayout linearLayout = this.reward_loading_layout;
        if (linearLayout != null && linearLayout.getVisibility() != 8) {
            this.reward_loading_layout.setVisibility(8);
        }
        stopRewardTimer();
    }

    private View.OnClickListener createOnClickLinstener(final String str, final MsgItem msgItem) {
        return new View.OnClickListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "pickRedPackage", this);
                if (str.equals("pickRedPackage")) {
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "actionName.equals pickRedPackage", this);
                    msgItem.handleRedPackageFinishState();
                    if (msgItem.messageState == 3) {
                        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "msgItem.sendState == MsgItem.FINISH", this);
                        if (ChatServiceController.getChatFragment() != null) {
                            ChatServiceController.getChatFragment().showRedPackageConfirm(msgItem);
                            return;
                        }
                        return;
                    }
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "msgItem.sendState ！= MsgItem.FINISH", this);
                    JniController.getInstance().excuteJNIVoidMethod("getRedPackageStatus", new Object[]{msgItem.attachmentId});
                    return;
                }
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "actionName.not equals pickRedPackage", this);
                MyActionBarActivity.this.hideRedPackagePopup();
                if (RedPackageManager.isNewUIEnable()) {
                    RedPackageManager.showRedPackageDetail(ChatServiceController.getCurrentActivity(), msgItem, str);
                } else {
                    ChatServiceController.doHostAction(str, "", "", msgItem.attachmentId, true);
                }
            }
        };
    }

    public MsgItem getRedPackagePopItem() {
        return this.redPackageItem;
    }

    private void showRedPackageBtnAnimation() {
        if (this.red_package_open_btn == null) {
            return;
        }
        final RotateAnimation rotateAnimation = new RotateAnimation(-15.0f, 15.0f, 1, 0.5f, 1, 0.6f);
        rotateAnimation.setRepeatCount(3);
        rotateAnimation.setDuration(100L);
        rotateAnimation.setRepeatMode(1);
        final RotateAnimation rotateAnimation2 = new RotateAnimation(0.0f, 0.0f, 1, 0.43f, 1, 0.5f);
        rotateAnimation2.setDuration(2000L);
        rotateAnimation2.setAnimationListener(new Animation.AnimationListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.6
            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationRepeat(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationStart(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationEnd(Animation animation) {
                rotateAnimation.reset();
                MyActionBarActivity.this.red_package_open_btn.setAnimation(rotateAnimation);
                rotateAnimation.startNow();
                rotateAnimation2.cancel();
            }
        });
        rotateAnimation.setAnimationListener(new Animation.AnimationListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.7
            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationRepeat(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationStart(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationEnd(Animation animation) {
                rotateAnimation2.reset();
                MyActionBarActivity.this.red_package_open_btn.setAnimation(rotateAnimation2);
                rotateAnimation2.startNow();
                rotateAnimation.cancel();
            }
        });
        this.red_package_open_btn.setAnimation(rotateAnimation);
        rotateAnimation.startNow();
    }

    private void setHeadImageLayoutParams() {
        int iDip2px = (int) (((double) ScaleUtil.dip2px(this, 42)) * ConfigManager.scaleRatio * getScreenCorrectionFactor());
        int iDip2px2 = (int) (((double) ScaleUtil.dip2px(this, 39)) * ConfigManager.scaleRatio * getScreenCorrectionFactor());
        ImageView imageView = this.red_package_senderHeaderPic;
        if (imageView != null) {
            FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) imageView.getLayoutParams();
            layoutParams.width = iDip2px2;
            layoutParams.height = iDip2px2;
            this.red_package_senderHeaderPic.setLayoutParams(layoutParams);
        }
        ImageView imageView2 = this.red_package_HeaderPicContainer;
        if (imageView2 != null) {
            FrameLayout.LayoutParams layoutParams2 = (FrameLayout.LayoutParams) imageView2.getLayoutParams();
            layoutParams2.width = iDip2px;
            layoutParams2.height = iDip2px;
            this.red_package_HeaderPicContainer.setLayoutParams(layoutParams2);
        }
    }

    public void showRedPackagePopup(MsgItem msgItem) {
        if (this.red_package_root_layout == null) {
            this.red_package_root_layout = (FrameLayout) findViewById(R.id.red_package_root_layout);
        }
        if (this.red_package_background_layout == null) {
            this.red_package_background_layout = findViewById(R.id.red_package_background_layout);
        }
        if (this.red_package_sendername == null) {
            this.red_package_sendername = (TextView) findViewById(R.id.red_package_sendername);
        }
        if (this.red_package_sendertip == null) {
            this.red_package_sendertip = (TextView) findViewById(R.id.red_package_sendertip);
        }
        if (this.red_package_senderHeaderPic == null) {
            this.red_package_senderHeaderPic = (ImageView) findViewById(R.id.red_package_senderHeaderPic);
        }
        if (this.red_package_HeaderPicContainer == null) {
            this.red_package_HeaderPicContainer = (ImageView) findViewById(R.id.red_package_HeaderPicContainer);
        }
        if (this.red_package_detail == null) {
            this.red_package_detail = (TextView) findViewById(R.id.red_package_detail);
        }
        if (this.red_package_warning == null) {
            this.red_package_warning = (TextView) findViewById(R.id.red_package_warning);
        }
        if (this.red_package_warning_layout == null) {
            this.red_package_warning_layout = (LinearLayout) findViewById(R.id.red_package_warning_layout);
        }
        if (this.red_package_open_btn == null) {
            this.red_package_open_btn = (ImageView) findViewById(R.id.red_package_open_btn);
        }
        if (this.red_package_unhandlelayout == null) {
            this.red_package_unhandlelayout = (LinearLayout) findViewById(R.id.red_package_unhandlelayout);
        }
        FrameLayout frameLayout = this.red_package_root_layout;
        if (frameLayout != null) {
            frameLayout.setVisibility(8);
        }
        adjustRedPackageSize();
        View view = this.red_package_background_layout;
        if (view != null) {
            view.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.8
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    MyActionBarActivity.this.hideRedPackagePopup();
                }
            });
            this.red_package_background_layout.setVisibility(0);
        }
        FrameLayout frameLayout2 = this.red_package_root_layout;
        if (frameLayout2 != null && frameLayout2.getVisibility() != 0) {
            this.red_package_root_layout.setVisibility(0);
        }
        FrameLayout frameLayout3 = this.red_package_root_layout;
        if (frameLayout3 != null) {
            ViewHelper.setAlpha(frameLayout3, 1.0f);
            ViewHelper.setScaleX(this.red_package_root_layout, 1.0f);
            ViewHelper.setScaleY(this.red_package_root_layout, 1.0f);
        }
        showRedPackageBtnAnimation();
        this.redPackageItem = msgItem;
        ImageView imageView = this.red_package_open_btn;
        if (imageView != null) {
            imageView.setOnClickListener(createOnClickLinstener("pickRedPackage", msgItem));
        }
        TextView textView = this.red_package_detail;
        if (textView != null) {
            textView.setOnClickListener(createOnClickLinstener("viewRedPackage", msgItem));
        }
        if (this.red_package_senderHeaderPic != null) {
            ImageUtil.setHeadImage(this, msgItem.getHeadPic(), this.red_package_senderHeaderPic, msgItem.getUser());
        }
        setHeadImageLayoutParams();
        TextView textView2 = this.red_package_sendername;
        if (textView2 != null) {
            textView2.setText(msgItem.getName());
        }
        TextView textView3 = this.red_package_sendertip;
        if (textView3 != null) {
            textView3.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_SEND_RED_PACKAGE, LanguageManager.getLangByKey("104983")));
        }
        TextView textView4 = this.red_package_detail;
        if (textView4 != null) {
            textView4.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RED_PACKAGE_DETAIL));
        }
        if (this.red_package_unhandlelayout == null || this.red_package_warning_layout == null) {
            return;
        }
        if (msgItem.messageState == 1) {
            this.red_package_unhandlelayout.setVisibility(0);
            this.red_package_warning_layout.setVisibility(8);
            return;
        }
        if (msgItem.messageState == 2) {
            this.red_package_unhandlelayout.setVisibility(8);
            this.red_package_warning_layout.setVisibility(0);
            TextView textView5 = this.red_package_warning;
            if (textView5 != null) {
                textView5.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RED_PACKAGE_NO_MONEY));
                return;
            }
            return;
        }
        if (msgItem.messageState == 3) {
            this.red_package_unhandlelayout.setVisibility(8);
            this.red_package_warning_layout.setVisibility(0);
            TextView textView6 = this.red_package_warning;
            if (textView6 != null) {
                textView6.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RED_PACKAGE_FINISH, LanguageManager.getLangByKey("104983")));
                return;
            }
            return;
        }
        if (msgItem.messageState == 4) {
            this.red_package_unhandlelayout.setVisibility(8);
            this.red_package_warning_layout.setVisibility(0);
            if (this.red_package_warning != null) {
                this.red_package_warning.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RED_PACKAGE_EnvelopesCastleLevel, String.valueOf(ChatServiceController.redEnvelopesCastleLevel)));
            }
        }
    }

    public void hideRedPackagePopup() {
        ObjectAnimator objectAnimatorOfFloat = ObjectAnimator.ofFloat(this.red_package_root_layout, "scaleX", 0.0f);
        ObjectAnimator objectAnimatorOfFloat2 = ObjectAnimator.ofFloat(this.red_package_root_layout, "scaleY", 0.0f);
        ObjectAnimator objectAnimatorOfFloat3 = ObjectAnimator.ofFloat(this.red_package_root_layout, "alpha", 0.0f);
        this.red_package_background_layout.setVisibility(8);
        AnimatorSet animatorSet = new AnimatorSet();
        animatorSet.playTogether(objectAnimatorOfFloat, objectAnimatorOfFloat2, objectAnimatorOfFloat3);
        animatorSet.setInterpolator(new AnticipateInterpolator(0.8f));
        animatorSet.setDuration(300L);
        animatorSet.start();
        animatorSet.addListener(new Animator.AnimatorListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.9
            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationCancel(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationRepeat(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationStart(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationEnd(Animator animator) {
                MyActionBarActivity.this.red_package_root_layout.setVisibility(8);
                if (MyActionBarActivity.this.redPackageItem != null && MyActionBarActivity.this.redPackageItem.messageState == 4) {
                    MyActionBarActivity.this.redPackageItem.messageState = 1;
                }
                MyActionBarActivity.this.redPackageItem = null;
            }
        });
    }

    public void showProgressBar() {
        this.activityProgressBar.setVisibility(0);
    }

    public void hideProgressBar() {
        ProgressBar progressBar = this.activityProgressBar;
        if (progressBar == null || progressBar.getVisibility() == 8) {
            return;
        }
        this.activityProgressBar.setVisibility(8);
    }

    public void showFragment(String str) {
        FragmentTransaction fragmentTransactionBeginTransaction = getSupportFragmentManager().beginTransaction();
        fragmentTransactionBeginTransaction.setTransition(FragmentTransaction.TRANSIT_FRAGMENT_OPEN);
        fragmentTransactionBeginTransaction.replace(this.fragmentHolderId, Fragment.instantiate(this, str, this.bundle));
        fragmentTransactionBeginTransaction.commitAllowingStateLoss();
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        beforeExit();
        super.onDestroy();
        this.actionbarLayout.getViewTreeObserver().removeOnGlobalLayoutListener(this.onGlobalLayoutListener);
        this.onGlobalLayoutListener = null;
        this.backButton.setOnClickListener(null);
        hideProgressBar();
        hideRewardLoadingPopup();
        this.backButton = null;
        this.titleLabel = null;
        this.optionButton = null;
        this.editButton = null;
        this.blogButton = null;
        this.writeButton = null;
        this.returnButton = null;
        this.showFriend = null;
        this.allianceShareBtn = null;
        this.allianceShareSend = null;
        this.imageChooseComfirmButton = null;
        this.imageDelButton = null;
        this.actionbarLayout = null;
        this.fragment_holder = null;
        this.activityProgressBar = null;
        this.reward_loading_layout = null;
        this.loading_textview = null;
    }

    protected void adjustSize() {
        if (!ConfigManager.getInstance().scaleFontandUI) {
            if (this.backButton.getWidth() == 0 || this.adjustSizeCompleted) {
                return;
            }
            this.adjustSizeCompleted = true;
            return;
        }
        if (this.backButton.getWidth() == 0 || this.adjustSizeCompleted) {
            return;
        }
        int i = (int) (ConfigManager.scaleRatioButton * 88.0d);
        this.actionbarLayout.setLayoutParams(new RelativeLayout.LayoutParams(this.actionbarLayout.getWidth(), i));
        RelativeLayout.LayoutParams layoutParams = (RelativeLayout.LayoutParams) this.backButton.getLayoutParams();
        layoutParams.width = i;
        layoutParams.height = i;
        this.backButton.setLayoutParams(layoutParams);
        RelativeLayout.LayoutParams layoutParams2 = (RelativeLayout.LayoutParams) this.optionButton.getLayoutParams();
        layoutParams2.width = i;
        layoutParams2.height = i;
        this.optionButton.setLayoutParams(layoutParams2);
        RelativeLayout.LayoutParams layoutParams3 = (RelativeLayout.LayoutParams) this.editButton.getLayoutParams();
        layoutParams3.width = (int) (ConfigManager.scaleRatioButton * 124.0d);
        layoutParams3.height = (int) (ConfigManager.scaleRatioButton * 48.0d);
        this.editButton.setLayoutParams(layoutParams3);
        RelativeLayout.LayoutParams layoutParams4 = (RelativeLayout.LayoutParams) this.returnButton.getLayoutParams();
        layoutParams4.width = (int) (ConfigManager.scaleRatioButton * 124.0d);
        layoutParams4.height = (int) (ConfigManager.scaleRatioButton * 48.0d);
        this.returnButton.setLayoutParams(layoutParams4);
        RelativeLayout.LayoutParams layoutParams5 = (RelativeLayout.LayoutParams) this.writeButton.getLayoutParams();
        layoutParams5.width = (int) (ConfigManager.scaleRatioButton * 124.0d);
        layoutParams5.height = (int) (ConfigManager.scaleRatioButton * 48.0d);
        this.writeButton.setLayoutParams(layoutParams5);
        RelativeLayout.LayoutParams layoutParams6 = (RelativeLayout.LayoutParams) this.showFriend.getLayoutParams();
        layoutParams6.width = (int) (((double) ScaleUtil.dip2px(120.0f)) * ConfigManager.scaleRatioButton);
        layoutParams6.height = (int) (ConfigManager.scaleRatioButton * 48.0d);
        this.showFriend.setLayoutParams(layoutParams6);
        RelativeLayout.LayoutParams layoutParams7 = (RelativeLayout.LayoutParams) this.allianceShareBtn.getLayoutParams();
        layoutParams7.width = i;
        layoutParams7.height = i;
        this.allianceShareBtn.setLayoutParams(layoutParams7);
        RelativeLayout.LayoutParams layoutParams8 = (RelativeLayout.LayoutParams) this.imageChooseComfirmButton.getLayoutParams();
        layoutParams8.height = (int) (ConfigManager.scaleRatioButton * 60.0d);
        this.imageChooseComfirmButton.setLayoutParams(layoutParams8);
        RelativeLayout.LayoutParams layoutParams9 = (RelativeLayout.LayoutParams) this.allianceShareSend.getLayoutParams();
        layoutParams9.width = i;
        layoutParams9.height = i;
        this.allianceShareSend.setLayoutParams(layoutParams9);
        RelativeLayout.LayoutParams layoutParams10 = (RelativeLayout.LayoutParams) this.imageDelButton.getLayoutParams();
        layoutParams10.width = i;
        layoutParams10.height = i;
        this.imageDelButton.setLayoutParams(layoutParams10);
        RelativeLayout.LayoutParams layoutParams11 = (RelativeLayout.LayoutParams) this.showNearbyPeopleBtn.getLayoutParams();
        layoutParams11.width = i;
        layoutParams11.height = i;
        this.showNearbyPeopleBtn.setLayoutParams(layoutParams11);
        RelativeLayout.LayoutParams layoutParams12 = (RelativeLayout.LayoutParams) this.nearby_btn_layout.getLayoutParams();
        layoutParams12.width = (int) (ConfigManager.scaleRatioButton * 129.0d);
        layoutParams12.height = (int) (ConfigManager.scaleRatioButton * 53.0d);
        this.nearby_btn_layout.setLayoutParams(layoutParams12);
        FrameLayout.LayoutParams layoutParams13 = (FrameLayout.LayoutParams) this.showNearbyMsgBtn.getLayoutParams();
        layoutParams13.width = (int) (ConfigManager.scaleRatioButton * 124.0d);
        layoutParams13.height = (int) (ConfigManager.scaleRatioButton * 48.0d);
        this.showNearbyMsgBtn.setLayoutParams(layoutParams13);
        FrameLayout.LayoutParams layoutParams14 = (FrameLayout.LayoutParams) this.nearby_unread_bg.getLayoutParams();
        layoutParams14.width = (int) (ConfigManager.scaleRatioButton * 30.0d);
        layoutParams14.height = (int) (ConfigManager.scaleRatioButton * 30.0d);
        this.nearby_unread_bg.setLayoutParams(layoutParams14);
        RelativeLayout.LayoutParams layoutParams15 = (RelativeLayout.LayoutParams) this.realtime_btn.getLayoutParams();
        layoutParams15.height = (int) (ConfigManager.scaleRatioButton * 53.0d);
        this.realtime_btn.setLayoutParams(layoutParams15);
        LinearLayout.LayoutParams layoutParams16 = (LinearLayout.LayoutParams) this.realtime_btn_image.getLayoutParams();
        layoutParams16.width = (int) (ConfigManager.scaleRatioButton * 30.0d);
        layoutParams16.height = (int) (ConfigManager.scaleRatioButton * 30.0d);
        this.realtime_btn_image.setLayoutParams(layoutParams16);
        ScaleUtil.adjustTextSize(this.titleLabel, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.nearby_unread_num, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.realtime_btn_text, ConfigManager.scaleRatio);
        this.adjustSizeCompleted = true;
    }

    protected void adjustRedPackageSize() {
        if (!ConfigManager.getInstance().scaleFontandUI || this.adjustRedPackageSizeCompleted) {
            return;
        }
        ScaleUtil.adjustTextSize(this.red_package_sendername, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.red_package_sendertip, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.red_package_detail, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(this.red_package_warning, ConfigManager.scaleRatio);
        this.adjustRedPackageSizeCompleted = true;
    }

    public double getScreenCorrectionFactor() {
        return getResources().getDisplayMetrics().densityDpi >= 480 ? 0.8d : 1.0d;
    }

    public int getToastPosY() {
        int[] iArr = {0, 0};
        this.fragment_holder.getLocationOnScreen(iArr);
        return iArr[1] + ScaleUtil.dip2px(this, 5.0f);
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onResume() {
        ICocos2dxScreenLockListener iCocos2dxScreenLockListener;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "this", this);
        super.onResume();
        ChatServiceController.setCurrentActivity(this);
        if (this.isScreenLocked) {
            this.isScreenLocked = false;
            if (System.currentTimeMillis() - this.screenLockTime > 60000) {
                isReturnFromScreenLock = true;
                ChatServiceController.showGameActivity(ChatServiceController.getCurrentActivity());
            } else {
                ICocos2dxScreenLockListener iCocos2dxScreenLockListener2 = previousActivity;
                if (iCocos2dxScreenLockListener2 != null && (iCocos2dxScreenLockListener2 instanceof ICocos2dxScreenLockListener)) {
                    iCocos2dxScreenLockListener2.handle2dxResume();
                }
            }
        } else if (isSwitchingScreenState() && (iCocos2dxScreenLockListener = previousActivity) != null && (iCocos2dxScreenLockListener instanceof ICocos2dxScreenLockListener)) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "previousActivity.handle2dxResume()");
            previousActivity.handle2dxResume();
        }
        ChatServiceController.isNativeOpenning = false;
        refreshNetWorkState();
    }

    private boolean isSwitchingScreenState() {
        return (ChatServiceController.isNativeOpenning || ChatServiceController.isReturningToGame) ? false : true;
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        ICocos2dxScreenLockListener iCocos2dxScreenLockListener;
        boolean zIsScreenOn = ((PowerManager) getSystemService("power")).isScreenOn();
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "this", this, "isScreenOn", Boolean.valueOf(zIsScreenOn), "previousActivity", previousActivity);
        super.onPause();
        if (!zIsScreenOn) {
            this.isScreenLocked = true;
            this.screenLockTime = System.currentTimeMillis();
        }
        if (isSwitchingScreenState() && (iCocos2dxScreenLockListener = previousActivity) != null && (iCocos2dxScreenLockListener instanceof ICocos2dxScreenLockListener)) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "previousActivity.handle2dxPause()");
            previousActivity.handle2dxPause();
        }
        hideAllStateAnimation();
    }

    private void beforeExit() {
        ActionBarFragment actionBarFragment = this.fragment;
        if (actionBarFragment != null) {
            actionBarFragment.saveState();
        }
        this.isExiting = true;
        ServiceInterface.stopFlyHintTimer();
    }

    public void onBackButtonClick() {
        exitActivity();
    }

    @Override // androidx.activity.ComponentActivity, android.app.Activity
    public void onBackPressed() {
        exitActivity();
    }

    public void exitActivity() {
        ServiceInterface.popActivity(this);
        if (ServiceInterface.getNativeActivityCount() == 0) {
            ChatServiceController.isReturningToGame = true;
        } else {
            ChatServiceController.isNativeOpenning = true;
        }
        try {
            super.onBackPressed();
        } catch (Exception e) {
            LogUtil.printException(e);
        }
        finish();
    }

    @Override // android.app.Activity
    public void finish() {
        super.finish();
        overridePendingTransition(R.anim.in_from_left, R.anim.out_to_right);
    }

    public void showFlyMutiReward(FlyMutiRewardInfo flyMutiRewardInfo) {
        this.reward_fly_layout.removeAllViews();
        this.reward_fly_layout.setVisibility(0);
        if (flyMutiRewardInfo != null) {
            createFlyNodeByType(flyMutiRewardInfo.getFlyToolReward(), 1);
            createFlyNodeByType(flyMutiRewardInfo.getFlyReward(), 2);
            hideRewardLoadingPopup();
            createFlyAnimationForAllNode();
        }
    }

    public void createFlyAnimationForAllNode() {
        if (this.reward_fly_layout.getChildCount() <= 0) {
            return;
        }
        int childNumByType = getChildNumByType("1");
        int childNumByType2 = getChildNumByType("2");
        int i = 0;
        int i2 = 0;
        for (int i3 = 0; i3 < this.reward_fly_layout.getChildCount(); i3++) {
            View childAt = this.reward_fly_layout.getChildAt(i3);
            String string = childAt.getTag().toString();
            if (string.equals("1")) {
                createFlyToolAnimationForSingleNode(childAt, childNumByType, i, 0);
                i++;
            } else if (string.equals("2")) {
                createFlyToolAnimationForSingleNode(childAt, childNumByType2, i2, 1600);
                i2++;
            }
        }
    }

    private int getChildNumByType(String str) {
        int i = 0;
        for (int i2 = 0; i2 < this.reward_fly_layout.getChildCount(); i2++) {
            if (this.reward_fly_layout.getChildAt(i2).getTag().toString().equals(str)) {
                i++;
            }
        }
        return i;
    }

    /* JADX WARN: Removed duplicated region for block: B:27:0x00bc  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private com.nineoldandroids.animation.Animator createflyOutAnimation(android.view.View r17, int r18, int r19, float r20, long r21, long r23) {
        /*
            Method dump skipped, instruction units count: 248
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.actionbar.MyActionBarActivity.createflyOutAnimation(android.view.View, int, int, float, long, long):com.nineoldandroids.animation.Animator");
    }

    private Animator createFlyToolAnimationForSingleNode(final View view, int i, int i2, int i3) {
        AnimatorSet animatorSet = new AnimatorSet();
        animatorSet.playTogether(ObjectAnimator.ofFloat(view, "translationX", 0.0f), ObjectAnimator.ofFloat(view, "translationY", ScaleUtil.getScreenHeight() / 2.0f), ObjectAnimator.ofFloat(view, "scaleX", 0.0f), ObjectAnimator.ofFloat(view, "scaleY", 0.0f));
        animatorSet.setInterpolator(new AnticipateInterpolator(0.5f));
        animatorSet.setDuration(600L);
        animatorSet.setStartDelay(400L);
        AnimatorSet animatorSet2 = new AnimatorSet();
        animatorSet2.playSequentially(createflyOutAnimation(view, i, i2, 0.0f, 500L, i3), animatorSet);
        animatorSet2.start();
        animatorSet2.addListener(new Animator.AnimatorListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.10
            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationCancel(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationRepeat(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationStart(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationEnd(Animator animator) throws Throwable {
                MyActionBarActivity.this.reward_fly_layout.removeView(view);
                if (MyActionBarActivity.this.reward_fly_layout.getChildCount() <= 0) {
                    MyActionBarActivity.this.hideFlyReward();
                }
            }
        });
        return animatorSet2;
    }

    private void createFlyAnimationForSingleNode(final View view, int i, int i2) {
        Animator animatorCreateflyOutAnimation = createflyOutAnimation(view, i, i2, 100.0f, 1200L, 0L);
        animatorCreateflyOutAnimation.start();
        animatorCreateflyOutAnimation.addListener(new Animator.AnimatorListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.11
            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationCancel(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationRepeat(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationStart(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationEnd(Animator animator) throws Throwable {
                MyActionBarActivity.this.reward_fly_layout.removeView(view);
                if (MyActionBarActivity.this.reward_fly_layout.getChildCount() <= 0) {
                    MyActionBarActivity.this.hideFlyReward();
                }
            }
        });
    }

    public void createFlyNodeByType(List<FlyRewardInfo> list, int i) {
        if (list != null) {
            for (int i2 = 0; i2 < list.size(); i2++) {
                createSingleRewardNode(list.get(i2), "" + i);
            }
        }
    }

    public void hideFlyReward() throws Throwable {
        this.reward_fly_layout.removeAllViews();
        this.reward_fly_layout.setVisibility(8);
        showMoveToTrashToast();
    }

    private void showMoveToTrashToast() throws Throwable {
        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
        if (localConfig != null && !localConfig.isFirstRewardTipShowed()) {
            localConfig.setFirstRewardTipShowed(true);
        } else {
            if (localConfig != null) {
                return;
            }
            LocalConfig localConfig2 = new LocalConfig();
            localConfig2.setFirstRewardTipShowed(true);
            ConfigManager.getInstance().setLocalConfig(localConfig2);
        }
        ConfigManager.getInstance().saveLocalConfig();
        if (ChatServiceController.getChannelListFragment() == null) {
            return;
        }
        MenuController.showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_MOVE_TO_TRASH));
    }

    private void createSingleRewardNode(FlyRewardInfo flyRewardInfo, String str) {
        if (flyRewardInfo == null) {
            return;
        }
        String itemPic = flyRewardInfo.getItemPic();
        String lowerCase = itemPic.toLowerCase();
        boolean z = false;
        if (StringUtils.isNotEmpty(lowerCase) && lowerCase.endsWith(".png")) {
            lowerCase = lowerCase.substring(0, lowerCase.indexOf(".png"));
        }
        int itemNum = flyRewardInfo.getItemNum();
        int id = ResUtil.getId(this, "drawable", lowerCase);
        if (id == 0) {
            id = R.drawable.no_iconflag;
            if (id == 0) {
                return;
            } else {
                z = true;
            }
        }
        View viewInflate = this.inflater.inflate(R.layout.item_reward, (ViewGroup) null);
        if (viewInflate != null) {
            ImageView imageView = (ImageView) viewInflate.findViewById(R.id.reward_img);
            TextView textView = (TextView) viewInflate.findViewById(R.id.reward_num);
            if (imageView != null) {
                imageView.setImageDrawable(getResources().getDrawable(id));
                if (z) {
                    ImageUtil.setDynamicImage(this, itemPic, imageView);
                }
            }
            if (textView != null) {
                textView.setText(Marker.ANY_NON_NULL_MARKER + itemNum);
            }
            viewInflate.setTag(str);
            addViewOnParent(viewInflate);
        }
    }

    public void addViewOnParent(View view) {
        view.setLayoutParams(new FrameLayout.LayoutParams(-2, -2, 17));
        this.reward_fly_layout.addView(view);
    }

    public void hideSoftKeyBoard() {
        RelativeLayout relativeLayout;
        InputMethodManager inputMethodManager = (InputMethodManager) getSystemService("input_method");
        if (inputMethodManager == null || (relativeLayout = this.fragmentLayout) == null || relativeLayout.getWindowToken() == null) {
            return;
        }
        inputMethodManager.hideSoftInputFromWindow(this.fragmentLayout.getWindowToken(), 0);
        this.isSoftKeyBoardVisibile = false;
    }

    public void showSoftKeyBoard(View view) {
        ((InputMethodManager) getSystemService("input_method")).showSoftInput(view, 0);
        this.isSoftKeyBoardVisibile = true;
    }

    public void setSendBtnEnable(View view, boolean z) {
        view.setEnabled(z);
        CompatibleApiUtil.getInstance().setButtonAlpha(view, z);
    }

    public void showNetworkConnectAnimation() {
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.12
            @Override // java.lang.Runnable
            public void run() {
                MyActionBarActivity.this.hideMailStateAnimation();
                if (MyActionBarActivity.this.network_state_layout.getVisibility() != 0) {
                    MyActionBarActivity.this.network_state_layout.setVisibility(0);
                }
                MyActionBarActivity.this.stopNetworkConnectAnimation();
                MyActionBarActivity.this.stopNetworkErrorAnimation();
                MyActionBarActivity.this.network_state_view.setImageResource(R.drawable.network_connect_anim);
                MyActionBarActivity.this.startNetworkConnectAnimation();
            }
        });
    }

    public void showNetwrokErrorAnimation() {
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.13
            @Override // java.lang.Runnable
            public void run() {
                MyActionBarActivity.this.hideMailStateAnimation();
                if (MyActionBarActivity.this.network_state_layout.getVisibility() != 0) {
                    MyActionBarActivity.this.network_state_layout.setVisibility(0);
                }
                MyActionBarActivity.this.stopNetworkConnectAnimation();
                MyActionBarActivity.this.stopNetworkErrorAnimation();
                MyActionBarActivity.this.network_state_view.setImageResource(R.drawable.network_error);
                MyActionBarActivity.this.startNetworkErrorAnimation();
            }
        });
    }

    public void startMailStateAnimation() {
        AnimationDrawable animationDrawable;
        SDKLog.d(TAG, "startMailStateAnimation");
        Drawable drawable = this.mail_pull1.getDrawable();
        if (drawable != null && (drawable instanceof AnimationDrawable) && (animationDrawable = (AnimationDrawable) this.mail_pull1.getDrawable()) != null && !animationDrawable.isRunning()) {
            animationDrawable.start();
        }
        Animation animation = this.mail_state_anim2;
        if (animation == null) {
            this.mail_state_anim2 = AnimationUtils.loadAnimation(this, R.anim.mail_state_anim1);
        } else {
            animation.reset();
        }
        this.mail_pull2.startAnimation(this.mail_state_anim2);
    }

    public void startNetworkErrorAnimation() {
        ViewHelper.setAlpha(this.network_state_view, 0.0f);
        if (this.networkErrorAnimSet == null) {
            this.networkErrorAnimSet = new AnimatorSet();
            ObjectAnimator objectAnimatorOfFloat = ObjectAnimator.ofFloat(this.network_state_view, "alpha", 0.0f, 1.0f);
            objectAnimatorOfFloat.setDuration(500L);
            ObjectAnimator objectAnimatorOfFloat2 = ObjectAnimator.ofFloat(this.network_state_view, "alpha", 1.0f, 0.0f);
            objectAnimatorOfFloat2.setStartDelay(500L);
            ObjectAnimator objectAnimatorOfFloat3 = ObjectAnimator.ofFloat(this.network_state_view, "alpha", 0.0f);
            objectAnimatorOfFloat3.setDuration(300L);
            this.networkErrorAnimSet.playSequentially(objectAnimatorOfFloat, objectAnimatorOfFloat2, objectAnimatorOfFloat3);
        }
        this.networkErrorAnimSet.start();
        this.networkErrorAnimSet.addListener(new Animator.AnimatorListener() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.14
            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationRepeat(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationStart(Animator animator) {
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationEnd(Animator animator) {
                animator.start();
            }

            @Override // com.nineoldandroids.animation.Animator.AnimatorListener
            public void onAnimationCancel(Animator animator) {
                animator.removeAllListeners();
            }
        });
    }

    public void startNetworkConnectAnimation() {
        Drawable drawable = this.network_state_view.getDrawable();
        if (drawable == null || !(drawable instanceof AnimationDrawable)) {
            return;
        }
        AnimationDrawable animationDrawable = (AnimationDrawable) this.network_state_view.getDrawable();
        this.network_state_animation = animationDrawable;
        if (animationDrawable == null || animationDrawable.isRunning()) {
            return;
        }
        this.network_state_animation.start();
    }

    public void stopNetworkErrorAnimation() {
        AnimatorSet animatorSet = this.networkErrorAnimSet;
        if (animatorSet != null) {
            animatorSet.cancel();
        }
    }

    public void stopNetworkConnectAnimation() {
        Drawable drawable = this.network_state_view.getDrawable();
        if (drawable == null || !(drawable instanceof AnimationDrawable)) {
            return;
        }
        AnimationDrawable animationDrawable = (AnimationDrawable) this.network_state_view.getDrawable();
        this.network_state_animation = animationDrawable;
        if (animationDrawable == null || !animationDrawable.isRunning()) {
            return;
        }
        this.network_state_animation.stop();
    }

    public void hideNetworkStateAnimation() {
        stopNetworkConnectAnimation();
        stopNetworkErrorAnimation();
        if (this.network_state_layout.getVisibility() != 8) {
            this.network_state_layout.setVisibility(8);
        }
    }

    public void hideAllStateAnimation() {
        hideNetworkStateAnimation();
        hideMailStateAnimation();
    }

    public void showMailStateAnimation() {
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.actionbar.MyActionBarActivity.15
            @Override // java.lang.Runnable
            public void run() {
                MyActionBarActivity.this.hideNetworkStateAnimation();
                if (MyActionBarActivity.this.mail_state_layout.getVisibility() != 0) {
                    MyActionBarActivity.this.mail_state_layout.setVisibility(0);
                }
                MyActionBarActivity.this.mail_pull1.setImageResource(R.drawable.mail_pull_anim);
                MyActionBarActivity.this.startMailStateAnimation();
            }
        });
    }

    public void stopMailStateAnimation() {
        AnimationDrawable animationDrawable;
        Drawable drawable = this.mail_pull1.getDrawable();
        if (drawable != null && (drawable instanceof AnimationDrawable) && (animationDrawable = (AnimationDrawable) drawable) != null && animationDrawable.isRunning()) {
            animationDrawable.stop();
        }
        Animation animation = this.mail_state_anim2;
        if (animation != null) {
            animation.cancel();
        }
    }

    public void hideMailStateAnimation() {
        stopMailStateAnimation();
        if (this.mail_state_layout.getVisibility() != 8) {
            this.mail_state_layout.setVisibility(8);
        }
    }

    public void refreshNetWorkState() {
        if (ConfigManager.isNetWorkConnecting() || ConfigManager.isWebSocketNetWorkConnecting()) {
            showNetworkConnectAnimation();
            return;
        }
        if (ConfigManager.isNetWorkError() || ConfigManager.isWebSocketNetWorkError()) {
            showNetwrokErrorAnimation();
        } else if (ConfigManager.mail_pull_state == 1 && ChatServiceController.getCurrentChannelType() == 4) {
            showMailStateAnimation();
        } else {
            hideAllStateAnimation();
        }
    }

    public void setChildContentView(int i) {
        View viewInflate = LayoutInflater.from(this).inflate(i, (ViewGroup) null);
        this.mContentView = viewInflate;
        if (viewInflate == null) {
            return;
        }
        this.mContentView.setLayoutParams(new FrameLayout.LayoutParams(-1, -1));
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        super.onRequestPermissionsResult(i, strArr, iArr);
        PermissionManager.getInstance().onRequestPermissionsResult(i, strArr, iArr);
    }
}
