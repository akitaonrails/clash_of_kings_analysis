package org.jdom;

import java.util.HashMap;

/* JADX INFO: loaded from: classes7.dex */
public final class Namespace {
    private static final String CVS_ID = "@(#) $RCSfile: Namespace.java,v $ $Revision: 1.43 $ $Date: 2007/11/10 05:28:59 $ $Name: jdom_1_1 $";
    public static final Namespace NO_NAMESPACE;
    public static final Namespace XML_NAMESPACE;
    private static HashMap namespaces;
    private String prefix;
    private String uri;

    static {
        Namespace namespace = new Namespace("", "");
        NO_NAMESPACE = namespace;
        Namespace namespace2 = new Namespace("xml", "http://www.w3.org/XML/1998/namespace");
        XML_NAMESPACE = namespace2;
        HashMap map = new HashMap(16);
        namespaces = map;
        map.put(new NamespaceKey(namespace), namespace);
        namespaces.put(new NamespaceKey(namespace2), namespace2);
    }

    public static Namespace getNamespace(String str, String str2) {
        if (str == null || str.trim().equals("")) {
            if (str2 != null && !str2.trim().equals("")) {
                str = "";
            } else {
                return NO_NAMESPACE;
            }
        } else if (str2 == null || str2.trim().equals("")) {
            str2 = "";
        }
        NamespaceKey namespaceKey = new NamespaceKey(str, str2);
        Namespace namespace = (Namespace) namespaces.get(namespaceKey);
        if (namespace != null) {
            return namespace;
        }
        String strCheckNamespacePrefix = Verifier.checkNamespacePrefix(str);
        if (strCheckNamespacePrefix != null) {
            throw new IllegalNameException(str, "Namespace prefix", strCheckNamespacePrefix);
        }
        String strCheckNamespaceURI = Verifier.checkNamespaceURI(str2);
        if (strCheckNamespaceURI != null) {
            throw new IllegalNameException(str2, "Namespace URI", strCheckNamespaceURI);
        }
        if (!str.equals("") && str2.equals("")) {
            throw new IllegalNameException("", "namespace", "Namespace URIs must be non-null and non-empty Strings");
        }
        if (str.equals("xml")) {
            throw new IllegalNameException(str, "Namespace prefix", "The xml prefix can only be bound to http://www.w3.org/XML/1998/namespace");
        }
        if (str2.equals("http://www.w3.org/XML/1998/namespace")) {
            throw new IllegalNameException(str2, "Namespace URI", "The http://www.w3.org/XML/1998/namespace must be bound to the xml prefix.");
        }
        Namespace namespace2 = new Namespace(str, str2);
        namespaces.put(namespaceKey, namespace2);
        return namespace2;
    }

    public static Namespace getNamespace(String str) {
        return getNamespace("", str);
    }

    private Namespace(String str, String str2) {
        this.prefix = str;
        this.uri = str2;
    }

    public String getPrefix() {
        return this.prefix;
    }

    public String getURI() {
        return this.uri;
    }

    public boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj instanceof Namespace) {
            return this.uri.equals(((Namespace) obj).uri);
        }
        return false;
    }

    public String toString() {
        return new StringBuffer("[Namespace: prefix \"").append(this.prefix).append("\" is mapped to URI \"").append(this.uri).append("\"]").toString();
    }

    public int hashCode() {
        return this.uri.hashCode();
    }
}
