package net.aihelp.core.util.elva.parser;

import java.io.IOException;
import java.io.InputStream;
import javax.xml.parsers.SAXParser;
import javax.xml.parsers.SAXParserFactory;
import net.aihelp.core.util.elva.Context;
import org.xml.sax.Attributes;
import org.xml.sax.SAXException;
import org.xml.sax.helpers.DefaultHandler;

/* JADX INFO: loaded from: classes6.dex */
public class ContextParser {
    private Context context;
    private final ContextHandler handler = new ContextHandler();
    private SAXParser parser = SAXParserFactory.newInstance().newSAXParser();

    private class ContextHandler extends DefaultHandler {
        private ContextHandler() {
        }

        @Override // org.xml.sax.helpers.DefaultHandler, org.xml.sax.ContentHandler
        public void startElement(String str, String str2, String str3, Attributes attributes) throws SAXException {
            if (str3.equals("set")) {
                ContextParser.this.context.property("predicate." + attributes.getValue("name"), attributes.getValue("value"));
                return;
            }
            if (str3.equals("bot")) {
                ContextParser.this.context.property("bot." + attributes.getValue("name"), attributes.getValue("value"));
            }
        }
    }

    public Context parse(InputStream inputStream) throws SAXException, IOException {
        parse(new Context(), inputStream);
        return this.context;
    }

    public void parse(Context context, InputStream inputStream) throws SAXException, IOException {
        this.context = context;
        this.parser.parse(inputStream, this.handler);
    }
}
