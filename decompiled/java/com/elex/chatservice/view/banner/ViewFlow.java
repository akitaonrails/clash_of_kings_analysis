package com.elex.chatservice.view.banner;

import android.content.Context;
import android.content.res.Configuration;
import android.database.DataSetObserver;
import android.os.Handler;
import android.os.Message;
import android.util.AttributeSet;
import android.view.MotionEvent;
import android.view.VelocityTracker;
import android.view.View;
import android.view.ViewConfiguration;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.widget.AbsListView;
import android.widget.Adapter;
import android.widget.AdapterView;
import android.widget.Scroller;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedList;

/* JADX INFO: loaded from: classes3.dex */
public class ViewFlow extends AdapterView<Adapter> {
    private static final int INVALID_SCREEN = -1;
    private static final int SNAP_VELOCITY = 1000;
    private static final int TOUCH_STATE_REST = 0;
    private static final int TOUCH_STATE_SCROLLING = 1;
    private Handler handler;
    private Adapter mAdapter;
    private int mCurrentAdapterIndex;
    private int mCurrentBufferIndex;
    private int mCurrentScreen;
    private AdapterDataSetObserver mDataSetObserver;
    private boolean mFirstLayout;
    private FlowIndicator mIndicator;
    private float mLastMotionX;
    private int mLastOrientation;
    private int mLastScrollDirection;
    private LinkedList<View> mLoadedViews;
    private int mMaximumVelocity;
    private int mNextScreen;
    private Scroller mScroller;
    private int mSideBuffer;
    private int mTouchSlop;
    private int mTouchState;
    private VelocityTracker mVelocityTracker;
    private ViewSwitchListener mViewSwitchListener;
    private ViewTreeObserver.OnGlobalLayoutListener orientationChangeListener;
    private long timeSpan;

    public interface ViewSwitchListener {
        void onSwitched(View view, int i);
    }

    public ViewFlow(Context context) {
        super(context);
        this.mSideBuffer = 2;
        this.mTouchState = 0;
        this.mNextScreen = -1;
        this.mFirstLayout = true;
        this.mLastOrientation = -1;
        this.timeSpan = 3000L;
        this.orientationChangeListener = new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.banner.ViewFlow.1
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                ViewFlow.this.getViewTreeObserver().removeGlobalOnLayoutListener(ViewFlow.this.orientationChangeListener);
                ViewFlow viewFlow = ViewFlow.this;
                viewFlow.setSelection(viewFlow.mCurrentAdapterIndex);
            }
        };
        this.mSideBuffer = 3;
        init();
    }

    public ViewFlow(Context context, int i) {
        super(context);
        this.mSideBuffer = 2;
        this.mTouchState = 0;
        this.mNextScreen = -1;
        this.mFirstLayout = true;
        this.mLastOrientation = -1;
        this.timeSpan = 3000L;
        this.orientationChangeListener = new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.banner.ViewFlow.1
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                ViewFlow.this.getViewTreeObserver().removeGlobalOnLayoutListener(ViewFlow.this.orientationChangeListener);
                ViewFlow viewFlow = ViewFlow.this;
                viewFlow.setSelection(viewFlow.mCurrentAdapterIndex);
            }
        };
        this.mSideBuffer = i;
        init();
    }

    public ViewFlow(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mSideBuffer = 2;
        this.mTouchState = 0;
        this.mNextScreen = -1;
        this.mFirstLayout = true;
        this.mLastOrientation = -1;
        this.timeSpan = 3000L;
        this.orientationChangeListener = new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.banner.ViewFlow.1
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                ViewFlow.this.getViewTreeObserver().removeGlobalOnLayoutListener(ViewFlow.this.orientationChangeListener);
                ViewFlow viewFlow = ViewFlow.this;
                viewFlow.setSelection(viewFlow.mCurrentAdapterIndex);
            }
        };
        this.mSideBuffer = 3;
        init();
    }

    private void init() {
        this.mLoadedViews = new LinkedList<>();
        this.mScroller = new Scroller(getContext());
        ViewConfiguration viewConfiguration = ViewConfiguration.get(getContext());
        this.mTouchSlop = viewConfiguration.getScaledTouchSlop();
        this.mMaximumVelocity = viewConfiguration.getScaledMaximumFlingVelocity();
    }

    public void startAutoFlowTimer() {
        Handler handler = new Handler() { // from class: com.elex.chatservice.view.banner.ViewFlow.2
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                ViewFlow viewFlow = ViewFlow.this;
                viewFlow.snapToScreen((viewFlow.mCurrentScreen + 1) % ViewFlow.this.getChildCount());
                sendMessageDelayed(ViewFlow.this.handler.obtainMessage(0), ViewFlow.this.timeSpan);
            }
        };
        this.handler = handler;
        this.handler.sendMessageDelayed(handler.obtainMessage(0), this.timeSpan);
    }

    public void stopAutoFlowTimer() {
        Handler handler = this.handler;
        if (handler != null) {
            handler.removeMessages(0);
        }
        this.handler = null;
    }

    @Override // android.view.View
    public void onConfigurationChanged(Configuration configuration) {
        if (configuration.orientation != this.mLastOrientation) {
            this.mLastOrientation = configuration.orientation;
            getViewTreeObserver().addOnGlobalLayoutListener(this.orientationChangeListener);
        }
    }

    public int getViewsCount() {
        return this.mSideBuffer;
    }

    @Override // android.view.View
    protected void onMeasure(int i, int i2) {
        super.onMeasure(i, i2);
        int size = View.MeasureSpec.getSize(i);
        if (View.MeasureSpec.getMode(i) != 1073741824 && !isInEditMode()) {
            throw new IllegalStateException("ViewFlow can only be used in EXACTLY mode.");
        }
        int childCount = getChildCount();
        for (int i3 = 0; i3 < childCount; i3++) {
            getChildAt(i3).measure(i, i2);
        }
        if (this.mFirstLayout) {
            this.mScroller.startScroll(0, 0, this.mCurrentScreen * size, 0, 0);
            this.mFirstLayout = false;
        }
    }

    @Override // android.widget.AdapterView, android.view.ViewGroup, android.view.View
    protected void onLayout(boolean z, int i, int i2, int i3, int i4) {
        int childCount = getChildCount();
        int i5 = 0;
        for (int i6 = 0; i6 < childCount; i6++) {
            View childAt = getChildAt(i6);
            if (childAt.getVisibility() != 8) {
                int measuredWidth = childAt.getMeasuredWidth() + i5;
                childAt.layout(i5, 0, measuredWidth, childAt.getMeasuredHeight());
                i5 = measuredWidth;
            }
        }
    }

    @Override // android.view.ViewGroup
    public boolean onInterceptTouchEvent(MotionEvent motionEvent) {
        int i;
        int right;
        if (getChildCount() == 0) {
            return false;
        }
        if (this.mVelocityTracker == null) {
            this.mVelocityTracker = VelocityTracker.obtain();
        }
        this.mVelocityTracker.addMovement(motionEvent);
        int action = motionEvent.getAction();
        float x = motionEvent.getX();
        if (action == 0) {
            if (!this.mScroller.isFinished()) {
                this.mScroller.abortAnimation();
            }
            this.mLastMotionX = x;
            this.mTouchState = !this.mScroller.isFinished() ? 1 : 0;
            Handler handler = this.handler;
            if (handler != null) {
                handler.removeMessages(0);
            }
        } else if (action == 1) {
            if (this.mTouchState == 1) {
                VelocityTracker velocityTracker = this.mVelocityTracker;
                velocityTracker.computeCurrentVelocity(1000, this.mMaximumVelocity);
                int xVelocity = (int) velocityTracker.getXVelocity();
                if (xVelocity > 1000 && (i = this.mCurrentScreen) > 0) {
                    snapToScreen(i - 1);
                } else if (xVelocity < -1000 && this.mCurrentScreen < getChildCount() - 1) {
                    snapToScreen(this.mCurrentScreen + 1);
                } else {
                    snapToDestination();
                }
                VelocityTracker velocityTracker2 = this.mVelocityTracker;
                if (velocityTracker2 != null) {
                    velocityTracker2.recycle();
                    this.mVelocityTracker = null;
                }
            }
            this.mTouchState = 0;
            Handler handler2 = this.handler;
            if (handler2 != null) {
                this.handler.sendMessageDelayed(handler2.obtainMessage(0), this.timeSpan);
            }
        } else if (action == 2) {
            if (((int) Math.abs(x - this.mLastMotionX)) > this.mTouchSlop) {
                this.mTouchState = 1;
            }
            if (this.mTouchState == 1) {
                int i2 = (int) (this.mLastMotionX - x);
                this.mLastMotionX = x;
                int scrollX = getScrollX();
                if (i2 < 0) {
                    if (scrollX > 0) {
                        scrollBy(Math.max(-scrollX, i2), 0);
                    }
                } else if (i2 > 0 && (right = (getChildAt(getChildCount() - 1).getRight() - scrollX) - getWidth()) > 0) {
                    scrollBy(Math.min(right, i2), 0);
                }
                return true;
            }
        } else if (action == 3) {
            this.mTouchState = 0;
        }
        return false;
    }

    @Override // android.view.View
    public boolean onTouchEvent(MotionEvent motionEvent) {
        int i;
        int right;
        if (getChildCount() == 0) {
            return false;
        }
        if (this.mVelocityTracker == null) {
            this.mVelocityTracker = VelocityTracker.obtain();
        }
        this.mVelocityTracker.addMovement(motionEvent);
        int action = motionEvent.getAction();
        float x = motionEvent.getX();
        if (action == 0) {
            if (!this.mScroller.isFinished()) {
                this.mScroller.abortAnimation();
            }
            this.mLastMotionX = x;
            this.mTouchState = !this.mScroller.isFinished() ? 1 : 0;
            Handler handler = this.handler;
            if (handler != null) {
                handler.removeMessages(0);
            }
        } else if (action == 1) {
            if (this.mTouchState == 1) {
                VelocityTracker velocityTracker = this.mVelocityTracker;
                velocityTracker.computeCurrentVelocity(1000, this.mMaximumVelocity);
                int xVelocity = (int) velocityTracker.getXVelocity();
                if (xVelocity > 1000 && (i = this.mCurrentScreen) > 0) {
                    snapToScreen(i - 1);
                } else if (xVelocity < -1000 && this.mCurrentScreen < getChildCount() - 1) {
                    snapToScreen(this.mCurrentScreen + 1);
                } else {
                    snapToDestination();
                }
                VelocityTracker velocityTracker2 = this.mVelocityTracker;
                if (velocityTracker2 != null) {
                    velocityTracker2.recycle();
                    this.mVelocityTracker = null;
                }
            }
            this.mTouchState = 0;
            Handler handler2 = this.handler;
            if (handler2 != null) {
                this.handler.sendMessageDelayed(handler2.obtainMessage(0), this.timeSpan);
            }
        } else if (action == 2) {
            if (((int) Math.abs(x - this.mLastMotionX)) > this.mTouchSlop) {
                this.mTouchState = 1;
            }
            if (this.mTouchState == 1) {
                int i2 = (int) (this.mLastMotionX - x);
                this.mLastMotionX = x;
                int scrollX = getScrollX();
                if (i2 < 0) {
                    if (scrollX > 0) {
                        scrollBy(Math.max(-scrollX, i2), 0);
                    }
                } else if (i2 > 0 && (right = (getChildAt(getChildCount() - 1).getRight() - scrollX) - getWidth()) > 0) {
                    scrollBy(Math.min(right, i2), 0);
                }
                return true;
            }
        } else if (action == 3) {
            snapToDestination();
            this.mTouchState = 0;
        }
        return true;
    }

    @Override // android.view.View
    protected void onScrollChanged(int i, int i2, int i3, int i4) {
        super.onScrollChanged(i, i2, i3, i4);
        if (this.mIndicator != null) {
            this.mIndicator.onScrolled(i + ((this.mCurrentAdapterIndex - this.mCurrentBufferIndex) * getWidth()), i2, i3, i4);
        }
    }

    private void snapToDestination() {
        int width = getWidth();
        snapToScreen((getScrollX() + (width / 2)) / width);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void snapToScreen(int i) {
        this.mLastScrollDirection = i - this.mCurrentScreen;
        if (this.mScroller.isFinished()) {
            int iMax = Math.max(0, Math.min(i, getChildCount() - 1));
            this.mNextScreen = iMax;
            int width = (iMax * getWidth()) - getScrollX();
            this.mScroller.startScroll(getScrollX(), 0, width, 0, Math.abs(width) * 2);
            invalidate();
        }
    }

    @Override // android.view.View
    public void computeScroll() {
        if (this.mScroller.computeScrollOffset()) {
            scrollTo(this.mScroller.getCurrX(), this.mScroller.getCurrY());
            postInvalidate();
            return;
        }
        int i = this.mNextScreen;
        if (i != -1) {
            this.mCurrentScreen = Math.max(0, Math.min(i, getChildCount() - 1));
            this.mNextScreen = -1;
            postViewSwitched(this.mLastScrollDirection);
        }
    }

    private void setVisibleView(int i, boolean z) {
        int iMax = Math.max(0, Math.min(i, getChildCount() - 1));
        this.mCurrentScreen = iMax;
        int width = (iMax * getWidth()) - this.mScroller.getCurrX();
        Scroller scroller = this.mScroller;
        scroller.startScroll(scroller.getCurrX(), this.mScroller.getCurrY(), width, 0, 0);
        if (width == 0) {
            onScrollChanged(this.mScroller.getCurrX() + width, this.mScroller.getCurrY(), this.mScroller.getCurrX() + width, this.mScroller.getCurrY());
        }
        if (z) {
            invalidate();
        } else {
            postInvalidate();
        }
    }

    public void setOnViewSwitchListener(ViewSwitchListener viewSwitchListener) {
        this.mViewSwitchListener = viewSwitchListener;
    }

    @Override // android.widget.AdapterView
    public Adapter getAdapter() {
        return this.mAdapter;
    }

    @Override // android.widget.AdapterView
    public void setAdapter(Adapter adapter) {
        setAdapter(adapter, 0);
    }

    public void setAdapter(Adapter adapter, int i) {
        Adapter adapter2 = this.mAdapter;
        if (adapter2 != null) {
            adapter2.unregisterDataSetObserver(this.mDataSetObserver);
        }
        this.mAdapter = adapter;
        if (adapter != null) {
            AdapterDataSetObserver adapterDataSetObserver = new AdapterDataSetObserver();
            this.mDataSetObserver = adapterDataSetObserver;
            this.mAdapter.registerDataSetObserver(adapterDataSetObserver);
        }
        Adapter adapter3 = this.mAdapter;
        if (adapter3 == null || adapter3.getCount() == 0) {
            return;
        }
        setSelection(i);
    }

    @Override // android.widget.AdapterView
    public View getSelectedView() {
        if (this.mCurrentBufferIndex < this.mLoadedViews.size()) {
            return this.mLoadedViews.get(this.mCurrentBufferIndex);
        }
        return null;
    }

    @Override // android.widget.AdapterView
    public int getSelectedItemPosition() {
        return this.mCurrentAdapterIndex;
    }

    public void setFlowIndicator(FlowIndicator flowIndicator) {
        this.mIndicator = flowIndicator;
        flowIndicator.setViewFlow(this);
    }

    @Override // android.widget.AdapterView
    public void setSelection(int i) {
        this.mNextScreen = -1;
        this.mScroller.forceFinished(true);
        if (this.mAdapter == null) {
            return;
        }
        int iMin = Math.min(Math.max(i, 0), this.mAdapter.getCount() - 1);
        ArrayList arrayList = new ArrayList();
        while (!this.mLoadedViews.isEmpty()) {
            View viewRemove = this.mLoadedViews.remove();
            arrayList.add(viewRemove);
            detachViewFromParent(viewRemove);
        }
        View viewMakeAndAddView = makeAndAddView(iMin, true, arrayList.isEmpty() ? null : (View) arrayList.remove(0));
        this.mLoadedViews.addLast(viewMakeAndAddView);
        for (int i2 = 1; this.mSideBuffer - i2 >= 0; i2++) {
            int i3 = iMin - i2;
            int i4 = iMin + i2;
            if (i3 >= 0) {
                this.mLoadedViews.addFirst(makeAndAddView(i3, false, arrayList.isEmpty() ? null : (View) arrayList.remove(0)));
            }
            if (i4 < this.mAdapter.getCount()) {
                this.mLoadedViews.addLast(makeAndAddView(i4, true, arrayList.isEmpty() ? null : (View) arrayList.remove(0)));
            }
        }
        this.mCurrentBufferIndex = this.mLoadedViews.indexOf(viewMakeAndAddView);
        this.mCurrentAdapterIndex = iMin;
        Iterator it = arrayList.iterator();
        while (it.hasNext()) {
            removeDetachedView((View) it.next(), false);
        }
        requestLayout();
        setVisibleView(this.mCurrentBufferIndex, false);
        FlowIndicator flowIndicator = this.mIndicator;
        if (flowIndicator != null) {
            flowIndicator.onSwitched(this.mLoadedViews.get(this.mCurrentBufferIndex), this.mCurrentAdapterIndex);
        }
        ViewSwitchListener viewSwitchListener = this.mViewSwitchListener;
        if (viewSwitchListener != null) {
            viewSwitchListener.onSwitched(this.mLoadedViews.get(this.mCurrentBufferIndex), this.mCurrentAdapterIndex);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void resetFocus() {
        this.mLoadedViews.clear();
        removeAllViewsInLayout();
        for (int iMax = Math.max(0, this.mCurrentAdapterIndex - this.mSideBuffer); iMax < Math.min(this.mAdapter.getCount(), this.mCurrentAdapterIndex + this.mSideBuffer + 1); iMax++) {
            this.mLoadedViews.addLast(makeAndAddView(iMax, true, null));
            if (iMax == this.mCurrentAdapterIndex) {
                this.mCurrentBufferIndex = this.mLoadedViews.size() - 1;
            }
        }
        requestLayout();
    }

    public void setCurrentAdapterIndex(int i) {
        this.mCurrentAdapterIndex = i;
    }

    private void postViewSwitched(int i) {
        if (i == 0) {
            return;
        }
        View viewRemoveLast = null;
        if (i > 0) {
            int i2 = this.mCurrentAdapterIndex + 1;
            this.mCurrentAdapterIndex = i2;
            this.mCurrentBufferIndex++;
            if (i2 > this.mSideBuffer) {
                viewRemoveLast = this.mLoadedViews.removeFirst();
                detachViewFromParent(viewRemoveLast);
                this.mCurrentBufferIndex--;
            }
            int i3 = this.mCurrentAdapterIndex + this.mSideBuffer;
            if (i3 < this.mAdapter.getCount()) {
                this.mLoadedViews.addLast(makeAndAddView(i3, true, viewRemoveLast));
            }
        } else {
            this.mCurrentAdapterIndex--;
            this.mCurrentBufferIndex--;
            if ((this.mAdapter.getCount() - 1) - this.mCurrentAdapterIndex > this.mSideBuffer) {
                viewRemoveLast = this.mLoadedViews.removeLast();
                detachViewFromParent(viewRemoveLast);
            }
            int i4 = this.mCurrentAdapterIndex - this.mSideBuffer;
            if (i4 > -1) {
                this.mLoadedViews.addFirst(makeAndAddView(i4, false, viewRemoveLast));
                this.mCurrentBufferIndex++;
            }
        }
        requestLayout();
        setVisibleView(this.mCurrentBufferIndex, true);
        FlowIndicator flowIndicator = this.mIndicator;
        if (flowIndicator != null) {
            flowIndicator.onSwitched(this.mLoadedViews.get(this.mCurrentBufferIndex), this.mCurrentAdapterIndex);
        }
        ViewSwitchListener viewSwitchListener = this.mViewSwitchListener;
        if (viewSwitchListener != null) {
            viewSwitchListener.onSwitched(this.mLoadedViews.get(this.mCurrentBufferIndex), this.mCurrentAdapterIndex);
        }
    }

    private View setupChild(View view, boolean z, boolean z2) {
        ViewGroup.LayoutParams layoutParams = view.getLayoutParams();
        if (layoutParams == null) {
            layoutParams = new AbsListView.LayoutParams(-1, -2, 0);
        }
        if (z2) {
            attachViewToParent(view, z ? -1 : 0, layoutParams);
        } else {
            addViewInLayout(view, z ? -1 : 0, layoutParams, true);
        }
        return view;
    }

    private View makeAndAddView(int i, boolean z, View view) {
        return setupChild(this.mAdapter.getView(i, view, this), z, view != null);
    }

    class AdapterDataSetObserver extends DataSetObserver {
        @Override // android.database.DataSetObserver
        public void onInvalidated() {
        }

        AdapterDataSetObserver() {
        }

        @Override // android.database.DataSetObserver
        public void onChanged() {
            ViewFlow viewFlow = ViewFlow.this;
            View childAt = viewFlow.getChildAt(viewFlow.mCurrentBufferIndex);
            if (childAt != null) {
                int i = 0;
                while (true) {
                    if (i >= ViewFlow.this.mAdapter.getCount()) {
                        break;
                    }
                    if (childAt.equals(ViewFlow.this.mAdapter.getItem(i))) {
                        ViewFlow.this.mCurrentAdapterIndex = i;
                        break;
                    }
                    i++;
                }
            }
            ViewFlow.this.resetFocus();
        }
    }

    public void setTimeSpan(long j) {
        this.timeSpan = j;
    }

    public void setmSideBuffer(int i) {
        this.mSideBuffer = i;
    }
}
