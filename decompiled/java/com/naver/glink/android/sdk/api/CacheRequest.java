package com.naver.glink.android.sdk.api;

import android.app.Activity;
import android.text.TextUtils;
import com.android.volley.VolleyError;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.Request;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
public abstract class CacheRequest<T extends Response> {
    private T cachedResponse;
    private final List<RequestListener<T>> pendingListeners = new ArrayList();
    private Request<T> pendingRequest;

    public abstract Request<T> createRequest();

    public void execute(Activity activity, RequestListener<T> requestListener) {
        execute(activity, null, requestListener);
    }

    boolean isTarget(String str, Object obj) {
        return TextUtils.isEmpty(str) || TextUtils.equals((String) obj, str);
    }

    public void execute(Activity activity, final String str, final RequestListener<T> requestListener) {
        T t = this.cachedResponse;
        if (t != null && isTarget(str, t.getTag())) {
            requestListener.onSuccess(this.cachedResponse);
            return;
        }
        Request<T> request = this.pendingRequest;
        if (request != null && !isTarget(str, request.getTag())) {
            this.pendingRequest.cancel();
            this.pendingRequest = null;
        }
        Request<T> request2 = this.pendingRequest;
        if (request2 == null || request2.isCanceled()) {
            this.pendingListeners.clear();
            this.pendingListeners.add(requestListener);
            Request<T> requestCreateRequest = createRequest();
            this.pendingRequest = requestCreateRequest;
            requestCreateRequest.setTag(str);
            this.pendingRequest.execute(activity, new RequestListener<T>() { // from class: com.naver.glink.android.sdk.api.CacheRequest.1
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                public void onSuccess(T t2) {
                    t2.setTag(str);
                    CacheRequest.this.cachedResponse = t2;
                    try {
                        Iterator it = CacheRequest.this.pendingListeners.iterator();
                        while (it.hasNext()) {
                            ((RequestListener) it.next()).onSuccess(t2);
                        }
                    } catch (Exception unused) {
                    }
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                public void onFailure(T t2, VolleyError volleyError) {
                    try {
                        Iterator it = CacheRequest.this.pendingListeners.iterator();
                        while (it.hasNext()) {
                            ((RequestListener) it.next()).onFailure(t2, volleyError);
                        }
                    } catch (Exception unused) {
                    }
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                public void onFinally(T t2, VolleyError volleyError) {
                    requestListener.onFinally(t2, volleyError);
                    try {
                        Iterator it = CacheRequest.this.pendingListeners.iterator();
                        while (it.hasNext()) {
                            ((RequestListener) it.next()).onFinally(t2, volleyError);
                        }
                    } catch (Exception unused) {
                    }
                    CacheRequest.this.pendingListeners.clear();
                    CacheRequest.this.pendingRequest = null;
                }
            });
            return;
        }
        this.pendingListeners.add(requestListener);
    }

    public void setCachedResponse(T t) {
        Request<T> request = this.pendingRequest;
        if (request != null) {
            request.cancel();
            this.pendingRequest = null;
        }
        this.cachedResponse = t;
    }

    public T getCachedResponse() {
        return this.cachedResponse;
    }
}
