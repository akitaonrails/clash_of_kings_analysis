package org.jdom.input;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.Reader;
import java.net.MalformedURLException;
import java.net.URL;
import java.util.HashMap;
import org.apache.commons.io.IOUtils;
import org.jdom.DefaultJDOMFactory;
import org.jdom.Document;
import org.jdom.JDOMException;
import org.jdom.JDOMFactory;
import org.xml.sax.DTDHandler;
import org.xml.sax.EntityResolver;
import org.xml.sax.ErrorHandler;
import org.xml.sax.InputSource;
import org.xml.sax.SAXException;
import org.xml.sax.SAXNotRecognizedException;
import org.xml.sax.SAXNotSupportedException;
import org.xml.sax.SAXParseException;
import org.xml.sax.XMLFilter;
import org.xml.sax.XMLReader;
import org.xml.sax.helpers.XMLReaderFactory;

/* JADX INFO: loaded from: classes7.dex */
public class SAXBuilder {
    private static final String CVS_ID = "@(#) $RCSfile: SAXBuilder.java,v $ $Revision: 1.92 $ $Date: 2007/11/10 05:29:00 $ $Name: jdom_1_1 $";
    private static final String DEFAULT_SAX_DRIVER = "org.apache.xerces.parsers.SAXParser";
    static /* synthetic */ Class class$java$util$Map;
    private boolean expand;
    private JDOMFactory factory;
    private HashMap features;
    private boolean ignoringBoundaryWhite;
    private boolean ignoringWhite;
    private HashMap properties;
    private boolean reuseParser;
    private DTDHandler saxDTDHandler;
    private String saxDriverClass;
    private EntityResolver saxEntityResolver;
    private ErrorHandler saxErrorHandler;
    private XMLReader saxParser;
    private XMLFilter saxXMLFilter;
    private boolean validate;

    public SAXBuilder() {
        this(false);
    }

    public SAXBuilder(boolean z) {
        this.expand = true;
        this.saxErrorHandler = null;
        this.saxEntityResolver = null;
        this.saxDTDHandler = null;
        this.saxXMLFilter = null;
        this.factory = new DefaultJDOMFactory();
        this.ignoringWhite = false;
        this.ignoringBoundaryWhite = false;
        this.features = new HashMap(5);
        this.properties = new HashMap(5);
        this.reuseParser = true;
        this.saxParser = null;
        this.validate = z;
    }

    public SAXBuilder(String str) {
        this(str, false);
    }

    public SAXBuilder(String str, boolean z) {
        this.expand = true;
        this.saxErrorHandler = null;
        this.saxEntityResolver = null;
        this.saxDTDHandler = null;
        this.saxXMLFilter = null;
        this.factory = new DefaultJDOMFactory();
        this.ignoringWhite = false;
        this.ignoringBoundaryWhite = false;
        this.features = new HashMap(5);
        this.properties = new HashMap(5);
        this.reuseParser = true;
        this.saxParser = null;
        this.saxDriverClass = str;
        this.validate = z;
    }

    public String getDriverClass() {
        return this.saxDriverClass;
    }

    public JDOMFactory getFactory() {
        return this.factory;
    }

    public void setFactory(JDOMFactory jDOMFactory) {
        this.factory = jDOMFactory;
    }

    public boolean getValidation() {
        return this.validate;
    }

    public void setValidation(boolean z) {
        this.validate = z;
    }

    public ErrorHandler getErrorHandler() {
        return this.saxErrorHandler;
    }

    public void setErrorHandler(ErrorHandler errorHandler) {
        this.saxErrorHandler = errorHandler;
    }

    public EntityResolver getEntityResolver() {
        return this.saxEntityResolver;
    }

    public void setEntityResolver(EntityResolver entityResolver) {
        this.saxEntityResolver = entityResolver;
    }

    public DTDHandler getDTDHandler() {
        return this.saxDTDHandler;
    }

    public void setDTDHandler(DTDHandler dTDHandler) {
        this.saxDTDHandler = dTDHandler;
    }

    public XMLFilter getXMLFilter() {
        return this.saxXMLFilter;
    }

    public void setXMLFilter(XMLFilter xMLFilter) {
        this.saxXMLFilter = xMLFilter;
    }

    public boolean getIgnoringElementContentWhitespace() {
        return this.ignoringWhite;
    }

    public void setIgnoringElementContentWhitespace(boolean z) {
        this.ignoringWhite = z;
    }

    public boolean getIgnoringBoundaryWhitespace() {
        return this.ignoringBoundaryWhite;
    }

    public void setIgnoringBoundaryWhitespace(boolean z) {
        this.ignoringBoundaryWhite = z;
    }

    public boolean getReuseParser() {
        return this.reuseParser;
    }

    public void setReuseParser(boolean z) {
        this.reuseParser = z;
        this.saxParser = null;
    }

    public void setFeature(String str, boolean z) {
        this.features.put(str, new Boolean(z));
    }

    public void setProperty(String str, Object obj) {
        this.properties.put(str, obj);
    }

    public Document build(InputSource inputSource) throws JDOMException, IOException {
        SAXHandler sAXHandlerCreateContentHandler;
        SAXHandler sAXHandler = null;
        try {
            sAXHandlerCreateContentHandler = createContentHandler();
        } catch (SAXParseException e) {
            e = e;
            sAXHandlerCreateContentHandler = null;
        } catch (SAXException e2) {
            e = e2;
        }
        try {
            configureContentHandler(sAXHandlerCreateContentHandler);
            XMLReader xMLReaderCreateParser = this.saxParser;
            if (xMLReaderCreateParser == null) {
                xMLReaderCreateParser = createParser();
                XMLFilter xMLFilter = this.saxXMLFilter;
                if (xMLFilter != null) {
                    while (xMLFilter.getParent() instanceof XMLFilter) {
                        xMLFilter = (XMLFilter) xMLFilter.getParent();
                    }
                    xMLFilter.setParent(xMLReaderCreateParser);
                    xMLReaderCreateParser = this.saxXMLFilter;
                }
                configureParser(xMLReaderCreateParser, sAXHandlerCreateContentHandler);
                if (this.reuseParser) {
                    this.saxParser = xMLReaderCreateParser;
                }
            } else {
                configureParser(xMLReaderCreateParser, sAXHandlerCreateContentHandler);
            }
            xMLReaderCreateParser.parse(inputSource);
            return sAXHandlerCreateContentHandler.getDocument();
        } catch (SAXParseException e3) {
            e = e3;
            Document document = sAXHandlerCreateContentHandler.getDocument();
            Document document2 = document.hasRootElement() ? document : null;
            String systemId = e.getSystemId();
            if (systemId != null) {
                throw new JDOMParseException(new StringBuffer().append("Error on line ").append(e.getLineNumber()).append(" of document ").append(systemId).toString(), e, document2);
            }
            throw new JDOMParseException(new StringBuffer().append("Error on line ").append(e.getLineNumber()).toString(), e, document2);
        } catch (SAXException e4) {
            e = e4;
            sAXHandler = sAXHandlerCreateContentHandler;
            throw new JDOMParseException(new StringBuffer().append("Error in building: ").append(e.getMessage()).toString(), e, sAXHandler.getDocument());
        }
    }

    protected SAXHandler createContentHandler() {
        return new SAXHandler(this.factory);
    }

    protected void configureContentHandler(SAXHandler sAXHandler) {
        sAXHandler.setExpandEntities(this.expand);
        sAXHandler.setIgnoringElementContentWhitespace(this.ignoringWhite);
        sAXHandler.setIgnoringBoundaryWhitespace(this.ignoringBoundaryWhite);
    }

    protected XMLReader createParser() throws JDOMException {
        XMLReader xMLReaderCreateXMLReader;
        String str = this.saxDriverClass;
        if (str != null) {
            try {
                xMLReaderCreateXMLReader = XMLReaderFactory.createXMLReader(str);
                setFeaturesAndProperties(xMLReaderCreateXMLReader, true);
            } catch (SAXException e) {
                throw new JDOMException(new StringBuffer("Could not load ").append(this.saxDriverClass).toString(), e);
            }
        } else {
            xMLReaderCreateXMLReader = null;
            try {
                try {
                    Class<?> cls = Class.forName("org.jdom.input.JAXPParserFactory");
                    Class<?> clsClass$ = class$java$util$Map;
                    if (clsClass$ == null) {
                        clsClass$ = class$("java.util.Map");
                        class$java$util$Map = clsClass$;
                    }
                    Class<?> clsClass$2 = class$java$util$Map;
                    if (clsClass$2 == null) {
                        clsClass$2 = class$("java.util.Map");
                        class$java$util$Map = clsClass$2;
                    }
                    XMLReader xMLReader = (XMLReader) cls.getMethod("createParser", Boolean.TYPE, clsClass$, clsClass$2).invoke(null, new Boolean(this.validate), this.features, this.properties);
                    try {
                        setFeaturesAndProperties(xMLReader, false);
                    } catch (Exception | NoClassDefFoundError unused) {
                    }
                    xMLReaderCreateXMLReader = xMLReader;
                } catch (JDOMException e2) {
                    throw e2;
                }
            } catch (Exception | NoClassDefFoundError unused2) {
            }
        }
        if (xMLReaderCreateXMLReader != null) {
            return xMLReaderCreateXMLReader;
        }
        try {
            XMLReader xMLReaderCreateXMLReader2 = XMLReaderFactory.createXMLReader(DEFAULT_SAX_DRIVER);
            this.saxDriverClass = xMLReaderCreateXMLReader2.getClass().getName();
            setFeaturesAndProperties(xMLReaderCreateXMLReader2, true);
            return xMLReaderCreateXMLReader2;
        } catch (SAXException e3) {
            throw new JDOMException("Could not load default SAX parser: org.apache.xerces.parsers.SAXParser", e3);
        }
    }

    static /* synthetic */ Class class$(String str) {
        try {
            return Class.forName(str);
        } catch (ClassNotFoundException e) {
            throw new NoClassDefFoundError(e.getMessage());
        }
    }

    protected void configureParser(XMLReader xMLReader, SAXHandler sAXHandler) throws JDOMException {
        xMLReader.setContentHandler(sAXHandler);
        EntityResolver entityResolver = this.saxEntityResolver;
        if (entityResolver != null) {
            xMLReader.setEntityResolver(entityResolver);
        }
        DTDHandler dTDHandler = this.saxDTDHandler;
        if (dTDHandler != null) {
            xMLReader.setDTDHandler(dTDHandler);
        } else {
            xMLReader.setDTDHandler(sAXHandler);
        }
        ErrorHandler errorHandler = this.saxErrorHandler;
        if (errorHandler != null) {
            xMLReader.setErrorHandler(errorHandler);
        } else {
            xMLReader.setErrorHandler(new BuilderErrorHandler());
        }
        try {
            try {
                xMLReader.setProperty("http://xml.org/sax/handlers/LexicalHandler", sAXHandler);
            } catch (SAXNotRecognizedException | SAXNotSupportedException unused) {
                xMLReader.setProperty("http://xml.org/sax/properties/lexical-handler", sAXHandler);
            }
        } catch (SAXNotRecognizedException | SAXNotSupportedException unused2) {
        }
        if (this.expand) {
            return;
        }
        try {
            xMLReader.setProperty("http://xml.org/sax/properties/declaration-handler", sAXHandler);
        } catch (SAXNotRecognizedException | SAXNotSupportedException unused3) {
        }
    }

    private void setFeaturesAndProperties(XMLReader xMLReader, boolean z) throws JDOMException {
        for (String str : this.features.keySet()) {
            internalSetFeature(xMLReader, str, ((Boolean) this.features.get(str)).booleanValue(), str);
        }
        for (String str2 : this.properties.keySet()) {
            internalSetProperty(xMLReader, str2, this.properties.get(str2), str2);
        }
        if (z) {
            try {
                internalSetFeature(xMLReader, "http://xml.org/sax/features/validation", this.validate, "Validation");
            } catch (JDOMException e) {
                if (this.validate) {
                    throw e;
                }
            }
            internalSetFeature(xMLReader, "http://xml.org/sax/features/namespaces", true, "Namespaces");
            internalSetFeature(xMLReader, "http://xml.org/sax/features/namespace-prefixes", true, "Namespace prefixes");
        }
        try {
            boolean feature = xMLReader.getFeature("http://xml.org/sax/features/external-general-entities");
            boolean z2 = this.expand;
            if (feature != z2) {
                xMLReader.setFeature("http://xml.org/sax/features/external-general-entities", z2);
            }
        } catch (SAXNotRecognizedException | SAXNotSupportedException unused) {
        }
    }

    private void internalSetFeature(XMLReader xMLReader, String str, boolean z, String str2) throws JDOMException {
        try {
            xMLReader.setFeature(str, z);
        } catch (SAXNotRecognizedException unused) {
            throw new JDOMException(new StringBuffer().append(str2).append(" feature not recognized for SAX driver ").append(xMLReader.getClass().getName()).toString());
        } catch (SAXNotSupportedException unused2) {
            throw new JDOMException(new StringBuffer().append(str2).append(" feature not supported for SAX driver ").append(xMLReader.getClass().getName()).toString());
        }
    }

    private void internalSetProperty(XMLReader xMLReader, String str, Object obj, String str2) throws JDOMException {
        try {
            xMLReader.setProperty(str, obj);
        } catch (SAXNotRecognizedException unused) {
            throw new JDOMException(new StringBuffer().append(str2).append(" property not recognized for SAX driver ").append(xMLReader.getClass().getName()).toString());
        } catch (SAXNotSupportedException unused2) {
            throw new JDOMException(new StringBuffer().append(str2).append(" property not supported for SAX driver ").append(xMLReader.getClass().getName()).toString());
        }
    }

    public Document build(InputStream inputStream) throws JDOMException, IOException {
        return build(new InputSource(inputStream));
    }

    public Document build(File file) throws JDOMException, IOException {
        try {
            return build(fileToURL(file));
        } catch (MalformedURLException e) {
            throw new JDOMException("Error in building", e);
        }
    }

    public Document build(URL url) throws JDOMException, IOException {
        return build(new InputSource(url.toExternalForm()));
    }

    public Document build(InputStream inputStream, String str) throws JDOMException, IOException {
        InputSource inputSource = new InputSource(inputStream);
        inputSource.setSystemId(str);
        return build(inputSource);
    }

    public Document build(Reader reader) throws JDOMException, IOException {
        return build(new InputSource(reader));
    }

    public Document build(Reader reader, String str) throws JDOMException, IOException {
        InputSource inputSource = new InputSource(reader);
        inputSource.setSystemId(str);
        return build(inputSource);
    }

    public Document build(String str) throws JDOMException, IOException {
        return build(new InputSource(str));
    }

    private static URL fileToURL(File file) throws MalformedURLException {
        StringBuffer stringBuffer = new StringBuffer();
        String absolutePath = file.getAbsolutePath();
        if (File.separatorChar != '/') {
            absolutePath = absolutePath.replace(File.separatorChar, IOUtils.DIR_SEPARATOR_UNIX);
        }
        if (!absolutePath.startsWith("/")) {
            stringBuffer.append(IOUtils.DIR_SEPARATOR_UNIX);
        }
        int length = absolutePath.length();
        for (int i = 0; i < length; i++) {
            char cCharAt = absolutePath.charAt(i);
            if (cCharAt == ' ') {
                stringBuffer.append("%20");
            } else if (cCharAt == '#') {
                stringBuffer.append("%23");
            } else if (cCharAt == '%') {
                stringBuffer.append("%25");
            } else if (cCharAt == '&') {
                stringBuffer.append("%26");
            } else if (cCharAt == ';') {
                stringBuffer.append("%3B");
            } else if (cCharAt == '<') {
                stringBuffer.append("%3C");
            } else if (cCharAt == '=') {
                stringBuffer.append("%3D");
            } else if (cCharAt == '>') {
                stringBuffer.append("%3E");
            } else if (cCharAt == '?') {
                stringBuffer.append("%3F");
            } else if (cCharAt == '~') {
                stringBuffer.append("%7E");
            } else {
                stringBuffer.append(cCharAt);
            }
        }
        if (!absolutePath.endsWith("/") && file.isDirectory()) {
            stringBuffer.append(IOUtils.DIR_SEPARATOR_UNIX);
        }
        return new URL("file", "", stringBuffer.toString());
    }

    public boolean getExpandEntities() {
        return this.expand;
    }

    public void setExpandEntities(boolean z) {
        this.expand = z;
    }
}
