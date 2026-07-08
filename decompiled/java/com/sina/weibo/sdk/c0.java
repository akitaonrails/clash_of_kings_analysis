package com.sina.weibo.sdk;

import android.content.Context;
import android.net.Uri;
import android.os.AsyncTask;
import android.os.Build;
import android.text.TextUtils;
import com.sina.weibo.sdk.a;
import com.sina.weibo.sdk.api.ImageObject;
import com.sina.weibo.sdk.api.VideoSourceObject;
import com.sina.weibo.sdk.api.WeiboMultiMessage;
import java.io.File;
import java.lang.ref.WeakReference;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes5.dex */
public final class c0 extends AsyncTask<WeiboMultiMessage, Void, b0> {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public WeakReference<Context> f528a;
    public a0 b;

    public c0(Context context, v vVar) {
        this.f528a = new WeakReference<>(context);
        this.b = vVar;
    }

    @Override // android.os.AsyncTask
    public final b0 doInBackground(WeiboMultiMessage[] weiboMultiMessageArr) {
        WeiboMultiMessage weiboMultiMessage;
        Uri uri;
        WeiboMultiMessage[] weiboMultiMessageArr2 = weiboMultiMessageArr;
        Context context = this.f528a.get();
        if (context == null || (weiboMultiMessage = weiboMultiMessageArr2[0]) == null) {
            return null;
        }
        a.C0128a c0128aA = a.a(context);
        String str = c0128aA != null ? c0128aA.f525a : "";
        if (TextUtils.isEmpty(str)) {
            str = "com.sina.weibo";
        }
        b0 b0Var = new b0();
        try {
            if (weiboMultiMessage.imageObject != null && weiboMultiMessage.multiImageObject != null) {
                weiboMultiMessage.imageObject = null;
            }
            if (weiboMultiMessage.videoSourceObject != null && (weiboMultiMessage.imageObject != null || weiboMultiMessage.multiImageObject != null)) {
                weiboMultiMessage.imageObject = null;
                weiboMultiMessage.multiImageObject = null;
            }
            if (weiboMultiMessage.multiImageObject != null) {
                ArrayList<Uri> arrayList = new ArrayList<>();
                for (Uri uri2 : weiboMultiMessage.multiImageObject.getImageList()) {
                    if (uri2 != null && l.b(context, uri2)) {
                        if (Build.VERSION.SDK_INT >= 24) {
                            arrayList.add(uri2);
                            context.grantUriPermission(str, uri2, 1);
                        } else {
                            String strA = w.a(context, uri2, 1);
                            if (TextUtils.isEmpty(strA)) {
                                throw new IllegalArgumentException("image's path is null");
                            }
                            arrayList.add(Uri.fromFile(new File(strA)));
                        }
                    }
                }
                weiboMultiMessage.multiImageObject.imageList = arrayList;
            }
            ImageObject imageObject = weiboMultiMessage.imageObject;
            if (imageObject != null && !imageObject.checkArgs()) {
                throw new IllegalArgumentException("imageObject is too large(more than 200k), please invoke imageObject.checkArgs before share");
            }
            VideoSourceObject videoSourceObject = weiboMultiMessage.videoSourceObject;
            if (videoSourceObject != null && (uri = videoSourceObject.videoPath) != null && l.c(context, uri)) {
                if (Build.VERSION.SDK_INT >= 24) {
                    VideoSourceObject videoSourceObject2 = weiboMultiMessage.videoSourceObject;
                    videoSourceObject2.videoPath = uri;
                    videoSourceObject2.during = l.a(l.a(context, uri));
                    context.grantUriPermission(str, weiboMultiMessage.videoSourceObject.videoPath, 1);
                } else {
                    String strA2 = w.a(context, uri, 0);
                    n.a(n.b, "prepare video resource and video'path is" + strA2);
                    if (TextUtils.isEmpty(strA2)) {
                        throw new IllegalArgumentException("video's path is null");
                    }
                    weiboMultiMessage.videoSourceObject.videoPath = Uri.fromFile(new File(strA2));
                    weiboMultiMessage.videoSourceObject.during = l.a(strA2);
                }
            }
            b0Var.b = weiboMultiMessage;
            b0Var.f527a = true;
        } catch (Throwable th) {
            b0Var.f527a = false;
            String message = th.getMessage();
            if (TextUtils.isEmpty(message)) {
                message = th.toString();
            }
            b0Var.c = message;
            n.a(n.b, "prepare resource error is :" + message, th);
        }
        return b0Var;
    }

    @Override // android.os.AsyncTask
    public final void onPostExecute(b0 b0Var) {
        b0 b0Var2 = b0Var;
        super.onPostExecute(b0Var2);
        a0 a0Var = this.b;
        if (a0Var != null) {
            v vVar = (v) a0Var;
            vVar.f554a.b.setVisibility(4);
            if (b0Var2 == null) {
                vVar.f554a.a("Trans result is null.");
                return;
            }
            if (n.d) {
                n.b(n.b, "share_msg_transfer: " + b0Var2.b);
            }
            if (b0Var2.f527a) {
                vVar.f554a.a(b0Var2.b);
            } else if (TextUtils.isEmpty(b0Var2.c)) {
                vVar.f554a.a("Trans resource fail.");
            } else {
                vVar.f554a.a(b0Var2.c);
            }
        }
    }

    @Override // android.os.AsyncTask
    public final void onPreExecute() {
        super.onPreExecute();
    }
}
