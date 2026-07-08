package org.jdom.output;

import org.jdom.Attribute;
import org.jdom.CDATA;
import org.jdom.Comment;
import org.jdom.DocType;
import org.jdom.Element;
import org.jdom.EntityRef;
import org.jdom.JDOMException;
import org.jdom.Namespace;
import org.jdom.ProcessingInstruction;
import org.jdom.Text;
import org.jdom.adapters.DOMAdapter;
import org.w3c.dom.Attr;
import org.w3c.dom.Document;

/* JADX INFO: loaded from: classes7.dex */
public class DOMOutputter {
    private static final String CVS_ID = "@(#) $RCSfile: DOMOutputter.java,v $ $Revision: 1.43 $ $Date: 2007/11/10 05:29:01 $ $Name: jdom_1_1 $";
    private static final String DEFAULT_ADAPTER_CLASS = "org.jdom.adapters.XercesDOMAdapter";
    private String adapterClass;
    private boolean forceNamespaceAware;

    public DOMOutputter() {
    }

    public DOMOutputter(String str) {
        this.adapterClass = str;
    }

    public void setForceNamespaceAware(boolean z) {
        this.forceNamespaceAware = z;
    }

    public boolean getForceNamespaceAware() {
        return this.forceNamespaceAware;
    }

    public Document output(org.jdom.Document document) throws JDOMException {
        NamespaceStack namespaceStack = new NamespaceStack();
        try {
            Document documentCreateDOMDocument = createDOMDocument(document.getDocType());
            for (Object obj : document.getContent()) {
                if (obj instanceof Element) {
                    org.w3c.dom.Element elementOutput = output((Element) obj, documentCreateDOMDocument, namespaceStack);
                    org.w3c.dom.Element documentElement = documentCreateDOMDocument.getDocumentElement();
                    if (documentElement == null) {
                        documentCreateDOMDocument.appendChild(elementOutput);
                    } else {
                        documentCreateDOMDocument.replaceChild(elementOutput, documentElement);
                    }
                } else if (obj instanceof Comment) {
                    documentCreateDOMDocument.appendChild(documentCreateDOMDocument.createComment(((Comment) obj).getText()));
                } else if (obj instanceof ProcessingInstruction) {
                    ProcessingInstruction processingInstruction = (ProcessingInstruction) obj;
                    documentCreateDOMDocument.appendChild(documentCreateDOMDocument.createProcessingInstruction(processingInstruction.getTarget(), processingInstruction.getData()));
                } else if (!(obj instanceof DocType)) {
                    throw new JDOMException(new StringBuffer().append("Document contained top-level content with type:").append(obj.getClass().getName()).toString());
                }
            }
            return documentCreateDOMDocument;
        } catch (Throwable th) {
            throw new JDOMException("Exception outputting Document", th);
        }
    }

    private Document createDOMDocument(DocType docType) throws JDOMException {
        String str = this.adapterClass;
        try {
            try {
                if (str != null) {
                    return ((DOMAdapter) Class.forName(str).newInstance()).createDocument(docType);
                }
                return ((DOMAdapter) Class.forName("org.jdom.adapters.JAXPDOMAdapter").newInstance()).createDocument(docType);
            } catch (ClassNotFoundException | IllegalAccessException | InstantiationException unused) {
                throw new JDOMException("No JAXP or default parser available");
            }
        } catch (ClassNotFoundException | IllegalAccessException | InstantiationException unused2) {
            return ((DOMAdapter) Class.forName(DEFAULT_ADAPTER_CLASS).newInstance()).createDocument(docType);
        }
    }

    private org.w3c.dom.Element output(Element element, Document document, NamespaceStack namespaceStack) throws JDOMException {
        org.w3c.dom.Element elementCreateElementNS;
        try {
            int size = namespaceStack.size();
            if (element.getNamespace() == Namespace.NO_NAMESPACE) {
                elementCreateElementNS = this.forceNamespaceAware ? document.createElementNS(null, element.getQualifiedName()) : document.createElement(element.getQualifiedName());
            } else {
                elementCreateElementNS = document.createElementNS(element.getNamespaceURI(), element.getQualifiedName());
            }
            Namespace namespace = element.getNamespace();
            if (namespace != Namespace.XML_NAMESPACE && (namespace != Namespace.NO_NAMESPACE || namespaceStack.getURI("") != null)) {
                if (!namespace.getURI().equals(namespaceStack.getURI(namespace.getPrefix()))) {
                    namespaceStack.push(namespace);
                    elementCreateElementNS.setAttribute(getXmlnsTagFor(namespace), namespace.getURI());
                }
            }
            for (Namespace namespace2 : element.getAdditionalNamespaces()) {
                if (!namespace2.getURI().equals(namespaceStack.getURI(namespace2.getPrefix()))) {
                    elementCreateElementNS.setAttribute(getXmlnsTagFor(namespace2), namespace2.getURI());
                    namespaceStack.push(namespace2);
                }
            }
            for (Attribute attribute : element.getAttributes()) {
                elementCreateElementNS.setAttributeNode(output(attribute, document));
                Namespace namespace3 = attribute.getNamespace();
                if (namespace3 != Namespace.NO_NAMESPACE && namespace3 != Namespace.XML_NAMESPACE) {
                    if (!namespace3.getURI().equals(namespaceStack.getURI(namespace3.getPrefix()))) {
                        elementCreateElementNS.setAttribute(getXmlnsTagFor(namespace3), namespace3.getURI());
                        namespaceStack.push(namespace3);
                    }
                }
                if (attribute.getNamespace() == Namespace.NO_NAMESPACE) {
                    if (this.forceNamespaceAware) {
                        elementCreateElementNS.setAttributeNS(null, attribute.getQualifiedName(), attribute.getValue());
                    } else {
                        elementCreateElementNS.setAttribute(attribute.getQualifiedName(), attribute.getValue());
                    }
                } else {
                    elementCreateElementNS.setAttributeNS(attribute.getNamespaceURI(), attribute.getQualifiedName(), attribute.getValue());
                }
            }
            for (Object obj : element.getContent()) {
                if (obj instanceof Element) {
                    elementCreateElementNS.appendChild(output((Element) obj, document, namespaceStack));
                } else if (obj instanceof String) {
                    elementCreateElementNS.appendChild(document.createTextNode((String) obj));
                } else if (obj instanceof CDATA) {
                    elementCreateElementNS.appendChild(document.createCDATASection(((CDATA) obj).getText()));
                } else if (obj instanceof Text) {
                    elementCreateElementNS.appendChild(document.createTextNode(((Text) obj).getText()));
                } else if (obj instanceof Comment) {
                    elementCreateElementNS.appendChild(document.createComment(((Comment) obj).getText()));
                } else if (obj instanceof ProcessingInstruction) {
                    ProcessingInstruction processingInstruction = (ProcessingInstruction) obj;
                    elementCreateElementNS.appendChild(document.createProcessingInstruction(processingInstruction.getTarget(), processingInstruction.getData()));
                } else if (obj instanceof EntityRef) {
                    elementCreateElementNS.appendChild(document.createEntityReference(((EntityRef) obj).getName()));
                } else {
                    throw new JDOMException(new StringBuffer().append("Element contained content with type:").append(obj.getClass().getName()).toString());
                }
            }
            while (namespaceStack.size() > size) {
                namespaceStack.pop();
            }
            return elementCreateElementNS;
        } catch (Exception e) {
            throw new JDOMException(new StringBuffer("Exception outputting Element ").append(element.getQualifiedName()).toString(), e);
        }
    }

    private Attr output(Attribute attribute, Document document) throws JDOMException {
        Attr attrCreateAttributeNS;
        try {
            if (attribute.getNamespace() == Namespace.NO_NAMESPACE) {
                if (this.forceNamespaceAware) {
                    attrCreateAttributeNS = document.createAttributeNS(null, attribute.getQualifiedName());
                } else {
                    attrCreateAttributeNS = document.createAttribute(attribute.getQualifiedName());
                }
            } else {
                attrCreateAttributeNS = document.createAttributeNS(attribute.getNamespaceURI(), attribute.getQualifiedName());
            }
            attrCreateAttributeNS.setValue(attribute.getValue());
            return attrCreateAttributeNS;
        } catch (Exception e) {
            throw new JDOMException(new StringBuffer("Exception outputting Attribute ").append(attribute.getQualifiedName()).toString(), e);
        }
    }

    private static String getXmlnsTagFor(Namespace namespace) {
        if (namespace.getPrefix().equals("")) {
            return "xmlns";
        }
        return new StringBuffer("xmlns:").append(namespace.getPrefix()).toString();
    }
}
