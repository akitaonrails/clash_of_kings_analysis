package com.elex.timeline.widget.superrecyclerview;

import android.content.Context;
import android.content.res.TypedArray;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewStub;
import android.widget.FrameLayout;
import androidx.recyclerview.widget.GridLayoutManager;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import androidx.recyclerview.widget.StaggeredGridLayoutManager;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.elex.timeline.R;
import com.elex.timeline.widget.superrecyclerview.swipe.SwipeDismissRecyclerViewTouchListener;
import com.elex.timeline.widget.superrecyclerview.util.FloatUtil;

/* JADX INFO: loaded from: classes3.dex */
public class SuperRecyclerView extends FrameLayout {
    protected int ITEM_LEFT_TO_LOAD_MORE;
    protected boolean isLoadingMore;
    private int[] lastScrollPositions;
    protected LAYOUT_MANAGER_TYPE layoutManagerType;
    protected boolean mClipToPadding;
    protected ViewStub mEmpty;
    protected int mEmptyId;
    protected View mEmptyView;
    protected RecyclerView.OnScrollListener mExternalOnScrollListener;
    protected RecyclerView.OnScrollListener mInternalOnScrollListener;
    protected ViewStub mMoreProgress;
    protected int mMoreProgressId;
    protected View mMoreProgressView;
    protected OnMoreListener mOnMoreListener;
    protected int mPadding;
    protected int mPaddingBottom;
    protected int mPaddingLeft;
    protected int mPaddingRight;
    protected int mPaddingTop;
    protected ViewStub mProgress;
    private int mProgressId;
    protected View mProgressView;
    protected SwipeRefreshLayout mPtrLayout;
    protected RecyclerView mRecycler;
    protected int mScrollbarStyle;
    protected int mSuperRecyclerViewMainLayout;
    private RecyclerView.OnScrollListener mSwipeDismissScrollListener;

    public enum LAYOUT_MANAGER_TYPE {
        LINEAR,
        GRID,
        STAGGERED_GRID
    }

    public SwipeRefreshLayout getSwipeToRefresh() {
        return this.mPtrLayout;
    }

    public RecyclerView getRecyclerView() {
        return this.mRecycler;
    }

    public SuperRecyclerView(Context context) {
        super(context);
        this.ITEM_LEFT_TO_LOAD_MORE = 10;
        initView();
    }

    public SuperRecyclerView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.ITEM_LEFT_TO_LOAD_MORE = 10;
        initAttrs(attributeSet);
        initView();
    }

    public SuperRecyclerView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.ITEM_LEFT_TO_LOAD_MORE = 10;
        initAttrs(attributeSet);
        initView();
    }

    protected void initAttrs(AttributeSet attributeSet) {
        TypedArray typedArrayObtainStyledAttributes = getContext().obtainStyledAttributes(attributeSet, R.styleable.superrecyclerview);
        try {
            this.mSuperRecyclerViewMainLayout = typedArrayObtainStyledAttributes.getResourceId(R.styleable.superrecyclerview_mainLayoutId, R.layout.layout_progress_recyclerview);
            this.mClipToPadding = typedArrayObtainStyledAttributes.getBoolean(R.styleable.superrecyclerview_recyclerClipToPadding, false);
            this.mPadding = (int) typedArrayObtainStyledAttributes.getDimension(R.styleable.superrecyclerview_recyclerPadding, -1.0f);
            this.mPaddingTop = (int) typedArrayObtainStyledAttributes.getDimension(R.styleable.superrecyclerview_recyclerPaddingTop, 0.0f);
            this.mPaddingBottom = (int) typedArrayObtainStyledAttributes.getDimension(R.styleable.superrecyclerview_recyclerPaddingBottom, 0.0f);
            this.mPaddingLeft = (int) typedArrayObtainStyledAttributes.getDimension(R.styleable.superrecyclerview_recyclerPaddingLeft, 0.0f);
            this.mPaddingRight = (int) typedArrayObtainStyledAttributes.getDimension(R.styleable.superrecyclerview_recyclerPaddingRight, 0.0f);
            this.mScrollbarStyle = typedArrayObtainStyledAttributes.getInt(R.styleable.superrecyclerview_scrollbarStyle, -1);
            this.mEmptyId = typedArrayObtainStyledAttributes.getResourceId(R.styleable.superrecyclerview_layout_empty, 0);
            this.mMoreProgressId = typedArrayObtainStyledAttributes.getResourceId(R.styleable.superrecyclerview_layout_moreProgress, R.layout.layout_more_progress);
            this.mProgressId = typedArrayObtainStyledAttributes.getResourceId(R.styleable.superrecyclerview_layout_progress, R.layout.layout_progress);
        } finally {
            typedArrayObtainStyledAttributes.recycle();
        }
    }

    private void initView() {
        if (isInEditMode()) {
            return;
        }
        View viewInflate = LayoutInflater.from(getContext()).inflate(this.mSuperRecyclerViewMainLayout, this);
        SwipeRefreshLayout swipeRefreshLayout = (SwipeRefreshLayout) viewInflate.findViewById(R.id.ptr_layout);
        this.mPtrLayout = swipeRefreshLayout;
        swipeRefreshLayout.setEnabled(false);
        ViewStub viewStub = (ViewStub) viewInflate.findViewById(android.R.id.progress);
        this.mProgress = viewStub;
        viewStub.setLayoutResource(this.mProgressId);
        this.mProgressView = this.mProgress.inflate();
        ViewStub viewStub2 = (ViewStub) viewInflate.findViewById(R.id.more_progress);
        this.mMoreProgress = viewStub2;
        viewStub2.setLayoutResource(this.mMoreProgressId);
        if (this.mMoreProgressId != 0) {
            this.mMoreProgressView = this.mMoreProgress.inflate();
        }
        this.mMoreProgress.setVisibility(8);
        ViewStub viewStub3 = (ViewStub) viewInflate.findViewById(R.id.empty);
        this.mEmpty = viewStub3;
        viewStub3.setLayoutResource(this.mEmptyId);
        if (this.mEmptyId != 0) {
            this.mEmptyView = this.mEmpty.inflate();
        }
        this.mEmpty.setVisibility(8);
        initRecyclerView(viewInflate);
    }

    protected void initRecyclerView(View view) {
        View viewFindViewById = view.findViewById(android.R.id.list);
        if (viewFindViewById instanceof RecyclerView) {
            RecyclerView recyclerView = (RecyclerView) viewFindViewById;
            this.mRecycler = recyclerView;
            recyclerView.setClipToPadding(this.mClipToPadding);
            RecyclerView.OnScrollListener onScrollListener = new RecyclerView.OnScrollListener() { // from class: com.elex.timeline.widget.superrecyclerview.SuperRecyclerView.1
                @Override // androidx.recyclerview.widget.RecyclerView.OnScrollListener
                public void onScrolled(RecyclerView recyclerView2, int i, int i2) {
                    super.onScrolled(recyclerView2, i, i2);
                    SuperRecyclerView.this.processOnMore();
                    if (SuperRecyclerView.this.mExternalOnScrollListener != null) {
                        SuperRecyclerView.this.mExternalOnScrollListener.onScrolled(recyclerView2, i, i2);
                    }
                    if (SuperRecyclerView.this.mSwipeDismissScrollListener != null) {
                        SuperRecyclerView.this.mSwipeDismissScrollListener.onScrolled(recyclerView2, i, i2);
                    }
                }

                @Override // androidx.recyclerview.widget.RecyclerView.OnScrollListener
                public void onScrollStateChanged(RecyclerView recyclerView2, int i) {
                    super.onScrollStateChanged(recyclerView2, i);
                    if (SuperRecyclerView.this.mExternalOnScrollListener != null) {
                        SuperRecyclerView.this.mExternalOnScrollListener.onScrollStateChanged(recyclerView2, i);
                    }
                    if (SuperRecyclerView.this.mSwipeDismissScrollListener != null) {
                        SuperRecyclerView.this.mSwipeDismissScrollListener.onScrollStateChanged(recyclerView2, i);
                    }
                }
            };
            this.mInternalOnScrollListener = onScrollListener;
            this.mRecycler.addOnScrollListener(onScrollListener);
            if (!FloatUtil.compareFloats(this.mPadding, -1.0f)) {
                RecyclerView recyclerView2 = this.mRecycler;
                int i = this.mPadding;
                recyclerView2.setPadding(i, i, i, i);
            } else {
                this.mRecycler.setPadding(this.mPaddingLeft, this.mPaddingTop, this.mPaddingRight, this.mPaddingBottom);
            }
            int i2 = this.mScrollbarStyle;
            if (i2 != -1) {
                this.mRecycler.setScrollBarStyle(i2);
                return;
            }
            return;
        }
        throw new IllegalArgumentException("SuperRecyclerView works with a RecyclerView!");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void processOnMore() {
        RecyclerView.LayoutManager layoutManager = this.mRecycler.getLayoutManager();
        int lastVisibleItemPosition = getLastVisibleItemPosition(layoutManager);
        int childCount = layoutManager.getChildCount();
        int itemCount = layoutManager.getItemCount();
        int i = itemCount - lastVisibleItemPosition;
        if ((i <= this.ITEM_LEFT_TO_LOAD_MORE || (i == 0 && itemCount > childCount)) && !this.isLoadingMore) {
            this.isLoadingMore = true;
            if (this.mOnMoreListener != null) {
                this.mMoreProgress.setVisibility(0);
                this.mOnMoreListener.onMoreAsked(this.mRecycler.getAdapter().getItemCount(), this.ITEM_LEFT_TO_LOAD_MORE, lastVisibleItemPosition);
            }
        }
    }

    private int getLastVisibleItemPosition(RecyclerView.LayoutManager layoutManager) {
        if (this.layoutManagerType == null) {
            if (layoutManager instanceof GridLayoutManager) {
                this.layoutManagerType = LAYOUT_MANAGER_TYPE.GRID;
            } else if (layoutManager instanceof LinearLayoutManager) {
                this.layoutManagerType = LAYOUT_MANAGER_TYPE.LINEAR;
            } else if (layoutManager instanceof StaggeredGridLayoutManager) {
                this.layoutManagerType = LAYOUT_MANAGER_TYPE.STAGGERED_GRID;
            } else {
                throw new RuntimeException("Unsupported LayoutManager used. Valid ones are LinearLayoutManager, GridLayoutManager and StaggeredGridLayoutManager");
            }
        }
        int i = AnonymousClass4.$SwitchMap$com$elex$timeline$widget$superrecyclerview$SuperRecyclerView$LAYOUT_MANAGER_TYPE[this.layoutManagerType.ordinal()];
        if (i == 1) {
            return ((LinearLayoutManager) layoutManager).findLastVisibleItemPosition();
        }
        if (i == 2) {
            return ((GridLayoutManager) layoutManager).findLastVisibleItemPosition();
        }
        if (i != 3) {
            return -1;
        }
        return caseStaggeredGrid(layoutManager);
    }

    /* JADX INFO: renamed from: com.elex.timeline.widget.superrecyclerview.SuperRecyclerView$4, reason: invalid class name */
    static /* synthetic */ class AnonymousClass4 {
        static final /* synthetic */ int[] $SwitchMap$com$elex$timeline$widget$superrecyclerview$SuperRecyclerView$LAYOUT_MANAGER_TYPE;

        static {
            int[] iArr = new int[LAYOUT_MANAGER_TYPE.values().length];
            $SwitchMap$com$elex$timeline$widget$superrecyclerview$SuperRecyclerView$LAYOUT_MANAGER_TYPE = iArr;
            try {
                iArr[LAYOUT_MANAGER_TYPE.LINEAR.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$com$elex$timeline$widget$superrecyclerview$SuperRecyclerView$LAYOUT_MANAGER_TYPE[LAYOUT_MANAGER_TYPE.GRID.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                $SwitchMap$com$elex$timeline$widget$superrecyclerview$SuperRecyclerView$LAYOUT_MANAGER_TYPE[LAYOUT_MANAGER_TYPE.STAGGERED_GRID.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
        }
    }

    private int caseStaggeredGrid(RecyclerView.LayoutManager layoutManager) {
        StaggeredGridLayoutManager staggeredGridLayoutManager = (StaggeredGridLayoutManager) layoutManager;
        if (this.lastScrollPositions == null) {
            this.lastScrollPositions = new int[staggeredGridLayoutManager.getSpanCount()];
        }
        staggeredGridLayoutManager.findLastVisibleItemPositions(this.lastScrollPositions);
        return findMax(this.lastScrollPositions);
    }

    private int findMax(int[] iArr) {
        int i = Integer.MIN_VALUE;
        for (int i2 : iArr) {
            if (i2 > i) {
                i = i2;
            }
        }
        return i;
    }

    private void setAdapterInternal(RecyclerView.Adapter adapter, boolean z, boolean z2) {
        if (z) {
            this.mRecycler.swapAdapter(adapter, z2);
        } else {
            this.mRecycler.setAdapter(adapter);
        }
        this.mProgress.setVisibility(8);
        this.mRecycler.setVisibility(0);
        this.mPtrLayout.setRefreshing(false);
        if (adapter != null) {
            adapter.registerAdapterDataObserver(new RecyclerView.AdapterDataObserver() { // from class: com.elex.timeline.widget.superrecyclerview.SuperRecyclerView.2
                @Override // androidx.recyclerview.widget.RecyclerView.AdapterDataObserver
                public void onItemRangeChanged(int i, int i2) {
                    super.onItemRangeChanged(i, i2);
                    update();
                }

                @Override // androidx.recyclerview.widget.RecyclerView.AdapterDataObserver
                public void onItemRangeInserted(int i, int i2) {
                    super.onItemRangeInserted(i, i2);
                    update();
                }

                @Override // androidx.recyclerview.widget.RecyclerView.AdapterDataObserver
                public void onItemRangeRemoved(int i, int i2) {
                    super.onItemRangeRemoved(i, i2);
                    update();
                }

                @Override // androidx.recyclerview.widget.RecyclerView.AdapterDataObserver
                public void onItemRangeMoved(int i, int i2, int i3) {
                    super.onItemRangeMoved(i, i2, i3);
                    update();
                }

                @Override // androidx.recyclerview.widget.RecyclerView.AdapterDataObserver
                public void onChanged() {
                    super.onChanged();
                    update();
                }

                private void update() {
                    SuperRecyclerView.this.mProgress.setVisibility(8);
                    SuperRecyclerView.this.mMoreProgress.setVisibility(8);
                    SuperRecyclerView.this.isLoadingMore = false;
                    SuperRecyclerView.this.mPtrLayout.setRefreshing(false);
                    if (SuperRecyclerView.this.mRecycler.getAdapter().getItemCount() == 0 && SuperRecyclerView.this.mEmptyId != 0) {
                        SuperRecyclerView.this.mEmpty.setVisibility(0);
                    } else if (SuperRecyclerView.this.mEmptyId != 0) {
                        SuperRecyclerView.this.mEmpty.setVisibility(8);
                    }
                }
            });
        }
        if (this.mEmptyId != 0) {
            this.mEmpty.setVisibility((adapter == null || adapter.getItemCount() <= 0) ? 0 : 8);
        }
    }

    public void setLayoutManager(RecyclerView.LayoutManager layoutManager) {
        this.mRecycler.setLayoutManager(layoutManager);
    }

    public void setAdapter(RecyclerView.Adapter adapter) {
        setAdapterInternal(adapter, false, true);
    }

    public void swapAdapter(RecyclerView.Adapter adapter, boolean z) {
        setAdapterInternal(adapter, true, z);
    }

    public void setupSwipeToDismiss(final SwipeDismissRecyclerViewTouchListener.DismissCallbacks dismissCallbacks) {
        SwipeDismissRecyclerViewTouchListener swipeDismissRecyclerViewTouchListener = new SwipeDismissRecyclerViewTouchListener(this.mRecycler, new SwipeDismissRecyclerViewTouchListener.DismissCallbacks() { // from class: com.elex.timeline.widget.superrecyclerview.SuperRecyclerView.3
            @Override // com.elex.timeline.widget.superrecyclerview.swipe.SwipeDismissRecyclerViewTouchListener.DismissCallbacks
            public boolean canDismiss(int i) {
                return dismissCallbacks.canDismiss(i);
            }

            @Override // com.elex.timeline.widget.superrecyclerview.swipe.SwipeDismissRecyclerViewTouchListener.DismissCallbacks
            public void onDismiss(RecyclerView recyclerView, int[] iArr) {
                dismissCallbacks.onDismiss(recyclerView, iArr);
            }
        });
        this.mSwipeDismissScrollListener = swipeDismissRecyclerViewTouchListener.makeScrollListener();
        this.mRecycler.setOnTouchListener(swipeDismissRecyclerViewTouchListener);
    }

    public void clear() {
        this.mRecycler.setAdapter(null);
    }

    public void showProgress() {
        hideRecycler();
        if (this.mEmptyId != 0) {
            this.mEmpty.setVisibility(4);
        }
        this.mProgress.setVisibility(0);
    }

    public void showRecycler() {
        hideProgress();
        if (this.mRecycler.getAdapter().getItemCount() == 0 && this.mEmptyId != 0) {
            this.mEmpty.setVisibility(0);
        } else if (this.mEmptyId != 0) {
            this.mEmpty.setVisibility(8);
        }
        this.mRecycler.setVisibility(0);
    }

    public void showMoreProgress() {
        this.mMoreProgress.setVisibility(0);
    }

    public void hideMoreProgress() {
        this.mMoreProgress.setVisibility(8);
    }

    public void setRefreshing(boolean z) {
        this.mPtrLayout.setRefreshing(z);
    }

    public void setRefreshListener(SwipeRefreshLayout.OnRefreshListener onRefreshListener) {
        this.mPtrLayout.setEnabled(true);
        this.mPtrLayout.setOnRefreshListener(onRefreshListener);
    }

    public void setRefreshingColorResources(int i, int i2, int i3, int i4) {
        this.mPtrLayout.setColorSchemeResources(i, i2, i3, i4);
    }

    public void setRefreshingColor(int i, int i2, int i3, int i4) {
        this.mPtrLayout.setColorSchemeColors(i, i2, i3, i4);
    }

    public void hideProgress() {
        this.mProgress.setVisibility(8);
    }

    public void hideRecycler() {
        this.mRecycler.setVisibility(8);
    }

    public void setOnScrollListener(RecyclerView.OnScrollListener onScrollListener) {
        this.mExternalOnScrollListener = onScrollListener;
    }

    public void addOnItemTouchListener(RecyclerView.OnItemTouchListener onItemTouchListener) {
        this.mRecycler.addOnItemTouchListener(onItemTouchListener);
    }

    public void removeOnItemTouchListener(RecyclerView.OnItemTouchListener onItemTouchListener) {
        this.mRecycler.removeOnItemTouchListener(onItemTouchListener);
    }

    public RecyclerView.Adapter getAdapter() {
        return this.mRecycler.getAdapter();
    }

    public void setupMoreListener(OnMoreListener onMoreListener, int i) {
        this.mOnMoreListener = onMoreListener;
        this.ITEM_LEFT_TO_LOAD_MORE = i;
    }

    public void setOnMoreListener(OnMoreListener onMoreListener) {
        this.mOnMoreListener = onMoreListener;
    }

    public void setNumberBeforeMoreIsCalled(int i) {
        this.ITEM_LEFT_TO_LOAD_MORE = i;
    }

    public boolean isLoadingMore() {
        return this.isLoadingMore;
    }

    public void setLoadingMore(boolean z) {
        this.isLoadingMore = z;
    }

    public void removeMoreListener() {
        this.mOnMoreListener = null;
    }

    @Override // android.view.View
    public void setOnTouchListener(View.OnTouchListener onTouchListener) {
        this.mRecycler.setOnTouchListener(onTouchListener);
    }

    public void addItemDecoration(RecyclerView.ItemDecoration itemDecoration) {
        this.mRecycler.addItemDecoration(itemDecoration);
    }

    public void addItemDecoration(RecyclerView.ItemDecoration itemDecoration, int i) {
        this.mRecycler.addItemDecoration(itemDecoration, i);
    }

    public void removeItemDecoration(RecyclerView.ItemDecoration itemDecoration) {
        this.mRecycler.removeItemDecoration(itemDecoration);
    }

    public View getProgressView() {
        return this.mProgressView;
    }

    public View getMoreProgressView() {
        return this.mMoreProgressView;
    }

    public View getEmptyView() {
        return this.mEmptyView;
    }

    public void smoothScrollBy(int i, int i2) {
        this.mRecycler.smoothScrollBy(i, i2);
    }
}
