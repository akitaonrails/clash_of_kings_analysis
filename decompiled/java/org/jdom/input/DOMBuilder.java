package org.jdom.input;

import org.jdom.DefaultJDOMFactory;
import org.jdom.DocType;
import org.jdom.Document;
import org.jdom.Element;
import org.jdom.JDOMFactory;
import org.jdom.Namespace;
import org.w3c.dom.Attr;
import org.w3c.dom.DocumentType;
import org.w3c.dom.NamedNodeMap;
import org.w3c.dom.Node;
import org.w3c.dom.NodeList;

/* JADX INFO: loaded from: classes7.dex */
public class DOMBuilder {
    private static final String CVS_ID = "@(#) $RCSfile: DOMBuilder.java,v $ $Revision: 1.60 $ $Date: 2007/11/10 05:29:00 $ $Name: jdom_1_1 $";
    private String adapterClass;
    private JDOMFactory factory = new DefaultJDOMFactory();

    public DOMBuilder() {
    }

    public DOMBuilder(String str) {
        this.adapterClass = str;
    }

    public void setFactory(JDOMFactory jDOMFactory) {
        this.factory = jDOMFactory;
    }

    public JDOMFactory getFactory() {
        return this.factory;
    }

    public Document build(org.w3c.dom.Document document) {
        Document document2 = this.factory.document(null);
        buildTree(document, document2, null, true);
        return document2;
    }

    public Element build(org.w3c.dom.Element element) {
        Document document = this.factory.document(null);
        buildTree(element, document, null, true);
        return document.getRootElement();
    }

    private void buildTree(Node node, Document document, Element element, boolean z) {
        String strSubstring;
        Namespace namespace;
        String strSubstring2;
        Namespace namespace2;
        String strSubstring3;
        switch (node.getNodeType()) {
            case 1:
                String nodeName = node.getNodeName();
                int iIndexOf = nodeName.indexOf(58);
                if (iIndexOf < 0) {
                    strSubstring = "";
                } else {
                    strSubstring = nodeName.substring(0, iIndexOf);
                    nodeName = nodeName.substring(iIndexOf + 1);
                }
                String namespaceURI = node.getNamespaceURI();
                if (namespaceURI == null) {
                    namespace = element == null ? Namespace.NO_NAMESPACE : element.getNamespace(strSubstring);
                } else {
                    namespace = Namespace.getNamespace(strSubstring, namespaceURI);
                }
                Element element2 = this.factory.element(nodeName, namespace);
                if (z) {
                    document.setRootElement(element2);
                } else {
                    this.factory.addContent(element, element2);
                }
                NamedNodeMap attributes = node.getAttributes();
                int length = attributes.getLength();
                for (int i = 0; i < length; i++) {
                    Attr attr = (Attr) attributes.item(i);
                    String name = attr.getName();
                    if (name.startsWith("xmlns")) {
                        int iIndexOf2 = name.indexOf(58);
                        if (iIndexOf2 < 0) {
                            strSubstring3 = "";
                        } else {
                            strSubstring3 = name.substring(iIndexOf2 + 1);
                        }
                        Namespace namespace3 = Namespace.getNamespace(strSubstring3, attr.getValue());
                        if (strSubstring.equals(strSubstring3)) {
                            element2.setNamespace(namespace3);
                        } else {
                            this.factory.addNamespaceDeclaration(element2, namespace3);
                        }
                    }
                }
                for (int i2 = 0; i2 < length; i2++) {
                    Attr attr2 = (Attr) attributes.item(i2);
                    String name2 = attr2.getName();
                    if (!name2.startsWith("xmlns")) {
                        int iIndexOf3 = name2.indexOf(58);
                        if (iIndexOf3 < 0) {
                            strSubstring2 = "";
                        } else {
                            strSubstring2 = name2.substring(0, iIndexOf3);
                            name2 = name2.substring(iIndexOf3 + 1);
                        }
                        String value = attr2.getValue();
                        if ("".equals(strSubstring2)) {
                            namespace2 = Namespace.NO_NAMESPACE;
                        } else {
                            namespace2 = element2.getNamespace(strSubstring2);
                        }
                        this.factory.setAttribute(element2, this.factory.attribute(name2, value, namespace2));
                    }
                }
                NodeList childNodes = node.getChildNodes();
                if (childNodes != null) {
                    int length2 = childNodes.getLength();
                    for (int i3 = 0; i3 < length2; i3++) {
                        Node nodeItem = childNodes.item(i3);
                        if (nodeItem != null) {
                            buildTree(nodeItem, document, element2, false);
                        }
                    }
                }
                break;
            case 3:
                String nodeValue = node.getNodeValue();
                JDOMFactory jDOMFactory = this.factory;
                jDOMFactory.addContent(element, jDOMFactory.text(nodeValue));
                break;
            case 4:
                String nodeValue2 = node.getNodeValue();
                JDOMFactory jDOMFactory2 = this.factory;
                jDOMFactory2.addContent(element, jDOMFactory2.cdata(nodeValue2));
                break;
            case 5:
                this.factory.addContent(element, this.factory.entityRef(node.getNodeName()));
                break;
            case 7:
                if (z) {
                    JDOMFactory jDOMFactory3 = this.factory;
                    jDOMFactory3.addContent(document, jDOMFactory3.processingInstruction(node.getNodeName(), node.getNodeValue()));
                } else {
                    JDOMFactory jDOMFactory4 = this.factory;
                    jDOMFactory4.addContent(element, jDOMFactory4.processingInstruction(node.getNodeName(), node.getNodeValue()));
                }
                break;
            case 8:
                if (z) {
                    JDOMFactory jDOMFactory5 = this.factory;
                    jDOMFactory5.addContent(document, jDOMFactory5.comment(node.getNodeValue()));
                } else {
                    JDOMFactory jDOMFactory6 = this.factory;
                    jDOMFactory6.addContent(element, jDOMFactory6.comment(node.getNodeValue()));
                }
                break;
            case 9:
                NodeList childNodes2 = node.getChildNodes();
                int length3 = childNodes2.getLength();
                for (int i4 = 0; i4 < length3; i4++) {
                    buildTree(childNodes2.item(i4), document, element, true);
                }
                break;
            case 10:
                DocumentType documentType = (DocumentType) node;
                String publicId = documentType.getPublicId();
                String systemId = documentType.getSystemId();
                String internalSubset = documentType.getInternalSubset();
                DocType docType = this.factory.docType(documentType.getName());
                docType.setPublicID(publicId);
                docType.setSystemID(systemId);
                docType.setInternalSubset(internalSubset);
                this.factory.addContent(document, docType);
                break;
        }
    }
}
