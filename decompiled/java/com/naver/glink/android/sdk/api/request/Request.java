package com.naver.glink.android.sdk.api.request;

import android.app.Activity;
import android.content.Context;
import android.text.TextUtils;
import android.util.Log;
import com.amazon.identity.auth.device.datastore.DatabaseHelper;
import com.android.volley.DefaultRetryPolicy;
import com.android.volley.RequestQueue;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.api.GlinkError;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.listener.RequestLifecycle;
import com.naver.glink.android.sdk.api.request.Builders;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.login.a;
import com.naver.glink.android.sdk.ui.a.g;
import com.navercorp.volleyextensions.volleyer.response.parser.NetworkResponseParser;
import java.lang.ref.WeakReference;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class Request<T extends Response> {
    private static final int DEFAULT_MAX_RETRY_COUNT = 1;
    private static final String TAG = "Request";
    private final Builders.Builder<T> builder;
    private PendingRequest<T> pendingRequest;
    private NetworkResponseParser responseParser;
    private boolean retryLoginError;
    private Object tag;
    private int timeoutMs;

    public Request(Builders.Builder<T> builder, int i) {
        this(builder, i, new GsonNetworkResponseParser());
    }

    public Request(Builders.Builder<T> builder, int i, NetworkResponseParser networkResponseParser) {
        this.builder = builder;
        this.timeoutMs = i;
        this.retryLoginError = true;
        this.responseParser = networkResponseParser;
    }

    public static void cancelAllRequests(Context context) {
        VolleyQueue.getInstance(context).getRequestQueue().cancelAll(new RequestQueue.RequestFilter() { // from class: com.naver.glink.android.sdk.api.request.Request.1
            @Override // com.android.volley.RequestQueue.RequestFilter
            public boolean apply(com.android.volley.Request<?> request) {
                return true;
            }
        });
    }

    public void execute(Activity activity, RequestLifecycle<T> requestLifecycle) {
        execute(activity, 1, requestLifecycle);
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference fix 'apply assigned field type' failed
    java.lang.UnsupportedOperationException: ArgType.getObject(), call class: class jadx.core.dex.instructions.args.ArgType$UnknownArg
    	at jadx.core.dex.instructions.args.ArgType.getObject(ArgType.java:593)
    	at jadx.core.dex.attributes.nodes.ClassTypeVarsAttr.getTypeVarsMapFor(ClassTypeVarsAttr.java:35)
    	at jadx.core.dex.nodes.utils.TypeUtils.replaceClassGenerics(TypeUtils.java:177)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.insertExplicitUseCast(FixTypesVisitor.java:397)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.tryFieldTypeWithNewCasts(FixTypesVisitor.java:359)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.applyFieldType(FixTypesVisitor.java:309)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.visit(FixTypesVisitor.java:94)
     */
    public void execute(final Activity activity, final int i, final RequestLifecycle<T> requestLifecycle) {
        if (activity == null) {
            return;
        }
        if (requestLifecycle != null) {
            requestLifecycle.onExecuteBefore(activity);
        }
        this.pendingRequest = new PendingRequest<>(this, activity, requestLifecycle, i);
        Object obj = new Response.Listener<T>() { // from class: com.naver.glink.android.sdk.api.request.Request.2
            @Override // com.android.volley.Response.Listener
            public void onResponse(T t) {
                if (t == null) {
                    Request.this.pendingRequest = null;
                    return;
                }
                if (i > 0 && Request.this.canRetryError(activity, t.getError())) {
                    g.c();
                    Request.this.executeRetry(activity, t.getError());
                    Request.this.pendingRequest = null;
                } else {
                    RequestLifecycle requestLifecycle2 = requestLifecycle;
                    if (requestLifecycle2 != null) {
                        requestLifecycle2.onExecuteFinish(t, null);
                    }
                    Request.this.pendingRequest = null;
                }
            }
        };
        Response.ErrorListener errorListener = new Response.ErrorListener() { // from class: com.naver.glink.android.sdk.api.request.Request.3
            @Override // com.android.volley.Response.ErrorListener
            public void onErrorResponse(VolleyError volleyError) {
                RequestLifecycle requestLifecycle2 = requestLifecycle;
                if (requestLifecycle2 != null) {
                    requestLifecycle2.onExecuteFinish(null, volleyError);
                }
                Request.this.pendingRequest = null;
            }
        };
        this.pendingRequest.volleyRequest = this.builder.buildRequest(VolleyQueue.getRequestQueue(activity), obj, errorListener, this.responseParser);
        this.pendingRequest.volleyRequest.setRetryPolicy(new DefaultRetryPolicy(this.timeoutMs, 1, 1.0f));
    }

    public void cancel() {
        PendingRequest<T> pendingRequest = this.pendingRequest;
        if (pendingRequest == null || pendingRequest.volleyRequest == null) {
            return;
        }
        this.pendingRequest.volleyRequest.cancel();
    }

    public boolean isCanceled() {
        PendingRequest<T> pendingRequest = this.pendingRequest;
        return (pendingRequest == null || pendingRequest.volleyRequest == null || !this.pendingRequest.volleyRequest.isCanceled()) ? false : true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean canRetryError(Context context, GlinkError glinkError) {
        return (context == null || glinkError == null || !glinkError.isAuthenticationError()) ? false : true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void executeRetry(Context context, GlinkError glinkError) {
        if (context == null || glinkError == null || !this.retryLoginError || !glinkError.isAuthenticationError()) {
            return;
        }
        handleLoginError((Activity) context, glinkError);
    }

    private void handleLoginError(Activity activity, GlinkError glinkError) {
        String str = TAG;
        if (Log.isLoggable(str, 3)) {
            Log.d(str, "login and retry count:" + this.pendingRequest.retryCount);
        }
        String str2 = glinkError.errorMessage;
        if (!TextUtils.isEmpty(str2) && str2.startsWith(DatabaseHelper.requestedScope_Scope)) {
            a.a(activity);
        }
        final PendingRequest<T> pendingRequest = this.pendingRequest;
        a.a(activity, this.builder.url().startsWith(c.d().c.f132a), new Glink.OnLoggedInListener() { // from class: com.naver.glink.android.sdk.api.request.Request.4
            @Override // com.naver.glink.android.sdk.Glink.OnLoggedInListener
            public void onLoggedIn(boolean z) {
                PendingRequest pendingRequest2 = pendingRequest;
                if (pendingRequest2 == null) {
                    return;
                }
                if (z) {
                    pendingRequest2.retry();
                } else {
                    pendingRequest2.cancel();
                }
            }
        });
    }

    public void setTimeoutMs(int i) {
        this.timeoutMs = i;
    }

    public void setRetryLoginError(boolean z) {
        this.retryLoginError = z;
    }

    public String getUrl() {
        return this.builder.url();
    }

    public Map<String, String> getHeaders() {
        return this.builder.headers();
    }

    public void setTag(Object obj) {
        this.tag = obj;
    }

    public Object getTag() {
        return this.tag;
    }

    private static class PendingRequest<T extends com.naver.glink.android.sdk.api.Response> {
        final RequestLifecycle<T> listener;
        final Request<T> request;
        final int retryCount;
        com.android.volley.Request<T> volleyRequest;
        final WeakReference<Activity> weakActivity;

        PendingRequest(Request<T> request, Activity activity, RequestLifecycle<T> requestLifecycle, int i) {
            this.request = request;
            this.weakActivity = new WeakReference<>(activity);
            this.listener = requestLifecycle;
            this.retryCount = i;
        }

        void retry() {
            Activity activity = this.weakActivity.get();
            Request<T> request = this.request;
            if (request == null || activity == null) {
                return;
            }
            request.execute(activity, this.retryCount - 1, this.listener);
        }

        void cancel() {
            com.android.volley.Request<T> request = this.volleyRequest;
            if (request != null) {
                request.deliverError(new VolleyError());
            }
        }
    }
}
