package com.naver.glink.android.sdk;

import com.naver.glink.android.sdk.Glink;

/* JADX INFO: compiled from: Callbacks.java */
/* JADX INFO: loaded from: classes5.dex */
public class b {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static Glink.OnClickAppSchemeBannerListener f110a;
    private static Glink.OnSdkStartedListener b;
    private static Glink.OnSdkStoppedListener c;
    private static Glink.OnJoinedListener d;
    private static Glink.OnPostedArticleListener e;
    private static Glink.OnPostedCommentListener f;
    private static Glink.OnWidgetScreenshotClickListener g;
    private static Glink.OnRecordFinishListener h;
    private static Glink.OnVotedListener i;

    public static void a(Glink.OnClickAppSchemeBannerListener onClickAppSchemeBannerListener) {
        f110a = onClickAppSchemeBannerListener;
    }

    public static void a(Glink.OnSdkStartedListener onSdkStartedListener) {
        b = onSdkStartedListener;
    }

    public static void a(Glink.OnSdkStoppedListener onSdkStoppedListener) {
        c = onSdkStoppedListener;
    }

    public static void a(Glink.OnJoinedListener onJoinedListener) {
        d = onJoinedListener;
    }

    public static void a(Glink.OnPostedArticleListener onPostedArticleListener) {
        e = onPostedArticleListener;
    }

    public static void a(Glink.OnPostedCommentListener onPostedCommentListener) {
        f = onPostedCommentListener;
    }

    public static void a(Glink.OnWidgetScreenshotClickListener onWidgetScreenshotClickListener) {
        g = onWidgetScreenshotClickListener;
    }

    public static void a(Glink.OnRecordFinishListener onRecordFinishListener) {
        h = onRecordFinishListener;
    }

    public static void a(Glink.OnVotedListener onVotedListener) {
        i = onVotedListener;
    }

    public static void a() {
        Glink.OnSdkStartedListener onSdkStartedListener = b;
        if (onSdkStartedListener != null) {
            onSdkStartedListener.onSdkStarted();
        }
    }

    public static void b() {
        Glink.OnSdkStoppedListener onSdkStoppedListener = c;
        if (onSdkStoppedListener != null) {
            onSdkStoppedListener.onSdkStopped();
        }
    }

    public static void a(String str) {
        Glink.OnClickAppSchemeBannerListener onClickAppSchemeBannerListener = f110a;
        if (onClickAppSchemeBannerListener != null) {
            try {
                onClickAppSchemeBannerListener.onClickAppSchemeBanner(str);
            } catch (Exception unused) {
            }
        }
    }

    public static void c() {
        Glink.OnJoinedListener onJoinedListener = d;
        if (onJoinedListener != null) {
            onJoinedListener.onJoined();
        }
    }

    public static void a(int i2, int i3, int i4) {
        Glink.OnPostedArticleListener onPostedArticleListener = e;
        if (onPostedArticleListener != null) {
            onPostedArticleListener.onPostedArticle(i2, i3, i4);
        }
    }

    public static void a(int i2) {
        Glink.OnPostedCommentListener onPostedCommentListener = f;
        if (onPostedCommentListener != null) {
            onPostedCommentListener.onPostedComment(i2);
        }
    }

    public static void d() {
        Glink.OnWidgetScreenshotClickListener onWidgetScreenshotClickListener = g;
        if (onWidgetScreenshotClickListener != null) {
            onWidgetScreenshotClickListener.onScreenshotClick();
        }
    }

    public static void b(String str) {
        Glink.OnRecordFinishListener onRecordFinishListener = h;
        if (onRecordFinishListener != null) {
            onRecordFinishListener.onRecordFinished(str);
        }
    }

    public static void b(int i2) {
        Glink.OnVotedListener onVotedListener = i;
        if (onVotedListener != null) {
            onVotedListener.onVoted(i2);
        }
    }
}
