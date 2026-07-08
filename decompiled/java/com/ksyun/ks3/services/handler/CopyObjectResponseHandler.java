package com.ksyun.ks3.services.handler;

import com.ksyun.ks3.exception.Ks3Error;
import com.ksyun.ks3.model.result.CopyResult;
import com.ksyun.ks3.util.DateUtil;
import com.ksyun.ks3.util.StringUtils;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import org.apache.http.Header;
import org.xmlpull.v1.XmlPullParser;
import org.xmlpull.v1.XmlPullParserException;
import org.xmlpull.v1.XmlPullParserFactory;

/* JADX INFO: loaded from: classes5.dex */
public abstract class CopyObjectResponseHandler extends Ks3HttpResponceHandler {
    public final void onCancel() {
    }

    public abstract void onFailure(int i, Ks3Error ks3Error, Header[] headerArr, String str, Throwable th);

    public final void onFinish() {
    }

    public final void onProgress(int i, int i2) {
    }

    public final void onStart() {
    }

    public abstract void onSuccess(int i, Header[] headerArr, CopyResult copyResult);

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onSuccess(int i, Header[] headerArr, byte[] bArr) {
        onSuccess(i, headerArr, parseXml(bArr));
    }

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onFailure(int i, Header[] headerArr, byte[] bArr, Throwable th) {
        String str;
        Ks3Error ks3Error = new Ks3Error(i, bArr, th);
        if (bArr == null) {
            str = "";
        } else {
            str = new String(bArr);
        }
        onFailure(i, ks3Error, headerArr, str, th);
    }

    private CopyResult parseXml(byte[] bArr) {
        CopyResult copyResult = new CopyResult();
        try {
            XmlPullParser xmlPullParserNewPullParser = XmlPullParserFactory.newInstance().newPullParser();
            xmlPullParserNewPullParser.setInput(new ByteArrayInputStream(bArr), "UTF-8");
            for (int eventType = xmlPullParserNewPullParser.getEventType(); 1 != eventType; eventType = xmlPullParserNewPullParser.next()) {
                String name = xmlPullParserNewPullParser.getName();
                if (eventType == 2) {
                    if ("LastModified".equalsIgnoreCase(name)) {
                        String strNextText = xmlPullParserNewPullParser.nextText();
                        if (!StringUtils.isBlank(strNextText)) {
                            copyResult.setLastModified(DateUtil.ConverToDate(strNextText));
                        }
                    }
                    if ("ETag".equalsIgnoreCase(name)) {
                        copyResult.setETag(xmlPullParserNewPullParser.nextText());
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
        return copyResult;
    }
}
