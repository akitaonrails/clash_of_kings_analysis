package net.aihelp.ui.adapter.cs.user;

import android.app.Activity;
import android.content.Context;
import android.view.View;
import android.widget.ImageView;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import net.aihelp.common.CustomConfig;
import net.aihelp.core.ui.adapter.ViewHolder;
import net.aihelp.core.util.concurrent.ApiExecutorFactory;
import net.aihelp.core.util.viewer.ImageViewer;
import net.aihelp.data.model.cs.ConversationMsg;
import net.aihelp.ui.adapter.cs.BaseMsgAdapter;
import net.aihelp.ui.widget.AIHelpLoadingImageView;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;
import net.aihelp.utils.TLog;

/* JADX INFO: loaded from: classes6.dex */
public class UserVideoAdapter extends BaseMsgAdapter {
    private final ExecutorService mExecutorService;

    public UserVideoAdapter(Context context) {
        super(context);
        this.mExecutorService = Executors.newCachedThreadPool();
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public int getItemViewLayoutId() {
        return ResResolver.getLayoutId("aihelp_ada_msg_user_video");
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public boolean isForViewType(ConversationMsg conversationMsg, int i) {
        return conversationMsg.getMsgType() == 7;
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public void convert(final ViewHolder viewHolder, final ConversationMsg conversationMsg, final int i) {
        Styles.loadIcon((ImageView) viewHolder.getView(getViewId("aihelp_iv_portrait")), CustomConfig.CustomerService.csUserPortrait, CustomConfig.CustomerService.isPortraitVisible, "aihelp_svg_portrait_user");
        viewHolder.setVisible(getViewId("aihelp_iv_msg_retry"), false);
        if (conversationMsg.getMsgStatus() == 1001) {
            ((AIHelpLoadingImageView) viewHolder.getView(getViewId("aihelp_iv_holder"))).resetStatus();
            return;
        }
        if (conversationMsg.getVideoThumbnail() != null) {
            loadUpImageView(viewHolder, conversationMsg, i);
            return;
        }
        ExecutorService executorService = this.mExecutorService;
        if (executorService != null) {
            executorService.execute(new Runnable() { // from class: net.aihelp.ui.adapter.cs.user.UserVideoAdapter.1
                @Override // java.lang.Runnable
                public void run() {
                    conversationMsg.prepareVideoThumbnail();
                    if ((UserVideoAdapter.this.mContext instanceof Activity) && ((Activity) UserVideoAdapter.this.mContext).isFinishing()) {
                        TLog.e("You cannot start a load for a destroyed activity, interrupt current invoke.");
                    } else {
                        ApiExecutorFactory.getHandlerExecutor().runOnUiThread(new Runnable() { // from class: net.aihelp.ui.adapter.cs.user.UserVideoAdapter.1.1
                            @Override // java.lang.Runnable
                            public void run() {
                                UserVideoAdapter.this.loadUpImageView(viewHolder, conversationMsg, i);
                            }
                        });
                    }
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void loadUpImageView(ViewHolder viewHolder, final ConversationMsg conversationMsg, final int i) {
        final AIHelpLoadingImageView aIHelpLoadingImageView = (AIHelpLoadingImageView) viewHolder.getView(getViewId("aihelp_iv_holder"));
        aIHelpLoadingImageView.loadIntoImageView(this.mContext, conversationMsg);
        if (conversationMsg.getMsgStatus() == 1002) {
            viewHolder.setVisible(getViewId("aihelp_iv_msg_retry"), true);
            viewHolder.setOnClickListener(getViewId("aihelp_iv_msg_retry"), new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.user.UserVideoAdapter.2
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (UserVideoAdapter.this.mWrapper != null) {
                        UserVideoAdapter.this.mWrapper.onRetrySendingMessage(i, conversationMsg);
                    }
                }
            });
        } else {
            aIHelpLoadingImageView.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.user.UserVideoAdapter.3
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (aIHelpLoadingImageView.isLoading()) {
                        return;
                    }
                    ImageViewer.getDefault(UserVideoAdapter.this.mContext).updateVideoResource(conversationMsg.getVideoThumbnail(), conversationMsg.getMsgContent()).show();
                }
            });
        }
    }
}
