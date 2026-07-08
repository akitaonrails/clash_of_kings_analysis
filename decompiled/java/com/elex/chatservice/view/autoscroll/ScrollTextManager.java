package com.elex.chatservice.view.autoscroll;

import android.widget.RelativeLayout;
import android.widget.TextView;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.util.LogUtil;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ScrollTextManager {
    private static ScrollTextManager _instance;
    private List<MsgItem> mBattleScrollQueue;
    private List<MsgItem> mScrollQueue;
    private TextView mHornNameTextView = null;
    private RelativeLayout mHornLayout = null;
    private TextView mBattleHornNameTextView = null;
    private RelativeLayout mBattleHornLayout = null;

    private ScrollTextManager() {
        this.mScrollQueue = null;
        this.mBattleScrollQueue = null;
        this.mScrollQueue = new ArrayList();
        this.mBattleScrollQueue = new ArrayList();
    }

    public void setHornLayout(RelativeLayout relativeLayout, TextView textView, int i) {
        if (i == 0) {
            this.mHornLayout = relativeLayout;
            this.mHornNameTextView = textView;
        } else if (i == 7) {
            this.mBattleHornLayout = relativeLayout;
            this.mBattleHornNameTextView = textView;
        }
    }

    public static ScrollTextManager getInstance() {
        if (_instance == null) {
            synchronized (ScrollTextManager.class) {
                if (_instance == null) {
                    _instance = new ScrollTextManager();
                }
            }
        }
        return _instance;
    }

    public void showScrollText(MsgItem msgItem, ScrollText scrollText, TextView textView, RelativeLayout relativeLayout, int i) {
        List<MsgItem> list;
        List<MsgItem> list2;
        if (msgItem == null) {
            LogUtil.printVariablesWithFuctionName(3, "showScrollText", "msgItem is null");
            return;
        }
        if (msgItem.getUser() != null && msgItem.getUser().isAccountDestroy()) {
            LogUtil.printVariablesWithFuctionName(3, "showScrollText", "user is destoryed" + msgItem.getUser().uid);
            return;
        }
        if (relativeLayout != null && relativeLayout.getVisibility() != 0) {
            relativeLayout.setVisibility(0);
        }
        setHornLayout(relativeLayout, textView, i);
        if (i == 0 && (list2 = this.mScrollQueue) != null) {
            list2.add(msgItem);
            scrollText.scrollNext();
        } else {
            if (i != 7 || ChatServiceController.isEatChickenBattle() || (list = this.mBattleScrollQueue) == null) {
                return;
            }
            list.add(msgItem);
            scrollText.scrollNext();
        }
    }

    public int getScrollQueueLength(int i) {
        List<MsgItem> list;
        List<MsgItem> list2;
        if (i == 0 && (list2 = this.mScrollQueue) != null) {
            return list2.size();
        }
        if (i != 7 || ChatServiceController.isEatChickenBattle() || (list = this.mBattleScrollQueue) == null) {
            return 0;
        }
        return list.size();
    }

    public MsgItem getNextText(int i) {
        List<MsgItem> list;
        if (i == 0) {
            try {
                List<MsgItem> list2 = this.mScrollQueue;
                if (list2 != null && !list2.isEmpty()) {
                    return this.mScrollQueue.get(0);
                }
            } catch (Exception unused) {
                return null;
            }
        }
        if (i != 7 || ChatServiceController.isEatChickenBattle() || (list = this.mBattleScrollQueue) == null || list.isEmpty()) {
            return null;
        }
        return this.mBattleScrollQueue.get(0);
    }

    public void pop(int i) {
        List<MsgItem> list;
        List<MsgItem> list2;
        if (i == 0 && (list2 = this.mScrollQueue) != null && !list2.isEmpty() && this.mScrollQueue.size() > 1) {
            this.mScrollQueue.remove(0);
        } else {
            if (i != 7 || (list = this.mBattleScrollQueue) == null || list.isEmpty() || this.mBattleScrollQueue.size() <= 1) {
                return;
            }
            this.mBattleScrollQueue.remove(0);
        }
    }

    public void clear(int i) {
        List<MsgItem> list;
        List<MsgItem> list2;
        if (i == 0 && (list2 = this.mScrollQueue) != null && !list2.isEmpty()) {
            this.mScrollQueue.clear();
        } else {
            if (i != 7 || (list = this.mBattleScrollQueue) == null || list.isEmpty()) {
                return;
            }
            this.mBattleScrollQueue.clear();
        }
    }

    public void push(MsgItem msgItem, int i) {
        List<MsgItem> list;
        List<MsgItem> list2;
        if (MaskWordManager.isMaskWord(msgItem) || MaskWordManager.isCountryFilter(msgItem)) {
            return;
        }
        if (i == 0 && (list2 = this.mScrollQueue) != null && !list2.contains(msgItem)) {
            this.mScrollQueue.add(msgItem);
        } else {
            if (i != 7 || ChatServiceController.isEatChickenBattle() || (list = this.mBattleScrollQueue) == null || list.contains(msgItem)) {
                return;
            }
            this.mBattleScrollQueue.add(msgItem);
        }
    }

    public void shutDownScrollText(ScrollText scrollText, int i) {
        List<MsgItem> list;
        List<MsgItem> list2;
        if (i == 0 && (list2 = this.mScrollQueue) != null && !list2.isEmpty()) {
            this.mScrollQueue.clear();
        } else if (i == 7 && (list = this.mBattleScrollQueue) != null && !list.isEmpty()) {
            this.mBattleScrollQueue.clear();
        }
        scrollText.stopScroll();
    }

    public void hideScrollLayout(int i) {
        RelativeLayout relativeLayout;
        RelativeLayout relativeLayout2;
        if (i == 0 && (relativeLayout2 = this.mHornLayout) != null) {
            relativeLayout2.setVisibility(8);
        } else {
            if (i != 7 || (relativeLayout = this.mBattleHornLayout) == null) {
                return;
            }
            relativeLayout.setVisibility(8);
        }
    }

    public void setHornName(String str, int i) {
        TextView textView;
        TextView textView2;
        if (i == 0 && (textView2 = this.mHornNameTextView) != null) {
            textView2.setText(str);
        } else {
            if (i != 7 || (textView = this.mBattleHornNameTextView) == null) {
                return;
            }
            textView.setText(str);
        }
    }

    public void removeHornLayout() {
        this.mHornNameTextView = null;
        this.mHornLayout = null;
        this.mBattleHornNameTextView = null;
        this.mBattleHornLayout = null;
    }
}
