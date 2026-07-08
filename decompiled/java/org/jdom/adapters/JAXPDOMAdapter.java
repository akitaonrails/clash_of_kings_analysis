package org.jdom.adapters;

import java.io.IOException;
import java.io.InputStream;
import java.lang.reflect.InvocationTargetException;
import org.jdom.JDOMException;
import org.jdom.input.BuilderErrorHandler;
import org.w3c.dom.Document;

/* JADX INFO: loaded from: classes7.dex */
public class JAXPDOMAdapter extends AbstractDOMAdapter {
    private static final String CVS_ID = "@(#) $RCSfile: JAXPDOMAdapter.java,v $ $Revision: 1.13 $ $Date: 2007/11/10 05:28:59 $ $Name: jdom_1_1 $";
    static /* synthetic */ Class class$java$io$InputStream;
    static /* synthetic */ Class class$org$xml$sax$ErrorHandler;

    @Override // org.jdom.adapters.AbstractDOMAdapter, org.jdom.adapters.DOMAdapter
    public Document getDocument(InputStream inputStream, boolean z) throws JDOMException, IOException {
        try {
            Class.forName("javax.xml.transform.Transformer");
            Class<?> cls = Class.forName("javax.xml.parsers.DocumentBuilderFactory");
            Object objInvoke = cls.getMethod("newInstance", null).invoke(null, null);
            cls.getMethod("setValidating", Boolean.TYPE).invoke(objInvoke, new Boolean(z));
            cls.getMethod("setNamespaceAware", Boolean.TYPE).invoke(objInvoke, Boolean.TRUE);
            Object objInvoke2 = cls.getMethod("newDocumentBuilder", null).invoke(objInvoke, null);
            Class<?> cls2 = objInvoke2.getClass();
            Class<?> clsClass$ = class$org$xml$sax$ErrorHandler;
            if (clsClass$ == null) {
                clsClass$ = class$("org.xml.sax.ErrorHandler");
                class$org$xml$sax$ErrorHandler = clsClass$;
            }
            cls2.getMethod("setErrorHandler", clsClass$).invoke(objInvoke2, new BuilderErrorHandler());
            Class<?> clsClass$2 = class$java$io$InputStream;
            if (clsClass$2 == null) {
                clsClass$2 = class$("java.io.InputStream");
                class$java$io$InputStream = clsClass$2;
            }
            return (Document) cls2.getMethod("parse", clsClass$2).invoke(objInvoke2, inputStream);
        } catch (InvocationTargetException e) {
            Throwable targetException = e.getTargetException();
            if (targetException instanceof IOException) {
                throw ((IOException) targetException);
            }
            throw new JDOMException(targetException.getMessage(), targetException);
        } catch (Exception e2) {
            throw new JDOMException("Reflection failed while parsing a document with JAXP", e2);
        }
    }

    static /* synthetic */ Class class$(String str) {
        try {
            return Class.forName(str);
        } catch (ClassNotFoundException e) {
            throw new NoClassDefFoundError(e.getMessage());
        }
    }

    @Override // org.jdom.adapters.AbstractDOMAdapter, org.jdom.adapters.DOMAdapter
    public Document createDocument() throws JDOMException {
        try {
            Class.forName("javax.xml.transform.Transformer");
            Class<?> cls = Class.forName("javax.xml.parsers.DocumentBuilderFactory");
            Object objInvoke = cls.getMethod("newDocumentBuilder", null).invoke(cls.getMethod("newInstance", null).invoke(null, null), null);
            return (Document) objInvoke.getClass().getMethod("newDocument", null).invoke(objInvoke, null);
        } catch (Exception e) {
            throw new JDOMException("Reflection failed while creating new JAXP document", e);
        }
    }
}
