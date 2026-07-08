package org.jdom;

import com.facebook.internal.security.CertificateUtil;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes7.dex */
public class IllegalAddException extends IllegalArgumentException {
    private static final String CVS_ID = "@(#) $RCSfile: IllegalAddException.java,v $ $Revision: 1.26 $ $Date: 2007/11/10 05:28:59 $ $Name: jdom_1_1 $";

    IllegalAddException(Element element, Attribute attribute, String str) {
        super(new StringBuffer("The attribute \"").append(attribute.getQualifiedName()).append("\" could not be added to the element \"").append(element.getQualifiedName()).append("\": ").append(str).toString());
    }

    IllegalAddException(Element element, Element element2, String str) {
        super(new StringBuffer("The element \"").append(element2.getQualifiedName()).append("\" could not be added as a child of \"").append(element.getQualifiedName()).append("\": ").append(str).toString());
    }

    IllegalAddException(Element element, String str) {
        super(new StringBuffer("The element \"").append(element.getQualifiedName()).append("\" could not be added as the root of the document: ").append(str).toString());
    }

    IllegalAddException(Element element, ProcessingInstruction processingInstruction, String str) {
        super(new StringBuffer("The PI \"").append(processingInstruction.getTarget()).append("\" could not be added as content to \"").append(element.getQualifiedName()).append("\": ").append(str).toString());
    }

    IllegalAddException(ProcessingInstruction processingInstruction, String str) {
        super(new StringBuffer("The PI \"").append(processingInstruction.getTarget()).append("\" could not be added to the top level of the document: ").append(str).toString());
    }

    IllegalAddException(Element element, Comment comment, String str) {
        super(new StringBuffer("The comment \"").append(comment.getText()).append("\" could not be added as content to \"").append(element.getQualifiedName()).append("\": ").append(str).toString());
    }

    IllegalAddException(Element element, CDATA cdata, String str) {
        super(new StringBuffer("The CDATA \"").append(cdata.getText()).append("\" could not be added as content to \"").append(element.getQualifiedName()).append("\": ").append(str).toString());
    }

    IllegalAddException(Element element, Text text, String str) {
        super(new StringBuffer("The Text \"").append(text.getText()).append("\" could not be added as content to \"").append(element.getQualifiedName()).append("\": ").append(str).toString());
    }

    IllegalAddException(Comment comment, String str) {
        super(new StringBuffer("The comment \"").append(comment.getText()).append("\" could not be added to the top level of the document: ").append(str).toString());
    }

    IllegalAddException(Element element, EntityRef entityRef, String str) {
        super(new StringBuffer("The entity reference\"").append(entityRef.getName()).append("\" could not be added as content to \"").append(element.getQualifiedName()).append("\": ").append(str).toString());
    }

    IllegalAddException(Element element, Namespace namespace, String str) {
        StringBuffer stringBuffer = new StringBuffer("The namespace xmlns");
        String string = "=";
        if (namespace.getPrefix() != null && !namespace.getPrefix().equals("")) {
            string = new StringBuffer(CertificateUtil.DELIMITER).append(namespace.getPrefix()).append("=").toString();
        }
        super(stringBuffer.append(string).append(JSONUtils.DOUBLE_QUOTE).append(namespace.getURI()).append("\" could not be added as a namespace to \"").append(element.getQualifiedName()).append("\": ").append(str).toString());
    }

    IllegalAddException(DocType docType, String str) {
        super(new StringBuffer("The DOCTYPE ").append(docType.toString()).append(" could not be added to the document: ").append(str).toString());
    }

    public IllegalAddException(String str) {
        super(str);
    }
}
