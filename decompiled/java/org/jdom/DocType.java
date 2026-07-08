package org.jdom;

import org.jdom.output.XMLOutputter;

/* JADX INFO: loaded from: classes7.dex */
public class DocType extends Content {
    private static final String CVS_ID = "@(#) $RCSfile: DocType.java,v $ $Revision: 1.32 $ $Date: 2007/11/10 05:28:58 $ $Name: jdom_1_1 $";
    protected String elementName;
    protected String internalSubset;
    protected String publicID;
    protected String systemID;

    protected DocType() {
    }

    public DocType(String str, String str2, String str3) {
        setElementName(str);
        setPublicID(str2);
        setSystemID(str3);
    }

    public DocType(String str, String str2) {
        this(str, null, str2);
    }

    public DocType(String str) {
        this(str, null, null);
    }

    public String getElementName() {
        return this.elementName;
    }

    public DocType setElementName(String str) {
        String strCheckXMLName = Verifier.checkXMLName(str);
        if (strCheckXMLName != null) {
            throw new IllegalNameException(str, "DocType", strCheckXMLName);
        }
        this.elementName = str;
        return this;
    }

    public String getPublicID() {
        return this.publicID;
    }

    public DocType setPublicID(String str) {
        String strCheckPublicID = Verifier.checkPublicID(str);
        if (strCheckPublicID != null) {
            throw new IllegalDataException(str, "DocType", strCheckPublicID);
        }
        this.publicID = str;
        return this;
    }

    public String getSystemID() {
        return this.systemID;
    }

    public DocType setSystemID(String str) {
        String strCheckSystemLiteral = Verifier.checkSystemLiteral(str);
        if (strCheckSystemLiteral != null) {
            throw new IllegalDataException(str, "DocType", strCheckSystemLiteral);
        }
        this.systemID = str;
        return this;
    }

    @Override // org.jdom.Content
    public String getValue() {
        return "";
    }

    public void setInternalSubset(String str) {
        this.internalSubset = str;
    }

    public String getInternalSubset() {
        return this.internalSubset;
    }

    public String toString() {
        return new StringBuffer("[DocType: ").append(new XMLOutputter().outputString(this)).append("]").toString();
    }
}
