package com.elex.ecg.chatui.data.model.impl.redpackage;

import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.UserInfo;
import com.elex.ecg.chatui.data.model.IRedPackageDetail;
import com.elex.ecg.chatui.data.model.impl.friend.BaseFriend;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class BaseRedPackageDetail implements IRedPackageDetail {
    public static final int FINISH = 3;
    public static final int HANDLED = 0;
    public static final int HANDLEDISABLE = 4;
    public static final int NONE_MONEY = 2;
    private static final String TAG = "BaseRedPackageDetail";
    public static final int TYPE_COMMON = 6;
    public static final int TYPE_GM_GOLD = 5;
    public static final int TYPE_GM_ITEM = 4;
    public static final int TYPE_HOLIDAY = 2;
    public static final int TYPE_PAY = 3;
    public static final int TYPE_PROPS = 1;
    public static final int UNHANDLE = 1;
    private int mType;

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public String getId() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public String getItemId() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getItemMaxCount() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getItemReceivedCount() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceiveCount() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceiveMaxCount() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getReceivedCount() {
        return 0;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public List<IRedPackageDetail.IRedPackageFriend> getReceiverList() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public IRedPackageDetail.IRedPackageFriend getSender() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getStatus() {
        return 1;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public boolean isValid() {
        return false;
    }

    public BaseRedPackageDetail(int i) {
        this.mType = i;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public int getType() {
        return this.mType;
    }

    @Override // com.elex.ecg.chatui.data.model.IRedPackageDetail
    public boolean hasReceive() {
        return getStatus() == 0;
    }

    public static IRedPackageDetail wrap(int i, String str) {
        CommonRedPackageEntry commonRedPackageEntry;
        try {
            if (1 == i || 3 == i || 5 == i) {
                PropsAndPayEntry propsAndPayEntry = PropsAndPayEntry.parse(str);
                if (propsAndPayEntry != null) {
                    return new PropsAndPayRedPackageDetail(propsAndPayEntry, i);
                }
                return null;
            }
            if (2 == i || 4 == i) {
                HolidayEntry holidayEntry = HolidayEntry.parse(str);
                if (holidayEntry != null) {
                    return new HolidayRedPackageDetail(holidayEntry, i);
                }
                return null;
            }
            if (6 != i || (commonRedPackageEntry = CommonRedPackageEntry.parse(str)) == null) {
                return null;
            }
            return new CommonRedPackegeDetail(commonRedPackageEntry, i);
        } catch (Exception e) {
            SDKLog.e(TAG, "wrap err:", e);
            return null;
        }
    }

    static class FriendImpl extends BaseFriend {
        public FriendImpl(String str, String str2, String str3, int i) {
            super(new UserInfo(str, str2, str3, i));
        }
    }
}
