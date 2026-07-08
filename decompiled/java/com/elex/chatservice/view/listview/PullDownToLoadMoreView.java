package com.elex.chatservice.view.listview;

import android.content.Context;
import android.os.Handler;
import android.os.Message;
import android.util.AttributeSet;
import android.view.GestureDetector;
import android.view.MotionEvent;
import android.view.View;
import android.view.animation.AccelerateInterpolator;
import android.widget.FrameLayout;
import android.widget.Scroller;
import com.elex.chatservice.R;
import com.elex.chatservice.util.LogUtil;

/* JADX INFO: loaded from: classes3.dex */
public class PullDownToLoadMoreView extends FrameLayout {
    private static int timeInterval = 400;
    private View bottomView;
    private int bottomViewHeight;
    private int bottomViewInitializeVisibility;
    private Context context;
    private boolean hasAddTopAndBottom;
    private boolean isBottomWithOutScroll;
    private boolean isCloseTopAllowRefersh;
    private boolean isFristTouch;
    private boolean isHideTopView;
    private boolean isMoveDown;
    private boolean isProgressBarShowed;
    private boolean isScrollFarTop;
    private boolean isScrollToDownStoped;
    private boolean isScrollToTop;
    private GestureDetector mGestureDetector;
    private Handler mHandler;
    private ListViewLoadListener mListViewLoadListener;
    private Scroller mScroller;
    private long mStartTime;
    private View.OnTouchListener mTouchListener;
    private GestureDetector.OnGestureListener onGestureListener;
    private int scrollDeltaY;
    private int scrollType;
    private View topView;
    private int topViewHeight;
    private int topViewInitializeVisibility;

    public void hideProgressBar() {
        if (this.isProgressBarShowed) {
            scrollTo(0, getPullDownHeight());
            this.isProgressBarShowed = false;
            this.mStartTime = System.currentTimeMillis();
        }
    }

    public boolean getIsProgressBarShowed() {
        return this.isProgressBarShowed;
    }

    public PullDownToLoadMoreView(Context context) {
        this(context, null);
    }

    public PullDownToLoadMoreView(Context context, AttributeSet attributeSet) {
        this(context, attributeSet, 0);
    }

    public PullDownToLoadMoreView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet);
        this.bottomViewInitializeVisibility = 4;
        this.topViewInitializeVisibility = 4;
        this.hasAddTopAndBottom = false;
        this.scrollDeltaY = 0;
        this.topViewHeight = 0;
        this.isScrollToTop = false;
        this.isScrollFarTop = false;
        this.isMoveDown = false;
        this.isScrollToDownStoped = false;
        this.isFristTouch = true;
        this.isHideTopView = false;
        this.isCloseTopAllowRefersh = true;
        this.isBottomWithOutScroll = true;
        this.isProgressBarShowed = false;
        this.mStartTime = 0L;
        this.mHandler = new Handler() { // from class: com.elex.chatservice.view.listview.PullDownToLoadMoreView.1
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                super.handleMessage(message);
                int i2 = PullDownToLoadMoreView.this.scrollType;
                if (i2 != 0) {
                    if (i2 == 1 && PullDownToLoadMoreView.this.bottomView.getVisibility() == 0) {
                        PullDownToLoadMoreView pullDownToLoadMoreView = PullDownToLoadMoreView.this;
                        pullDownToLoadMoreView.scrollTo(0, pullDownToLoadMoreView.bottomViewHeight);
                        return;
                    }
                    return;
                }
                if (PullDownToLoadMoreView.this.topView.getVisibility() == 0 && PullDownToLoadMoreView.this.mListViewLoadListener != null) {
                    PullDownToLoadMoreView pullDownToLoadMoreView2 = PullDownToLoadMoreView.this;
                    pullDownToLoadMoreView2.scrollDeltaY = Math.abs(pullDownToLoadMoreView2.getScrollY());
                    PullDownToLoadMoreView.this.mListViewLoadListener.refreshData();
                }
            }
        };
        this.onGestureListener = new GestureDetector.OnGestureListener() { // from class: com.elex.chatservice.view.listview.PullDownToLoadMoreView.2
            @Override // android.view.GestureDetector.OnGestureListener
            public boolean onFling(MotionEvent motionEvent, MotionEvent motionEvent2, float f, float f2) {
                return false;
            }

            @Override // android.view.GestureDetector.OnGestureListener
            public void onLongPress(MotionEvent motionEvent) {
            }

            @Override // android.view.GestureDetector.OnGestureListener
            public void onShowPress(MotionEvent motionEvent) {
            }

            @Override // android.view.GestureDetector.OnGestureListener
            public boolean onSingleTapUp(MotionEvent motionEvent) {
                return false;
            }

            @Override // android.view.GestureDetector.OnGestureListener
            public boolean onScroll(MotionEvent motionEvent, MotionEvent motionEvent2, float f, float f2) {
                if (f2 <= 0.0f) {
                    PullDownToLoadMoreView.this.isMoveDown = false;
                } else {
                    PullDownToLoadMoreView.this.isMoveDown = true;
                }
                int scrollY = -1;
                if ((!PullDownToLoadMoreView.this.isMoveDown || !PullDownToLoadMoreView.this.isScrollFarTop) && (PullDownToLoadMoreView.this.isMoveDown || PullDownToLoadMoreView.this.getScrollY() - PullDownToLoadMoreView.this.topViewHeight <= 0 || !PullDownToLoadMoreView.this.isScrollFarTop)) {
                    if ((PullDownToLoadMoreView.this.isMoveDown || !PullDownToLoadMoreView.this.isScrollToTop) && !(PullDownToLoadMoreView.this.isMoveDown && PullDownToLoadMoreView.this.getScrollY() - PullDownToLoadMoreView.this.topViewHeight < 0 && PullDownToLoadMoreView.this.isScrollToTop)) {
                        return false;
                    }
                    int i2 = (int) (((double) f2) * 0.5d);
                    if (i2 != 0) {
                        scrollY = i2;
                    } else if (f2 > 0.0f) {
                        scrollY = 1;
                    }
                    if (PullDownToLoadMoreView.this.getScrollY() + scrollY > PullDownToLoadMoreView.this.topViewHeight) {
                        scrollY = PullDownToLoadMoreView.this.topViewHeight - PullDownToLoadMoreView.this.getScrollY();
                    }
                    if (PullDownToLoadMoreView.this.getScrollY() + PullDownToLoadMoreView.this.topViewHeight <= 0 || PullDownToLoadMoreView.this.getScrollY() > 0) {
                        PullDownToLoadMoreView.this.scrollBy(0, scrollY);
                    }
                    return true;
                }
                int i3 = (int) (((double) f2) * 0.5d);
                if (i3 != 0) {
                    scrollY = i3;
                } else if (f2 > 0.0f) {
                    scrollY = 1;
                }
                if (PullDownToLoadMoreView.this.getScrollY() + scrollY < PullDownToLoadMoreView.this.topViewHeight && !PullDownToLoadMoreView.this.isMoveDown) {
                    scrollY = PullDownToLoadMoreView.this.topViewHeight - PullDownToLoadMoreView.this.getScrollY();
                }
                PullDownToLoadMoreView.this.scrollBy(0, scrollY);
                return true;
            }

            @Override // android.view.GestureDetector.OnGestureListener
            public boolean onDown(MotionEvent motionEvent) {
                if (PullDownToLoadMoreView.this.mScroller.isFinished()) {
                    return false;
                }
                PullDownToLoadMoreView.this.mScroller.abortAnimation();
                return false;
            }
        };
        this.mScroller = new Scroller(context, new AccelerateInterpolator());
        this.mGestureDetector = new GestureDetector(context, this.onGestureListener);
        this.context = context;
    }

    @Override // android.widget.FrameLayout, android.view.ViewGroup, android.view.View
    protected void onLayout(boolean z, int i, int i2, int i3, int i4) {
        int i5;
        setBackgroundColor(0);
        if (!this.hasAddTopAndBottom) {
            View viewInflate = inflate(this.context, R.layout.loading_view, null);
            View viewInflate2 = inflate(this.context, R.layout.loading_view, null);
            addView(viewInflate, 0, new FrameLayout.LayoutParams(-1, -2));
            addView(viewInflate2, new FrameLayout.LayoutParams(-1, -2));
            this.hasAddTopAndBottom = true;
        }
        int childCount = getChildCount();
        boolean z2 = true;
        int i6 = 0;
        int i7 = 0;
        int i8 = 0;
        for (int i9 = 0; i9 < childCount; i9++) {
            View childAt = getChildAt(i9);
            try {
                int measuredHeight = childAt.getMeasuredHeight();
                int measuredWidth = childAt.getMeasuredWidth();
                if (measuredWidth != 0) {
                    i6 = measuredWidth;
                } else {
                    z2 = false;
                }
                if (measuredHeight == 0 || measuredWidth == 0) {
                    childAt.measure(View.MeasureSpec.makeMeasureSpec(0, 0), View.MeasureSpec.makeMeasureSpec(0, 0));
                    measuredHeight = childAt.getMeasuredHeight();
                    measuredWidth = childAt.getMeasuredWidth();
                }
                if (i9 == 0) {
                    i7 = measuredHeight;
                }
                if (childAt.getVisibility() != 8) {
                    int i10 = measuredHeight + i8;
                    childAt.layout(0, i8, measuredWidth, i10);
                    i8 = i10;
                }
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
        this.topView = getChildAt(0);
        this.bottomView = getChildAt(getChildCount() - 1);
        View view = this.topView;
        if (view != null) {
            view.setVisibility(0);
            if (!z2 && i6 != 0) {
                this.topView.layout(0, 0, i6, i7);
            }
            this.topViewHeight = this.topView.getHeight();
        }
        View view2 = this.bottomView;
        if (view2 != null) {
            view2.setVisibility(4);
            this.bottomViewHeight = this.bottomView.getHeight();
        }
        if (this.isHideTopView || (i5 = this.topViewHeight) == 0) {
            return;
        }
        this.isHideTopView = true;
        scrollTo(0, i5);
    }

    public final int getTopViewHeight() {
        return this.topViewHeight;
    }

    public int getPullDownHeight() {
        int scrollY = (getScrollY() >= this.topViewHeight || getScrollY() <= 0) ? this.topViewHeight : getScrollY();
        int i = this.scrollDeltaY;
        return i > this.topViewHeight ? i : scrollY;
    }

    public boolean isTopViewShowed() {
        return this.topView.getVisibility() == 0;
    }

    public final void startTopScroll() {
        if (!this.isCloseTopAllowRefersh) {
            if (this.topView.getVisibility() == 4) {
                this.mScroller.startScroll(0, getScrollY(), 0, (-getScrollY()) + this.topViewHeight, 200);
            } else if (this.topView.getVisibility() == 0) {
                this.mScroller.startScroll(0, getScrollY(), 0, -getScrollY(), 200);
            }
            if (!this.isProgressBarShowed) {
                this.isScrollToDownStoped = true;
            }
            this.scrollType = 0;
            this.isFristTouch = false;
        } else {
            this.mScroller.startScroll(0, getScrollY(), 0, (-getScrollY()) + this.topViewHeight, 200);
        }
        postInvalidate();
    }

    public void setListViewLoadListener(ListViewLoadListener listViewLoadListener) {
        this.mListViewLoadListener = listViewLoadListener;
    }

    public void setListViewTouchListener(View.OnTouchListener onTouchListener) {
        this.mTouchListener = onTouchListener;
    }

    public final void setAllowPullDownRefersh(boolean z) {
        this.isCloseTopAllowRefersh = z;
    }

    public final void setBottomViewWithoutScroll(boolean z) {
        this.isBottomWithOutScroll = z;
    }

    public final void setTopViewInitialize(boolean z) {
        int i = z ? 0 : 4;
        this.topViewInitializeVisibility = i;
        View view = this.topView;
        if (view != null) {
            view.setVisibility(i);
        }
    }

    @Override // android.view.View
    protected void onScrollChanged(int i, int i2, int i3, int i4) {
        super.onScrollChanged(i, i2, i3, i4);
    }

    private void startScroll() {
        if (getScrollY() - this.topViewHeight < 0) {
            if (!this.isCloseTopAllowRefersh && getScrollY() + this.topViewHeight > 0) {
                if (this.topView.getVisibility() == 4) {
                    this.mScroller.startScroll(0, getScrollY(), 0, (-getScrollY()) + this.topViewHeight, 200);
                } else if (this.topView.getVisibility() == 0 && getScrollY() < 0) {
                    scrollBy(0, -getScrollY());
                }
                this.scrollType = 0;
                if (!this.isProgressBarShowed) {
                    if (System.currentTimeMillis() - this.mStartTime >= 2000) {
                        this.isScrollToDownStoped = true;
                    } else {
                        scrollTo(0, this.topViewHeight);
                    }
                }
                this.isFristTouch = false;
            } else {
                this.mScroller.startScroll(0, getScrollY(), 0, (-getScrollY()) + this.topViewHeight, 200);
            }
            postInvalidate();
        } else if (getScrollY() > this.bottomViewHeight) {
            if (!this.isBottomWithOutScroll) {
                if (this.bottomView.getVisibility() == 4) {
                    this.mScroller.startScroll(0, getScrollY(), 0, this.bottomViewHeight - getScrollY(), 200);
                } else if (this.bottomView.getVisibility() == 0) {
                    this.mScroller.startScroll(0, getScrollY(), 0, (this.bottomViewHeight - getScrollY()) + this.bottomViewHeight, 200);
                }
                this.scrollType = 1;
                this.isFristTouch = false;
            } else {
                this.mScroller.startScroll(0, getScrollY(), 0, this.bottomViewHeight - getScrollY(), 200);
            }
            postInvalidate();
        }
        this.isMoveDown = false;
    }

    @Override // android.view.ViewGroup, android.view.View
    public boolean dispatchTouchEvent(MotionEvent motionEvent) {
        if (!this.isFristTouch) {
            return true;
        }
        ListViewLoadListener listViewLoadListener = this.mListViewLoadListener;
        if (listViewLoadListener != null) {
            this.isScrollToTop = listViewLoadListener.getIsListViewToTop();
            this.isScrollFarTop = this.mListViewLoadListener.getIsListViewToBottom();
        } else {
            this.isScrollToTop = false;
            this.isScrollFarTop = false;
        }
        if (this.topViewInitializeVisibility == 0) {
            if (!this.isCloseTopAllowRefersh) {
                this.topView.setVisibility(0);
            } else {
                this.topView.setVisibility(4);
            }
        }
        if (this.bottomViewInitializeVisibility == 0) {
            if (!this.isBottomWithOutScroll) {
                this.bottomView.setVisibility(0);
            } else {
                this.bottomView.setVisibility(4);
            }
        }
        if (motionEvent.getAction() != 1) {
            if (motionEvent.getAction() != 3) {
                if (!this.mGestureDetector.onTouchEvent(motionEvent)) {
                    try {
                        return super.dispatchTouchEvent(motionEvent);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                        return true;
                    }
                }
                try {
                    return super.dispatchTouchEvent(motionEvent);
                } catch (Exception e2) {
                    LogUtil.printException(e2);
                    return true;
                }
            }
            startScroll();
            return true;
        }
        this.mTouchListener.onTouch(this, motionEvent);
        startScroll();
        try {
            return super.dispatchTouchEvent(motionEvent);
        } catch (Exception e3) {
            LogUtil.printException(e3);
            return true;
        }
    }

    @Override // android.view.View
    public void computeScroll() {
        super.computeScroll();
        if (!this.mScroller.computeScrollOffset()) {
            if (this.isScrollToDownStoped) {
                this.isScrollToDownStoped = false;
                this.mHandler.sendEmptyMessageDelayed(0, timeInterval);
                this.isProgressBarShowed = true;
            }
        } else {
            scrollTo(this.mScroller.getCurrX(), this.mScroller.getCurrY());
            postInvalidate();
        }
        this.isFristTouch = this.mScroller.isFinished();
    }

    @Override // android.view.View
    public boolean onTouchEvent(MotionEvent motionEvent) {
        if (motionEvent.getAction() == 1) {
            if (getScrollY() - this.topViewHeight < 0) {
                this.isScrollToTop = true;
            }
            if (getScrollY() > this.bottomViewHeight) {
                this.isScrollFarTop = true;
            }
            startScroll();
        }
        return true;
    }
}
