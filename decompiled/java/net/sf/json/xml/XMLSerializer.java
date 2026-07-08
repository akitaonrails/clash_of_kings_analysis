package net.sf.json.xml;

import com.amazonaws.services.s3.internal.Constants;
import com.facebook.internal.NativeProtocol;
import com.facebook.internal.security.CertificateUtil;
import java.io.BufferedReader;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.io.StringReader;
import java.io.UnsupportedEncodingException;
import java.util.Map;
import java.util.TreeMap;
import net.sf.json.JSON;
import net.sf.json.JSONArray;
import net.sf.json.JSONException;
import net.sf.json.JSONFunction;
import net.sf.json.JSONNull;
import net.sf.json.JSONObject;
import net.sf.json.util.JSONUtils;
import nu.xom.Attribute;
import nu.xom.Builder;
import nu.xom.Document;
import nu.xom.Element;
import nu.xom.Elements;
import nu.xom.Serializer;
import nu.xom.Text;
import org.apache.commons.lang.ArrayUtils;
import org.apache.commons.lang.StringUtils;
import org.apache.commons.lang.exception.NestableRuntimeException;
import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;
import sfs2x.client.requests.buddylist.GoOnlineRequest;

/* JADX INFO: loaded from: classes6.dex */
public class XMLSerializer {
    private static final String[] EMPTY_ARRAY = new String[0];
    private static final String JSON_PREFIX = "json_";
    static /* synthetic */ Class class$net$sf$json$xml$XMLSerializer;
    private static final Log log;
    private String arrayName;
    private String elementName;
    private String[] expandableProperties;
    private boolean forceTopLevelObject;
    private boolean namespaceLenient;
    private String objectName;
    private boolean removeNamespacePrefixFromElements;
    private String rootName;
    private boolean skipNamespaces;
    private boolean skipWhitespace;
    private boolean trimSpaces;
    private boolean typeHintsCompatibility;
    private boolean typeHintsEnabled;
    private Map namespacesPerElement = new TreeMap();
    private Map rootNamespace = new TreeMap();

    static {
        Class clsClass$ = class$net$sf$json$xml$XMLSerializer;
        if (clsClass$ == null) {
            clsClass$ = class$("net.sf.json.xml.XMLSerializer");
            class$net$sf$json$xml$XMLSerializer = clsClass$;
        }
        log = LogFactory.getLog(clsClass$);
    }

    static /* synthetic */ Class class$(String str) {
        try {
            return Class.forName(str);
        } catch (ClassNotFoundException e) {
            throw new NoClassDefFoundError(e.getMessage());
        }
    }

    public XMLSerializer() {
        setObjectName(GoOnlineRequest.KEY_ONLINE);
        setArrayName("a");
        setElementName("e");
        setTypeHintsEnabled(true);
        setTypeHintsCompatibility(true);
        setNamespaceLenient(false);
        setSkipNamespaces(false);
        setRemoveNamespacePrefixFromElements(false);
        setTrimSpaces(false);
        setExpandableProperties(EMPTY_ARRAY);
        setSkipNamespaces(false);
    }

    public void addNamespace(String str, String str2) {
        addNamespace(str, str2, null);
    }

    public void addNamespace(String str, String str2, String str3) {
        if (StringUtils.isBlank(str2)) {
            return;
        }
        if (str == null) {
            str = "";
        }
        if (StringUtils.isBlank(str3)) {
            this.rootNamespace.put(str.trim(), str2.trim());
            return;
        }
        Map treeMap = (Map) this.namespacesPerElement.get(str3);
        if (treeMap == null) {
            treeMap = new TreeMap();
            this.namespacesPerElement.put(str3, treeMap);
        }
        treeMap.put(str, str2);
    }

    public void clearNamespaces() {
        this.rootNamespace.clear();
        this.namespacesPerElement.clear();
    }

    public void clearNamespaces(String str) {
        if (StringUtils.isBlank(str)) {
            this.rootNamespace.clear();
        } else {
            this.namespacesPerElement.remove(str);
        }
    }

    public String getArrayName() {
        return this.arrayName;
    }

    public String getElementName() {
        return this.elementName;
    }

    public String[] getExpandableProperties() {
        return this.expandableProperties;
    }

    public String getObjectName() {
        return this.objectName;
    }

    public String getRootName() {
        return this.rootName;
    }

    public boolean isForceTopLevelObject() {
        return this.forceTopLevelObject;
    }

    public boolean isNamespaceLenient() {
        return this.namespaceLenient;
    }

    public boolean isRemoveNamespacePrefixFromElements() {
        return this.removeNamespacePrefixFromElements;
    }

    public boolean isSkipNamespaces() {
        return this.skipNamespaces;
    }

    public boolean isSkipWhitespace() {
        return this.skipWhitespace;
    }

    public boolean isTrimSpaces() {
        return this.trimSpaces;
    }

    public boolean isTypeHintsCompatibility() {
        return this.typeHintsCompatibility;
    }

    public boolean isTypeHintsEnabled() {
        return this.typeHintsEnabled;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSON read(String str) throws NestableRuntimeException {
        try {
            Element rootElement = new Builder().build(new StringReader(str)).getRootElement();
            if (isNullObject(rootElement)) {
                return JSONNull.getInstance();
            }
            String type = getType(rootElement, JSONTypes.STRING);
            if (isArray(rootElement, true)) {
                JSON jsonProcessArrayElement = processArrayElement(rootElement, type);
                if (!this.forceTopLevelObject) {
                    return jsonProcessArrayElement;
                }
                return new JSONObject().element(removeNamespacePrefix(rootElement.getQualifiedName()), jsonProcessArrayElement);
            }
            JSON jsonProcessObjectElement = processObjectElement(rootElement, type);
            if (!this.forceTopLevelObject) {
                return jsonProcessObjectElement;
            }
            return new JSONObject().element(removeNamespacePrefix(rootElement.getQualifiedName()), jsonProcessObjectElement);
        } catch (Exception e) {
            throw new JSONException(e);
        } catch (JSONException e2) {
            throw e2;
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSON readFromFile(File file) throws NestableRuntimeException {
        if (file == null) {
            throw new JSONException("File is null");
        }
        if (!file.canRead()) {
            throw new JSONException("Can't read input file");
        }
        if (file.isDirectory()) {
            throw new JSONException("File is a directory");
        }
        try {
            return readFromStream(new FileInputStream(file));
        } catch (IOException e) {
            throw new JSONException(e);
        }
    }

    public JSON readFromFile(String str) {
        return readFromStream(Thread.currentThread().getContextClassLoader().getResourceAsStream(str));
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSON readFromStream(InputStream inputStream) throws NestableRuntimeException {
        try {
            StringBuffer stringBuffer = new StringBuffer();
            BufferedReader bufferedReader = new BufferedReader(new InputStreamReader(inputStream));
            while (true) {
                String line = bufferedReader.readLine();
                if (line != null) {
                    stringBuffer.append(line);
                } else {
                    return read(stringBuffer.toString());
                }
            }
        } catch (IOException e) {
            throw new JSONException(e);
        }
    }

    public void removeNamespace(String str) {
        removeNamespace(str, null);
    }

    public void removeNamespace(String str, String str2) {
        if (str == null) {
            str = "";
        }
        if (StringUtils.isBlank(str2)) {
            this.rootNamespace.remove(str.trim());
        } else {
            ((Map) this.namespacesPerElement.get(str2)).remove(str);
        }
    }

    public void setArrayName(String str) {
        if (StringUtils.isBlank(str)) {
            str = "a";
        }
        this.arrayName = str;
    }

    public void setElementName(String str) {
        if (StringUtils.isBlank(str)) {
            str = "e";
        }
        this.elementName = str;
    }

    public void setExpandableProperties(String[] strArr) {
        if (strArr == null) {
            strArr = EMPTY_ARRAY;
        }
        this.expandableProperties = strArr;
    }

    public void setForceTopLevelObject(boolean z) {
        this.forceTopLevelObject = z;
    }

    public void setNamespace(String str, String str2) {
        setNamespace(str, str2, null);
    }

    public void setNamespace(String str, String str2, String str3) {
        if (StringUtils.isBlank(str2)) {
            return;
        }
        if (str == null) {
            str = "";
        }
        if (StringUtils.isBlank(str3)) {
            this.rootNamespace.clear();
            this.rootNamespace.put(str.trim(), str2.trim());
            return;
        }
        Map treeMap = (Map) this.namespacesPerElement.get(str3);
        if (treeMap == null) {
            treeMap = new TreeMap();
            this.namespacesPerElement.put(str3, treeMap);
        }
        treeMap.clear();
        treeMap.put(str, str2);
    }

    public void setNamespaceLenient(boolean z) {
        this.namespaceLenient = z;
    }

    public void setObjectName(String str) {
        if (StringUtils.isBlank(str)) {
            str = GoOnlineRequest.KEY_ONLINE;
        }
        this.objectName = str;
    }

    public void setRemoveNamespacePrefixFromElements(boolean z) {
        this.removeNamespacePrefixFromElements = z;
    }

    public void setRootName(String str) {
        if (StringUtils.isBlank(str)) {
            str = null;
        }
        this.rootName = str;
    }

    public void setSkipNamespaces(boolean z) {
        this.skipNamespaces = z;
    }

    public void setSkipWhitespace(boolean z) {
        this.skipWhitespace = z;
    }

    public void setTrimSpaces(boolean z) {
        this.trimSpaces = z;
    }

    public void setTypeHintsCompatibility(boolean z) {
        this.typeHintsCompatibility = z;
    }

    public void setTypeHintsEnabled(boolean z) {
        this.typeHintsEnabled = z;
    }

    public String write(JSON json) {
        return write(json, null);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public String write(JSON json, String str) throws NestableRuntimeException {
        Element elementProcessJSONObject;
        if (JSONNull.getInstance().equals(json)) {
            Element elementNewElement = newElement(getRootName() == null ? getObjectName() : getRootName());
            elementNewElement.addAttribute(new Attribute(addJsonPrefix(Constants.NULL_VERSION_ID), "true"));
            return writeDocument(new Document(elementNewElement), str);
        }
        if (json instanceof JSONArray) {
            return writeDocument(new Document(processJSONArray((JSONArray) json, newElement(getRootName() == null ? getArrayName() : getRootName()), this.expandableProperties)), str);
        }
        JSONObject jSONObject = (JSONObject) json;
        if (jSONObject.isNullObject()) {
            elementProcessJSONObject = newElement(getObjectName());
            elementProcessJSONObject.addAttribute(new Attribute(addJsonPrefix(Constants.NULL_VERSION_ID), "true"));
        } else {
            elementProcessJSONObject = processJSONObject(jSONObject, newElement(getRootName() == null ? getObjectName() : getRootName()), this.expandableProperties, true);
        }
        return writeDocument(new Document(elementProcessJSONObject), str);
    }

    private String addJsonPrefix(String str) {
        return !isTypeHintsCompatibility() ? new StringBuffer(JSON_PREFIX).append(str).toString() : str;
    }

    private void addNameSpaceToElement(Element element) {
        String qualifiedName;
        if (element instanceof CustomElement) {
            qualifiedName = ((CustomElement) element).getQName();
        } else {
            qualifiedName = element.getQualifiedName();
        }
        Map map = (Map) this.namespacesPerElement.get(qualifiedName);
        if (map == null || map.isEmpty()) {
            return;
        }
        setNamespaceLenient(true);
        for (Map.Entry entry : map.entrySet()) {
            String str = (String) entry.getKey();
            String str2 = (String) entry.getValue();
            if (StringUtils.isBlank(str)) {
                element.setNamespaceURI(str2);
            } else {
                element.addNamespaceDeclaration(str, str2);
            }
        }
    }

    private boolean checkChildElements(Element element, boolean z) {
        int childCount = element.getChildCount();
        Elements childElements = element.getChildElements();
        int size = childElements.size();
        if (childCount == 1 && (element.getChild(0) instanceof Text)) {
            return z;
        }
        if (childCount == size) {
            if (size == 0) {
                return true;
            }
            if (size == 1) {
                return this.skipWhitespace || (element.getChild(0) instanceof Text);
            }
        }
        if (childCount > size) {
            for (int i = 0; i < childCount; i++) {
                Text child = element.getChild(i);
                if ((child instanceof Text) && StringUtils.isNotBlank(StringUtils.strip(child.getValue())) && !this.skipWhitespace) {
                    return false;
                }
            }
        }
        String qualifiedName = childElements.get(0).getQualifiedName();
        for (int i2 = 1; i2 < size; i2++) {
            if (qualifiedName.compareTo(childElements.get(i2).getQualifiedName()) != 0) {
                return false;
            }
        }
        return true;
    }

    private String getClass(Element element) {
        Attribute attribute = element.getAttribute(addJsonPrefix("class"));
        if (attribute != null) {
            String strTrim = attribute.getValue().trim();
            if (JSONTypes.OBJECT.compareToIgnoreCase(strTrim) == 0) {
                return JSONTypes.OBJECT;
            }
            if (JSONTypes.ARRAY.compareToIgnoreCase(strTrim) == 0) {
                return JSONTypes.ARRAY;
            }
        }
        return null;
    }

    private String getType(Element element) {
        return getType(element, null);
    }

    private String getType(Element element, String str) {
        Attribute attribute = element.getAttribute(addJsonPrefix("type"));
        if (attribute != null) {
            String strTrim = attribute.getValue().trim();
            if (JSONTypes.BOOLEAN.compareToIgnoreCase(strTrim) == 0) {
                return JSONTypes.BOOLEAN;
            }
            if (JSONTypes.NUMBER.compareToIgnoreCase(strTrim) == 0) {
                return JSONTypes.NUMBER;
            }
            if (JSONTypes.INTEGER.compareToIgnoreCase(strTrim) == 0) {
                return JSONTypes.INTEGER;
            }
            if (JSONTypes.FLOAT.compareToIgnoreCase(strTrim) == 0) {
                return JSONTypes.FLOAT;
            }
            if (JSONTypes.OBJECT.compareToIgnoreCase(strTrim) == 0) {
                return JSONTypes.OBJECT;
            }
            if (JSONTypes.ARRAY.compareToIgnoreCase(strTrim) == 0) {
                return JSONTypes.ARRAY;
            }
            if (JSONTypes.STRING.compareToIgnoreCase(strTrim) == 0) {
                return JSONTypes.STRING;
            }
            if (JSONTypes.FUNCTION.compareToIgnoreCase(strTrim) == 0) {
                return JSONTypes.FUNCTION;
            }
        } else if (str != null) {
            log.info(new StringBuffer("Using default type ").append(str).toString());
            return str;
        }
        return null;
    }

    private boolean hasNamespaces(Element element) {
        int i = 0;
        for (int i2 = 0; i2 < element.getNamespaceDeclarationCount(); i2++) {
            if (!StringUtils.isBlank(element.getNamespaceURI(element.getNamespacePrefix(i2)))) {
                i++;
            }
        }
        return i > 0;
    }

    private boolean isArray(Element element, boolean z) {
        String str = getClass(element);
        boolean zCheckChildElements = true;
        if (str == null || !str.equals(JSONTypes.ARRAY)) {
            if (element.getAttributeCount() == 0) {
                zCheckChildElements = checkChildElements(element, z);
            } else if (element.getAttributeCount() == 1 && (element.getAttribute(addJsonPrefix("class")) != null || element.getAttribute(addJsonPrefix("type")) != null)) {
                zCheckChildElements = checkChildElements(element, z);
            } else {
                zCheckChildElements = (element.getAttributeCount() != 2 || element.getAttribute(addJsonPrefix("class")) == null || element.getAttribute(addJsonPrefix("type")) == null) ? false : checkChildElements(element, z);
            }
        }
        if (zCheckChildElements) {
            for (int i = 0; i < element.getNamespaceDeclarationCount(); i++) {
                if (!StringUtils.isBlank(element.getNamespaceURI(element.getNamespacePrefix(i)))) {
                    return false;
                }
            }
        }
        return zCheckChildElements;
    }

    private boolean isFunction(Element element) {
        int attributeCount = element.getAttributeCount();
        if (attributeCount <= 0) {
            return false;
        }
        Attribute attribute = element.getAttribute(addJsonPrefix("type"));
        Attribute attribute2 = element.getAttribute(addJsonPrefix(NativeProtocol.WEB_DIALOG_PARAMS));
        if (attributeCount == 1 && attribute2 != null) {
            return true;
        }
        if (attributeCount != 2 || attribute2 == null || attribute == null) {
            return false;
        }
        return attribute.getValue().compareToIgnoreCase(JSONTypes.STRING) == 0 || attribute.getValue().compareToIgnoreCase(JSONTypes.FUNCTION) == 0;
    }

    private boolean isNullObject(Element element) {
        if (element.getChildCount() == 0) {
            if (element.getAttributeCount() == 0 || element.getAttribute(addJsonPrefix(Constants.NULL_VERSION_ID)) != null) {
                return true;
            }
            if (element.getAttributeCount() == 1 && (element.getAttribute(addJsonPrefix("class")) != null || element.getAttribute(addJsonPrefix("type")) != null)) {
                return true;
            }
            if (element.getAttributeCount() == 2 && element.getAttribute(addJsonPrefix("class")) != null && element.getAttribute(addJsonPrefix("type")) != null) {
                return true;
            }
        }
        return this.skipWhitespace && element.getChildCount() == 1 && (element.getChild(0) instanceof Text);
    }

    private boolean isObject(Element element, boolean z) {
        if (isArray(element, z) || isFunction(element)) {
            return false;
        }
        if (hasNamespaces(element)) {
            return true;
        }
        int attributeCount = element.getAttributeCount();
        if (attributeCount > 0) {
            int i = (element.getAttribute(addJsonPrefix(Constants.NULL_VERSION_ID)) == null ? 0 : 1) + (element.getAttribute(addJsonPrefix("class")) == null ? 0 : 1) + (element.getAttribute(addJsonPrefix("type")) == null ? 0 : 1);
            if (attributeCount != 1) {
                if (attributeCount != 2) {
                    if (attributeCount != 3 || i < 3) {
                        return true;
                    }
                } else if (i < 2) {
                    return true;
                }
            } else if (i == 0) {
                return true;
            }
        }
        if (element.getChildCount() == 1 && (element.getChild(0) instanceof Text)) {
            return z;
        }
        return true;
    }

    private Element newElement(String str) {
        if (str.indexOf(58) != -1) {
            this.namespaceLenient = true;
        }
        return this.namespaceLenient ? new CustomElement(str) : new Element(str);
    }

    private JSON processArrayElement(Element element, String str) {
        JSONArray jSONArray = new JSONArray();
        int childCount = element.getChildCount();
        for (int i = 0; i < childCount; i++) {
            Text child = element.getChild(i);
            if (child instanceof Text) {
                Text text = child;
                if (StringUtils.isNotBlank(StringUtils.strip(text.getValue()))) {
                    jSONArray.element(text.getValue());
                }
            } else if (child instanceof Element) {
                setValue(jSONArray, (Element) child, str);
            }
        }
        return jSONArray;
    }

    private Object processElement(Element element, String str) {
        if (isNullObject(element)) {
            return JSONNull.getInstance();
        }
        if (isArray(element, false)) {
            return processArrayElement(element, str);
        }
        if (isObject(element, false)) {
            return processObjectElement(element, str);
        }
        return trimSpaceFromValue(element.getValue());
    }

    private Element processJSONArray(JSONArray jSONArray, Element element, String[] strArr) {
        int size = jSONArray.size();
        for (int i = 0; i < size; i++) {
            element.appendChild(processJSONValue(jSONArray.get(i), element, null, strArr));
        }
        return element;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Removed duplicated region for block: B:58:0x0136  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private nu.xom.Element processJSONObject(net.sf.json.JSONObject r11, nu.xom.Element r12, java.lang.String[] r13, boolean r14) throws org.apache.commons.lang.exception.NestableRuntimeException {
        /*
            Method dump skipped, instruction units count: 329
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: net.sf.json.xml.XMLSerializer.processJSONObject(net.sf.json.JSONObject, nu.xom.Element, java.lang.String[], boolean):nu.xom.Element");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private Element processJSONValue(Object obj, Element element, Element element2, String[] strArr) throws NestableRuntimeException {
        if (element2 == null) {
            element2 = newElement(getElementName());
        }
        if (JSONUtils.isBoolean(obj)) {
            if (isTypeHintsEnabled()) {
                element2.addAttribute(new Attribute(addJsonPrefix("type"), JSONTypes.BOOLEAN));
            }
            element2.appendChild(obj.toString());
            return element2;
        }
        if (JSONUtils.isNumber(obj)) {
            if (isTypeHintsEnabled()) {
                element2.addAttribute(new Attribute(addJsonPrefix("type"), JSONTypes.NUMBER));
            }
            element2.appendChild(obj.toString());
            return element2;
        }
        if (JSONUtils.isFunction(obj)) {
            if (obj instanceof String) {
                obj = JSONFunction.parse((String) obj);
            }
            JSONFunction jSONFunction = (JSONFunction) obj;
            if (isTypeHintsEnabled()) {
                element2.addAttribute(new Attribute(addJsonPrefix("type"), JSONTypes.FUNCTION));
            }
            String strSubstring = ArrayUtils.toString(jSONFunction.getParams()).substring(1);
            element2.addAttribute(new Attribute(addJsonPrefix(NativeProtocol.WEB_DIALOG_PARAMS), strSubstring.substring(0, strSubstring.length() - 1)));
            element2.appendChild(new Text(new StringBuffer("<![CDATA[").append(jSONFunction.getText()).append("]]>").toString()));
            return element2;
        }
        if (JSONUtils.isString(obj)) {
            if (isTypeHintsEnabled()) {
                element2.addAttribute(new Attribute(addJsonPrefix("type"), JSONTypes.STRING));
            }
            element2.appendChild(obj.toString());
            return element2;
        }
        if (obj instanceof JSONArray) {
            if (isTypeHintsEnabled()) {
                element2.addAttribute(new Attribute(addJsonPrefix("class"), JSONTypes.ARRAY));
            }
            return processJSONArray((JSONArray) obj, element2, strArr);
        }
        if (obj instanceof JSONObject) {
            if (isTypeHintsEnabled()) {
                element2.addAttribute(new Attribute(addJsonPrefix("class"), JSONTypes.OBJECT));
            }
            return processJSONObject((JSONObject) obj, element2, strArr, false);
        }
        if (!JSONUtils.isNull(obj)) {
            return element2;
        }
        if (isTypeHintsEnabled()) {
            element2.addAttribute(new Attribute(addJsonPrefix("class"), JSONTypes.OBJECT));
        }
        element2.addAttribute(new Attribute(addJsonPrefix(Constants.NULL_VERSION_ID), "true"));
        return element2;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private JSON processObjectElement(Element element, String str) throws NestableRuntimeException {
        if (isNullObject(element)) {
            return JSONNull.getInstance();
        }
        JSONObject jSONObject = new JSONObject();
        if (!this.skipNamespaces) {
            for (int i = 0; i < element.getNamespaceDeclarationCount(); i++) {
                String namespacePrefix = element.getNamespacePrefix(i);
                String namespaceURI = element.getNamespaceURI(namespacePrefix);
                if (!StringUtils.isBlank(namespaceURI)) {
                    if (!StringUtils.isBlank(namespacePrefix)) {
                        namespacePrefix = new StringBuffer(CertificateUtil.DELIMITER).append(namespacePrefix).toString();
                    }
                    setOrAccumulate(jSONObject, new StringBuffer("@xmlns").append(namespacePrefix).toString(), trimSpaceFromValue(namespaceURI));
                }
            }
        }
        int attributeCount = element.getAttributeCount();
        for (int i2 = 0; i2 < attributeCount; i2++) {
            Attribute attribute = element.getAttribute(i2);
            String qualifiedName = attribute.getQualifiedName();
            if (!isTypeHintsEnabled() || (addJsonPrefix("class").compareToIgnoreCase(qualifiedName) != 0 && addJsonPrefix("type").compareToIgnoreCase(qualifiedName) != 0)) {
                setOrAccumulate(jSONObject, new StringBuffer("@").append(removeNamespacePrefix(qualifiedName)).toString(), trimSpaceFromValue(attribute.getValue()));
            }
        }
        int childCount = element.getChildCount();
        for (int i3 = 0; i3 < childCount; i3++) {
            Text child = element.getChild(i3);
            if (child instanceof Text) {
                Text text = child;
                if (StringUtils.isNotBlank(StringUtils.strip(text.getValue()))) {
                    setOrAccumulate(jSONObject, "#text", trimSpaceFromValue(text.getValue()));
                }
            } else if (child instanceof Element) {
                setValue(jSONObject, (Element) child, str);
            }
        }
        return jSONObject;
    }

    private String removeNamespacePrefix(String str) {
        int iIndexOf;
        return (!isRemoveNamespacePrefixFromElements() || (iIndexOf = str.indexOf(58)) == -1) ? str : str.substring(iIndexOf + 1);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private void setOrAccumulate(JSONObject jSONObject, String str, Object obj) throws NestableRuntimeException {
        if (jSONObject.has(str)) {
            jSONObject.accumulate(str, obj);
            Object obj2 = jSONObject.get(str);
            if (obj2 instanceof JSONArray) {
                ((JSONArray) obj2).setExpandElements(true);
                return;
            }
            return;
        }
        jSONObject.element(str, obj);
    }

    private void setValue(JSONArray jSONArray, Element element, String str) {
        String str2 = getClass(element);
        String type = getType(element);
        if (type == null) {
            type = str;
        }
        if (hasNamespaces(element) && !this.skipNamespaces) {
            jSONArray.element(simplifyValue(null, processElement(element, type)));
            return;
        }
        if (element.getAttributeCount() > 0) {
            if (isFunction(element)) {
                jSONArray.element(new JSONFunction(StringUtils.split(element.getAttribute(addJsonPrefix(NativeProtocol.WEB_DIALOG_PARAMS)).getValue(), ","), element.getValue()));
                return;
            } else {
                jSONArray.element(simplifyValue(null, processElement(element, type)));
                return;
            }
        }
        if (str2 != null) {
            if (str2.compareToIgnoreCase(JSONTypes.ARRAY) == 0) {
                jSONArray.element(processArrayElement(element, type));
                return;
            } else if (str2.compareToIgnoreCase(JSONTypes.OBJECT) == 0) {
                jSONArray.element(simplifyValue(null, processObjectElement(element, type)));
                return;
            }
        }
        if (type.compareToIgnoreCase(JSONTypes.BOOLEAN) == 0) {
            jSONArray.element(Boolean.valueOf(element.getValue()));
            return;
        }
        if (type.compareToIgnoreCase(JSONTypes.NUMBER) == 0) {
            try {
                jSONArray.element(Integer.valueOf(element.getValue()));
                return;
            } catch (NumberFormatException unused) {
                jSONArray.element(Double.valueOf(element.getValue()));
                return;
            }
        }
        if (type.compareToIgnoreCase(JSONTypes.INTEGER) == 0) {
            jSONArray.element(Integer.valueOf(element.getValue()));
            return;
        }
        if (type.compareToIgnoreCase(JSONTypes.FLOAT) == 0) {
            jSONArray.element(Double.valueOf(element.getValue()));
            return;
        }
        if (type.compareToIgnoreCase(JSONTypes.FUNCTION) == 0) {
            String value = element.getValue();
            Attribute attribute = element.getAttribute(addJsonPrefix(NativeProtocol.WEB_DIALOG_PARAMS));
            jSONArray.element(new JSONFunction(attribute != null ? StringUtils.split(attribute.getValue(), ",") : null, value));
        } else if (type.compareToIgnoreCase(JSONTypes.STRING) == 0) {
            Attribute attribute2 = element.getAttribute(addJsonPrefix(NativeProtocol.WEB_DIALOG_PARAMS));
            if (attribute2 != null) {
                jSONArray.element(new JSONFunction(StringUtils.split(attribute2.getValue(), ","), element.getValue()));
                return;
            }
            if (isArray(element, false)) {
                jSONArray.element(processArrayElement(element, str));
            } else if (isObject(element, false)) {
                jSONArray.element(simplifyValue(null, processObjectElement(element, str)));
            } else {
                jSONArray.element(trimSpaceFromValue(element.getValue()));
            }
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private void setValue(JSONObject jSONObject, Element element, String str) throws NestableRuntimeException {
        String str2 = getClass(element);
        String type = getType(element);
        if (type == null) {
            type = str;
        }
        String strRemoveNamespacePrefix = removeNamespacePrefix(element.getQualifiedName());
        if (hasNamespaces(element) && !this.skipNamespaces) {
            setOrAccumulate(jSONObject, strRemoveNamespacePrefix, simplifyValue(jSONObject, processElement(element, type)));
            return;
        }
        if (element.getAttributeCount() > 0 && isFunction(element)) {
            setOrAccumulate(jSONObject, strRemoveNamespacePrefix, new JSONFunction(StringUtils.split(element.getAttribute(addJsonPrefix(NativeProtocol.WEB_DIALOG_PARAMS)).getValue(), ","), element.getValue()));
            return;
        }
        if (str2 != null) {
            if (str2.compareToIgnoreCase(JSONTypes.ARRAY) == 0) {
                setOrAccumulate(jSONObject, strRemoveNamespacePrefix, processArrayElement(element, type));
                return;
            } else if (str2.compareToIgnoreCase(JSONTypes.OBJECT) == 0) {
                setOrAccumulate(jSONObject, strRemoveNamespacePrefix, simplifyValue(jSONObject, processObjectElement(element, type)));
                return;
            }
        }
        if (type.compareToIgnoreCase(JSONTypes.BOOLEAN) == 0) {
            setOrAccumulate(jSONObject, strRemoveNamespacePrefix, Boolean.valueOf(element.getValue()));
            return;
        }
        if (type.compareToIgnoreCase(JSONTypes.NUMBER) == 0) {
            try {
                setOrAccumulate(jSONObject, strRemoveNamespacePrefix, Integer.valueOf(element.getValue()));
                return;
            } catch (NumberFormatException unused) {
                setOrAccumulate(jSONObject, strRemoveNamespacePrefix, Double.valueOf(element.getValue()));
                return;
            }
        }
        if (type.compareToIgnoreCase(JSONTypes.INTEGER) == 0) {
            setOrAccumulate(jSONObject, strRemoveNamespacePrefix, Integer.valueOf(element.getValue()));
            return;
        }
        if (type.compareToIgnoreCase(JSONTypes.FLOAT) == 0) {
            setOrAccumulate(jSONObject, strRemoveNamespacePrefix, Double.valueOf(element.getValue()));
            return;
        }
        if (type.compareToIgnoreCase(JSONTypes.FUNCTION) == 0) {
            String value = element.getValue();
            Attribute attribute = element.getAttribute(addJsonPrefix(NativeProtocol.WEB_DIALOG_PARAMS));
            setOrAccumulate(jSONObject, strRemoveNamespacePrefix, new JSONFunction(attribute != null ? StringUtils.split(attribute.getValue(), ",") : null, value));
        } else if (type.compareToIgnoreCase(JSONTypes.STRING) == 0) {
            Attribute attribute2 = element.getAttribute(addJsonPrefix(NativeProtocol.WEB_DIALOG_PARAMS));
            if (attribute2 != null) {
                setOrAccumulate(jSONObject, strRemoveNamespacePrefix, new JSONFunction(StringUtils.split(attribute2.getValue(), ","), element.getValue()));
                return;
            }
            if (isArray(element, false)) {
                setOrAccumulate(jSONObject, strRemoveNamespacePrefix, processArrayElement(element, str));
            } else if (isObject(element, false)) {
                setOrAccumulate(jSONObject, strRemoveNamespacePrefix, simplifyValue(jSONObject, processObjectElement(element, str)));
            } else {
                setOrAccumulate(jSONObject, strRemoveNamespacePrefix, trimSpaceFromValue(element.getValue()));
            }
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private Object simplifyValue(JSONObject jSONObject, Object obj) throws NestableRuntimeException {
        if (obj instanceof JSONObject) {
            JSONObject jSONObject2 = (JSONObject) obj;
            if (jSONObject != null) {
                for (Map.Entry entry : jSONObject.entrySet()) {
                    String str = (String) entry.getKey();
                    Object value = entry.getValue();
                    if (str.startsWith("@xmlns") && value.equals(jSONObject2.opt(str))) {
                        jSONObject2.remove(str);
                    }
                }
            }
            if (jSONObject2.size() == 1 && jSONObject2.has("#text")) {
                return jSONObject2.get("#text");
            }
        }
        return obj;
    }

    private String trimSpaceFromValue(String str) {
        return isTrimSpaces() ? str.trim() : str;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private String writeDocument(Document document, String str) throws NestableRuntimeException {
        ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
        try {
            XomSerializer xomSerializer = str == null ? new XomSerializer(this, byteArrayOutputStream) : new XomSerializer(this, byteArrayOutputStream, str);
            xomSerializer.write(document);
            try {
                return byteArrayOutputStream.toString(xomSerializer.getEncoding());
            } catch (UnsupportedEncodingException e) {
                throw new JSONException(e);
            }
        } catch (IOException e2) {
            throw new JSONException(e2);
        }
    }

    private static class CustomElement extends Element {
        private String prefix;

        private static String getName(String str) {
            int iIndexOf = str.indexOf(58);
            return iIndexOf != -1 ? str.substring(iIndexOf + 1) : str;
        }

        private static String getPrefix(String str) {
            int iIndexOf = str.indexOf(58);
            if (iIndexOf != -1) {
                return str.substring(0, iIndexOf);
            }
            return "";
        }

        public CustomElement(String str) {
            super(getName(str));
            this.prefix = getPrefix(str);
        }

        public final String getQName() {
            if (this.prefix.length() == 0) {
                return getLocalName();
            }
            return new StringBuffer().append(this.prefix).append(CertificateUtil.DELIMITER).append(getLocalName()).toString();
        }
    }

    private class XomSerializer extends Serializer {
        private final /* synthetic */ XMLSerializer this$0;

        public XomSerializer(XMLSerializer xMLSerializer, OutputStream outputStream) {
            super(outputStream);
            this.this$0 = xMLSerializer;
        }

        public XomSerializer(XMLSerializer xMLSerializer, OutputStream outputStream, String str) throws UnsupportedEncodingException {
            super(outputStream, str);
            this.this$0 = xMLSerializer;
        }

        protected void write(Text text) throws IOException {
            String value = text.getValue();
            if (value.startsWith("<![CDATA[") && value.endsWith("]]>")) {
                String strSubstring = value.substring(9).substring(0, r5.length() - 3);
                writeRaw("<![CDATA[");
                writeRaw(strSubstring);
                writeRaw("]]>");
                return;
            }
            super.write(text);
        }

        protected void writeEmptyElementTag(Element element) throws IOException {
            if ((element instanceof CustomElement) && this.this$0.isNamespaceLenient()) {
                writeTagBeginning((CustomElement) element);
                writeRaw("/>");
            } else {
                super.writeEmptyElementTag(element);
            }
        }

        protected void writeEndTag(Element element) throws IOException {
            if ((element instanceof CustomElement) && this.this$0.isNamespaceLenient()) {
                writeRaw("</");
                writeRaw(((CustomElement) element).getQName());
                writeRaw(">");
                return;
            }
            super.writeEndTag(element);
        }

        protected void writeNamespaceDeclaration(String str, String str2) throws IOException {
            if (StringUtils.isBlank(str2)) {
                return;
            }
            super.writeNamespaceDeclaration(str, str2);
        }

        protected void writeStartTag(Element element) throws IOException {
            if ((element instanceof CustomElement) && this.this$0.isNamespaceLenient()) {
                writeTagBeginning((CustomElement) element);
                writeRaw(">");
            } else {
                super.writeStartTag(element);
            }
        }

        private void writeTagBeginning(CustomElement customElement) throws IOException {
            writeRaw("<");
            writeRaw(customElement.getQName());
            writeAttributes(customElement);
            writeNamespaceDeclarations(customElement);
        }
    }
}
