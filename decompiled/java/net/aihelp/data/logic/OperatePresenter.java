package net.aihelp.data.logic;

import android.content.Context;
import net.aihelp.core.mvp.AbsPresenter;
import net.aihelp.core.mvp.IRepository;
import net.aihelp.data.localize.data.OperateHelper;
import net.aihelp.data.model.op.OperateArticle;
import net.aihelp.ui.op.OperateContentFragment;

/* JADX INFO: loaded from: classes6.dex */
public class OperatePresenter extends AbsPresenter<OperateContentFragment, IRepository> {
    public OperatePresenter(Context context) {
        super(context);
    }

    public void goFetchOperateContent(String str) {
        if (this.mView != 0) {
            OperateArticle articleById = OperateHelper.INSTANCE.getArticleById(str);
            if (articleById != null) {
                ((OperateContentFragment) this.mView).refreshOperateContent(articleById);
            } else {
                ((OperateContentFragment) this.mView).showEmpty(new int[0]);
            }
        }
    }

    public boolean haveUnreadArticles() {
        return OperateHelper.INSTANCE.haveUnreadArticles();
    }

    public boolean shouldShowEvaluateFooter(String str) {
        return OperateHelper.INSTANCE.shouldShowArticleFooter(str);
    }
}
