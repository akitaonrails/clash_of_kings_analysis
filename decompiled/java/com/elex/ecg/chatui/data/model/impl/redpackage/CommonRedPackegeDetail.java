package com.elex.ecg.chatui.data.model.impl.redpackage;

import android.text.TextUtils;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IRedPackageDetail;
import com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail;
import com.elex.ecg.chatui.data.model.impl.redpackage.CommonRedPackageEntry;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class CommonRedPackegeDetail extends BaseRedPackageDetail {
    private final CommonRedPackageEntry mEntry;

    public CommonRedPackegeDetail(CommonRedPackageEntry commonRedPackageEntry, int i) {
        super(i);
        this.mEntry = commonRedPackageEntry;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public String getId() {
        return "";
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public boolean hasReceive() {
        Iterator<CommonRedPackageEntry.ReceiverInfo> it = this.mEntry.receiveInfos.iterator();
        while (it.hasNext()) {
            if (isCurrentUser(it.next().receiverInfo)) {
                return true;
            }
        }
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getStatus() {
        return hasReceive() ? 0 : 1;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public String getItemId() {
        return this.mEntry.envelopeInfo.itemId;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getItemMaxCount() {
        return this.mEntry.envelopeInfo.totalCount;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getItemReceivedCount() {
        return this.mEntry.envelopeInfo.gotCount;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceiveMaxCount() {
        return this.mEntry.envelopeInfo.maxSize;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceiveCount() {
        if (this.mEntry.receiveInfos == null) {
            return 0;
        }
        for (CommonRedPackageEntry.ReceiverInfo receiverInfo : this.mEntry.receiveInfos) {
            if (receiverInfo.receiverInfo.uid.equals(UserManager.getInstance().getCurrentUser().uid)) {
                return receiverInfo.gotCount;
            }
        }
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceivedCount() {
        return this.mEntry.envelopeInfo.curSize;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getType() {
        return super.getType();
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public IRedPackageDetail.IRedPackageFriend getSender() {
        return new CommonSender(this);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public boolean isValid() {
        return !TextUtils.isEmpty(this.mEntry.envelopeInfo.senderInfo.uid);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public List<IRedPackageDetail.IRedPackageFriend> getReceiverList() {
        ArrayList arrayList = new ArrayList();
        if (this.mEntry.receiveInfos != null) {
            Iterator<CommonRedPackageEntry.ReceiverInfo> it = this.mEntry.receiveInfos.iterator();
            while (it.hasNext()) {
                arrayList.add(new CommonReceiver(this, it.next()));
            }
        }
        return arrayList;
    }

    public int getItemType() {
        return this.mEntry.envelopeInfo.itemType;
    }

    private boolean isCurrentUser(CommonRedPackageEntry.Info info) {
        if (info == null || info.uid == null) {
            return false;
        }
        return info.uid.equals(UserManager.getInstance().getCurrentUserId());
    }

    static class CommonSender implements IRedPackageDetail.IRedPackageFriend {
        private final IFriend mFriend;
        private final CommonRedPackegeDetail mRedPackage;

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public boolean isSender() {
            return true;
        }

        public CommonSender(CommonRedPackegeDetail commonRedPackegeDetail) {
            this.mRedPackage = commonRedPackegeDetail;
            this.mFriend = new BaseRedPackageDetail.FriendImpl(commonRedPackegeDetail.mEntry.envelopeInfo.senderInfo.uid, commonRedPackegeDetail.mEntry.envelopeInfo.senderInfo.name, commonRedPackegeDetail.mEntry.envelopeInfo.senderInfo.headPic, commonRedPackegeDetail.mEntry.envelopeInfo.senderInfo.headPicVer);
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public IFriend getFriend() {
            return this.mFriend;
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public IRedPackageDetail getRedPackage() {
            return this.mRedPackage;
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public long getTime() {
            return this.mRedPackage.mEntry.envelopeInfo.sendTime * 1000;
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public int getReceiverCount() {
            return this.mRedPackage.mEntry.envelopeInfo.gotCount;
        }
    }

    static class CommonReceiver implements IRedPackageDetail.IRedPackageFriend {
        private final IFriend mFriend;
        private final CommonRedPackageEntry.ReceiverInfo mInfo;
        private final CommonRedPackegeDetail mRedPackage;

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public boolean isSender() {
            return false;
        }

        public CommonReceiver(CommonRedPackegeDetail commonRedPackegeDetail, CommonRedPackageEntry.ReceiverInfo receiverInfo) {
            this.mRedPackage = commonRedPackegeDetail;
            this.mInfo = receiverInfo;
            this.mFriend = new BaseRedPackageDetail.FriendImpl(receiverInfo.receiverInfo.uid, receiverInfo.receiverInfo.name, receiverInfo.receiverInfo.headPic, receiverInfo.receiverInfo.headPicVer);
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public IFriend getFriend() {
            return this.mFriend;
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public IRedPackageDetail getRedPackage() {
            return this.mRedPackage;
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public long getTime() {
            return this.mInfo.receiveTime;
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public int getReceiverCount() {
            return this.mInfo.gotCount;
        }
    }
}
