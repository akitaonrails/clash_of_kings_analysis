package com.elex.ecg.chatui.manager;

import android.app.Activity;
import com.elex.chatservice.chatui.listener.RedPackageListener;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.view.ChannelListFragment;
import com.elex.chatservice.view.ChatActivity;
import com.elex.ecg.chatui.activity.RedPackageDetailActivity;
import com.elex.ecg.chatui.data.model.IRedPackageDetail;
import com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail;
import com.elex.ecg.chatui.viewmodel.IRedPackageDetailView;
import com.elex.ecg.chatui.viewmodel.impl.redpackage.RedPackageDetailView;
import io.reactivex.subjects.BehaviorSubject;
import io.reactivex.subjects.Subject;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageProxyManager implements RedPackageListener {
    private static final String TAG = "RedPackageProxyManager";
    private Subject<RedPackageStatus> mStatusSubject;
    private Subject<IRedPackageDetailView> mSubject;

    private static class Instance {
        public static final RedPackageProxyManager instance = new RedPackageProxyManager();

        private Instance() {
        }
    }

    public static RedPackageProxyManager getInstance() {
        return Instance.instance;
    }

    private RedPackageProxyManager() {
        this.mSubject = BehaviorSubject.create();
        this.mStatusSubject = BehaviorSubject.create();
    }

    public Subject<IRedPackageDetailView> getSubject() {
        return this.mSubject;
    }

    public Subject<RedPackageStatus> getStatusSubject() {
        return this.mStatusSubject;
    }

    @Override // com.elex.chatservice.chatui.listener.RedPackageListener
    public void onReceiveRedPackageInfo(int i, String str) {
        try {
            SDKLog.d(TAG, "onReceiveRedPackageInfo redPacketType: " + i + ", json:" + str);
            IRedPackageDetail iRedPackageDetailWrap = BaseRedPackageDetail.wrap(i, str);
            if (iRedPackageDetailWrap == null) {
                return;
            }
            this.mSubject.onNext(new RedPackageDetailView(iRedPackageDetailWrap));
        } catch (Exception e) {
            SDKLog.e(TAG, "onReceiveRedPackageInfo err:", e);
        }
    }

    @Override // com.elex.chatservice.chatui.listener.RedPackageListener
    public void onReceiveRedPackageStatus(String str, int i) {
        SDKLog.d(TAG, "onReceiveRedPackageStatus redPackageId: " + str + ", status:" + i);
        this.mStatusSubject.onNext(new RedPackageStatus(str, i));
    }

    @Override // com.elex.chatservice.chatui.listener.RedPackageListener
    public void showRedPackageDetail(Activity activity, MsgItem msgItem, String str) {
        SDKLog.d(TAG, "showRedPackageDetail redPackageId: " + msgItem.attachmentId + ", status:" + msgItem.messageState);
        if (activity instanceof ChatActivity) {
            ChatServiceController.isNativeOpenning = true;
            ChatServiceController.isNativeShowing = true;
            ChatServiceController.isReturningToGame = false;
            ChannelListFragment.preventSecondChannelId = false;
        }
        RedPackageDetailActivity.showActivity(activity, msgItem.attachmentId, msgItem.messageState, msgItem.isClicked);
    }

    public static class RedPackageStatus {
        public final String redPackageId;
        public final int status;

        RedPackageStatus(String str, int i) {
            this.redPackageId = str;
            this.status = i;
        }
    }
}
