package com.elex.ecg.chatui.data.model.impl.redpackage;

import android.text.TextUtils;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IRedPackageDetail;
import com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail;
import com.elex.ecg.chatui.data.model.impl.redpackage.PropsAndPayEntry;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class PropsAndPayRedPackageDetail extends BaseRedPackageDetail {
    protected final PropsAndPayEntry mEntry;

    PropsAndPayRedPackageDetail(PropsAndPayEntry propsAndPayEntry, int i) {
        super(i);
        this.mEntry = propsAndPayEntry;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public boolean hasReceive() {
        Iterator<PropsAndPayEntry.Record> it = this.mEntry.records.iterator();
        while (it.hasNext()) {
            if (isCurrentUser(it.next())) {
                return true;
            }
        }
        return false;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public String getId() {
        return this.mEntry.info.id + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + this.mEntry.ext.serverId;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getStatus() {
        return this.mEntry.status;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceiveMaxCount() {
        return this.mEntry.info.count;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceivedCount() {
        return this.mEntry.info.receiveCount;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getItemMaxCount() {
        return this.mEntry.info.goldCount;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getItemReceivedCount() {
        int i = 0;
        if (this.mEntry.records != null) {
            for (PropsAndPayEntry.Record record : this.mEntry.records) {
                if (record != null) {
                    i += record.value;
                }
            }
        }
        return i;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceiveCount() {
        if (!hasReceive()) {
            return 0;
        }
        for (PropsAndPayEntry.Record record : this.mEntry.records) {
            if (isCurrentUser(record)) {
                return record.value;
            }
        }
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public boolean isValid() {
        return !TextUtils.isEmpty(this.mEntry.info.id);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public IRedPackageDetail.IRedPackageFriend getSender() {
        return new PropsAndPaySender(this);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public List<IRedPackageDetail.IRedPackageFriend> getReceiverList() {
        ArrayList arrayList = new ArrayList();
        if (this.mEntry.records != null) {
            Iterator<PropsAndPayEntry.Record> it = this.mEntry.records.iterator();
            while (it.hasNext()) {
                arrayList.add(new PropsAndPayReceiver(this, it.next()));
            }
        }
        return arrayList;
    }

    private boolean isCurrentUser(PropsAndPayEntry.Record record) {
        if (record == null || record.uid == null) {
            return false;
        }
        return record.uid.equals(UserManager.getInstance().getCurrentUserId());
    }

    static class PropsAndPaySender implements IRedPackageDetail.IRedPackageFriend {
        private final IFriend mFriend;
        private final PropsAndPayRedPackageDetail mRedPackage;

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public boolean isSender() {
            return true;
        }

        public PropsAndPaySender(PropsAndPayRedPackageDetail propsAndPayRedPackageDetail) {
            this.mRedPackage = propsAndPayRedPackageDetail;
            this.mFriend = new BaseRedPackageDetail.FriendImpl(propsAndPayRedPackageDetail.mEntry.info.uid, propsAndPayRedPackageDetail.mEntry.info.name, propsAndPayRedPackageDetail.mEntry.info.headPic, propsAndPayRedPackageDetail.mEntry.info.headPicVer);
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
            return this.mRedPackage.mEntry.info.time;
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public int getReceiverCount() {
            return this.mRedPackage.mEntry.info.receiveCount;
        }
    }

    static class PropsAndPayReceiver implements IRedPackageDetail.IRedPackageFriend {
        private final IFriend mFriend;
        private final PropsAndPayEntry.Record mRecord;
        private final PropsAndPayRedPackageDetail mRedPackage;

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public boolean isSender() {
            return false;
        }

        public PropsAndPayReceiver(PropsAndPayRedPackageDetail propsAndPayRedPackageDetail, PropsAndPayEntry.Record record) {
            this.mRedPackage = propsAndPayRedPackageDetail;
            this.mRecord = record;
            this.mFriend = new BaseRedPackageDetail.FriendImpl(record.uid, record.name, record.headPic, record.headPicVer);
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
            return this.mRecord.time;
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public int getReceiverCount() {
            return this.mRecord.value;
        }
    }
}
