package com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview;

import android.content.Context;
import android.graphics.Rect;
import android.util.AttributeSet;
import android.util.TypedValue;
import android.view.MotionEvent;
import android.view.View;
import android.view.animation.Interpolator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class SwipeMenuRecyclerListView extends RecyclerView {
    public static final int DIRECTION_LEFT = 1;
    public static final int DIRECTION_RIGHT = -1;
    private static final int TOUCH_STATE_NONE = 0;
    private static final int TOUCH_STATE_X = 1;
    private static final int TOUCH_STATE_Y = 2;
    private int MAX_X;
    private int MAX_Y;
    private LinearLayoutManager layoutManager;
    private SwipeMenuRecyclerAdapter mAdapter;
    private Interpolator mCloseInterpolator;
    private int mDirection;
    private float mDownX;
    private float mDownY;
    private List<View> mFootViews;
    private RecyclerSwipeMenuCreator mMenuCreator;
    private OnItemClickListener mOnItemClickListener;
    private OnMenuItemClickListener mOnMenuItemClickListener;
    private OnMenuStateChangeListener mOnMenuStateChangeListener;
    private OnSwipeListener mOnSwipeListener;
    private Interpolator mOpenInterpolator;
    private int mTouchPosition;
    private int mTouchState;
    private SwipeMenuRecyclerLayout mTouchView;

    public interface OnItemClickListener {
    }

    public interface OnMenuItemClickListener {
        boolean onMenuItemClick(int i, RecyclerSwipeMenu recyclerSwipeMenu, int i2);
    }

    public interface OnMenuStateChangeListener {
        void onMenuClose(int i);

        void onMenuOpen(int i);
    }

    public interface OnSwipeListener {
        void onSwipeEnd(int i);

        void onSwipeStart(int i);
    }

    public void addFooterView(View view) {
    }

    public SwipeMenuRecyclerListView(Context context) {
        super(context);
        this.mDirection = 1;
        this.MAX_Y = 5;
        this.MAX_X = 3;
        init(context);
    }

    public SwipeMenuRecyclerListView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mDirection = 1;
        this.MAX_Y = 5;
        this.MAX_X = 3;
        init(context);
    }

    public SwipeMenuRecyclerListView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mDirection = 1;
        this.MAX_Y = 5;
        this.MAX_X = 3;
        init(context);
    }

    private void init(Context context) {
        this.MAX_X = dp2px(this.MAX_X);
        this.MAX_Y = dp2px(this.MAX_Y);
        this.mTouchState = 0;
        LinearLayoutManager linearLayoutManager = new LinearLayoutManager(context);
        this.layoutManager = linearLayoutManager;
        setLayoutManager(linearLayoutManager);
        this.mFootViews = new ArrayList();
    }

    public int getLastVisiblePosition() {
        LinearLayoutManager linearLayoutManager = this.layoutManager;
        if (linearLayoutManager != null) {
            return linearLayoutManager.findLastVisibleItemPosition();
        }
        return -1;
    }

    public int getFirstVisiblePosition() {
        LinearLayoutManager linearLayoutManager = this.layoutManager;
        if (linearLayoutManager != null) {
            return linearLayoutManager.findFirstVisibleItemPosition();
        }
        return -1;
    }

    public void notifyDataSetChanged() {
        SwipeMenuRecyclerAdapter swipeMenuRecyclerAdapter = this.mAdapter;
        if (swipeMenuRecyclerAdapter != null) {
            swipeMenuRecyclerAdapter.notifyDataSetChangedUI();
        }
        this.mTouchView = null;
    }

    public void notifyItemChanged(int i) {
        SwipeMenuRecyclerAdapter swipeMenuRecyclerAdapter = this.mAdapter;
        if (swipeMenuRecyclerAdapter != null) {
            swipeMenuRecyclerAdapter.notifyItemChangedUI(i);
        }
        this.mTouchView = null;
    }

    public void notifyItemRemoved(int i) {
        SwipeMenuRecyclerAdapter swipeMenuRecyclerAdapter = this.mAdapter;
        if (swipeMenuRecyclerAdapter != null) {
            swipeMenuRecyclerAdapter.notifyItemRemovedUI(i);
        }
        this.mTouchView = null;
    }

    @Override // androidx.recyclerview.widget.RecyclerView
    public void setAdapter(RecyclerView.Adapter adapter) {
        SwipeMenuRecyclerAdapter swipeMenuRecyclerAdapter = new SwipeMenuRecyclerAdapter(getContext(), adapter) { // from class: com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerListView.1
            @Override // com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerAdapter, com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerView.OnSwipeItemClickListener
            public void createMenu(RecyclerSwipeMenu recyclerSwipeMenu) {
                if (SwipeMenuRecyclerListView.this.mMenuCreator != null) {
                    SwipeMenuRecyclerListView.this.mMenuCreator.create(recyclerSwipeMenu);
                }
            }

            @Override // com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerAdapter, com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerView.OnSwipeItemClickListener
            public void onItemClick(SwipeMenuRecyclerView swipeMenuRecyclerView, RecyclerSwipeMenu recyclerSwipeMenu, int i) {
                boolean zOnMenuItemClick = SwipeMenuRecyclerListView.this.mOnMenuItemClickListener != null ? SwipeMenuRecyclerListView.this.mOnMenuItemClickListener.onMenuItemClick(swipeMenuRecyclerView.getPosition(), recyclerSwipeMenu, i) : false;
                if (SwipeMenuRecyclerListView.this.mTouchView == null || zOnMenuItemClick) {
                    return;
                }
                SwipeMenuRecyclerListView.this.mTouchView.smoothCloseMenu();
            }
        };
        this.mAdapter = swipeMenuRecyclerAdapter;
        super.setAdapter(swipeMenuRecyclerAdapter);
    }

    public void setSwipMenuHandle(SwipeMenuHandle swipeMenuHandle) {
        SwipeMenuRecyclerAdapter swipeMenuRecyclerAdapter = this.mAdapter;
        if (swipeMenuRecyclerAdapter != null) {
            swipeMenuRecyclerAdapter.setSwipMenuHandle(swipeMenuHandle);
        }
    }

    public void setCloseInterpolator(Interpolator interpolator) {
        this.mCloseInterpolator = interpolator;
    }

    public void setOpenInterpolator(Interpolator interpolator) {
        this.mOpenInterpolator = interpolator;
    }

    public Interpolator getOpenInterpolator() {
        return this.mOpenInterpolator;
    }

    public Interpolator getCloseInterpolator() {
        return this.mCloseInterpolator;
    }

    public int pointToPosition(int i, int i2, int i3) {
        Rect rect = new Rect();
        for (int childCount = getChildCount() - 1; childCount >= 0; childCount--) {
            View childAt = getChildAt(childCount);
            if (childAt.getVisibility() == 0) {
                childAt.getHitRect(rect);
                if (rect.contains(i, i2)) {
                    return i3 + childCount;
                }
            }
        }
        return -1;
    }

    @Override // androidx.recyclerview.widget.RecyclerView, android.view.ViewGroup
    public boolean onInterceptTouchEvent(MotionEvent motionEvent) {
        int action = motionEvent.getAction();
        if (action == 0) {
            this.mDownX = motionEvent.getX();
            this.mDownY = motionEvent.getY();
            boolean zOnInterceptTouchEvent = super.onInterceptTouchEvent(motionEvent);
            this.mTouchState = 0;
            int iFindFirstVisibleItemPosition = this.layoutManager.findFirstVisibleItemPosition();
            int iPointToPosition = pointToPosition((int) motionEvent.getX(), (int) motionEvent.getY(), iFindFirstVisibleItemPosition);
            this.mTouchPosition = iPointToPosition;
            View childAt = getChildAt(iPointToPosition - iFindFirstVisibleItemPosition);
            if (childAt instanceof SwipeMenuRecyclerLayout) {
                SwipeMenuRecyclerLayout swipeMenuRecyclerLayout = this.mTouchView;
                if (swipeMenuRecyclerLayout != null && swipeMenuRecyclerLayout.isOpen() && !inRangeOfView(this.mTouchView.getMenuView(), motionEvent)) {
                    return true;
                }
                SwipeMenuRecyclerLayout swipeMenuRecyclerLayout2 = (SwipeMenuRecyclerLayout) childAt;
                this.mTouchView = swipeMenuRecyclerLayout2;
                swipeMenuRecyclerLayout2.setSwipeDirection(this.mDirection);
            }
            SwipeMenuRecyclerLayout swipeMenuRecyclerLayout3 = this.mTouchView;
            boolean z = (swipeMenuRecyclerLayout3 == null || !swipeMenuRecyclerLayout3.isOpen() || childAt == this.mTouchView) ? zOnInterceptTouchEvent : true;
            SwipeMenuRecyclerLayout swipeMenuRecyclerLayout4 = this.mTouchView;
            if (swipeMenuRecyclerLayout4 != null) {
                swipeMenuRecyclerLayout4.onSwipe(motionEvent);
            }
            return z;
        }
        if (action == 2) {
            float fAbs = Math.abs(motionEvent.getY() - this.mDownY);
            float fAbs2 = Math.abs(motionEvent.getX() - this.mDownX);
            if (Math.abs(fAbs) > this.MAX_Y || Math.abs(fAbs2) > this.MAX_X) {
                if (this.mTouchState == 0) {
                    if (Math.abs(fAbs) > this.MAX_Y) {
                        this.mTouchState = 2;
                    } else if (fAbs2 > this.MAX_X) {
                        this.mTouchState = 1;
                        OnSwipeListener onSwipeListener = this.mOnSwipeListener;
                        if (onSwipeListener != null) {
                            onSwipeListener.onSwipeStart(this.mTouchPosition);
                        }
                    }
                }
                return true;
            }
        }
        return super.onInterceptTouchEvent(motionEvent);
    }

    @Override // androidx.recyclerview.widget.RecyclerView, android.view.View
    public boolean onTouchEvent(MotionEvent motionEvent) {
        SwipeMenuRecyclerLayout swipeMenuRecyclerLayout;
        OnMenuStateChangeListener onMenuStateChangeListener;
        if (motionEvent.getAction() != 0 && this.mTouchView == null) {
            return super.onTouchEvent(motionEvent);
        }
        int action = motionEvent.getAction();
        int iFindFirstVisibleItemPosition = this.layoutManager.findFirstVisibleItemPosition();
        if (action == 0) {
            int i = this.mTouchPosition;
            this.mDownX = motionEvent.getX();
            this.mDownY = motionEvent.getY();
            this.mTouchState = 0;
            int iPointToPosition = pointToPosition((int) motionEvent.getX(), (int) motionEvent.getY(), iFindFirstVisibleItemPosition);
            this.mTouchPosition = iPointToPosition;
            if (iPointToPosition == i && (swipeMenuRecyclerLayout = this.mTouchView) != null && swipeMenuRecyclerLayout.isOpen()) {
                this.mTouchState = 1;
                this.mTouchView.onSwipe(motionEvent);
                return true;
            }
            View childAt = getChildAt(this.mTouchPosition - iFindFirstVisibleItemPosition);
            SwipeMenuRecyclerLayout swipeMenuRecyclerLayout2 = this.mTouchView;
            if (swipeMenuRecyclerLayout2 != null && swipeMenuRecyclerLayout2.isOpen()) {
                this.mTouchView.smoothCloseMenu();
                this.mTouchView = null;
                MotionEvent motionEventObtain = MotionEvent.obtain(motionEvent);
                motionEventObtain.setAction(3);
                onTouchEvent(motionEventObtain);
                OnMenuStateChangeListener onMenuStateChangeListener2 = this.mOnMenuStateChangeListener;
                if (onMenuStateChangeListener2 != null) {
                    onMenuStateChangeListener2.onMenuClose(i);
                }
                return true;
            }
            if (childAt instanceof SwipeMenuRecyclerLayout) {
                SwipeMenuRecyclerLayout swipeMenuRecyclerLayout3 = (SwipeMenuRecyclerLayout) childAt;
                this.mTouchView = swipeMenuRecyclerLayout3;
                swipeMenuRecyclerLayout3.setSwipeDirection(this.mDirection);
            }
            SwipeMenuRecyclerLayout swipeMenuRecyclerLayout4 = this.mTouchView;
            if (swipeMenuRecyclerLayout4 != null) {
                swipeMenuRecyclerLayout4.onSwipe(motionEvent);
            }
        } else if (action != 1) {
            if (action == 2) {
                this.mTouchPosition = pointToPosition((int) motionEvent.getX(), (int) motionEvent.getY(), iFindFirstVisibleItemPosition);
                if (this.mTouchView.getSwipEnable() && this.mTouchPosition == this.mTouchView.getPosition()) {
                    float fAbs = Math.abs(motionEvent.getY() - this.mDownY);
                    float fAbs2 = Math.abs(motionEvent.getX() - this.mDownX);
                    int i2 = this.mTouchState;
                    if (i2 == 1) {
                        SwipeMenuRecyclerLayout swipeMenuRecyclerLayout5 = this.mTouchView;
                        if (swipeMenuRecyclerLayout5 != null) {
                            swipeMenuRecyclerLayout5.onSwipe(motionEvent);
                        }
                        motionEvent.setAction(3);
                        super.onTouchEvent(motionEvent);
                        return true;
                    }
                    if (i2 == 0) {
                        if (Math.abs(fAbs) > this.MAX_Y) {
                            this.mTouchState = 2;
                        } else if (fAbs2 > this.MAX_X) {
                            this.mTouchState = 1;
                            OnSwipeListener onSwipeListener = this.mOnSwipeListener;
                            if (onSwipeListener != null) {
                                onSwipeListener.onSwipeStart(this.mTouchPosition);
                            }
                        }
                    }
                }
            }
        } else if (this.mTouchState == 1) {
            SwipeMenuRecyclerLayout swipeMenuRecyclerLayout6 = this.mTouchView;
            if (swipeMenuRecyclerLayout6 != null) {
                boolean zIsOpen = swipeMenuRecyclerLayout6.isOpen();
                this.mTouchView.onSwipe(motionEvent);
                boolean zIsOpen2 = this.mTouchView.isOpen();
                if (zIsOpen != zIsOpen2 && (onMenuStateChangeListener = this.mOnMenuStateChangeListener) != null) {
                    if (zIsOpen2) {
                        onMenuStateChangeListener.onMenuOpen(this.mTouchPosition);
                    } else {
                        onMenuStateChangeListener.onMenuClose(this.mTouchPosition);
                    }
                }
                if (!zIsOpen2) {
                    this.mTouchPosition = -1;
                    this.mTouchView = null;
                }
            }
            OnSwipeListener onSwipeListener2 = this.mOnSwipeListener;
            if (onSwipeListener2 != null) {
                onSwipeListener2.onSwipeEnd(this.mTouchPosition);
            }
            motionEvent.setAction(3);
            super.onTouchEvent(motionEvent);
            return true;
        }
        return super.onTouchEvent(motionEvent);
    }

    public void smoothOpenMenu(int i) {
        int iFindFirstVisibleItemPosition = this.layoutManager.findFirstVisibleItemPosition();
        int iFindLastVisibleItemPosition = this.layoutManager.findLastVisibleItemPosition();
        if (i < iFindFirstVisibleItemPosition || i > iFindLastVisibleItemPosition) {
            return;
        }
        View childAt = getChildAt(i - iFindFirstVisibleItemPosition);
        if (childAt instanceof SwipeMenuRecyclerLayout) {
            this.mTouchPosition = i;
            SwipeMenuRecyclerLayout swipeMenuRecyclerLayout = this.mTouchView;
            if (swipeMenuRecyclerLayout != null && swipeMenuRecyclerLayout.isOpen()) {
                this.mTouchView.smoothCloseMenu();
            }
            SwipeMenuRecyclerLayout swipeMenuRecyclerLayout2 = (SwipeMenuRecyclerLayout) childAt;
            this.mTouchView = swipeMenuRecyclerLayout2;
            swipeMenuRecyclerLayout2.setSwipeDirection(this.mDirection);
            this.mTouchView.smoothOpenMenu();
        }
    }

    public void smoothCloseMenu() {
        SwipeMenuRecyclerLayout swipeMenuRecyclerLayout = this.mTouchView;
        if (swipeMenuRecyclerLayout == null || !swipeMenuRecyclerLayout.isOpen()) {
            return;
        }
        this.mTouchView.smoothCloseMenu();
    }

    public void setSwipEnable(boolean z) {
        SwipeMenuRecyclerLayout swipeMenuRecyclerLayout = this.mTouchView;
        if (swipeMenuRecyclerLayout != null) {
            swipeMenuRecyclerLayout.setSwipEnable(z);
        }
    }

    private int dp2px(int i) {
        return (int) TypedValue.applyDimension(1, i, getContext().getResources().getDisplayMetrics());
    }

    public void setMenuCreator(RecyclerSwipeMenuCreator recyclerSwipeMenuCreator) {
        this.mMenuCreator = recyclerSwipeMenuCreator;
    }

    public void setOnMenuItemClickListener(OnMenuItemClickListener onMenuItemClickListener) {
        this.mOnMenuItemClickListener = onMenuItemClickListener;
    }

    public void setOnSwipeListener(OnSwipeListener onSwipeListener) {
        this.mOnSwipeListener = onSwipeListener;
    }

    public void setOnMenuStateChangeListener(OnMenuStateChangeListener onMenuStateChangeListener) {
        this.mOnMenuStateChangeListener = onMenuStateChangeListener;
    }

    public void setSwipeDirection(int i) {
        this.mDirection = i;
    }

    public static boolean inRangeOfView(View view, MotionEvent motionEvent) {
        int[] iArr = new int[2];
        view.getLocationOnScreen(iArr);
        int i = iArr[0];
        int i2 = iArr[1];
        return motionEvent.getRawX() >= ((float) i) && motionEvent.getRawX() <= ((float) (i + view.getWidth())) && motionEvent.getRawY() >= ((float) i2) && motionEvent.getRawY() <= ((float) (i2 + view.getHeight()));
    }

    public void setSelectionFromTop(int i, int i2) {
        LinearLayoutManager linearLayoutManager = this.layoutManager;
        if (linearLayoutManager != null) {
            linearLayoutManager.scrollToPositionWithOffset(i, i2);
        }
    }
}
