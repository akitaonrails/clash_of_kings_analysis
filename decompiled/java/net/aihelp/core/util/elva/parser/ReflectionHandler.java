package net.aihelp.core.util.elva.parser;

import org.xml.sax.Attributes;
import org.xml.sax.helpers.DefaultHandler;

/* JADX INFO: loaded from: classes6.dex */
public class ReflectionHandler extends DefaultHandler {
    private ReflectionBuilder builder;

    public ReflectionHandler() {
        this.builder = null;
    }

    public ReflectionHandler(ReflectionBuilder reflectionBuilder) {
        this.builder = reflectionBuilder;
    }

    @Override // org.xml.sax.helpers.DefaultHandler, org.xml.sax.ContentHandler
    public void characters(char[] cArr, int i, int i2) {
        this.builder.characters(cArr, i, i2);
    }

    @Override // org.xml.sax.helpers.DefaultHandler, org.xml.sax.ContentHandler
    public void endElement(String str, String str2, String str3) {
        try {
            this.builder.getClass().getMethod("end" + str3.substring(0, 1).toUpperCase() + str3.substring(1), null).invoke(this.builder, null);
        } catch (NoSuchMethodException unused) {
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override // org.xml.sax.helpers.DefaultHandler, org.xml.sax.ContentHandler
    public void startElement(String str, String str2, String str3, Attributes attributes) {
        try {
            this.builder.getClass().getMethod("start" + str3.substring(0, 1).toUpperCase() + str3.substring(1), Attributes.class).invoke(this.builder, attributes);
        } catch (NoSuchMethodException unused) {
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public ReflectionBuilder getReflectionBuilder() {
        return this.builder;
    }

    public void setReflectionBuilder(ReflectionBuilder reflectionBuilder) {
        this.builder = reflectionBuilder;
    }
}
