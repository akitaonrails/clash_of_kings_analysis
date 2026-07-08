package com.elex.ecg.chatui.fragment;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import androidx.fragment.app.Fragment;
import com.elex.chatservice.chatui.log.SDKLog;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseFragment extends Fragment implements View.OnAttachStateChangeListener {
    private static boolean DEBUG = true;
    private static final String TAG = "BaseFragment";
    private boolean mCreateView = false;
    private boolean mFragmentShow = false;

    public void clearState() {
    }

    public void hideExpandView() {
    }

    public boolean isSoftKeyBoardShow() {
        return false;
    }

    public void onChoice(boolean z) {
    }

    protected abstract void onFragmentCreate(Bundle bundle);

    protected abstract void onInitData();

    protected abstract void onQueryData();

    public void recordState() {
    }

    @Override // androidx.fragment.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        onFragmentCreate(bundle);
    }

    @Override // androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.mCreateView = true;
        return super.onCreateView(layoutInflater, viewGroup, bundle);
    }

    @Override // androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        SDKLog.d(TAG, "onViewCreated");
        view.addOnAttachStateChangeListener(this);
    }

    @Override // android.view.View.OnAttachStateChangeListener
    public void onViewAttachedToWindow(View view) {
        SDKLog.d(TAG, "onViewAttachedToWindow");
        if (isFragmentShow()) {
            onFragmentShow();
        } else if (isVisible()) {
            onFragmentHide();
        }
    }

    @Override // android.view.View.OnAttachStateChangeListener
    public void onViewDetachedFromWindow(View view) {
        SDKLog.d(TAG, "onViewDetachedFromWindow");
    }

    @Override // androidx.fragment.app.Fragment
    public void onActivityCreated(Bundle bundle) {
        super.onActivityCreated(bundle);
        onInitData();
    }

    @Override // androidx.fragment.app.Fragment
    public void onResume() {
        SDKLog.d(TAG, "onResume");
        super.onResume();
        if (isFragmentShow()) {
            onFragmentShow();
        } else if (isVisible()) {
            onFragmentHide();
        }
    }

    @Override // androidx.fragment.app.Fragment
    public void onPause() {
        super.onPause();
        onFragmentHide();
    }

    @Override // androidx.fragment.app.Fragment
    public void onDestroy() {
        super.onDestroy();
    }

    @Override // androidx.fragment.app.Fragment
    public void setUserVisibleHint(boolean z) {
        super.setUserVisibleHint(z);
        if (isFragmentShow()) {
            onFragmentShow();
        } else if (isVisible()) {
            onFragmentHide();
        }
    }

    @Override // androidx.fragment.app.Fragment
    public void onHiddenChanged(boolean z) {
        super.onHiddenChanged(z);
        if (z) {
            onFragmentHide();
        } else {
            onFragmentShow();
        }
    }

    protected boolean isFragmentShow() {
        return this.mCreateView && getUserVisibleHint() && isVisible() && isParentFragmentShow();
    }

    protected void onFragmentShow() {
        if (DEBUG) {
            SDKLog.d(TAG, "onFragmentShow " + this);
        }
        if (this.mFragmentShow) {
            return;
        }
        this.mFragmentShow = true;
        onQueryData();
        dispatchParentFragmentShow();
    }

    protected boolean isFragmentHide() {
        return !isFragmentShow();
    }

    protected void onFragmentHide() {
        if (DEBUG) {
            SDKLog.d(TAG, "onFragmentHide " + this);
        }
        if (this.mFragmentShow) {
            this.mFragmentShow = false;
            dispatchParentFragmentHide();
        }
    }

    private void dispatchParentFragmentShow() {
        List<Fragment> fragments = getChildFragmentManager().getFragments();
        if (fragments == null || fragments.isEmpty()) {
            return;
        }
        for (Fragment fragment : fragments) {
            if (fragment instanceof BaseFragment) {
                BaseFragment baseFragment = (BaseFragment) fragment;
                if (baseFragment.isFragmentShow()) {
                    baseFragment.onFragmentShow();
                }
            }
        }
    }

    private void dispatchParentFragmentHide() {
        List<Fragment> fragments = getChildFragmentManager().getFragments();
        if (fragments == null || fragments.isEmpty()) {
            return;
        }
        for (Fragment fragment : fragments) {
            if (fragment instanceof BaseFragment) {
                BaseFragment baseFragment = (BaseFragment) fragment;
                if (baseFragment.isFragmentHide()) {
                    baseFragment.onFragmentHide();
                }
            }
        }
    }

    protected boolean isParentFragmentShow() {
        Fragment parentFragment = getParentFragment();
        if (parentFragment == null) {
            return true;
        }
        if (parentFragment instanceof BaseFragment) {
            return ((BaseFragment) parentFragment).isFragmentShow();
        }
        return false;
    }

    protected boolean isParentFragmentHide() {
        Fragment parentFragment = getParentFragment();
        if (parentFragment == null) {
            return false;
        }
        return !(parentFragment instanceof BaseFragment) || ((BaseFragment) parentFragment).isFragmentHide();
    }
}
