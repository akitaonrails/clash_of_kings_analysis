package com.ksyun.ks3.services.handler;

import com.elex.chatservice.model.db.DBDefinition;
import com.ksyun.ks3.exception.Ks3Error;
import com.ksyun.ks3.model.Owner;
import com.ksyun.ks3.model.Part;
import com.ksyun.ks3.model.result.ListPartsResult;
import com.ksyun.ks3.util.DateUtil;
import com.ksyun.ks3.util.StringUtils;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import org.apache.http.Header;
import org.xmlpull.v1.XmlPullParser;
import org.xmlpull.v1.XmlPullParserException;
import org.xmlpull.v1.XmlPullParserFactory;

/* JADX INFO: loaded from: classes5.dex */
public abstract class ListPartsResponseHandler extends Ks3HttpResponceHandler {
    private static String RESPONSE_TAG_PRIFIX = "ns2:";

    public final void onCancel() {
    }

    public abstract void onFailure(int i, Ks3Error ks3Error, Header[] headerArr, String str, Throwable th);

    public final void onFinish() {
    }

    public final void onProgress(int i, int i2) {
    }

    public final void onStart() {
    }

    public abstract void onSuccess(int i, Header[] headerArr, ListPartsResult listPartsResult);

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onSuccess(int i, Header[] headerArr, byte[] bArr) {
        onSuccess(i, headerArr, parseXml(headerArr, bArr));
    }

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onFailure(int i, Header[] headerArr, byte[] bArr, Throwable th) {
        onFailure(i, new Ks3Error(i, bArr, th), headerArr, bArr == null ? "" : new String(bArr), th);
    }

    private ListPartsResult parseXml(Header[] headerArr, byte[] bArr) {
        ListPartsResult listPartsResult = null;
        try {
            XmlPullParser xmlPullParserNewPullParser = XmlPullParserFactory.newInstance().newPullParser();
            xmlPullParserNewPullParser.setInput(new ByteArrayInputStream(bArr), "UTF-8");
            Owner owner = null;
            Part part = null;
            boolean z = false;
            Owner owner2 = null;
            for (int eventType = xmlPullParserNewPullParser.getEventType(); 1 != eventType; eventType = xmlPullParserNewPullParser.next()) {
                String name = xmlPullParserNewPullParser.getName();
                if (!StringUtils.isBlank(name) && name.startsWith(RESPONSE_TAG_PRIFIX)) {
                    name = name.substring(4);
                }
                if (eventType == 2) {
                    if ("ListPartsResult".equalsIgnoreCase(name)) {
                        listPartsResult = new ListPartsResult();
                    }
                    if ("Bucket".equalsIgnoreCase(name)) {
                        listPartsResult.setBucketname(xmlPullParserNewPullParser.nextText());
                    }
                    if ("Key".equalsIgnoreCase(name)) {
                        listPartsResult.setKey(xmlPullParserNewPullParser.nextText());
                    }
                    if ("UploadId".equalsIgnoreCase(name)) {
                        listPartsResult.setUploadId(xmlPullParserNewPullParser.nextText());
                    }
                    if ("Initiator".equalsIgnoreCase(name)) {
                        owner2 = new Owner();
                    }
                    if ("Owner".equalsIgnoreCase(name)) {
                        owner = new Owner();
                        z = true;
                    }
                    if (DBDefinition.MAIL_ID.equalsIgnoreCase(name)) {
                        if (z) {
                            owner.setId(xmlPullParserNewPullParser.nextText());
                        } else {
                            owner2.setId(xmlPullParserNewPullParser.nextText());
                        }
                    }
                    if ("DisplayName".equalsIgnoreCase(name)) {
                        if (z) {
                            owner.setDisplayName(xmlPullParserNewPullParser.nextText());
                        } else {
                            owner2.setDisplayName(xmlPullParserNewPullParser.nextText());
                        }
                    }
                    "StorageClass".equalsIgnoreCase(name);
                    if ("PartNumberMarker".equalsIgnoreCase(name)) {
                        listPartsResult.setPartNumberMarker(xmlPullParserNewPullParser.nextText());
                    }
                    if ("NextPartNumberMarker".equalsIgnoreCase(name)) {
                        listPartsResult.setNextPartNumberMarker(xmlPullParserNewPullParser.nextText());
                    }
                    if ("MaxParts".equalsIgnoreCase(name)) {
                        listPartsResult.setMaxParts(xmlPullParserNewPullParser.nextText());
                    }
                    if ("IsTruncated".equalsIgnoreCase(name)) {
                        listPartsResult.setTruncated(Boolean.valueOf(xmlPullParserNewPullParser.nextText()).booleanValue());
                    }
                    if ("Part".equalsIgnoreCase(name)) {
                        part = new Part();
                    }
                    if ("PartNumber".equalsIgnoreCase(name)) {
                        part.setPartNumber(Integer.valueOf(xmlPullParserNewPullParser.nextText()).intValue());
                    }
                    if ("LastModified".equalsIgnoreCase(name)) {
                        String strNextText = xmlPullParserNewPullParser.nextText();
                        if (!StringUtils.isBlank(strNextText)) {
                            part.setLastModified(DateUtil.ConverToDate(strNextText));
                        }
                    }
                    if ("ETag".equalsIgnoreCase(name)) {
                        part.setETag(xmlPullParserNewPullParser.nextText());
                    }
                    if ("Size".equalsIgnoreCase(name)) {
                        part.setSize(Long.valueOf(xmlPullParserNewPullParser.nextText()).longValue());
                    }
                    if ("Encoding-Type".equalsIgnoreCase(name)) {
                        listPartsResult.setEncodingType(xmlPullParserNewPullParser.nextText());
                    }
                } else if (eventType == 3) {
                    "ListPartsResult".equalsIgnoreCase(name);
                    if ("Initiator".equalsIgnoreCase(name)) {
                        listPartsResult.setInitiator(owner2);
                    }
                    if ("Owner".equalsIgnoreCase(name)) {
                        listPartsResult.setOwner(owner);
                        z = false;
                    }
                    if ("Part".equalsIgnoreCase(name)) {
                        listPartsResult.getParts().add(part);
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
        return listPartsResult;
    }
}
