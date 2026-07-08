package com.ksyun.ks3.model;

import com.ksyun.ks3.util.ModelUtil;
import com.loopj.android.http.RequestParams;
import java.util.Map;
import org.apache.http.Header;
import org.apache.http.HttpEntity;

/* JADX INFO: loaded from: classes5.dex */
public class AsyncHttpRequsetParam {
    private String contentType;
    private HttpEntity entity;
    private RequestParams finalParams;
    private Header[] header;
    private String url;

    public AsyncHttpRequsetParam() {
    }

    public AsyncHttpRequsetParam(String str) {
        this.url = str;
    }

    public AsyncHttpRequsetParam(String str, Map<String, String> map, Map<String, String> map2) {
        this.url = str;
        this.header = ModelUtil.convertHeaderArray(map);
        this.finalParams = ModelUtil.convertRequsetParams(map2);
    }

    public AsyncHttpRequsetParam(String str, String str2, Map<String, String> map, Map<String, String> map2, HttpEntity httpEntity) {
        this.url = str;
        this.contentType = str2;
        this.header = ModelUtil.convertHeaderArray(map);
        this.finalParams = ModelUtil.convertRequsetParams(map2);
        this.entity = httpEntity;
    }

    public String getUrl() {
        return this.url;
    }

    public void setUrl(String str) {
        this.url = str;
    }

    public Header[] getHeader() {
        return this.header;
    }

    public void setHeader(Header[] headerArr) {
        this.header = headerArr;
    }

    public RequestParams getParams() {
        return this.finalParams;
    }

    public void setParams(RequestParams requestParams) {
        this.finalParams = requestParams;
    }

    public String getContentType() {
        return this.contentType;
    }

    public void setContentType(String str) {
        this.contentType = str;
    }

    public HttpEntity getEntity() {
        return this.entity;
    }

    public void setEntity(HttpEntity httpEntity) {
        this.entity = httpEntity;
    }
}
