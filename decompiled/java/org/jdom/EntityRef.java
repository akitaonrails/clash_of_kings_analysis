package org.jdom;

/* JADX INFO: loaded from: classes7.dex */
public class EntityRef extends Content {
    private static final String CVS_ID = "@(#) $RCSfile: EntityRef.java,v $ $Revision: 1.22 $ $Date: 2007/11/10 05:28:59 $ $Name: jdom_1_1 $";
    protected String name;
    protected String publicID;
    protected String systemID;

    protected EntityRef() {
    }

    public EntityRef(String str) {
        this(str, null, null);
    }

    public EntityRef(String str, String str2) {
        this(str, null, str2);
    }

    public EntityRef(String str, String str2, String str3) {
        setName(str);
        setPublicID(str2);
        setSystemID(str3);
    }

    public String getName() {
        return this.name;
    }

    @Override // org.jdom.Content
    public String getValue() {
        return "";
    }

    public String getPublicID() {
        return this.publicID;
    }

    public String getSystemID() {
        return this.systemID;
    }

    public EntityRef setName(String str) {
        String strCheckXMLName = Verifier.checkXMLName(str);
        if (strCheckXMLName != null) {
            throw new IllegalNameException(str, "EntityRef", strCheckXMLName);
        }
        this.name = str;
        return this;
    }

    public EntityRef setPublicID(String str) {
        String strCheckPublicID = Verifier.checkPublicID(str);
        if (strCheckPublicID != null) {
            throw new IllegalDataException(str, "EntityRef", strCheckPublicID);
        }
        this.publicID = str;
        return this;
    }

    public EntityRef setSystemID(String str) {
        String strCheckSystemLiteral = Verifier.checkSystemLiteral(str);
        if (strCheckSystemLiteral != null) {
            throw new IllegalDataException(str, "EntityRef", strCheckSystemLiteral);
        }
        this.systemID = str;
        return this;
    }

    public String toString() {
        return new StringBuffer("[EntityRef: &").append(this.name).append(";]").toString();
    }
}
