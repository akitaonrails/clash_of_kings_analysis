package net.minidev.json.parser;

/* JADX INFO: loaded from: classes6.dex */
class JSONParserByteArray extends JSONParserMemory {
    private byte[] in;

    public JSONParserByteArray(int i) {
        super(i);
    }

    public Object parse(byte[] bArr) throws ParseException {
        return parse(bArr, ContainerFactory.FACTORY_SIMPLE, ContentHandlerDumy.HANDLER);
    }

    public Object parse(byte[] bArr, ContainerFactory containerFactory) throws ParseException {
        return parse(bArr, containerFactory, ContentHandlerDumy.HANDLER);
    }

    public Object parse(byte[] bArr, ContainerFactory containerFactory, ContentHandler contentHandler) throws ParseException {
        this.in = bArr;
        this.len = bArr.length;
        this.pos = -1;
        return parse(containerFactory, contentHandler);
    }

    public Object parse(byte[] bArr, int i, int i2, ContainerFactory containerFactory, ContentHandler contentHandler) throws ParseException {
        this.in = bArr;
        this.len = i2;
        this.pos = i - 1;
        return parse(containerFactory, contentHandler);
    }

    @Override // net.minidev.json.parser.JSONParserMemory
    protected void extractString(int i, int i2) {
        this.xs = new String(this.in, i, i2 - i);
    }

    @Override // net.minidev.json.parser.JSONParserMemory
    protected int indexOf(char c, int i) {
        int i2 = i;
        while (i < this.len) {
            if (this.in[i2] == ((byte) c)) {
                return i2;
            }
            i2++;
        }
        return -1;
    }

    @Override // net.minidev.json.parser.JSONParserBase
    protected void read() {
        int i = this.pos + 1;
        this.pos = i;
        if (i >= this.len) {
            this.c = (char) 26;
        } else {
            this.c = (char) this.in[this.pos];
        }
    }

    @Override // net.minidev.json.parser.JSONParserBase
    protected void readS() {
        int i = this.pos + 1;
        this.pos = i;
        if (i >= this.len) {
            this.c = (char) 26;
        } else {
            this.c = (char) this.in[this.pos];
        }
    }

    @Override // net.minidev.json.parser.JSONParserBase
    protected void readNoEnd() throws ParseException {
        int i = this.pos + 1;
        this.pos = i;
        if (i >= this.len) {
            this.c = (char) 26;
            throw new ParseException(this.pos - 1, 3, "EOF");
        }
        this.c = (char) this.in[this.pos];
    }
}
