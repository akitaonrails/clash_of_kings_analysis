package com.elex.timeline.utils;

import android.content.Context;
import android.view.View;
import android.view.inputmethod.InputMethodManager;
import com.elex.timeline.model.User;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;

/* JADX INFO: loaded from: classes3.dex */
public class CommonUtils {
    public static void showSoftInput(Context context, View view) {
        ((InputMethodManager) context.getSystemService("input_method")).toggleSoftInput(0, 2);
    }

    public static String getHeadPic(User user) {
        if (user.getHeadPicVer() != 0 && user.getUid() != null) {
            return user.getUid() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + user.getHeadPicVer() + ".jpg";
        }
        return user.getUid() + "_1.jpg";
    }

    public static void hideSoftInput(Context context, View view) {
        ((InputMethodManager) context.getSystemService("input_method")).hideSoftInputFromWindow(view.getWindowToken(), 0);
    }

    public static boolean isShowSoftInput(Context context) {
        return ((InputMethodManager) context.getSystemService("input_method")).isActive();
    }
}
