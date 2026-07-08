package org.jdom;

import java.io.IOException;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.io.Serializable;
import net.sf.json.xml.JSONTypes;
import org.apache.commons.lang3.BooleanUtils;

/* JADX INFO: loaded from: classes7.dex */
public class Attribute implements Serializable, Cloneable {
    public static final int CDATA_TYPE = 1;
    private static final String CVS_ID = "@(#) $RCSfile: Attribute.java,v $ $Revision: 1.56 $ $Date: 2007/11/10 05:28:58 $ $Name: jdom_1_1 $";
    public static final int ENTITIES_TYPE = 6;
    public static final int ENTITY_TYPE = 5;
    public static final int ENUMERATED_TYPE = 10;
    public static final int IDREFS_TYPE = 4;
    public static final int IDREF_TYPE = 3;
    public static final int ID_TYPE = 2;
    public static final int NMTOKENS_TYPE = 8;
    public static final int NMTOKEN_TYPE = 7;
    public static final int NOTATION_TYPE = 9;
    public static final int UNDECLARED_TYPE = 0;
    protected String name;
    protected transient Namespace namespace;
    protected Element parent;
    protected int type;
    protected String value;

    public final boolean equals(Object obj) {
        return obj == this;
    }

    protected Attribute() {
        this.type = 0;
    }

    public Attribute(String str, String str2, Namespace namespace) {
        this(str, str2, 0, namespace);
    }

    public Attribute(String str, String str2, int i, Namespace namespace) {
        this.type = 0;
        setName(str);
        setValue(str2);
        setAttributeType(i);
        setNamespace(namespace);
    }

    public Attribute(String str, String str2) {
        this(str, str2, 0, Namespace.NO_NAMESPACE);
    }

    public Attribute(String str, String str2, int i) {
        this(str, str2, i, Namespace.NO_NAMESPACE);
    }

    public Element getParent() {
        return this.parent;
    }

    public Document getDocument() {
        Element parent = getParent();
        if (parent != null) {
            return parent.getDocument();
        }
        return null;
    }

    protected Attribute setParent(Element element) {
        this.parent = element;
        return this;
    }

    public Attribute detach() {
        Element parent = getParent();
        if (parent != null) {
            parent.removeAttribute(getName(), getNamespace());
        }
        return this;
    }

    public String getName() {
        return this.name;
    }

    public Attribute setName(String str) {
        String strCheckAttributeName = Verifier.checkAttributeName(str);
        if (strCheckAttributeName != null) {
            throw new IllegalNameException(str, "attribute", strCheckAttributeName);
        }
        this.name = str;
        return this;
    }

    public String getQualifiedName() {
        String prefix = this.namespace.getPrefix();
        if (prefix == null || "".equals(prefix)) {
            return getName();
        }
        return new StringBuffer(prefix).append(':').append(getName()).toString();
    }

    public String getNamespacePrefix() {
        return this.namespace.getPrefix();
    }

    public String getNamespaceURI() {
        return this.namespace.getURI();
    }

    public Namespace getNamespace() {
        return this.namespace;
    }

    public Attribute setNamespace(Namespace namespace) {
        if (namespace == null) {
            namespace = Namespace.NO_NAMESPACE;
        }
        if (namespace != Namespace.NO_NAMESPACE && "".equals(namespace.getPrefix())) {
            throw new IllegalNameException("", "attribute namespace", "An attribute namespace without a prefix can only be the NO_NAMESPACE namespace");
        }
        this.namespace = namespace;
        return this;
    }

    public String getValue() {
        return this.value;
    }

    public Attribute setValue(String str) {
        String strCheckCharacterData = Verifier.checkCharacterData(str);
        if (strCheckCharacterData != null) {
            throw new IllegalDataException(str, "attribute", strCheckCharacterData);
        }
        this.value = str;
        return this;
    }

    public int getAttributeType() {
        return this.type;
    }

    public Attribute setAttributeType(int i) {
        if (i < 0 || i > 10) {
            throw new IllegalDataException(String.valueOf(i), "attribute", "Illegal attribute type");
        }
        this.type = i;
        return this;
    }

    public String toString() {
        return new StringBuffer("[Attribute: ").append(getQualifiedName()).append("=\"").append(this.value).append("\"]").toString();
    }

    public final int hashCode() {
        return super.hashCode();
    }

    public Object clone() {
        Attribute attribute;
        try {
            attribute = (Attribute) super.clone();
        } catch (CloneNotSupportedException unused) {
            attribute = null;
        }
        attribute.parent = null;
        return attribute;
    }

    public int getIntValue() throws DataConversionException {
        try {
            return Integer.parseInt(this.value.trim());
        } catch (NumberFormatException unused) {
            throw new DataConversionException(this.name, "int");
        }
    }

    public long getLongValue() throws DataConversionException {
        try {
            return Long.parseLong(this.value.trim());
        } catch (NumberFormatException unused) {
            throw new DataConversionException(this.name, "long");
        }
    }

    public float getFloatValue() throws DataConversionException {
        try {
            return Float.valueOf(this.value.trim()).floatValue();
        } catch (NumberFormatException unused) {
            throw new DataConversionException(this.name, JSONTypes.FLOAT);
        }
    }

    public double getDoubleValue() throws DataConversionException {
        try {
            return Double.valueOf(this.value.trim()).doubleValue();
        } catch (NumberFormatException unused) {
            String strTrim = this.value.trim();
            if ("INF".equals(strTrim)) {
                return Double.POSITIVE_INFINITY;
            }
            if ("-INF".equals(strTrim)) {
                return Double.NEGATIVE_INFINITY;
            }
            throw new DataConversionException(this.name, "double");
        }
    }

    public boolean getBooleanValue() throws DataConversionException {
        String strTrim = this.value.trim();
        if (strTrim.equalsIgnoreCase("true") || strTrim.equalsIgnoreCase("on") || strTrim.equalsIgnoreCase("1") || strTrim.equalsIgnoreCase(BooleanUtils.YES)) {
            return true;
        }
        if (strTrim.equalsIgnoreCase("false") || strTrim.equalsIgnoreCase("off") || strTrim.equalsIgnoreCase("0") || strTrim.equalsIgnoreCase(BooleanUtils.NO)) {
            return false;
        }
        throw new DataConversionException(this.name, JSONTypes.BOOLEAN);
    }

    private void writeObject(ObjectOutputStream objectOutputStream) throws IOException {
        objectOutputStream.defaultWriteObject();
        objectOutputStream.writeObject(this.namespace.getPrefix());
        objectOutputStream.writeObject(this.namespace.getURI());
    }

    private void readObject(ObjectInputStream objectInputStream) throws ClassNotFoundException, IOException {
        objectInputStream.defaultReadObject();
        this.namespace = Namespace.getNamespace((String) objectInputStream.readObject(), (String) objectInputStream.readObject());
    }
}
