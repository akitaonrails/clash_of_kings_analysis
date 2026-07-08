package com.ksyun.ks3.services.request;

import android.content.Context;
import android.text.TextUtils;
import android.util.Log;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.ksyun.ks3.auth.AuthEvent;
import com.ksyun.ks3.auth.AuthEventCode;
import com.ksyun.ks3.auth.AuthUtils;
import com.ksyun.ks3.auth.DefaultSigner;
import com.ksyun.ks3.auth.RepeatableInputStreamRequestEntity;
import com.ksyun.ks3.exception.Ks3ClientException;
import com.ksyun.ks3.model.AsyncHttpRequsetParam;
import com.ksyun.ks3.model.HttpHeaders;
import com.ksyun.ks3.model.HttpMethod;
import com.ksyun.ks3.model.acl.Authorization;
import com.ksyun.ks3.model.transfer.MD5DigestCalculatingInputStream;
import com.ksyun.ks3.model.transfer.RequestProgressListener;
import com.ksyun.ks3.services.AuthListener;
import com.ksyun.ks3.services.Ks3AuthHandler;
import com.ksyun.ks3.util.ByteUtil;
import com.ksyun.ks3.util.Constants;
import com.ksyun.ks3.util.DateUtil;
import com.ksyun.ks3.util.RequestUtils;
import com.ksyun.ks3.util.StringUtils;
import com.loopj.android.http.AsyncHttpResponseHandler;
import com.loopj.android.http.RequestHandle;
import java.io.IOException;
import java.io.InputStream;
import java.io.Serializable;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.apache.http.HttpEntity;
import org.apache.http.entity.BufferedHttpEntity;
import org.apache.http.entity.StringEntity;
import org.apache.http.protocol.HTTP;
import org.slf4j.Marker;

/* JADX INFO: loaded from: classes5.dex */
public abstract class Ks3HttpRequest implements Serializable {
    private static final Pattern ENCODED_CHARACTERS_PATTERN = Pattern.compile(Pattern.quote(Marker.ANY_NON_NULL_MARKER) + AESEncryptionHelper.SEPARATOR + Pattern.quote(Marker.ANY_MARKER) + AESEncryptionHelper.SEPARATOR + Pattern.quote("%7E") + AESEncryptionHelper.SEPARATOR);
    private static final long serialVersionUID = -5871616471337887313L;
    private AsyncHttpRequsetParam asyncHttpRequestParam;
    private AuthListener authListener;
    private Authorization authorization;
    private String authorizationStr;
    private String bucketname;
    private Context context;
    private HttpEntity entity;
    private RequestHandle handler;
    private HttpMethod httpMethod;
    private String objectkey;
    private RequestProgressListener progressListener;
    private InputStream requestBody;
    private String url;
    private String paramsToSign = "";
    private Map<String, String> header = new HashMap();
    private Map<String, String> params = new HashMap();

    protected abstract void setupRequest() throws Ks3ClientException;

    protected abstract void validateParams() throws Ks3ClientException;

    public String getUrl() {
        return this.url;
    }

    public void setUrl(String str) {
        this.url = str;
    }

    public void setBucketname(String str) {
        this.bucketname = str;
    }

    public String getBucketname() {
        return this.bucketname;
    }

    public HttpEntity getEntity() {
        return this.entity;
    }

    public void setEntity(HttpEntity httpEntity) {
        this.entity = httpEntity;
    }

    public String getEndpoint() {
        return this.header.get(HttpHeaders.Host.toString());
    }

    public void setEndpoint(String str) {
        addHeader(HttpHeaders.Host.toString(), str);
    }

    public void setObjectkey(String str) {
        this.objectkey = str;
    }

    public String getObjectkey() {
        return this.objectkey;
    }

    public void setAuthorization(Authorization authorization) {
        this.authorization = authorization;
    }

    public Authorization getAuthorization() {
        return this.authorization;
    }

    public InputStream getRequestBody() {
        return this.requestBody;
    }

    public void setRequestBody(InputStream inputStream) {
        this.requestBody = inputStream;
    }

    public void addHeader(String str, String str2) {
        this.header.put(str, str2);
    }

    protected void addHeader(HttpHeaders httpHeaders, String str) {
        addHeader(httpHeaders.toString(), str);
    }

    public void setHeader(Map<String, String> map) {
        this.header = map;
    }

    public Map<String, String> getHeader() {
        return this.header;
    }

    protected void setParamsToSign(String str) {
        this.paramsToSign = str;
    }

    public String getParamsToSign() {
        return this.paramsToSign;
    }

    protected void addParams(String str, String str2) {
        this.params.put(str, str2);
    }

    public void setParams(Map<String, String> map) {
        this.params = map;
    }

    public Map<String, String> getParams() {
        return this.params;
    }

    public void setHttpMethod(HttpMethod httpMethod) {
        this.httpMethod = httpMethod;
    }

    public HttpMethod getHttpMethod() {
        return this.httpMethod;
    }

    protected void setContentMD5(String str) {
        addHeader(HttpHeaders.ContentMD5.toString(), str);
    }

    public String getContentMD5() {
        return this.header.get(HttpHeaders.ContentMD5.toString());
    }

    protected void setContentType(String str) {
        this.header.put(HttpHeaders.ContentType.toString(), str);
    }

    public String getContentType() {
        return this.header.get(HttpHeaders.ContentType.toString());
    }

    public String getDate() {
        String str = this.header.get(HttpHeaders.Date.toString());
        if (TextUtils.isEmpty(str)) {
            return null;
        }
        return str;
    }

    protected void setDate(String str) {
        addHeader(HttpHeaders.Date.toString(), str);
    }

    public Context getContext() {
        return this.context;
    }

    public void setContext(Context context) {
        this.context = context;
    }

    public AsyncHttpRequsetParam getAsyncHttpRequestParam() {
        return this.asyncHttpRequestParam;
    }

    public void setAsyncHttpRequestParam(AsyncHttpRequsetParam asyncHttpRequsetParam) {
        this.asyncHttpRequestParam = asyncHttpRequsetParam;
    }

    public void completeRequset(Ks3AuthHandler ks3AuthHandler, AsyncHttpResponseHandler asyncHttpResponseHandler) throws Ks3ClientException {
        validateParams();
        setupRequestDefault();
        setupRequest();
        if (asyncHttpResponseHandler instanceof RequestProgressListener) {
            this.progressListener = (RequestProgressListener) asyncHttpResponseHandler;
        }
        this.asyncHttpRequestParam = finishHttpRequest(ks3AuthHandler);
        if (this.authListener != null && ks3AuthHandler.isNeedCalculateAuth) {
            if (!TextUtils.isEmpty(this.authorizationStr)) {
                AuthEvent authEvent = new AuthEvent();
                authEvent.setCode(AuthEventCode.Success);
                authEvent.setContent(this.authorizationStr);
                Log.d(Constants.LOG_TAG, "retrieve auth string success :" + this.authorizationStr);
                Log.d(Constants.LOG_TAG, "make requset complete");
                ks3AuthHandler.onSuccess(authEvent);
            } else {
                AuthEvent authEvent2 = new AuthEvent();
                authEvent2.setCode(AuthEventCode.Failure);
                authEvent2.setContent("failure reason : authorizaion is not correct :" + this.authorizationStr);
                Log.d(Constants.LOG_TAG, "make requset failed");
                ks3AuthHandler.onFailure(authEvent2);
            }
        }
        Log.d(Constants.LOG_TAG, "make requset complete");
    }

    private void setupRequestDefault() {
        String string = getEndpoint().toString();
        this.url = string;
        if (string.startsWith("http://") || this.url.startsWith("https://")) {
            this.url = this.url.replace("http://", "").replace("https://", "");
        }
        this.httpMethod = HttpMethod.POST;
        setContentMD5("");
        addHeader(HttpHeaders.UserAgent, Constants.KS3_SDK_USER_AGENT);
        setContentType(HTTP.PLAIN_TEXT_TYPE);
        setDate(DateUtil.GetUTCTime());
    }

    private AsyncHttpRequsetParam finishHttpRequest(Ks3AuthHandler ks3AuthHandler) throws Ks3ClientException {
        if ((this instanceof MD5CalculateAble) && getRequestBody() != null && !(getRequestBody() instanceof MD5DigestCalculatingInputStream)) {
            setRequestBody(new MD5DigestCalculatingInputStream(getRequestBody()));
        }
        String strEncodeParams = encodeParams();
        String string = new StringBuffer("http://").append(this.url).append("/").append(StringUtils.isBlank(this.objectkey) ? "" : URLEncoder.encode(this.objectkey)).toString();
        this.url = string;
        this.url = urlEncode(string);
        if (!TextUtils.isEmpty(strEncodeParams)) {
            this.url = String.valueOf(this.url) + "?" + strEncodeParams;
        }
        setUrl(this.url);
        if (getHttpMethod() == HttpMethod.POST) {
            if (this.requestBody == null && this.params != null) {
                try {
                    setEntity(new StringEntity(strEncodeParams));
                } catch (UnsupportedEncodingException e) {
                    throw new Ks3ClientException("Unable to create HTTP entity:" + e, e);
                }
            } else {
                try {
                    setEntity(new BufferedHttpEntity(new RepeatableInputStreamRequestEntity(this.requestBody, getHeader().get(HttpHeaders.ContentLength.toString()))));
                } catch (IOException e2) {
                    e2.printStackTrace();
                    throw new Ks3ClientException("init http request error(" + e2 + ")", e2);
                }
            }
        } else if (getHttpMethod() != HttpMethod.GET) {
            if (getHttpMethod() == HttpMethod.PUT) {
                if (this.requestBody != null) {
                    String str = getHeader().get(HttpHeaders.ContentLength.toString());
                    if (str == null) {
                        throw new Ks3ClientException("content-length can not be null when put request");
                    }
                    RepeatableInputStreamRequestEntity repeatableInputStreamRequestEntity = new RepeatableInputStreamRequestEntity(this.requestBody, str);
                    repeatableInputStreamRequestEntity.setProgressLisener(this.progressListener);
                    setEntity(repeatableInputStreamRequestEntity);
                }
            } else if (getHttpMethod() != HttpMethod.DELETE && getHttpMethod() != HttpMethod.HEAD) {
                throw new Ks3ClientException("Unknow http method : " + getHttpMethod());
            }
        }
        if (!StringUtils.isBlank(this.header.get(HttpHeaders.ContentLength.toString()))) {
            this.header.remove(HttpHeaders.ContentLength.toString());
        }
        if (this.authListener != null) {
            StringBuffer stringBuffer = new StringBuffer();
            stringBuffer.append(getHttpMethod().toString()).append("\n");
            stringBuffer.append(getContentMD5()).append("\n");
            stringBuffer.append(getContentType()).append("\n");
            stringBuffer.append(getDate()).append("\n");
            stringBuffer.append(AuthUtils.CanonicalizedKSSHeaders(this));
            stringBuffer.append(AuthUtils.CanonicalizedKSSResource(this));
            Log.i(Constants.LOG_TAG, "the correct StringToSign should be :" + stringBuffer.toString());
            if (this.authorization != null) {
                Log.i(Constants.LOG_TAG, "the correct auth string should be " + new DefaultSigner().calculate(this.authorization, this).trim());
            }
            this.authorizationStr = this.authListener.onCalculateAuth(getHttpMethod().toString(), getContentType(), getDate(), getContentMD5(), AuthUtils.CanonicalizedKSSResource(this), AuthUtils.CanonicalizedKSSHeaders(this));
            Log.i(Constants.LOG_TAG, "app server return auth string is  :" + this.authorizationStr.trim());
            addHeader(HttpHeaders.Authorization.toString(), this.authorizationStr.trim());
        } else {
            addHeader(HttpHeaders.Authorization.toString(), new DefaultSigner().calculate(this.authorization, this).trim());
        }
        if (this.entity != null) {
            return new AsyncHttpRequsetParam(this.url, getContentType(), this.header, this.params, this.entity);
        }
        return new AsyncHttpRequsetParam(this.url, this.header, this.params);
    }

    private String encodeParams() {
        ArrayList<Map.Entry> arrayList = new ArrayList(this.params.entrySet());
        Collections.sort(arrayList, new Comparator<Map.Entry<String, String>>() { // from class: com.ksyun.ks3.services.request.Ks3HttpRequest.1
            @Override // java.util.Comparator
            public int compare(Map.Entry<String, String> entry, Map.Entry<String, String> entry2) {
                return ByteUtil.compareTo(entry.getKey().toString().getBytes(), entry2.getKey().toString().getBytes());
            }
        });
        ArrayList arrayList2 = new ArrayList();
        ArrayList arrayList3 = new ArrayList();
        for (Map.Entry entry : arrayList) {
            String strReplace = ((String) entry.getKey()).replace(String.valueOf((char) 8203), "");
            String strEncode = !StringUtils.isBlank((String) entry.getValue()) ? URLEncoder.encode((String) entry.getValue()) : null;
            if (RequestUtils.subResource.contains(entry.getKey())) {
                if (strEncode == null || strEncode.equals("")) {
                    arrayList2.add(strReplace);
                } else {
                    arrayList2.add(String.valueOf(strReplace) + "=" + strEncode);
                }
            }
            if (strEncode != null && !strEncode.equals("")) {
                arrayList3.add(String.valueOf(strReplace) + "=" + strEncode);
            } else if (RequestUtils.subResource.contains(strReplace)) {
                arrayList3.add(strReplace);
            }
        }
        String strJoin = TextUtils.join("&", arrayList3.toArray());
        setParamsToSign(TextUtils.join("&", arrayList2.toArray()));
        return strJoin;
    }

    public AuthListener getAuthListener() {
        return this.authListener;
    }

    public void setAuthListener(AuthListener authListener) {
        this.authListener = authListener;
    }

    public void setRequestHandler(RequestHandle requestHandle) {
        if (this.handler != null) {
            Log.e(Constants.LOG_TAG, "method : setRequestHandler , is an internal method, and the handler is already set up , ingnore ! ");
        } else {
            this.handler = requestHandle;
        }
    }

    public boolean abort() {
        RequestHandle requestHandle = this.handler;
        if (requestHandle != null) {
            return requestHandle.cancel(true);
        }
        Log.e(Constants.LOG_TAG, "the request is on RUNNING status , or the request is on sync mode , igonre abort request ! ");
        return false;
    }

    public static String urlEncode(String str) {
        if (str == null) {
            return "";
        }
        Matcher matcher = ENCODED_CHARACTERS_PATTERN.matcher(str);
        StringBuffer stringBuffer = new StringBuffer(str.length());
        while (matcher.find()) {
            String strGroup = matcher.group(0);
            if (Marker.ANY_NON_NULL_MARKER.equals(strGroup)) {
                strGroup = "%20";
            } else if (Marker.ANY_MARKER.equals(strGroup)) {
                strGroup = "%2A";
            } else if ("%7E".equals(strGroup)) {
                strGroup = "~";
            }
            matcher.appendReplacement(stringBuffer, strGroup);
        }
        matcher.appendTail(stringBuffer);
        return stringBuffer.toString();
    }
}
