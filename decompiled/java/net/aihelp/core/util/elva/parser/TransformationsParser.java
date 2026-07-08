package net.aihelp.core.util.elva.parser;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Iterator;
import java.util.LinkedList;
import java.util.List;
import java.util.Map;
import javax.xml.parsers.ParserConfigurationException;
import javax.xml.parsers.SAXParser;
import javax.xml.parsers.SAXParserFactory;
import net.aihelp.core.util.elva.config.ConfigException;
import net.aihelp.core.util.elva.config.TokenizerConfigStream;
import net.aihelp.core.util.elva.text.Tokenizer;
import net.aihelp.core.util.elva.text.Transformations;
import org.xml.sax.SAXException;

/* JADX INFO: loaded from: classes6.dex */
public class TransformationsParser {
    private SAXParser parser;
    private final SplitterHandler splitHandler;
    private final SubstitutionBuilder substBuilder;
    private final ReflectionHandler substHandler;

    public TransformationsParser() throws ParserConfigurationException, SAXException {
        SubstitutionBuilder substitutionBuilder = new SubstitutionBuilder();
        this.substBuilder = substitutionBuilder;
        this.substHandler = new ReflectionHandler(substitutionBuilder);
        this.splitHandler = new SplitterHandler();
        this.parser = SAXParserFactory.newInstance().newSAXParser();
    }

    private List<String> parseSplitters(InputStream inputStream) throws SAXException, IOException {
        this.splitHandler.clear();
        this.parser.parse(inputStream, this.splitHandler);
        return this.splitHandler.parsed();
    }

    private Map<String, Map<String, String>> parseSubstitutions(InputStream inputStream) throws SAXException, IOException {
        this.substBuilder.clear();
        this.parser.parse(inputStream, this.substHandler);
        return this.substBuilder.parsed();
    }

    private byte[] toByteArray(InputStream inputStream) throws IOException {
        LinkedList linkedList = new LinkedList();
        while (true) {
            int i = inputStream.read();
            if (i <= -1) {
                break;
            }
            linkedList.add(Byte.valueOf((byte) i));
        }
        byte[] bArr = new byte[linkedList.size()];
        Iterator it = linkedList.iterator();
        int i2 = 0;
        while (it.hasNext()) {
            bArr[i2] = ((Byte) it.next()).byteValue();
            i2++;
        }
        return bArr;
    }

    public Transformations parse(InputStream inputStream, InputStream inputStream2) throws SAXException, IOException, ConfigException {
        byte[] byteArray = toByteArray(inputStream);
        return new Transformations(parseSplitters(new ByteArrayInputStream(byteArray)), parseSubstitutions(inputStream2), new Tokenizer(new TokenizerConfigStream(new ByteArrayInputStream(byteArray))));
    }
}
