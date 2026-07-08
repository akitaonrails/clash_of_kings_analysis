package com.ksyun.ks3.services;

import android.content.Context;
import android.text.TextUtils;
import android.util.Log;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.ksyun.ks3.auth.AuthEvent;
import com.ksyun.ks3.exception.Ks3ClientException;
import com.ksyun.ks3.model.HttpMethod;
import com.ksyun.ks3.model.acl.Authorization;
import com.ksyun.ks3.services.request.Ks3HttpRequest;
import com.ksyun.ks3.util.Constants;
import com.loopj.android.http.AsyncHttpClient;
import com.loopj.android.http.AsyncHttpResponseHandler;
import com.loopj.android.http.RequestHandle;
import com.loopj.android.http.RequestParams;
import org.apache.http.Header;

/* JADX INFO: loaded from: classes5.dex */
public class Ks3HttpExector {
    private static /* synthetic */ int[] $SWITCH_TABLE$com$ksyun$ks3$model$HttpMethod;
    private AsyncHttpClient client;

    static /* synthetic */ int[] $SWITCH_TABLE$com$ksyun$ks3$model$HttpMethod() {
        int[] iArr = $SWITCH_TABLE$com$ksyun$ks3$model$HttpMethod;
        if (iArr != null) {
            return iArr;
        }
        int[] iArr2 = new int[HttpMethod.valuesCustom().length];
        try {
            iArr2[HttpMethod.DELETE.ordinal()] = 4;
        } catch (NoSuchFieldError unused) {
        }
        try {
            iArr2[HttpMethod.GET.ordinal()] = 1;
        } catch (NoSuchFieldError unused2) {
        }
        try {
            iArr2[HttpMethod.HEAD.ordinal()] = 5;
        } catch (NoSuchFieldError unused3) {
        }
        try {
            iArr2[HttpMethod.POST.ordinal()] = 2;
        } catch (NoSuchFieldError unused4) {
        }
        try {
            iArr2[HttpMethod.PUT.ordinal()] = 3;
        } catch (NoSuchFieldError unused5) {
        }
        $SWITCH_TABLE$com$ksyun$ks3$model$HttpMethod = iArr2;
        return iArr2;
    }

    public void invoke(Authorization authorization, final Ks3HttpRequest ks3HttpRequest, final AsyncHttpResponseHandler asyncHttpResponseHandler, Ks3ClientConfiguration ks3ClientConfiguration, final Context context, String str, AuthListener authListener, Boolean bool) {
        if (TextUtils.isEmpty(str)) {
            Log.e(Constants.LOG_TAG, "The endpoint is empty,do you call setEndpoint() after you create Ks3Client?");
            return;
        }
        if (ks3ClientConfiguration != null) {
            if (bool.booleanValue()) {
                this.client = AsyncHttpClientFactory.getInstance(ks3ClientConfiguration);
            } else {
                this.client = SyncHttpClientFactory.getInstance(ks3ClientConfiguration);
            }
        } else if (bool.booleanValue()) {
            this.client = AsyncHttpClientFactory.getInstance();
        } else {
            this.client = SyncHttpClientFactory.getInstance();
        }
        ks3HttpRequest.setAuthorization(authorization);
        if (ks3HttpRequest.getBucketname() == null || ks3ClientConfiguration.getDomainMode().booleanValue()) {
            ks3HttpRequest.setEndpoint(str);
        } else {
            ks3HttpRequest.setEndpoint(String.valueOf(ks3HttpRequest.getBucketname()) + InstructionFileId.DOT + str);
        }
        if (bool.booleanValue()) {
            if (authListener != null) {
                ks3HttpRequest.setAuthListener(authListener);
                setUpRequsetInBackground(ks3HttpRequest, new Ks3AuthHandler() { // from class: com.ksyun.ks3.services.Ks3HttpExector.1
                    @Override // com.ksyun.ks3.services.Ks3AuthHandler
                    public void onSuccess(AuthEvent authEvent) {
                        Ks3HttpExector.this.doRequset(ks3HttpRequest, context, asyncHttpResponseHandler);
                    }

                    @Override // com.ksyun.ks3.services.Ks3AuthHandler
                    public void onFailure(AuthEvent authEvent) {
                        asyncHttpResponseHandler.onFailure(0, (Header[]) null, (byte[]) null, new Ks3ClientException(authEvent.getContent()));
                    }
                }, asyncHttpResponseHandler);
                return;
            }
            try {
                ks3HttpRequest.completeRequset(null, asyncHttpResponseHandler);
                doRequset(ks3HttpRequest, context, asyncHttpResponseHandler);
                return;
            } catch (Ks3ClientException e) {
                asyncHttpResponseHandler.onFailure(0, (Header[]) null, (byte[]) null, e);
                return;
            }
        }
        if (authListener != null) {
            ks3HttpRequest.setAuthListener(authListener);
            Ks3AuthHandler ks3AuthHandler = new Ks3AuthHandler() { // from class: com.ksyun.ks3.services.Ks3HttpExector.2
                @Override // com.ksyun.ks3.services.Ks3AuthHandler
                public void onSuccess(AuthEvent authEvent) {
                    Ks3HttpExector.this.doRequset(ks3HttpRequest, context, asyncHttpResponseHandler);
                }

                @Override // com.ksyun.ks3.services.Ks3AuthHandler
                public void onFailure(AuthEvent authEvent) {
                    asyncHttpResponseHandler.onFailure(0, (Header[]) null, (byte[]) null, new Ks3ClientException(authEvent.getContent()));
                }
            };
            try {
                ks3HttpRequest.completeRequset(ks3AuthHandler, asyncHttpResponseHandler);
                return;
            } catch (Ks3ClientException e2) {
                ks3AuthHandler.isNeedCalculateAuth = false;
                asyncHttpResponseHandler.onFailure(0, (Header[]) null, (byte[]) null, e2);
                return;
            }
        }
        try {
            ks3HttpRequest.completeRequset(null, asyncHttpResponseHandler);
            doRequset(ks3HttpRequest, context, asyncHttpResponseHandler);
        } catch (Ks3ClientException e3) {
            asyncHttpResponseHandler.onFailure(0, (Header[]) null, (byte[]) null, e3);
        }
    }

    protected void doRequset(Ks3HttpRequest ks3HttpRequest, Context context, AsyncHttpResponseHandler asyncHttpResponseHandler) {
        RequestHandle requestHandlePost;
        LogShow(ks3HttpRequest);
        Log.d(Constants.LOG_TAG, "requset url = " + ks3HttpRequest.getUrl());
        int i = $SWITCH_TABLE$com$ksyun$ks3$model$HttpMethod()[ks3HttpRequest.getHttpMethod().ordinal()];
        if (i == 1) {
            requestHandlePost = this.client.get(context, ks3HttpRequest.getAsyncHttpRequestParam().getUrl(), ks3HttpRequest.getAsyncHttpRequestParam().getHeader(), (RequestParams) null, asyncHttpResponseHandler);
        } else if (i == 2) {
            requestHandlePost = this.client.post(context, ks3HttpRequest.getAsyncHttpRequestParam().getUrl(), ks3HttpRequest.getAsyncHttpRequestParam().getHeader(), ks3HttpRequest.getEntity(), ks3HttpRequest.getContentType(), asyncHttpResponseHandler);
        } else if (i == 3) {
            requestHandlePost = this.client.put(context, ks3HttpRequest.getAsyncHttpRequestParam().getUrl(), ks3HttpRequest.getAsyncHttpRequestParam().getHeader(), ks3HttpRequest.getEntity(), ks3HttpRequest.getContentType(), asyncHttpResponseHandler);
        } else if (i == 4) {
            requestHandlePost = this.client.delete(context, ks3HttpRequest.getAsyncHttpRequestParam().getUrl(), ks3HttpRequest.getAsyncHttpRequestParam().getHeader(), asyncHttpResponseHandler);
        } else if (i == 5) {
            requestHandlePost = this.client.head(context, ks3HttpRequest.getAsyncHttpRequestParam().getUrl(), ks3HttpRequest.getAsyncHttpRequestParam().getHeader(), (RequestParams) null, asyncHttpResponseHandler);
        } else {
            Log.e(Constants.LOG_TAG, "unsupport http method ! ");
            requestHandlePost = null;
        }
        ks3HttpRequest.setRequestHandler(requestHandlePost);
    }

    private void setUpRequsetInBackground(final Ks3HttpRequest ks3HttpRequest, final Ks3AuthHandler ks3AuthHandler, final AsyncHttpResponseHandler asyncHttpResponseHandler) {
        new Thread(new Runnable() { // from class: com.ksyun.ks3.services.Ks3HttpExector.3
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ks3HttpRequest.completeRequset(ks3AuthHandler, asyncHttpResponseHandler);
                } catch (Ks3ClientException e) {
                    ks3AuthHandler.isNeedCalculateAuth = false;
                    asyncHttpResponseHandler.onFailure(0, (Header[]) null, (byte[]) null, e);
                }
            }
        }).start();
    }

    private void LogShow(Ks3HttpRequest ks3HttpRequest) {
        ks3HttpRequest.getAsyncHttpRequestParam().getUrl();
        ks3HttpRequest.getAsyncHttpRequestParam().getHeader();
        ks3HttpRequest.getAsyncHttpRequestParam().getParams();
        StringBuffer stringBuffer = new StringBuffer();
        stringBuffer.append("**url** " + ks3HttpRequest.getAsyncHttpRequestParam().getUrl()).append("\n**heads**\n");
        for (int i = 0; i < ks3HttpRequest.getAsyncHttpRequestParam().getHeader().length; i++) {
            stringBuffer.append(ks3HttpRequest.getAsyncHttpRequestParam().getHeader()[i].getName()).append("=>").append(ks3HttpRequest.getAsyncHttpRequestParam().getHeader()[i].getValue()).append("\n");
        }
        Log.e(Constants.LOG_TAG, stringBuffer.toString());
    }

    public void cancel(Context context) {
        this.client.cancelRequests(context, true);
    }

    public void pause(Context context) {
        this.client.cancelRequests(context, true);
    }
}
