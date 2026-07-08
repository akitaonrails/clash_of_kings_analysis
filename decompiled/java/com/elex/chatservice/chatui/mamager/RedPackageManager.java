package com.elex.chatservice.chatui.mamager;

import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import com.elex.chatservice.chatui.listener.RedPackageWrapper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.model.AllianceConfig;
import com.elex.chatservice.chatui.mamager.model.AllianceInfo;
import com.elex.chatservice.chatui.mamager.model.RedPackagePayItem;
import com.elex.chatservice.chatui.mamager.model.RedPackagePayItemResult;
import com.elex.chatservice.dot.RedPackageDot;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import com.elex.chatservice.util.JsonUtils;
import com.google.gson.reflect.TypeToken;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes.dex */
public class RedPackageManager {
    private static final String FILE_NAME = "red_package_file";
    private static final String PREVIOUS_COUNT = "red_package_previous_count";
    public static final int RED_PACKAGE_TYPE_ALLIANCE = 1;
    public static final int RED_PACKAGE_TYPE_COUNTRY = 0;
    private static final String TAG = "RedPackageManager";
    private AllianceConfig mAllianceConfig;
    private String mDefaultPayId;
    private int mExpireTime;
    private OnRedPackagePayListener mListener;
    private Handler mMainHandler;
    private int mMaxCount;
    private int mMinCount;

    public interface OnRedPackagePayDataListener {
        void onQueryResult(List<RedPackagePayItem> list, int i);
    }

    public interface OnRedPackagePayListener {
        void onPayResult(RedPackagePayItemResult redPackagePayItemResult);
    }

    private static class Instance {
        private static final RedPackageManager instance = new RedPackageManager();

        private Instance() {
        }
    }

    public static RedPackageManager getInstance() {
        return Instance.instance;
    }

    private RedPackageManager() {
        this.mMinCount = 10;
        this.mMaxCount = 50;
        this.mExpireTime = 24;
        this.mDefaultPayId = null;
        this.mMainHandler = new Handler(Looper.getMainLooper());
    }

    public void setRedPackage(int i, int i2, int i3, String str) {
        this.mMinCount = i;
        this.mMaxCount = i2;
        this.mExpireTime = i3;
        this.mDefaultPayId = str;
    }

    public void setAllianceConfig(AllianceConfig allianceConfig) {
        this.mAllianceConfig = allianceConfig;
    }

    public int getMinCount() {
        return this.mMinCount;
    }

    public int getMaxCount() {
        return this.mMaxCount;
    }

    public int getExpireTime() {
        return this.mExpireTime;
    }

    public boolean isRedPackageEnable(ChatChannel chatChannel) {
        try {
            if (!SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_ENABLE) && chatChannel != null && !isCrossServerNow()) {
                if (chatChannel.isCountryChannel()) {
                    return isCountryEnable();
                }
                if (chatChannel.isAllianceChannel()) {
                    return isAllianceEnable();
                }
            }
            return false;
        } catch (Exception e) {
            SDKLog.e(TAG, "isRedPackageEnable err:", e);
            return false;
        }
    }

    private boolean isCountryEnable() {
        return !SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_COUNTRY_ENABLE) && getUserCanBuyRedEnvelopeNum() > 0;
    }

    private boolean isAllianceEnable() {
        if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_ALLIANCE_ENABLE) || getUserCanBuyRedEnvelopeNum() <= 0) {
            return false;
        }
        String allianceInfo = ECGNativeJniAdapter.getAllianceInfo();
        SDKLog.d(TAG, "json:" + allianceInfo);
        AllianceInfo allianceInfo2 = AllianceInfo.parse(allianceInfo);
        AllianceConfig allianceConfig = this.mAllianceConfig;
        if (allianceConfig == null) {
            allianceConfig = new AllianceConfig();
        }
        return allianceConfig.isEnable(allianceInfo2);
    }

    private int getUserCanBuyRedEnvelopeNum() {
        final int[] iArr = new int[1];
        try {
            final CountDownLatch countDownLatch = new CountDownLatch(1);
            ECGNativeJniAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.chatui.mamager.RedPackageManager.1
                @Override // java.lang.Runnable
                public void run() {
                    iArr[0] = ECGNativeJniAdapter.getUserCanBuyRedEnvelopeNum();
                    countDownLatch.countDown();
                }
            });
            countDownLatch.await(2L, TimeUnit.SECONDS);
            RedPackageDot.userCanBuyRedEnvelopeNum(iArr[0]);
            SDKLog.d(TAG, "getUserCanBuyRedEnvelopeNum:" + iArr[0]);
        } catch (Exception e) {
            SDKLog.e(TAG, "getUserCanBuyRedEnvelopeNum err:", e);
        }
        return iArr[0];
    }

    public boolean isCrossServerNow() {
        final boolean[] zArr = new boolean[1];
        try {
            final CountDownLatch countDownLatch = new CountDownLatch(1);
            ECGNativeJniAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.chatui.mamager.RedPackageManager.2
                @Override // java.lang.Runnable
                public void run() {
                    zArr[0] = ECGNativeJniAdapter.isCrossServerNow();
                    countDownLatch.countDown();
                }
            });
            countDownLatch.await(2L, TimeUnit.SECONDS);
        } catch (Exception e) {
            SDKLog.e(TAG, "isCrossServerNow err:", e);
        }
        return zArr[0];
    }

    public void getRedEnvelopePayData(final OnRedPackagePayDataListener onRedPackagePayDataListener) {
        try {
            ECGNativeJniAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.chatui.mamager.RedPackageManager.3
                @Override // java.lang.Runnable
                public void run() {
                    final String redEnvelopePayData = ECGNativeJniAdapter.getRedEnvelopePayData();
                    RedPackageManager.this.mMainHandler.post(new Runnable() { // from class: com.elex.chatservice.chatui.mamager.RedPackageManager.3.1
                        @Override // java.lang.Runnable
                        public void run() {
                            RedPackageManager.this.onQueryRedEnvelopePayDataResult(redEnvelopePayData, onRedPackagePayDataListener);
                        }
                    });
                }
            });
        } catch (Exception e) {
            SDKLog.e(TAG, "getRedEnvelopePayData err:", e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onQueryRedEnvelopePayDataResult(String str, OnRedPackagePayDataListener onRedPackagePayDataListener) {
        if (onRedPackagePayDataListener == null) {
            return;
        }
        try {
            ArrayList arrayList = new ArrayList();
            int i = 0;
            if (TextUtils.isEmpty(str)) {
                RedPackageDot.redEnvelopeBuyListIsNull(str);
                onRedPackagePayDataListener.onQueryResult(arrayList, 0);
                return;
            }
            SDKLog.d(TAG, "onQueryRedEnvelopePayDataResult result:" + str);
            Map map = (Map) JsonUtils.fromJson(str, new TypeToken<HashMap<String, RedPackagePayItem>>() { // from class: com.elex.chatservice.chatui.mamager.RedPackageManager.4
            }.getType());
            SDKLog.d(TAG, "itemMap:" + map.size());
            if (map == null || map.isEmpty()) {
                RedPackageDot.redEnvelopeBuyListIsNull(str);
            }
            arrayList.addAll(map.values());
            Collections.sort(arrayList, new Comparator<RedPackagePayItem>() { // from class: com.elex.chatservice.chatui.mamager.RedPackageManager.5
                @Override // java.util.Comparator
                public int compare(RedPackagePayItem redPackagePayItem, RedPackagePayItem redPackagePayItem2) {
                    if (redPackagePayItem == null) {
                        return redPackagePayItem2 == null ? 0 : 1;
                    }
                    if (redPackagePayItem2 == null) {
                        return -1;
                    }
                    return Float.compare(redPackagePayItem2.getDollar(), redPackagePayItem.getDollar());
                }
            });
            if (!TextUtils.isEmpty(this.mDefaultPayId)) {
                int i2 = 0;
                while (true) {
                    if (i2 < arrayList.size()) {
                        RedPackagePayItem redPackagePayItem = arrayList.get(i2);
                        if (redPackagePayItem != null && this.mDefaultPayId.equals(redPackagePayItem.getId())) {
                            i = i2;
                            break;
                        }
                        i2++;
                    } else {
                        break;
                    }
                }
            }
            onRedPackagePayDataListener.onQueryResult(arrayList, i);
        } catch (Exception e) {
            SDKLog.e(TAG, "onQueryRedEnvelopePayDataResult err:", e);
            RedPackageDot.redEnvelopeBuyListIsNull(str);
        }
    }

    public boolean callPayment(final RedPackagePayItem redPackagePayItem, final int i, final int i2, final String str) {
        final boolean[] zArr = new boolean[1];
        try {
            RedPackageDot.bugRedPackage(redPackagePayItem, i, i2, str);
        } catch (Exception e) {
            SDKLog.e(TAG, "callPayment err:", e);
            RedPackageDot.buyRedEnvelopeItemIdIsNull();
        }
        if (redPackagePayItem == null || TextUtils.isEmpty(redPackagePayItem.getId())) {
            RedPackageDot.buyRedEnvelopeItemIdIsNull();
            throw new IllegalArgumentException("PayItem is null!");
        }
        if (i != 0 && i != 1) {
            throw new IllegalArgumentException("Not support red package type!");
        }
        if (i2 < 1) {
            throw new IllegalArgumentException("Red package size must more than 1!");
        }
        SDKLog.d(TAG, "callPayment id:" + redPackagePayItem.getId() + ", redPackageType:" + i + ", redPacketSize:" + i2 + ", message:" + str);
        final CountDownLatch countDownLatch = new CountDownLatch(1);
        ECGNativeJniAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.chatui.mamager.RedPackageManager.6
            @Override // java.lang.Runnable
            public void run() {
                zArr[0] = ECGNativeJniAdapter.callPayment(redPackagePayItem.getId(), i, i2, str);
                countDownLatch.countDown();
            }
        });
        countDownLatch.await(3L, TimeUnit.SECONDS);
        return zArr[0];
    }

    public void notifyPayResult(final String str) {
        try {
            RedPackageDot.bugRedPackageResult(str);
            this.mMainHandler.post(new Runnable() { // from class: com.elex.chatservice.chatui.mamager.RedPackageManager.7
                @Override // java.lang.Runnable
                public void run() {
                    RedPackageManager.this.notifyPayResultOnMainThread(str);
                }
            });
        } catch (Exception e) {
            SDKLog.e(TAG, "notifyPayResult err:", e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void notifyPayResultOnMainThread(String str) {
        try {
            SDKLog.d(TAG, "notifyPayResultOnMainThread resultJson:" + str);
            RedPackagePayItemResult redPackagePayItemResult = (RedPackagePayItemResult) JsonUtils.fromJson(str, RedPackagePayItemResult.class);
            if (redPackagePayItemResult == null) {
                RedPackageDot.buyRedEnvelopeResultIsNull(str);
            }
            OnRedPackagePayListener onRedPackagePayListener = this.mListener;
            if (onRedPackagePayListener != null) {
                onRedPackagePayListener.onPayResult(redPackagePayItemResult);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "notifyPayResultOnMainThread err:", e);
            RedPackageDot.buyRedEnvelopeResultIsNull(str);
        }
    }

    public boolean checkRedPackageSize(int i) {
        return i >= this.mMinCount && i <= this.mMaxCount;
    }

    public int getPreviousInputCount(Context context) {
        try {
            return context.getSharedPreferences(FILE_NAME, 0).getInt(PREVIOUS_COUNT + UserManager.getInstance().getCurrentUserId(), 0);
        } catch (Exception unused) {
            return 0;
        }
    }

    public void setInputCount(Context context, int i) {
        try {
            SharedPreferences sharedPreferences = context.getSharedPreferences(FILE_NAME, 0);
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            SharedPreferences.Editor editorEdit = sharedPreferences.edit();
            editorEdit.putInt(PREVIOUS_COUNT + currentUserId, i);
            editorEdit.apply();
        } catch (Exception unused) {
        }
    }

    public void addRedPackagePayListener(OnRedPackagePayListener onRedPackagePayListener) {
        this.mListener = onRedPackagePayListener;
    }

    public void removeRedPackagePayListener() {
        this.mListener = null;
    }

    public void notifyRedPackageDetail(final int i, final String str) {
        this.mMainHandler.post(new Runnable() { // from class: com.elex.chatservice.chatui.mamager.RedPackageManager.8
            @Override // java.lang.Runnable
            public void run() {
                RedPackageWrapper.getInstance().onReceiveRedPackageInfo(i, str);
            }
        });
    }

    public static boolean isNewUIEnable() {
        return SwitchManager.isEnable(Constant.CHAT_RED_PACKAGE_NEW_UI);
    }

    public static void showRedPackageDetail(Activity activity, MsgItem msgItem, String str) {
        try {
            if ("pickRedPackage".equals(str)) {
                ECGNativeJniWrapper.pickRedPackage(msgItem.attachmentId);
            } else if ("viewRedPackage".equals(str)) {
                ECGNativeJniWrapper.viewRedPackage(msgItem.attachmentId);
            }
            RedPackageWrapper.getInstance().showRedPackageDetail(activity, msgItem, str);
        } catch (Exception unused) {
        }
    }
}
