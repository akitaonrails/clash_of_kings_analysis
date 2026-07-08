package com.elex.ecg.chatui.dialog;

import android.app.Activity;
import android.app.Dialog;
import android.content.Context;
import android.content.DialogInterface;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.View;
import android.view.animation.Animation;
import android.view.animation.RotateAnimation;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.view.dialog.DialogHelper;
import com.elex.ecg.chatui.helper.GameAction;
import com.elex.ecg.chatui.lib.R;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageDialog extends Dialog {
    private static final String TAG = "RedPackageDialog";
    private View mBackgroundView;
    private TextView mDetailView;
    private TextView mNameView;
    private ImageView mOpenButton;
    private ImageView mPhotoContainerView;
    private ImageView mPhotoView;
    private FrameLayout mRootLayout;
    private TextView mTipView;
    private LinearLayout mUnHandleView;
    private LinearLayout mWarnLayout;
    private TextView mWarnView;

    public RedPackageDialog(Context context) {
        super(context);
    }

    public RedPackageDialog(Context context, int i) {
        super(context, i);
    }

    protected RedPackageDialog(Context context, boolean z, DialogInterface.OnCancelListener onCancelListener) {
        super(context, z, onCancelListener);
    }

    @Override // android.app.Dialog
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        initView();
    }

    private void initView() {
        View viewInflate = View.inflate(getContext(), R.layout.ecg_chatui_dialog_chat_message_red_package, null);
        this.mRootLayout = (FrameLayout) viewInflate.findViewById(R.id.red_package_root_layout);
        this.mBackgroundView = viewInflate.findViewById(R.id.red_package_background_layout);
        this.mNameView = (TextView) viewInflate.findViewById(R.id.red_package_sendername);
        this.mTipView = (TextView) viewInflate.findViewById(R.id.red_package_sendertip);
        this.mPhotoView = (ImageView) viewInflate.findViewById(R.id.red_package_senderHeaderPic);
        this.mPhotoContainerView = (ImageView) viewInflate.findViewById(R.id.red_package_HeaderPicContainer);
        this.mDetailView = (TextView) viewInflate.findViewById(R.id.red_package_detail);
        this.mWarnView = (TextView) viewInflate.findViewById(R.id.red_package_warning);
        this.mWarnLayout = (LinearLayout) viewInflate.findViewById(R.id.red_package_warning_layout);
        this.mOpenButton = (ImageView) viewInflate.findViewById(R.id.red_package_open_btn);
        this.mUnHandleView = (LinearLayout) viewInflate.findViewById(R.id.red_package_unhandlelayout);
        setContentView(viewInflate);
        RedPackageDialogClick redPackageDialogClick = new RedPackageDialogClick(this);
        this.mOpenButton.setOnClickListener(redPackageDialogClick);
        this.mDetailView.setOnClickListener(redPackageDialogClick);
        this.mBackgroundView.setOnClickListener(redPackageDialogClick);
    }

    public void showRedPackage(MsgItem msgItem) {
        if (DialogHelper.checkActivity(getDialogActivity())) {
            show();
            setPlayer(msgItem);
            setRedPackageStatus(msgItem);
            startButtonAnimation();
        }
    }

    private Activity getDialogActivity() {
        Activity ownerActivity = getOwnerActivity();
        return ownerActivity != null ? ownerActivity : DialogHelper.getActivity(getContext());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void hideRedPackage() {
        dismiss();
    }

    private void setPlayer(MsgItem msgItem) {
        if (!SwitchManager.isEnable(Constant.CHAT_ANONYMOUS_RED_PACKAGE) && msgItem.isClicked && msgItem.uid != UserManager.getInstance().getCurrentUserId()) {
            this.mPhotoView.setImageResource(com.elex.chatservice.R.drawable.g032);
            this.mNameView.setText(LanguageManager.getLangByKey(LanguageKeys.YOUR_ALLY));
        } else {
            ImageUtil.setHeadImage(getContext(), msgItem.getHeadPic(), this.mPhotoView, msgItem.getUser());
            this.mNameView.setText(msgItem.getName());
        }
    }

    private void setRedPackageStatus(MsgItem msgItem) {
        this.mDetailView.setTag(R.id.tag_red_package_action_arg, new ActionArg("viewRedPackage", msgItem));
        this.mOpenButton.setTag(R.id.tag_red_package_action_arg, new ActionArg("pickRedPackage", msgItem));
        this.mBackgroundView.setTag(R.id.tag_red_package_action_arg, new ActionArg("", msgItem));
        this.mTipView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_SEND_RED_PACKAGE, LanguageManager.getLangByKey("104983")));
        this.mDetailView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RED_PACKAGE_DETAIL));
        if (this.mUnHandleView == null || this.mWarnLayout == null) {
            return;
        }
        switch (msgItem.messageState) {
            case 1:
                this.mUnHandleView.setVisibility(0);
                this.mWarnLayout.setVisibility(8);
                break;
            case 2:
                this.mUnHandleView.setVisibility(8);
                this.mWarnLayout.setVisibility(0);
                TextView textView = this.mWarnView;
                if (textView != null) {
                    textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RED_PACKAGE_NO_MONEY));
                }
                break;
            case 3:
                this.mUnHandleView.setVisibility(8);
                this.mWarnLayout.setVisibility(0);
                TextView textView2 = this.mWarnView;
                if (textView2 != null) {
                    textView2.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RED_PACKAGE_FINISH, LanguageManager.getLangByKey("104983")));
                }
                break;
            case 4:
                this.mUnHandleView.setVisibility(8);
                this.mWarnLayout.setVisibility(0);
                if (this.mWarnView != null) {
                    this.mWarnView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RED_PACKAGE_EnvelopesCastleLevel, String.valueOf(ChatServiceController.redEnvelopesCastleLevel)));
                }
                break;
            case 5:
            case 6:
            case 7:
            case 8:
                this.mUnHandleView.setVisibility(8);
                this.mWarnLayout.setVisibility(0);
                if (this.mWarnView != null) {
                    String.valueOf(ChatServiceController.redEnvelopesCastleLevel);
                    this.mWarnView.setText(LanguageManager.getLangByKey("180013"));
                }
                break;
        }
    }

    private void startButtonAnimation() {
        if (this.mOpenButton == null) {
            return;
        }
        final RotateAnimation rotateAnimation = new RotateAnimation(-15.0f, 15.0f, 1, 0.5f, 1, 0.6f);
        rotateAnimation.setRepeatCount(3);
        rotateAnimation.setDuration(100L);
        rotateAnimation.setRepeatMode(1);
        final RotateAnimation rotateAnimation2 = new RotateAnimation(0.0f, 0.0f, 1, 0.43f, 1, 0.5f);
        rotateAnimation2.setDuration(2000L);
        rotateAnimation2.setAnimationListener(new Animation.AnimationListener() { // from class: com.elex.ecg.chatui.dialog.RedPackageDialog.1
            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationRepeat(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationStart(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationEnd(Animation animation) {
                rotateAnimation.reset();
                RedPackageDialog.this.mOpenButton.setAnimation(rotateAnimation);
                rotateAnimation.startNow();
                rotateAnimation2.cancel();
            }
        });
        rotateAnimation.setAnimationListener(new Animation.AnimationListener() { // from class: com.elex.ecg.chatui.dialog.RedPackageDialog.2
            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationRepeat(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationStart(Animation animation) {
            }

            @Override // android.view.animation.Animation.AnimationListener
            public void onAnimationEnd(Animation animation) {
                rotateAnimation2.reset();
                RedPackageDialog.this.mOpenButton.setAnimation(rotateAnimation2);
                rotateAnimation2.startNow();
                rotateAnimation.cancel();
            }
        });
        this.mOpenButton.setAnimation(rotateAnimation);
        rotateAnimation.startNow();
    }

    private class RedPackageDialogClick implements View.OnClickListener {
        RedPackageDialog dialog;

        RedPackageDialogClick(RedPackageDialog redPackageDialog) {
            this.dialog = redPackageDialog;
        }

        @Override // android.view.View.OnClickListener
        public void onClick(View view) {
            LogUtil.printVariablesWithFuctionName(2, RedPackageDialog.TAG, "pickRedPackage", this);
            ActionArg actionArg = (ActionArg) view.getTag(R.id.tag_red_package_action_arg);
            if (actionArg == null || actionArg.msgItem == null) {
                return;
            }
            if (view == this.dialog.mBackgroundView) {
                RedPackageDialog.this.hideRedPackage();
            } else {
                doAction(actionArg);
            }
        }

        private void doAction(ActionArg actionArg) {
            if (TextUtils.isEmpty(actionArg.action)) {
                return;
            }
            LogUtil.printVariablesWithFuctionName(2, RedPackageDialog.TAG, "actionName:", actionArg.action, "sendState:" + actionArg.msgItem.sendState);
            if (!actionArg.action.equals("pickRedPackage")) {
                RedPackageDialog.this.hideRedPackage();
                GameAction.viewRedPackage(actionArg.msgItem);
                return;
            }
            actionArg.msgItem.handleRedPackageFinishState();
            if (actionArg.msgItem.messageState == 3) {
                this.dialog.showRedPackage(actionArg.msgItem);
            } else {
                GameAction.getRedPackageStatus(actionArg.msgItem.attachmentId);
            }
        }
    }

    class ActionArg {
        String action;
        MsgItem msgItem;

        ActionArg(String str, MsgItem msgItem) {
            this.action = str;
            this.msgItem = msgItem;
        }
    }
}
