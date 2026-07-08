package net.aihelp.core.util.elva.aiml;

import java.util.Arrays;
import java.util.HashSet;
import java.util.LinkedList;
import java.util.List;
import net.aihelp.core.util.elva.util.ParseUtil;
import org.xml.sax.Attributes;
import org.xml.sax.SAXException;
import org.xml.sax.helpers.DefaultHandler;

/* JADX INFO: loaded from: classes6.dex */
public class AIMLHandler extends DefaultHandler {
    private boolean ignoreWhitespace;
    private final java.util.Set<String> ignored;
    final AIMLStack stack;
    final StringBuilder text;

    public AIMLHandler(String... strArr) {
        HashSet hashSet = new HashSet();
        this.ignored = hashSet;
        this.text = new StringBuilder();
        this.ignoreWhitespace = true;
        this.stack = new AIMLStack();
        hashSet.addAll(Arrays.asList(strArr));
    }

    private String buildClassName(String str) {
        return "net.aihelp.core.util.elva.aiml." + str.substring(0, 1).toUpperCase() + str.substring(1).toLowerCase();
    }

    private void pushTextNode(Boolean bool) {
        String string = this.text.toString();
        StringBuilder sb = this.text;
        sb.delete(0, sb.length());
        if (bool.booleanValue()) {
            string = ParseUtil.blankSplit(string);
        }
        if (this.ignoreWhitespace) {
            string = string.replaceAll("[ ]{2,}", " ");
        }
        if ("".equals(string.trim())) {
            return;
        }
        this.stack.push(new Text(string));
    }

    private void updateIgnoreWhitespace(Attributes attributes) {
        try {
            this.ignoreWhitespace = !"preserve".equals(attributes.getValue("xml:space"));
        } catch (NullPointerException unused) {
        }
    }

    public List<Category> unload() {
        LinkedList linkedList = new LinkedList();
        while (true) {
            Object objPop = this.stack.pop();
            if (objPop == null) {
                return linkedList;
            }
            if (objPop instanceof Aiml) {
                linkedList.addAll(((Aiml) objPop).children());
            }
        }
    }

    @Override // org.xml.sax.helpers.DefaultHandler, org.xml.sax.ContentHandler
    public void characters(char[] cArr, int i, int i2) {
        this.text.append(cArr, i, i2);
    }

    @Override // org.xml.sax.helpers.DefaultHandler, org.xml.sax.ContentHandler
    public void startElement(String str, String str2, String str3, Attributes attributes) {
        if (this.ignored.contains(str3)) {
            return;
        }
        updateIgnoreWhitespace(attributes);
        pushTextNode(Boolean.valueOf(ParseUtil.needBlankSplit(str3)));
        try {
            this.stack.push(Class.forName(buildClassName(str3)).getConstructor(Attributes.class).newInstance(attributes));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override // org.xml.sax.helpers.DefaultHandler, org.xml.sax.ContentHandler
    public void endElement(String str, String str2, String str3) {
        if (this.ignored.contains(str3)) {
            return;
        }
        pushTextNode(Boolean.valueOf(ParseUtil.needBlankSplit(str3)));
        this.ignoreWhitespace = true;
        String strBuildClassName = buildClassName(str3);
        try {
            Class.forName(strBuildClassName);
            LinkedList linkedList = new LinkedList();
            while (true) {
                Object objPop = this.stack.pop();
                if (objPop == null) {
                    throw new SAXException("No matching start tag found for " + str3);
                }
                if (!strBuildClassName.equals(objPop.getClass().getName())) {
                    linkedList.add(0, (AIMLElement) objPop);
                } else {
                    try {
                        if (linkedList.size() > 0) {
                            ((AIMLElement) objPop).appendChildren(linkedList);
                        }
                        this.stack.push(objPop);
                        return;
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            }
        } catch (Exception e2) {
            e2.printStackTrace();
        }
    }
}
