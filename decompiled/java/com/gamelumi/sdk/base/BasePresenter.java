package com.gamelumi.sdk.base;

import com.gamelumi.sdk.base.BaseView;

/* JADX INFO: loaded from: classes3.dex */
public interface BasePresenter<T extends BaseView> {
    void attachView(T t);

    void detachView();
}
