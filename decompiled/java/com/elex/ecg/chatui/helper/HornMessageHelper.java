package com.elex.ecg.chatui.helper;

import android.content.Context;
import android.util.Log;
import android.view.View;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.ecg.chatui.dialog.HornMessageDialog;
import com.elex.ecg.chatui.skin.R;

/* JADX INFO: loaded from: classes3.dex */
public class HornMessageHelper {
    private static final String TAG = "HornMessageHelper";

    public interface Listener {
        void onResult(boolean z, boolean z2);
    }

    public static void checkHorn(Context context, Listener listener) {
        try {
            if (listener == null) {
                throw new NullPointerException("Listener is null!");
            }
            if (!checkSupport()) {
                throw new UnsupportedOperationException("UnSupport horn message!");
            }
            int iIsHornEnough = GameAction.isHornEnough();
            if (iIsHornEnough == 0) {
                if (isFirstUse()) {
                    showHornMessageConfirm(context, listener);
                    return;
                } else {
                    listener.onResult(true, false);
                    return;
                }
            }
            if (iIsHornEnough > 0) {
                if (isFirstUseCorn()) {
                    showHornMessage(context, iIsHornEnough, listener);
                } else if (hasCorn(iIsHornEnough)) {
                    listener.onResult(true, true);
                } else {
                    showHornMessage(context, false, listener);
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "checkHorn", e);
            if (listener != null) {
                listener.onResult(true, true);
            }
        }
    }

    private static void showHornMessageConfirm(Context context, final Listener listener) {
        showHornMessageDialog(context, LanguageManager.getLangByKey(LanguageKeys.TIP_USEITEM, LanguageManager.getLangByKey(LanguageKeys.TIP_HORN)), true, false, 0, new View.OnClickListener() { // from class: com.elex.ecg.chatui.helper.HornMessageHelper.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                Listener listener2 = listener;
                if (listener2 != null) {
                    listener2.onResult(true, false);
                }
            }
        }, null);
    }

    private static void showHornMessage(final Context context, final int i, final Listener listener) {
        showHornMessageDialog(context, LanguageManager.getLangByKey(LanguageKeys.TIP_USEITEM, LanguageManager.getLangByKey(LanguageKeys.TIP_HORN)), true, true, i, new View.OnClickListener() { // from class: com.elex.ecg.chatui.helper.HornMessageHelper.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (!GameAction.isCornEnough(i)) {
                    HornMessageHelper.showHornMessage(context, false, listener);
                    return;
                }
                Listener listener2 = listener;
                if (listener2 != null) {
                    listener2.onResult(true, true);
                }
            }
        }, null);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void showHornMessage(Context context, boolean z, Listener listener) {
        showHornMessageDialog(context, LanguageManager.getLangByKey(LanguageKeys.TIP_CORN_NOT_ENOUGH), z, false, 0, null, null);
    }

    private static void showHornMessageDialog(Context context, String str, boolean z, boolean z2, int i, View.OnClickListener onClickListener, View.OnClickListener onClickListener2) {
        HornMessageDialog hornMessageDialog = new HornMessageDialog(context, R.style.EcgFullScreenDialog);
        hornMessageDialog.setCancelable(true);
        hornMessageDialog.setCanceledOnTouchOutside(true);
        hornMessageDialog.showHornMessageDialog(str, z, z2, i, onClickListener, onClickListener2);
    }

    private static boolean checkSupport() {
        return GameAction.getHornBanedTime() == 0;
    }

    private static boolean isFirstUse() {
        return ConfigManager.isFirstUserHorn;
    }

    private static boolean isFirstUseCorn() {
        return ConfigManager.isFirstUserCornForHorn;
    }

    private static boolean hasCorn(int i) {
        return GameAction.isCornEnough(i);
    }
}
