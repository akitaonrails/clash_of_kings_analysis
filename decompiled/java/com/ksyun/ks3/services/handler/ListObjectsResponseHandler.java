package com.ksyun.ks3.services.handler;

import com.amazon.identity.auth.map.device.token.MAPCookie;
import com.elex.chatservice.model.db.DBDefinition;
import com.ksyun.ks3.exception.Ks3Error;
import com.ksyun.ks3.model.Ks3ObjectSummary;
import com.ksyun.ks3.model.ObjectListing;
import com.ksyun.ks3.model.Owner;
import com.ksyun.ks3.util.DateUtil;
import com.ksyun.ks3.util.StringUtils;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.ArrayList;
import org.apache.http.Header;
import org.xmlpull.v1.XmlPullParser;
import org.xmlpull.v1.XmlPullParserException;
import org.xmlpull.v1.XmlPullParserFactory;

/* JADX INFO: loaded from: classes5.dex */
public abstract class ListObjectsResponseHandler extends Ks3HttpResponceHandler {
    private boolean isCommonPrefixes = false;

    public final void onCancel() {
    }

    public abstract void onFailure(int i, Ks3Error ks3Error, Header[] headerArr, String str, Throwable th);

    public final void onFinish() {
    }

    public final void onProgress(int i, int i2) {
    }

    public final void onStart() {
    }

    public abstract void onSuccess(int i, Header[] headerArr, ObjectListing objectListing);

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onSuccess(int i, Header[] headerArr, byte[] bArr) {
        onSuccess(i, headerArr, parseXml(headerArr, bArr));
    }

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onFailure(int i, Header[] headerArr, byte[] bArr, Throwable th) {
        onFailure(i, new Ks3Error(i, bArr, th), headerArr, bArr == null ? "" : new String(bArr), th);
    }

    private ObjectListing parseXml(Header[] headerArr, byte[] bArr) {
        ObjectListing objectListing = null;
        try {
            XmlPullParser xmlPullParserNewPullParser = XmlPullParserFactory.newInstance().newPullParser();
            xmlPullParserNewPullParser.setInput(new ByteArrayInputStream(bArr), "UTF-8");
            Ks3ObjectSummary ks3ObjectSummary = null;
            Owner owner = null;
            ArrayList arrayList = null;
            ArrayList arrayList2 = null;
            for (int eventType = xmlPullParserNewPullParser.getEventType(); 1 != eventType; eventType = xmlPullParserNewPullParser.next()) {
                String name = xmlPullParserNewPullParser.getName();
                if (eventType == 0) {
                    ObjectListing objectListing2 = new ObjectListing();
                    try {
                        ArrayList arrayList3 = new ArrayList();
                        arrayList = new ArrayList();
                        arrayList2 = arrayList3;
                        objectListing = objectListing2;
                    } catch (IOException e) {
                        e = e;
                        objectListing = objectListing2;
                        e.printStackTrace();
                        return objectListing;
                    } catch (XmlPullParserException e2) {
                        e = e2;
                        objectListing = objectListing2;
                        e.printStackTrace();
                        return objectListing;
                    } catch (Exception e3) {
                        e = e3;
                        objectListing = objectListing2;
                        e.printStackTrace();
                        return objectListing;
                    }
                } else if (eventType == 2) {
                    "ListBucketResult".equalsIgnoreCase(name);
                    if (MAPCookie.KEY_NAME.equalsIgnoreCase(name)) {
                        objectListing.setBucketName(xmlPullParserNewPullParser.nextText());
                    }
                    if ("Prefix".equalsIgnoreCase(name)) {
                        if (this.isCommonPrefixes) {
                            arrayList.add(xmlPullParserNewPullParser.nextText());
                        } else {
                            objectListing.setPrefix(xmlPullParserNewPullParser.nextText());
                        }
                    }
                    if ("Marker".equalsIgnoreCase(name)) {
                        objectListing.setMarker(xmlPullParserNewPullParser.nextText());
                    }
                    if ("MaxKeys".equalsIgnoreCase(name)) {
                        objectListing.setMaxKeys(Integer.valueOf(xmlPullParserNewPullParser.nextText()).intValue());
                    }
                    if ("NextMarker".equalsIgnoreCase(name)) {
                        objectListing.setNextMarker(xmlPullParserNewPullParser.nextText());
                    }
                    if ("Delimiter".equalsIgnoreCase(name)) {
                        objectListing.setDelimiter(xmlPullParserNewPullParser.nextText());
                    }
                    if ("IsTruncated".equalsIgnoreCase(name)) {
                        objectListing.setTruncated(Boolean.valueOf(xmlPullParserNewPullParser.nextText()).booleanValue());
                    }
                    if (DBDefinition.MAIL_CONTENTS.equalsIgnoreCase(name)) {
                        ks3ObjectSummary = new Ks3ObjectSummary();
                    }
                    if ("Key".equalsIgnoreCase(name)) {
                        ks3ObjectSummary.setKey(xmlPullParserNewPullParser.nextText());
                    }
                    if ("ETag".equalsIgnoreCase(name)) {
                        ks3ObjectSummary.setETag(xmlPullParserNewPullParser.nextText());
                    }
                    if ("Size".equalsIgnoreCase(name)) {
                        ks3ObjectSummary.setSize(Long.valueOf(xmlPullParserNewPullParser.nextText()).longValue());
                    }
                    if ("Owner".equalsIgnoreCase(name)) {
                        owner = new Owner();
                    }
                    if (DBDefinition.MAIL_ID.equalsIgnoreCase(name)) {
                        owner.setId(xmlPullParserNewPullParser.nextText());
                    }
                    if ("DisplayName".equalsIgnoreCase(name)) {
                        owner.setDisplayName(xmlPullParserNewPullParser.nextText());
                    }
                    if ("StorageClass".equalsIgnoreCase(name)) {
                        ks3ObjectSummary.setStorageClass(xmlPullParserNewPullParser.nextText());
                    }
                    if ("LastModified".equalsIgnoreCase(name)) {
                        String strNextText = xmlPullParserNewPullParser.nextText();
                        if (!StringUtils.isBlank(strNextText)) {
                            ks3ObjectSummary.setLastModified(DateUtil.ConverToDate(strNextText));
                        }
                    }
                    if ("CommonPrefixes".equalsIgnoreCase(name)) {
                        this.isCommonPrefixes = true;
                    }
                } else if (eventType == 3) {
                    if (DBDefinition.MAIL_CONTENTS.equalsIgnoreCase(name)) {
                        arrayList2.add(ks3ObjectSummary);
                    }
                    if ("Owner".equalsIgnoreCase(name)) {
                        ks3ObjectSummary.setOwner(owner);
                    }
                    if ("CommonPrefixes".equalsIgnoreCase(name)) {
                        objectListing.setCommonPrefixes(arrayList);
                    }
                    if ("ListBucketResult".equalsIgnoreCase(name)) {
                        objectListing.setObjectSummaries(arrayList2);
                    }
                }
            }
        } catch (IOException e4) {
            e = e4;
        } catch (XmlPullParserException e5) {
            e = e5;
        } catch (Exception e6) {
            e = e6;
        }
        return objectListing;
    }
}
