package com.ksyun.ks3.services.handler;

import com.elex.chatservice.model.db.DBDefinition;
import com.ksyun.ks3.exception.Ks3Error;
import com.ksyun.ks3.model.Owner;
import com.ksyun.ks3.model.acl.AccessControlList;
import com.ksyun.ks3.model.acl.AccessControlPolicy;
import com.ksyun.ks3.model.acl.Grant;
import com.ksyun.ks3.model.acl.Grantee;
import com.ksyun.ks3.model.acl.GranteeEmail;
import com.ksyun.ks3.model.acl.GranteeId;
import com.ksyun.ks3.model.acl.GranteeUri;
import com.ksyun.ks3.model.acl.Permission;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import org.apache.http.Header;
import org.xmlpull.v1.XmlPullParser;
import org.xmlpull.v1.XmlPullParserException;
import org.xmlpull.v1.XmlPullParserFactory;

/* JADX INFO: loaded from: classes5.dex */
public abstract class GetBucketACLResponceHandler extends Ks3HttpResponceHandler {
    public final void onCancel() {
    }

    public abstract void onFailure(int i, Ks3Error ks3Error, Header[] headerArr, String str, Throwable th);

    public final void onFinish() {
    }

    public final void onProgress(int i, int i2) {
    }

    public final void onStart() {
    }

    public abstract void onSuccess(int i, Header[] headerArr, AccessControlPolicy accessControlPolicy);

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onSuccess(int i, Header[] headerArr, byte[] bArr) {
        onSuccess(i, headerArr, parseXml(headerArr, bArr));
    }

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onFailure(int i, Header[] headerArr, byte[] bArr, Throwable th) {
        onFailure(i, new Ks3Error(i, bArr, th), headerArr, bArr == null ? "" : new String(bArr), th);
    }

    private AccessControlPolicy parseXml(Header[] headerArr, byte[] bArr) {
        AccessControlPolicy accessControlPolicy = null;
        try {
            XmlPullParser xmlPullParserNewPullParser = XmlPullParserFactory.newInstance().newPullParser();
            xmlPullParserNewPullParser.setInput(new ByteArrayInputStream(bArr), "UTF-8");
            Grantee granteeId = null;
            Permission permission = null;
            AccessControlList accessControlList = null;
            Owner owner = null;
            Grant grant = null;
            for (int eventType = xmlPullParserNewPullParser.getEventType(); 1 != eventType; eventType = xmlPullParserNewPullParser.next()) {
                String name = xmlPullParserNewPullParser.getName();
                if (eventType == 2) {
                    if ("AccessControlPolicy".equalsIgnoreCase(name)) {
                        accessControlPolicy = new AccessControlPolicy();
                    }
                    if ("Owner".equalsIgnoreCase(name)) {
                        owner = new Owner();
                        xmlPullParserNewPullParser.next();
                        if (DBDefinition.MAIL_ID.equalsIgnoreCase(xmlPullParserNewPullParser.getName())) {
                            owner.setId(xmlPullParserNewPullParser.nextText());
                        }
                        xmlPullParserNewPullParser.next();
                        name = xmlPullParserNewPullParser.getName();
                        if ("DisplayName".equalsIgnoreCase(name)) {
                            owner.setDisplayName(xmlPullParserNewPullParser.nextText());
                        }
                    }
                    if (name.equalsIgnoreCase("AccessControlList")) {
                        accessControlList = new AccessControlList();
                    }
                    if ("Grant".equalsIgnoreCase(name)) {
                        grant = new Grant();
                    }
                    if ("Grantee".equalsIgnoreCase(name)) {
                        xmlPullParserNewPullParser.next();
                        name = xmlPullParserNewPullParser.getName();
                        if ("EmailAddress".equalsIgnoreCase(name)) {
                            granteeId = new GranteeEmail();
                            granteeId.setIdentifier(xmlPullParserNewPullParser.nextText());
                        } else if ("URI".equalsIgnoreCase(name)) {
                            granteeId = GranteeUri.parse(xmlPullParserNewPullParser.nextText());
                        } else if (DBDefinition.MAIL_ID.equalsIgnoreCase(name)) {
                            granteeId = new GranteeId();
                            granteeId.setIdentifier(xmlPullParserNewPullParser.nextText());
                        }
                    }
                    if ("Permission".equalsIgnoreCase(name)) {
                        permission = Permission.getInstance(xmlPullParserNewPullParser.nextText());
                    }
                } else if (eventType == 3) {
                    name.equalsIgnoreCase("AccessControlList");
                    if ("Grant".equalsIgnoreCase(name)) {
                        grant.setGrantee(granteeId);
                        grant.setPermission(permission);
                        accessControlList.addGrant(grant);
                    }
                    if ("AccessControlPolicy".equalsIgnoreCase(name)) {
                        accessControlPolicy.setAccessControlList(accessControlList);
                        accessControlPolicy.setOwner(owner);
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
        return accessControlPolicy;
    }
}
