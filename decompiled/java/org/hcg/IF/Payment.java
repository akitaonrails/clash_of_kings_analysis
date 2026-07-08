package org.hcg.IF;

import android.app.Activity;
import android.os.Looper;
import android.widget.Toast;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import com.elex.chatservice.ndk.ECGNdkConstant;
import java.lang.ref.WeakReference;

/* JADX INFO: loaded from: classes7.dex */
public class Payment {
    public static WeakReference<Activity> m_activity;

    public static native void nativeCallPayFailed(int i, String str);

    public static native void nativeCallPaySuccess(String str, String str2, String str3, String str4, String str5, boolean z, String str6);

    public static native void nativeCallPurchaseHistoryErro(String str, String str2, String str3, String str4, String str5, String str6);

    public static native void nativeCallPurchaseSamsungHistoryErro(String str, String str2, String str3, String str4, String str5);

    public static native String nativeGetUserUid();

    public void buyGold(String str, String str2, String str3) {
    }

    public void consumeCallback(String str, int i) {
    }

    public void doInit() {
    }

    public void queryPurchaseOrder() {
    }

    public void init(Activity activity) {
        m_activity = new WeakReference<>(activity);
    }

    public static void callBuyGold(String str, String str2, String str3) {
        if (m_activity.get() != null) {
            ECGNativeJniWrapper.postPayEventToNative(ECGNdkConstant.PAY_START, "Pay start,itemId:" + str2);
            ((IF) m_activity.get()).m_payment.buyGold(str, str2, str3);
        }
    }

    public static void onConsumeCallback(String str, int i) {
        if (m_activity.get() != null) {
            ECGNativeJniWrapper.postPayEventToNative(ECGNdkConstant.PAY_CONSUME, String.format("Pay consume,orderID:%s,consumeState:%d", str, Integer.valueOf(i)));
            ((IF) m_activity.get()).m_payment.consumeCallback(str, i);
        }
    }

    public static void onConsumeHistoryPurchaseCallback(String str, String str2) {
        if (m_activity.get() != null) {
            ECGNativeJniWrapper.postPayEventToNative(ECGNdkConstant.PAY_CONSUME, String.format("Pay consume history,orderID:%s,token:%s", str, str2));
            ((IF) m_activity.get()).m_payment.consumeCallback(str, 4);
        }
    }

    public static void callPayInit() {
        if (m_activity.get() != null) {
            ((IF) m_activity.get()).m_payment.doInit();
        }
    }

    public static void callPayFailed(final int i, final String str) {
        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.Payment.1
            @Override // java.lang.Runnable
            public void run() {
                ECGNativeJniWrapper.postPayEventToNative(ECGNdkConstant.PAY_FAILED, str);
                Payment.nativeCallPayFailed(i, str);
            }
        });
    }

    public static void callPaySuccess(final String str, final String str2, final String str3, final String str4, final String str5, final boolean z, final String str6) {
        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.Payment$$ExternalSyntheticLambda1
            @Override // java.lang.Runnable
            public final void run() {
                Payment.lambda$callPaySuccess$0(str, str2, str3, str6, str4, str5, z);
            }
        });
    }

    static /* synthetic */ void lambda$callPaySuccess$0(String str, String str2, String str3, String str4, String str5, String str6, boolean z) {
        ECGNativeJniWrapper.postPayEventToNative(ECGNdkConstant.PAY_SUCCESS, String.format("Pay success,orderId:%s,purchaseTime:%s,productId:%s,channel:%s", str, str2, str3, str4));
        nativeCallPaySuccess(str, str2, str3, str5, str6, z, str4);
    }

    public static void callPurchaseHistoryErro(final String str, final String str2, final String str3, final String str4, final String str5, final String str6) {
        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.Payment$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                Payment.nativeCallPurchaseHistoryErro(str, str2, str3, str4, str5, str6);
            }
        });
    }

    public static void callPurchaseSamsungHistoryErro(final String str, final String str2, final String str3, final String str4, final String str5) {
        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.Payment$$ExternalSyntheticLambda2
            @Override // java.lang.Runnable
            public final void run() {
                Payment.nativeCallPurchaseSamsungHistoryErro(str, str2, str3, str4, str5);
            }
        });
    }

    public static void toastOnUiThread(final String str) {
        if (Looper.myLooper() != Looper.getMainLooper()) {
            WeakReference<Activity> weakReference = m_activity;
            if (weakReference == null || weakReference.get() == null) {
                return;
            }
            m_activity.get().runOnUiThread(new Runnable() { // from class: org.hcg.IF.Payment$$ExternalSyntheticLambda3
                @Override // java.lang.Runnable
                public final void run() {
                    Toast.makeText(Payment.m_activity.get(), str, 0).show();
                }
            });
            return;
        }
        Toast.makeText(m_activity.get(), str, 0).show();
    }
}
