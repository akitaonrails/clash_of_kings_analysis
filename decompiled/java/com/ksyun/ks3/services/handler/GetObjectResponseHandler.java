package com.ksyun.ks3.services.handler;

import com.ksyun.ks3.asynchttpclient.FileAsyncHttpResponseHandler;
import com.ksyun.ks3.exception.Ks3Error;
import com.ksyun.ks3.model.HttpHeaders;
import com.ksyun.ks3.model.ObjectMetadata;
import com.ksyun.ks3.model.result.GetObjectResult;
import com.ksyun.ks3.util.Md5Utils;
import java.io.File;
import net.sf.json.util.JSONUtils;
import org.apache.http.Header;

/* JADX INFO: loaded from: classes5.dex */
public abstract class GetObjectResponseHandler extends FileAsyncHttpResponseHandler {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private String mBucketName;
    private String mObjectKey;

    public abstract void onTaskCancel();

    public abstract void onTaskFailure(int i, Ks3Error ks3Error, Header[] headerArr, Throwable th, File file);

    public abstract void onTaskFinish();

    public abstract void onTaskProgress(double d);

    public abstract void onTaskStart();

    public abstract void onTaskSuccess(int i, Header[] headerArr, GetObjectResult getObjectResult);

    public GetObjectResponseHandler(File file, boolean z) {
        super(file, z);
    }

    public GetObjectResponseHandler(File file, String str, String str2) {
        this(file, false);
        this.mBucketName = str;
        this.mObjectKey = str2;
    }

    @Override // com.ksyun.ks3.asynchttpclient.FileAsyncHttpResponseHandler
    public final void onFailure(int i, Header[] headerArr, Throwable th, byte[] bArr, File file) {
        onTaskFailure(i, new Ks3Error(i, bArr, th), headerArr, th, file);
    }

    @Override // com.ksyun.ks3.asynchttpclient.FileAsyncHttpResponseHandler
    public final void onSuccess(int i, Header[] headerArr, File file) {
        onTaskSuccess(i, headerArr, parse(i, headerArr, file));
    }

    public final void onProgress(int i, int i2) {
        double d = i2 > 0 ? ((((double) i) * 1.0d) / ((double) i2)) * 100.0d : -1.0d;
        Double.valueOf(d).getClass();
        onTaskProgress(d);
    }

    public final void onStart() {
        onTaskStart();
    }

    public final void onFinish() {
        onTaskFinish();
    }

    public final void onCancel() {
        onTaskCancel();
    }

    @Override // com.ksyun.ks3.asynchttpclient.FileAsyncHttpResponseHandler
    public final boolean deleteTargetFile() {
        return getTargetFile() != null && getTargetFile().delete();
    }

    @Override // com.ksyun.ks3.asynchttpclient.FileAsyncHttpResponseHandler
    protected final File getTargetFile() {
        return this.mFile;
    }

    private GetObjectResult parse(int i, Header[] headerArr, File file) {
        GetObjectResult getObjectResult = new GetObjectResult();
        ObjectMetadata objectMetadata = new ObjectMetadata();
        getObjectResult.getObject().setBucketName(this.mBucketName);
        getObjectResult.getObject().setKey(this.mObjectKey);
        if (i == 200 || i == 206) {
            getObjectResult.getObject().setFile(file);
            for (int i2 = 0; i2 < headerArr.length; i2++) {
                String name = headerArr[i2].getName();
                String value = headerArr[i2].getValue();
                if (HttpHeaders.XKssWebsiteRedirectLocation.toString().equalsIgnoreCase(name)) {
                    getObjectResult.getObject().setRedirectLocation(value);
                } else if (name.startsWith(ObjectMetadata.userMetaPrefix)) {
                    objectMetadata.addOrEditUserMeta(headerArr[i2].getName(), value);
                } else if (name.equalsIgnoreCase(HttpHeaders.LastModified.toString())) {
                    objectMetadata.addOrEditMeta(ObjectMetadata.Meta.LastModified, value);
                } else if (name.equalsIgnoreCase(HttpHeaders.ETag.toString())) {
                    objectMetadata.addOrEditMeta(ObjectMetadata.Meta.Etag, value.replace(JSONUtils.DOUBLE_QUOTE, ""));
                    objectMetadata.addOrEditMeta(ObjectMetadata.Meta.ContentMD5, Md5Utils.ETag2MD5(value));
                } else if (name.equalsIgnoreCase(ObjectMetadata.Meta.CacheControl.toString())) {
                    objectMetadata.addOrEditMeta(ObjectMetadata.Meta.CacheControl, value);
                } else if (name.equalsIgnoreCase(ObjectMetadata.Meta.ContentDisposition.toString())) {
                    objectMetadata.addOrEditMeta(ObjectMetadata.Meta.ContentDisposition, value);
                } else if (name.equalsIgnoreCase(ObjectMetadata.Meta.ContentEncoding.toString())) {
                    objectMetadata.addOrEditMeta(ObjectMetadata.Meta.ContentEncoding, value);
                } else if (name.equalsIgnoreCase(ObjectMetadata.Meta.ContentLength.toString())) {
                    objectMetadata.addOrEditMeta(ObjectMetadata.Meta.ContentLength, value);
                } else if (name.equalsIgnoreCase(ObjectMetadata.Meta.ContentType.toString())) {
                    objectMetadata.addOrEditMeta(ObjectMetadata.Meta.ContentType, value);
                } else if (name.equalsIgnoreCase(ObjectMetadata.Meta.Expires.toString())) {
                    objectMetadata.setExpires(value);
                }
            }
            getObjectResult.getObject().setObjectMetadata(objectMetadata);
        } else if (i == 304) {
            getObjectResult.setIfModified(false);
        } else if (i == 412) {
            getObjectResult.setIfPreconditionSuccess(false);
        }
        return getObjectResult;
    }
}
