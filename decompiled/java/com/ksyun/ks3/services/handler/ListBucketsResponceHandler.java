package com.ksyun.ks3.services.handler;

import com.amazon.identity.auth.map.device.token.MAPCookie;
import com.elex.chatservice.model.db.DBDefinition;
import com.ksyun.ks3.exception.Ks3Error;
import com.ksyun.ks3.model.Bucket;
import com.ksyun.ks3.model.Owner;
import com.ksyun.ks3.util.DateUtil;
import com.ksyun.ks3.util.StringUtils;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.ArrayList;
import org.apache.http.Header;
import org.apache.http.impl.cookie.DateParseException;
import org.xmlpull.v1.XmlPullParser;
import org.xmlpull.v1.XmlPullParserException;
import org.xmlpull.v1.XmlPullParserFactory;

/* JADX INFO: loaded from: classes5.dex */
public abstract class ListBucketsResponceHandler extends Ks3HttpResponceHandler {
    private Bucket bucket;
    private Owner owner;
    private ArrayList<Bucket> result;

    public final void onCancel() {
    }

    public abstract void onFailure(int i, Ks3Error ks3Error, Header[] headerArr, String str, Throwable th);

    public final void onFinish() {
    }

    public final void onProgress(int i, int i2) {
    }

    public final void onStart() {
    }

    public abstract void onSuccess(int i, Header[] headerArr, ArrayList<Bucket> arrayList);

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

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onSuccess(int i, Header[] headerArr, byte[] bArr) {
        onSuccess(i, headerArr, parseXml(headerArr, bArr));
    }

    private ArrayList<Bucket> parseXml(Header[] headerArr, byte[] bArr) {
        try {
            XmlPullParser xmlPullParserNewPullParser = XmlPullParserFactory.newInstance().newPullParser();
            xmlPullParserNewPullParser.setInput(new ByteArrayInputStream(bArr), "UTF-8");
            for (int eventType = xmlPullParserNewPullParser.getEventType(); 1 != eventType; eventType = xmlPullParserNewPullParser.next()) {
                String name = xmlPullParserNewPullParser.getName();
                if (eventType == 0) {
                    this.result = new ArrayList<>();
                } else if (eventType == 2) {
                    if (name.equalsIgnoreCase("Owner")) {
                        this.owner = new Owner();
                    }
                    if (name.equalsIgnoreCase(DBDefinition.MAIL_ID)) {
                        this.owner.setId(xmlPullParserNewPullParser.nextText());
                    }
                    if (name.equalsIgnoreCase("DisplayName")) {
                        this.owner.setDisplayName(xmlPullParserNewPullParser.nextText());
                    }
                    if (name.equalsIgnoreCase("Bucket")) {
                        this.bucket = new Bucket();
                    }
                    if (name.equalsIgnoreCase(MAPCookie.KEY_NAME)) {
                        this.bucket.setName(xmlPullParserNewPullParser.nextText());
                    }
                    if (name.equalsIgnoreCase("CreationDate")) {
                        String strNextText = xmlPullParserNewPullParser.nextText();
                        if (!StringUtils.isBlank(strNextText)) {
                            this.bucket.setCreationDate(DateUtil.ConverToDate(strNextText));
                        }
                    }
                } else if (eventType == 3 && name.equalsIgnoreCase("Bucket")) {
                    this.bucket.setOwner(this.owner);
                    this.result.add(this.bucket);
                }
            }
        } catch (IOException e) {
            e.printStackTrace();
        } catch (DateParseException e2) {
            e2.printStackTrace();
        } catch (XmlPullParserException e3) {
            e3.printStackTrace();
        } catch (Exception e4) {
            e4.printStackTrace();
        }
        return this.result;
    }
}
