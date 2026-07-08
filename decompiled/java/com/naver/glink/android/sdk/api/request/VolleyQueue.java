package com.naver.glink.android.sdk.api.request;

import android.content.Context;
import com.android.volley.RequestQueue;
import com.navercorp.volleyextensions.volleyer.factory.DefaultRequestQueueFactory;

/* JADX INFO: loaded from: classes5.dex */
public class VolleyQueue {
    private static VolleyQueue sharedInstance;
    private Context applicationContext;
    private RequestQueue requestQueue = getRequestQueue();

    private VolleyQueue(Context context) {
        this.applicationContext = context.getApplicationContext();
    }

    public static synchronized VolleyQueue getInstance(Context context) {
        if (sharedInstance == null) {
            sharedInstance = new VolleyQueue(context);
        }
        return sharedInstance;
    }

    static RequestQueue getRequestQueue(Context context) {
        return getInstance(context).getRequestQueue();
    }

    public RequestQueue getRequestQueue() {
        if (this.requestQueue == null) {
            RequestQueue requestQueueCreate = DefaultRequestQueueFactory.create(this.applicationContext);
            this.requestQueue = requestQueueCreate;
            requestQueueCreate.start();
        }
        return this.requestQueue;
    }
}
