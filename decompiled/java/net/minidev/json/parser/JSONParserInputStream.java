package net.minidev.json.parser;

import java.io.IOException;
import java.io.InputStream;

/* JADX INFO: loaded from: classes6.dex */
class JSONParserInputStream extends JSONParserStream {
    private InputStream in;

    public JSONParserInputStream(int i) {
        super(i);
    }

    public Object parse(InputStream inputStream) throws ParseException {
        return parse(inputStream, ContainerFactory.FACTORY_SIMPLE, ContentHandlerDumy.HANDLER);
    }

    public Object parse(InputStream inputStream, ContainerFactory containerFactory) throws ParseException {
        return parse(inputStream, containerFactory, ContentHandlerDumy.HANDLER);
    }

    public Object parse(InputStream inputStream, ContainerFactory containerFactory, ContentHandler contentHandler) throws ParseException {
        this.in = inputStream;
        this.pos = -1;
        return super.parse(containerFactory, contentHandler);
    }

    @Override // net.minidev.json.parser.JSONParserBase
    protected void read() throws IOException {
        int i = this.in.read();
        this.c = i == -1 ? (char) 26 : (char) i;
        this.pos++;
    }

    @Override // net.minidev.json.parser.JSONParserBase
    protected void readS() throws IOException {
        this.sb.append(this.c);
        int i = this.in.read();
        if (i == -1) {
            this.c = (char) 26;
        } else {
            this.c = (char) i;
            this.pos++;
        }
    }

    @Override // net.minidev.json.parser.JSONParserBase
    protected void readNoEnd() throws ParseException, IOException {
        int i = this.in.read();
        if (i == -1) {
            throw new ParseException(this.pos - 1, 3, "EOF");
        }
        this.c = (char) i;
    }
}
