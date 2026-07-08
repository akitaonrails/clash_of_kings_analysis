package com.sina.weibo.sdk;

import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.os.Process;
import com.sina.weibo.sdk.auth.AccessTokenHelper;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import com.sina.weibo.sdk.t;
import com.twitter.sdk.android.core.internal.oauth.OAuthConstants;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.concurrent.Callable;
import java.util.concurrent.CancellationException;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.FutureTask;

/* JADX INFO: loaded from: classes5.dex */
public abstract class j<Params, Progress, Result> {
    public final b b;
    public final c c;

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public volatile int f541a = 1;
    public a d = new a(Looper.getMainLooper());

    public class a extends Handler {
        public a(Looper looper) {
            super(looper);
        }

        @Override // android.os.Handler
        public final void handleMessage(Message message) {
            s<String> sVar;
            d dVar = (d) message.obj;
            int i = message.what;
            if (i != 1) {
                if (i == 2) {
                    dVar.f544a.getClass();
                    return;
                } else {
                    if (i != 3) {
                        return;
                    }
                    dVar.f544a.getClass();
                    return;
                }
            }
            j jVar = dVar.f544a;
            Object obj = dVar.b[0];
            jVar.getClass();
            q qVar = (q) jVar;
            String str = (String) obj;
            if (qVar.f == null && (sVar = qVar.e) != null) {
                AccessTokenHelper.writeAccessToken(((AccessTokenHelper.a) sVar).f526a, Oauth2AccessToken.parseAccessToken(str));
            }
            jVar.f541a = 3;
            message.obj = null;
        }
    }

    public class b extends f<Params, Result> {
        public b() {
            super(0);
        }

        @Override // java.util.concurrent.Callable
        public final Result call() {
            j.this.getClass();
            Process.setThreadPriority(5);
            j jVar = j.this;
            jVar.getClass();
            q qVar = (q) jVar;
            try {
                t.a aVar = new t.a();
                aVar.f552a = "https://api.weibo.com/oauth2/access_token";
                u uVarA = p.a(new t(aVar.a("client_id", qVar.g).a("appKey", qVar.g).a(OAuthConstants.PARAM_GRANT_TYPE, "refresh_token").a("refresh_token", qVar.h.getRefreshToken())));
                try {
                    ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
                    byte[] bArr = new byte[1024];
                    while (true) {
                        int i = uVarA.f553a.read(bArr);
                        if (i == -1) {
                            Result result = (Result) byteArrayOutputStream.toString();
                            byteArrayOutputStream.close();
                            return result;
                        }
                        byteArrayOutputStream.write(bArr, 0, i);
                    }
                } catch (IOException e) {
                    throw e;
                }
            } catch (Throwable th) {
                th.printStackTrace();
                qVar.f = th;
                return null;
            }
        }
    }

    public class c extends j<Params, Progress, Result>.e {
        public c(b bVar) {
            super(bVar);
        }

        @Override // java.lang.Comparable
        public final int compareTo(Object obj) {
            return 0;
        }

        @Override // java.util.concurrent.FutureTask
        public final void done() {
            try {
                Result result = get();
                j jVar = j.this;
                jVar.d.obtainMessage(1, new d(jVar, result)).sendToTarget();
            } catch (InterruptedException unused) {
                throw new RuntimeException("An error occur while execute doInBackground().");
            } catch (CancellationException unused2) {
                j.this.d.obtainMessage(3, new d(j.this, null)).sendToTarget();
            } catch (ExecutionException unused3) {
                throw new RuntimeException("An error occur while execute doInBackground().");
            }
        }
    }

    public static class d<Data> {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final j f544a;
        public final Data[] b;

        public d(j jVar, Data... dataArr) {
            this.f544a = jVar;
            this.b = dataArr;
        }
    }

    public abstract class e extends FutureTask<Result> implements Comparable<Object> {
        public e(b bVar) {
            super(bVar);
        }
    }

    public static abstract class f<Params, Result> implements Callable<Result> {
        public f() {
        }

        public /* synthetic */ f(int i) {
            this();
        }
    }

    public j() {
        b bVar = new b();
        this.b = bVar;
        this.c = new c(bVar);
    }
}
