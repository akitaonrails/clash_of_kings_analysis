package org.jdom.adapters;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import org.jdom.DocType;
import org.jdom.JDOMException;
import org.w3c.dom.DOMImplementation;
import org.w3c.dom.Document;
import org.w3c.dom.DocumentType;

/* JADX INFO: loaded from: classes7.dex */
public abstract class AbstractDOMAdapter implements DOMAdapter {
    private static final String CVS_ID = "@(#) $RCSfile: AbstractDOMAdapter.java,v $ $Revision: 1.21 $ $Date: 2007/11/10 05:28:59 $ $Name: jdom_1_1 $";
    static /* synthetic */ Class class$java$lang$String;

    @Override // org.jdom.adapters.DOMAdapter
    public abstract Document createDocument() throws JDOMException;

    @Override // org.jdom.adapters.DOMAdapter
    public abstract Document getDocument(InputStream inputStream, boolean z) throws JDOMException, IOException;

    @Override // org.jdom.adapters.DOMAdapter
    public Document getDocument(File file, boolean z) throws JDOMException, IOException {
        return getDocument(new FileInputStream(file), z);
    }

    @Override // org.jdom.adapters.DOMAdapter
    public Document createDocument(DocType docType) throws JDOMException {
        if (docType == null) {
            return createDocument();
        }
        DOMImplementation implementation = createDocument().getImplementation();
        DocumentType documentTypeCreateDocumentType = implementation.createDocumentType(docType.getElementName(), docType.getPublicID(), docType.getSystemID());
        setInternalSubset(documentTypeCreateDocumentType, docType.getInternalSubset());
        return implementation.createDocument("http://temporary", docType.getElementName(), documentTypeCreateDocumentType);
    }

    protected void setInternalSubset(DocumentType documentType, String str) {
        if (documentType == null || str == null) {
            return;
        }
        try {
            Class<?> cls = documentType.getClass();
            Class<?> clsClass$ = class$java$lang$String;
            if (clsClass$ == null) {
                clsClass$ = class$("java.lang.String");
                class$java$lang$String = clsClass$;
            }
            cls.getMethod("setInternalSubset", clsClass$).invoke(documentType, str);
        } catch (Exception unused) {
        }
    }

    static /* synthetic */ Class class$(String str) {
        try {
            return Class.forName(str);
        } catch (ClassNotFoundException e) {
            throw new NoClassDefFoundError(e.getMessage());
        }
    }
}
