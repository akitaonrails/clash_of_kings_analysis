package com.elex.ecg.chatui.data.model.impl.redpackage;

import android.text.TextUtils;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IRedPackageDetail;
import com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail;
import com.elex.ecg.chatui.data.model.impl.redpackage.HolidayEntry;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class HolidayRedPackageDetail extends BaseRedPackageDetail {
    private final HolidayEntry mEntry;

    HolidayRedPackageDetail(HolidayEntry holidayEntry, int i) {
        super(i);
        this.mEntry = holidayEntry;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public String getId() {
        return this.mEntry.ext.redId + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + UserManager.getInstance().getCurrentUser().serverId;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public boolean hasReceive() {
        Iterator<HolidayEntry.Info> it = this.mEntry.infos.iterator();
        while (it.hasNext()) {
            if (isCurrentUser(it.next())) {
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
    public int getReceiveMaxCount() {
        return this.mEntry.max;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceivedCount() {
        return this.mEntry.total;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public String getItemId() {
        return this.mEntry.itemId;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getItemMaxCount() {
        return this.mEntry.itemMax;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getItemReceivedCount() {
        return this.mEntry.itemCount;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceiveCount() {
        return this.mEntry.count;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public boolean isValid() {
        return !TextUtils.isEmpty(this.mEntry.sendUid);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public IRedPackageDetail.IRedPackageFriend getSender() {
        return new HolidaySender(this);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.redpackage.BaseRedPackageDetail, com.elex.ecg.chatui.data.model.IRedPackageDetail
    public List<IRedPackageDetail.IRedPackageFriend> getReceiverList() {
        ArrayList arrayList = new ArrayList();
        if (this.mEntry.infos != null) {
            Iterator<HolidayEntry.Info> it = this.mEntry.infos.iterator();
            while (it.hasNext()) {
                arrayList.add(new HolidayReceiver(this, it.next()));
            }
        }
        return arrayList;
    }

    private boolean isCurrentUser(HolidayEntry.Info info) {
        if (info == null || info.uid == null) {
            return false;
        }
        return info.uid.equals(UserManager.getInstance().getCurrentUserId());
    }

    static class HolidaySender implements IRedPackageDetail.IRedPackageFriend {
        private final IFriend mFriend;
        private final HolidayRedPackageDetail mRedPackage;

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public int getReceiverCount() {
            return 0;
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public boolean isSender() {
            return true;
        }

        public HolidaySender(HolidayRedPackageDetail holidayRedPackageDetail) {
            this.mRedPackage = holidayRedPackageDetail;
            this.mFriend = new BaseRedPackageDetail.FriendImpl(holidayRedPackageDetail.mEntry.sendUid, holidayRedPackageDetail.mEntry.sendName, holidayRedPackageDetail.mEntry.sendHeadPic, holidayRedPackageDetail.mEntry.sendHeadPicVer);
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
            return this.mRedPackage.mEntry.addingTime * 1000;
        }
    }

    static class HolidayReceiver implements IRedPackageDetail.IRedPackageFriend {
        private final IFriend mFriend;
        private final HolidayEntry.Info mInfo;
        private final HolidayRedPackageDetail mRedPackage;

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public boolean isSender() {
            return false;
        }

        public HolidayReceiver(HolidayRedPackageDetail holidayRedPackageDetail, HolidayEntry.Info info) {
            this.mRedPackage = holidayRedPackageDetail;
            this.mInfo = info;
            this.mFriend = new BaseRedPackageDetail.FriendImpl(info.uid, info.name, info.headPic, info.headPicVer);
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
            return this.mInfo.time * 1000;
        }

        @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail.IRedPackageFriend
        public int getReceiverCount() {
            return this.mInfo.value;
        }
    }
}
