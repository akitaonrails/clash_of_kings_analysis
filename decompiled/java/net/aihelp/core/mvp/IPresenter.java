package net.aihelp.core.mvp;

import net.aihelp.core.mvp.IView;

/* JADX INFO: loaded from: classes6.dex */
public interface IPresenter<V extends IView> {
    void attachView(V v);

    void detachView();
}
