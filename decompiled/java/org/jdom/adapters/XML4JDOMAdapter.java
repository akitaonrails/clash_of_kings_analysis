package org.jdom.adapters;

import java.io.IOException;
import java.io.InputStream;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import org.jdom.JDOMException;
import org.jdom.input.BuilderErrorHandler;
import org.w3c.dom.Document;
import org.xml.sax.InputSource;
import org.xml.sax.SAXParseException;

/* JADX INFO: loaded from: classes7.dex */
public class XML4JDOMAdapter extends AbstractDOMAdapter {
    private static final String CVS_ID = "@(#) $RCSfile: XML4JDOMAdapter.java,v $ $Revision: 1.18 $ $Date: 2007/11/10 05:28:59 $ $Name: jdom_1_1 $";
    static /* synthetic */ Class class$java$lang$String;
    static /* synthetic */ Class class$org$xml$sax$ErrorHandler;
    static /* synthetic */ Class class$org$xml$sax$InputSource;

    @Override // org.jdom.adapters.AbstractDOMAdapter, org.jdom.adapters.DOMAdapter
    public Document getDocument(InputStream inputStream, boolean z) throws JDOMException, IOException {
        try {
            Class<?> cls = Class.forName("org.apache.xerces.parsers.DOMParser");
            Object objNewInstance = cls.newInstance();
            Class<?> clsClass$ = class$java$lang$String;
            if (clsClass$ == null) {
                clsClass$ = class$("java.lang.String");
                class$java$lang$String = clsClass$;
            }
            Method method = cls.getMethod("setFeature", clsClass$, Boolean.TYPE);
            method.invoke(objNewInstance, "http://xml.org/sax/features/validation", new Boolean(z));
            method.invoke(objNewInstance, "http://xml.org/sax/features/namespaces", new Boolean(false));
            if (z) {
                Class<?> clsClass$2 = class$org$xml$sax$ErrorHandler;
                if (clsClass$2 == null) {
                    clsClass$2 = class$("org.xml.sax.ErrorHandler");
                    class$org$xml$sax$ErrorHandler = clsClass$2;
                }
                cls.getMethod("setErrorHandler", clsClass$2).invoke(objNewInstance, new BuilderErrorHandler());
            }
            Class<?> clsClass$3 = class$org$xml$sax$InputSource;
            if (clsClass$3 == null) {
                clsClass$3 = class$("org.xml.sax.InputSource");
                class$org$xml$sax$InputSource = clsClass$3;
            }
            cls.getMethod("parse", clsClass$3).invoke(objNewInstance, new InputSource(inputStream));
            return (Document) cls.getMethod("getDocument", null).invoke(objNewInstance, null);
        } catch (InvocationTargetException e) {
            Throwable targetException = e.getTargetException();
            if (targetException instanceof SAXParseException) {
                SAXParseException sAXParseException = (SAXParseException) targetException;
                throw new JDOMException(new StringBuffer("Error on line ").append(sAXParseException.getLineNumber()).append(" of XML document: ").append(sAXParseException.getMessage()).toString(), sAXParseException);
            }
            if (targetException instanceof IOException) {
                throw ((IOException) targetException);
            }
            throw new JDOMException(targetException.getMessage(), targetException);
        } catch (Exception e2) {
            throw new JDOMException(new StringBuffer().append(e2.getClass().getName()).append(": ").append(e2.getMessage()).toString(), e2);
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
            return (Document) Class.forName("org.apache.xerces.dom.DocumentImpl").newInstance();
        } catch (Exception e) {
            throw new JDOMException(new StringBuffer().append(e.getClass().getName()).append(": ").append(e.getMessage()).append(" while creating document").toString(), e);
        }
    }
}
