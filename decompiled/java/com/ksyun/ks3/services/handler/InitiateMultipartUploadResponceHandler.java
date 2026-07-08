package com.ksyun.ks3.services.handler;

import com.ksyun.ks3.exception.Ks3Error;
import com.ksyun.ks3.model.result.InitiateMultipartUploadResult;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import org.apache.http.Header;
import org.xmlpull.v1.XmlPullParser;
import org.xmlpull.v1.XmlPullParserException;
import org.xmlpull.v1.XmlPullParserFactory;

/* JADX INFO: loaded from: classes5.dex */
public abstract class InitiateMultipartUploadResponceHandler extends Ks3HttpResponceHandler {
    public final void onCancel() {
    }

    public abstract void onFailure(int i, Ks3Error ks3Error, Header[] headerArr, String str, Throwable th);

    public final void onFinish() {
    }

    public final void onProgress(int i, int i2) {
    }

    public final void onStart() {
    }

    public abstract void onSuccess(int i, Header[] headerArr, InitiateMultipartUploadResult initiateMultipartUploadResult);

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onSuccess(int i, Header[] headerArr, byte[] bArr) {
        onSuccess(i, headerArr, parseXml(headerArr, bArr));
    }

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onFailure(int i, Header[] headerArr, byte[] bArr, Throwable th) {
        onFailure(i, new Ks3Error(i, bArr, th), headerArr, bArr == null ? "" : new String(bArr), th);
    }

    private InitiateMultipartUploadResult parseXml(Header[] headerArr, byte[] bArr) {
        InitiateMultipartUploadResult initiateMultipartUploadResult = null;
        try {
            XmlPullParser xmlPullParserNewPullParser = XmlPullParserFactory.newInstance().newPullParser();
            xmlPullParserNewPullParser.setInput(new ByteArrayInputStream(bArr), "UTF-8");
            for (int eventType = xmlPullParserNewPullParser.getEventType(); 1 != eventType; eventType = xmlPullParserNewPullParser.next()) {
                String name = xmlPullParserNewPullParser.getName();
                if (eventType == 0) {
                    initiateMultipartUploadResult = new InitiateMultipartUploadResult();
                } else if (eventType == 2) {
                    if ("Bucket".equalsIgnoreCase(name)) {
                        initiateMultipartUploadResult.setBucket(xmlPullParserNewPullParser.nextText());
                    }
                    if ("Key".equalsIgnoreCase(name)) {
                        initiateMultipartUploadResult.setKey(xmlPullParserNewPullParser.nextText());
                    }
                    if ("UploadId".equalsIgnoreCase(name)) {
                        initiateMultipartUploadResult.setUploadId(xmlPullParserNewPullParser.nextText());
                    }
                }
            }
        } catch (IOException e) {
            e.printStackTrace();
        } catch (XmlPullParserException e2) {
            e2.printStackTrace();
        } catch (Exception e3) {
            e3.printStackTrace();
        }
        return initiateMultipartUploadResult;
    }
}
