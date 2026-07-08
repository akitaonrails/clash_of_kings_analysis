package com.naver.glink.android.sdk;

import android.app.Activity;
import android.content.Context;
import android.os.Build;
import com.naver.glink.android.sdk.a.g;
import com.naver.glink.android.sdk.ui.tabs.Tab;

/* JADX INFO: loaded from: classes5.dex */
public class Glink {

    public interface OnClickAppSchemeBannerListener {
        void onClickAppSchemeBanner(String str);
    }

    public interface OnJoinedListener {
        void onJoined();
    }

    public interface OnLoggedInListener {
        void onLoggedIn(boolean z);
    }

    public interface OnPostedArticleListener {
        void onPostedArticle(int i, int i2, int i3);
    }

    public interface OnPostedCommentListener {
        void onPostedComment(int i);
    }

    public interface OnRecordFinishListener {
        void onRecordFinished(String str);
    }

    public interface OnSdkStartedListener {
        void onSdkStarted();
    }

    public interface OnSdkStoppedListener {
        void onSdkStopped();
    }

    public interface OnVotedListener {
        void onVoted(int i);
    }

    public interface OnWidgetScreenshotClickListener {
        void onScreenshotClick();
    }

    public static boolean isSupportAndroidVersion() {
        return true;
    }

    public static void init(Activity activity, String str, String str2, int i) {
        c.a(activity, str, str2, i);
    }

    public static void initGlobal(Activity activity, String str, int i, String str2) {
        c.a(activity, str, i, str2);
    }

    public static void setChannelCode(String str) {
        g.a(c.k(), str);
    }

    public static String getChannelCode() {
        return c.d().a();
    }

    public static void setThemeColor(String str) {
        c.a(new com.naver.glink.android.sdk.configure.c(str, "#44484e"));
    }

    public static void setThemeColor(String str, String str2) {
        c.a(new com.naver.glink.android.sdk.configure.c(str, str2));
    }

    public static void startHome(Activity activity) {
        c.a(activity, Tab.Type.HOME);
    }

    public static void startNotice(Activity activity) {
        c.a(activity, Tab.Type.NOTICE);
    }

    public static void startEvent(Activity activity) {
        c.a(activity, Tab.Type.EVENT);
    }

    public static void startMenu(Activity activity) {
        c.a(activity, Tab.Type.MENU);
    }

    public static void startMenu(Activity activity, int i) {
        c.a(activity, i);
    }

    public static void startProfile(Activity activity) {
        c.a(activity, Tab.Type.PROFILE);
    }

    public static void startArticle(Activity activity, int i) {
        c.b(activity, i);
    }

    public static void startWidget(Activity activity) {
        c.a(activity);
    }

    public static void startImageWrite(Activity activity, int i, String str, String str2, String str3) {
        c.a(activity, i, str, str2, str3);
    }

    public static void startVideoWrite(Activity activity, int i, String str, String str2, String str3) {
        c.b(activity, i, str, str2, str3);
    }

    public static void startWrite(Activity activity, int i, String str, String str2) {
        c.a(activity, i, str, str2);
    }

    public static void syncGameUserId(Activity activity, String str) {
        c.a(activity, str, (String) null);
    }

    public static void setTransparentable(Activity activity, boolean z) {
        c.a(activity, z);
    }

    public static void showWidgetWhenUnloadSdk(Activity activity, boolean z) {
        c.b(activity, z);
    }

    public static void stopWidget(Activity activity) {
        c.b(activity);
    }

    public static void setUseVideoRecord(Activity activity, boolean z) {
        c.c(activity, z);
    }

    public static void setXButtonTypeClose(Activity activity, boolean z) {
        c.d(activity, z);
    }

    public static boolean isShowGlink(Activity activity) {
        return c.f(activity);
    }

    public static void stop(Activity activity) {
        c.g(activity);
    }

    public static void popBackStack(Activity activity) {
        c.i(activity);
    }

    public static void login(Activity activity, final OnLoggedInListener onLoggedInListener) {
        activity.runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.Glink.1
            @Override // java.lang.Runnable
            public void run() {
                com.naver.glink.android.sdk.login.a.a(c.k(), onLoggedInListener);
            }
        });
    }

    public static void logout(Activity activity) {
        activity.runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.Glink.2
            @Override // java.lang.Runnable
            public void run() {
                com.naver.glink.android.sdk.login.a.a(c.k());
            }
        });
    }

    public static boolean isLogin(Activity activity) {
        return com.naver.glink.android.sdk.login.a.a((Context) activity);
    }

    public static int getAndroidVersion() {
        return Build.VERSION.SDK_INT;
    }

    public static void setOnClickAppSchemeBannerListener(OnClickAppSchemeBannerListener onClickAppSchemeBannerListener) {
        b.a(onClickAppSchemeBannerListener);
    }

    public static void setOnSdkStartedListener(OnSdkStartedListener onSdkStartedListener) {
        b.a(onSdkStartedListener);
    }

    public static void setOnSdkStoppedListener(OnSdkStoppedListener onSdkStoppedListener) {
        b.a(onSdkStoppedListener);
    }

    public static void setOnJoinedListener(OnJoinedListener onJoinedListener) {
        b.a(onJoinedListener);
    }

    public static void setOnPostedArticleListener(OnPostedArticleListener onPostedArticleListener) {
        b.a(onPostedArticleListener);
    }

    public static void setOnPostedCommentListener(OnPostedCommentListener onPostedCommentListener) {
        b.a(onPostedCommentListener);
    }

    public static void setOnWidgetScreenshotClickListener(OnWidgetScreenshotClickListener onWidgetScreenshotClickListener) {
        b.a(onWidgetScreenshotClickListener);
    }

    public static void setOnRecordFinishListener(OnRecordFinishListener onRecordFinishListener) {
        b.a(onRecordFinishListener);
    }

    public static void setOnVotedListener(OnVotedListener onVotedListener) {
        b.a(onVotedListener);
    }

    public static boolean checkPermission(Context context, String str) {
        return context != null && context.checkCallingOrSelfPermission(str) == 0;
    }
}
