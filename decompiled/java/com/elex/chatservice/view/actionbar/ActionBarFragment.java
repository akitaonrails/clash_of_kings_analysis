package com.elex.chatservice.view.actionbar;

import android.graphics.Rect;
import android.os.Bundle;
import android.view.View;
import android.view.inputmethod.InputMethodManager;
import android.widget.Button;
import android.widget.TextView;
import androidx.fragment.app.Fragment;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ResUtil;
import com.elex.chatservice.view.allianceshare.PopupWindows;
import java.util.TimerTask;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes3.dex */
public class ActionBarFragment extends Fragment {
    private static final String TAG = "ActionBarFragment";
    protected MyActionBarActivity activity;
    protected View fragmentLayout;
    private ScheduledExecutorService service;
    protected boolean adjustSizeCompleted = false;
    private PopupWindows popupMenu = null;
    protected int usableHeight = -1;
    public boolean isSoftKeyBoardVisibile = false;
    protected boolean inited = false;
    protected int timerDelay = 200;

    protected void createList() {
    }

    protected void onBecomeVisible() {
    }

    protected void renderList() {
    }

    public void saveState() {
    }

    @Override // androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        this.fragmentLayout = view.findViewById(ResUtil.getId(this.activity, "id", "fragmentLayout"));
        getMemberSelectButton().setVisibility(8);
        getEditButton().setVisibility(8);
        getBlogButton().setVisibility(8);
        getReturnButton().setVisibility(8);
        getWriteButton().setVisibility(8);
        getShowFriendButton().setVisibility(8);
        getShowNearbyMsgBtn().setVisibility(8);
        getShowNearbyPeopleBtn().setVisibility(8);
        getAllianceShareButton().setVisibility(8);
        getAllianceShareSendButton().setVisibility(8);
        getAllianceImageDelButton().setVisibility(8);
        getImageChooseConfirmButton().setVisibility(8);
        getRealtimeRightBtn().setVisibility(8);
    }

    public TextView getTitleLabel() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.titleLabel;
    }

    protected Button getMemberSelectButton() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.optionButton;
    }

    protected Button getEditButton() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.editButton;
    }

    protected Button getBlogButton() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.blogButton;
    }

    protected Button getWriteButton() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.writeButton;
    }

    protected Button getShowFriendButton() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.showFriend;
    }

    protected View getRealtimeRightBtn() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.realtime_btn;
    }

    protected TextView getRealtimeRightBtnText() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.realtime_btn_text;
    }

    protected Button getShowNearbyPeopleBtn() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.showNearbyPeopleBtn;
    }

    protected View getShowNearbyMsgBtn() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.showNearbyMsgBtn;
    }

    protected Button getAllianceShareButton() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.allianceShareBtn;
    }

    protected Button getAllianceShareSendButton() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.allianceShareSend;
    }

    protected Button getAllianceImageDelButton() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.imageDelButton;
    }

    protected Button getImageChooseConfirmButton() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.imageChooseComfirmButton;
    }

    protected Button getReturnButton() {
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity == null) {
            return null;
        }
        return myActionBarActivity.returnButton;
    }

    protected int computeUsableHeight() {
        Rect rect = new Rect();
        View view = this.fragmentLayout;
        if (view != null) {
            view.getWindowVisibleDisplayFrame(rect);
        }
        return rect.bottom - rect.top;
    }

    public void hideSoftKeyBoard() {
        View view;
        InputMethodManager inputMethodManager = (InputMethodManager) this.activity.getSystemService("input_method");
        if (inputMethodManager == null || (view = this.fragmentLayout) == null || view.getWindowToken() == null) {
            return;
        }
        inputMethodManager.hideSoftInputFromWindow(this.fragmentLayout.getWindowToken(), 0);
        this.isSoftKeyBoardVisibile = false;
    }

    public void showSoftKeyBoard(View view) {
        ((InputMethodManager) this.activity.getSystemService("input_method")).showSoftInput(view, 0);
        this.isSoftKeyBoardVisibile = true;
    }

    protected void stopTimer() {
        ScheduledExecutorService scheduledExecutorService = this.service;
        if (scheduledExecutorService != null) {
            scheduledExecutorService.shutdown();
        }
    }

    protected void startTimer() {
        TimerTask timerTask = new TimerTask() { // from class: com.elex.chatservice.view.actionbar.ActionBarFragment.1
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                try {
                    if (ActionBarFragment.this.activity == null) {
                        ActionBarFragment.this.stopTimer();
                        ActionBarFragment.this.activity.hideProgressBar();
                    } else {
                        ActionBarFragment.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.actionbar.ActionBarFragment.1.1
                            @Override // java.lang.Runnable
                            public void run() {
                                ActionBarFragment.this.stopTimer();
                                ActionBarFragment.this.initData();
                            }
                        });
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        };
        ScheduledExecutorService scheduledExecutorServiceNewSingleThreadScheduledExecutor = Executors.newSingleThreadScheduledExecutor(ThreadFactoryUtils.threadFactory("ActionBarFragment-Timer"));
        this.service = scheduledExecutorServiceNewSingleThreadScheduledExecutor;
        scheduledExecutorServiceNewSingleThreadScheduledExecutor.schedule(timerTask, this.timerDelay, TimeUnit.MILLISECONDS);
    }

    public void hidePopupMenu() {
        PopupWindows popupWindows = this.popupMenu;
        if (popupWindows == null || !popupWindows.isShowing()) {
            return;
        }
        this.popupMenu.dismiss();
    }

    protected void initData() {
        if (this.inited) {
            MyActionBarActivity myActionBarActivity = this.activity;
            if (myActionBarActivity != null) {
                myActionBarActivity.hideProgressBar();
                return;
            }
            return;
        }
        MyActionBarActivity myActionBarActivity2 = this.activity;
        if (myActionBarActivity2 == null) {
            return;
        }
        myActionBarActivity2.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.actionbar.ActionBarFragment.2
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ActionBarFragment.this.createList();
                    ActionBarFragment.this.renderList();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
        this.inited = true;
    }

    @Override // androidx.fragment.app.Fragment
    public void onDestroy() {
        this.activity = null;
        this.fragmentLayout = null;
        this.popupMenu = null;
        this.isSoftKeyBoardVisibile = false;
        super.onDestroy();
    }
}
