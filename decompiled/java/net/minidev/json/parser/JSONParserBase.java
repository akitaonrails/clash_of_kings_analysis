package net.minidev.json.parser;

import com.google.firebase.database.core.ValidationPath;
import com.nhn.android.naverlogin.connection.ResponseData;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.BigInteger;
import kotlin.text.Typography;
import okio.internal.BufferKt;
import org.apache.commons.io.IOUtils;
import org.apache.commons.lang3.CharUtils;

/* JADX INFO: loaded from: classes6.dex */
abstract class JSONParserBase {
    public static final byte EOI = 26;
    protected static final char MAX_STOP = '~';
    protected static boolean[] stopAll;
    protected static boolean[] stopArray;
    protected static boolean[] stopKey;
    protected static boolean[] stopValue;
    protected static boolean[] stopX;
    protected final boolean acceptLeadinZero;
    protected final boolean acceptNaN;
    protected final boolean acceptNonQuote;
    protected final boolean acceptSimpleQuote;
    protected final boolean acceptUselessComma;
    protected char c;
    protected final boolean checkTaillingData;
    protected final boolean checkTaillingSpace;
    protected ContainerFactory containerFactory;
    protected ContentHandler handler;
    protected final boolean ignoreControlChar;
    protected int pos;
    protected final MSB sb = new MSB(15);
    protected final boolean useHiPrecisionFloat;
    protected final boolean useIntegerStorage;
    protected Object xo;
    protected String xs;

    protected abstract void read() throws IOException;

    protected abstract void readNQString(boolean[] zArr) throws IOException;

    protected abstract void readNoEnd() throws ParseException, IOException;

    protected abstract Object readNumber(boolean[] zArr) throws ParseException, IOException;

    abstract void readS() throws IOException;

    protected abstract void readString() throws ParseException, IOException;

    static {
        boolean[] zArr = new boolean[126];
        stopAll = zArr;
        boolean[] zArr2 = new boolean[126];
        stopArray = zArr2;
        boolean[] zArr3 = new boolean[126];
        stopKey = zArr3;
        boolean[] zArr4 = new boolean[126];
        stopValue = zArr4;
        boolean[] zArr5 = new boolean[126];
        stopX = zArr5;
        zArr3[26] = true;
        zArr3[58] = true;
        zArr4[26] = true;
        zArr4[125] = true;
        zArr4[44] = true;
        zArr2[26] = true;
        zArr2[93] = true;
        zArr2[44] = true;
        zArr5[26] = true;
        zArr[58] = true;
        zArr[44] = true;
        zArr[26] = true;
        zArr[125] = true;
        zArr[93] = true;
    }

    public JSONParserBase(int i) {
        this.acceptNaN = (i & 4) > 0;
        this.acceptNonQuote = (i & 2) > 0;
        this.acceptSimpleQuote = (i & 1) > 0;
        this.ignoreControlChar = (i & 8) > 0;
        this.useIntegerStorage = (i & 16) > 0;
        this.acceptLeadinZero = (i & 32) > 0;
        this.acceptUselessComma = (i & 64) > 0;
        this.useHiPrecisionFloat = (i & 128) > 0;
        this.checkTaillingData = (i & ValidationPath.MAX_PATH_LENGTH_BYTES) == 0;
        this.checkTaillingSpace = (i & 512) == 0;
    }

    /* JADX WARN: Type inference failed for: r3v1, types: [char, java.lang.String] */
    public void checkControleChar() throws ParseException {
        if (this.ignoreControlChar) {
            return;
        }
        int length = this.xs.length();
        for (int i = 0; i < length; i++) {
            ?? CharAt = this.xs.charAt(i);
            if (CharAt >= 0) {
                if (CharAt <= 31) {
                    throw new ParseException(this.pos + i, 0, ResponseData.ResponseDataStat.valueOf(CharAt));
                }
                if (CharAt == 127) {
                    throw new ParseException(this.pos + i, 0, ResponseData.ResponseDataStat.valueOf(CharAt));
                }
            }
        }
    }

    public void checkLeadinZero() throws ParseException {
        int length = this.xs.length();
        if (length == 1) {
            return;
        }
        if (length == 2) {
            if (this.xs.equals("00")) {
                throw new ParseException(this.pos, 6, this.xs);
            }
            return;
        }
        char cCharAt = this.xs.charAt(0);
        char cCharAt2 = this.xs.charAt(1);
        if (cCharAt != '-') {
            if (cCharAt == '0' && cCharAt2 >= '0' && cCharAt2 <= '9') {
                throw new ParseException(this.pos, 6, this.xs);
            }
            return;
        }
        char cCharAt3 = this.xs.charAt(2);
        if (cCharAt2 == '0' && cCharAt3 >= '0' && cCharAt3 <= '9') {
            throw new ParseException(this.pos, 6, this.xs);
        }
    }

    protected Number extractFloat() throws ParseException {
        if (!this.acceptLeadinZero) {
            checkLeadinZero();
        }
        if (!this.useHiPrecisionFloat) {
            return Float.valueOf(Float.parseFloat(this.xs));
        }
        if (this.xs.length() > 18) {
            return new BigDecimal(this.xs);
        }
        return Double.valueOf(Double.parseDouble(this.xs));
    }

    /* JADX WARN: Type inference failed for: r1v0, types: [char, java.lang.String] */
    protected Object parse(ContainerFactory containerFactory, ContentHandler contentHandler) throws ParseException {
        this.containerFactory = containerFactory;
        this.handler = contentHandler;
        try {
            read();
            contentHandler.startJSON();
            Object main = readMain(stopX);
            contentHandler.endJSON();
            if (this.checkTaillingData) {
                if (!this.checkTaillingSpace) {
                    skipSpace();
                }
                if (this.c != 26) {
                    throw new ParseException(this.pos - 1, 1, ResponseData.ResponseDataStat.valueOf(this.c));
                }
            }
            this.xs = null;
            this.xo = null;
            return main;
        } catch (IOException e) {
            throw new ParseException(this.pos, e);
        }
    }

    protected Number parseNumber(String str) throws ParseException {
        int i;
        int i2;
        boolean z;
        int length = str.length();
        boolean z2 = false;
        if (str.charAt(0) == '-') {
            if (!this.acceptLeadinZero && length >= 3 && str.charAt(1) == '0') {
                throw new ParseException(this.pos, 6, str);
            }
            i = 20;
            i2 = 1;
            z = true;
        } else {
            if (!this.acceptLeadinZero && length >= 2 && str.charAt(0) == '0') {
                throw new ParseException(this.pos, 6, str);
            }
            i = 19;
            i2 = 0;
            z = false;
        }
        if (length >= i) {
            if (length > i) {
                return new BigInteger(str, 10);
            }
            length--;
            z2 = true;
        }
        long jCharAt = 0;
        while (i2 < length) {
            jCharAt = (jCharAt * 10) + ((long) ('0' - str.charAt(i2)));
            i2++;
        }
        if (z2) {
            if (jCharAt <= BufferKt.OVERFLOW_ZONE) {
                if (jCharAt >= BufferKt.OVERFLOW_ZONE) {
                    if (z) {
                    }
                }
                return new BigInteger(str, 10);
            }
            jCharAt = (jCharAt * 10) + ((long) ('0' - str.charAt(i2)));
        }
        if (z) {
            if (this.useIntegerStorage && jCharAt >= -2147483648L) {
                return Integer.valueOf((int) jCharAt);
            }
            return Long.valueOf(jCharAt);
        }
        long j = -jCharAt;
        if (this.useIntegerStorage && j <= 2147483647L) {
            return Integer.valueOf((int) j);
        }
        return Long.valueOf(j);
    }

    /* JADX WARN: Code restructure failed: missing block: B:19:0x0033, code lost:
    
        if (r3 == ':') goto L48;
     */
    /* JADX WARN: Code restructure failed: missing block: B:21:0x0037, code lost:
    
        if (r3 == ']') goto L49;
     */
    /* JADX WARN: Code restructure failed: missing block: B:23:0x003b, code lost:
    
        if (r3 == '}') goto L50;
     */
    /* JADX WARN: Code restructure failed: missing block: B:25:0x0047, code lost:
    
        if (r2 == false) goto L31;
     */
    /* JADX WARN: Code restructure failed: missing block: B:27:0x004b, code lost:
    
        if (r6.acceptUselessComma == false) goto L29;
     */
    /* JADX WARN: Code restructure failed: missing block: B:30:0x005b, code lost:
    
        throw new net.minidev.json.parser.ParseException(r6.pos, 0, com.nhn.android.naverlogin.connection.ResponseData.ResponseDataStat.valueOf(r6.c));
     */
    /* JADX WARN: Code restructure failed: missing block: B:31:0x005c, code lost:
    
        read();
        r6.handler.endArray();
     */
    /* JADX WARN: Code restructure failed: missing block: B:32:0x0064, code lost:
    
        return r0;
     */
    /* JADX WARN: Code restructure failed: missing block: B:34:0x0072, code lost:
    
        throw new net.minidev.json.parser.ParseException(r6.pos, 0, com.nhn.android.naverlogin.connection.ResponseData.ResponseDataStat.valueOf(r6.c));
     */
    /* JADX WARN: Type inference failed for: r3v2, types: [char, java.lang.String] */
    /* JADX WARN: Type inference failed for: r3v4, types: [char, java.lang.String] */
    /* JADX WARN: Type inference failed for: r3v6, types: [char, java.lang.String] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    protected java.util.List<java.lang.Object> readArray() throws net.minidev.json.parser.ParseException, java.io.IOException {
        /*
            r6 = this;
            net.minidev.json.parser.ContainerFactory r0 = r6.containerFactory
            java.util.List r0 = r0.createArrayContainer()
            char r1 = r6.c
            r2 = 91
            if (r1 != r2) goto L9e
            r6.read()
            net.minidev.json.parser.ContentHandler r1 = r6.handler
            r1.startArray()
            r1 = 0
        L15:
            r2 = 0
        L16:
            char r3 = r6.c
            r4 = 9
            if (r3 == r4) goto L99
            r4 = 10
            if (r3 == r4) goto L99
            r4 = 13
            if (r3 == r4) goto L99
            r4 = 26
            r5 = 1
            if (r3 == r4) goto L8d
            r4 = 32
            if (r3 == r4) goto L99
            r4 = 44
            if (r3 == r4) goto L73
            r4 = 58
            if (r3 == r4) goto L65
            r4 = 93
            if (r3 == r4) goto L47
            r2 = 125(0x7d, float:1.75E-43)
            if (r3 == r2) goto L65
            boolean[] r2 = net.minidev.json.parser.JSONParserBase.stopArray
            java.lang.Object r2 = r6.readMain(r2)
            r0.add(r2)
            goto L15
        L47:
            if (r2 == 0) goto L5c
            boolean r2 = r6.acceptUselessComma
            if (r2 == 0) goto L4e
            goto L5c
        L4e:
            net.minidev.json.parser.ParseException r0 = new net.minidev.json.parser.ParseException
            int r2 = r6.pos
            char r3 = r6.c
            com.nhn.android.naverlogin.connection.ResponseData$ResponseDataStat r3 = com.nhn.android.naverlogin.connection.ResponseData.ResponseDataStat.valueOf(r3)
            r0.<init>(r2, r1, r3)
            throw r0
        L5c:
            r6.read()
            net.minidev.json.parser.ContentHandler r1 = r6.handler
            r1.endArray()
            return r0
        L65:
            net.minidev.json.parser.ParseException r0 = new net.minidev.json.parser.ParseException
            int r2 = r6.pos
            char r3 = r6.c
            com.nhn.android.naverlogin.connection.ResponseData$ResponseDataStat r3 = com.nhn.android.naverlogin.connection.ResponseData.ResponseDataStat.valueOf(r3)
            r0.<init>(r2, r1, r3)
            throw r0
        L73:
            if (r2 == 0) goto L88
            boolean r2 = r6.acceptUselessComma
            if (r2 == 0) goto L7a
            goto L88
        L7a:
            net.minidev.json.parser.ParseException r0 = new net.minidev.json.parser.ParseException
            int r2 = r6.pos
            char r3 = r6.c
            com.nhn.android.naverlogin.connection.ResponseData$ResponseDataStat r3 = com.nhn.android.naverlogin.connection.ResponseData.ResponseDataStat.valueOf(r3)
            r0.<init>(r2, r1, r3)
            throw r0
        L88:
            r6.read()
            r2 = 1
            goto L16
        L8d:
            net.minidev.json.parser.ParseException r0 = new net.minidev.json.parser.ParseException
            int r1 = r6.pos
            int r1 = r1 - r5
            r2 = 3
            java.lang.String r3 = "EOF"
            r0.<init>(r1, r2, r3)
            throw r0
        L99:
            r6.read()
            goto L16
        L9e:
            java.lang.RuntimeException r0 = new java.lang.RuntimeException
            java.lang.String r1 = "Internal Error"
            r0.<init>(r1)
            throw r0
        */
        throw new UnsupportedOperationException("Method not decompiled: net.minidev.json.parser.JSONParserBase.readArray():java.util.List");
    }

    /* JADX WARN: Code restructure failed: missing block: B:48:0x00c9, code lost:
    
        throw new net.minidev.json.parser.ParseException(r3.pos, 0, com.nhn.android.naverlogin.connection.ResponseData.ResponseDataStat.valueOf(r3.c));
     */
    /* JADX WARN: Code restructure failed: missing block: B:65:0x0112, code lost:
    
        r4 = readNumber(r4);
        r3.xo = r4;
        r3.handler.primitive(r4);
     */
    /* JADX WARN: Code restructure failed: missing block: B:66:0x011f, code lost:
    
        return r3.xo;
     */
    /* JADX WARN: Type inference failed for: r1v4, types: [char, java.lang.String] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    protected java.lang.Object readMain(boolean[] r4) throws net.minidev.json.parser.ParseException, java.io.IOException {
        /*
            Method dump skipped, instruction units count: 386
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: net.minidev.json.parser.JSONParserBase.readMain(boolean[]):java.lang.Object");
    }

    /* JADX WARN: Code restructure failed: missing block: B:70:0x00fd, code lost:
    
        throw new net.minidev.json.parser.ParseException(r13.pos, 0, com.nhn.android.naverlogin.connection.ResponseData.ResponseDataStat.valueOf(r13.c));
     */
    /* JADX WARN: Type inference failed for: r3v1, types: [char, java.lang.String] */
    /* JADX WARN: Type inference failed for: r3v3, types: [char, java.lang.String] */
    /* JADX WARN: Type inference failed for: r3v5, types: [char, java.lang.String] */
    /* JADX WARN: Type inference failed for: r3v7, types: [char, java.lang.String] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    protected java.util.Map<java.lang.String, java.lang.Object> readObject() throws net.minidev.json.parser.ParseException, java.io.IOException {
        /*
            Method dump skipped, instruction units count: 286
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: net.minidev.json.parser.JSONParserBase.readObject():java.util.Map");
    }

    /* JADX WARN: Type inference failed for: r2v3, types: [char, java.lang.String] */
    protected void readString2() throws ParseException, IOException {
        char c = this.c;
        while (true) {
            read();
            char c2 = this.c;
            if (c2 == '\"' || c2 == '\'') {
                if (c == c2) {
                    read();
                    this.xs = this.sb.toString();
                    return;
                }
                this.sb.append(c2);
            } else if (c2 == '\\') {
                read();
                char c3 = this.c;
                if (c3 == '\"') {
                    this.sb.append(Typography.quote);
                } else if (c3 == '\'') {
                    this.sb.append('\'');
                } else if (c3 == '/') {
                    this.sb.append(IOUtils.DIR_SEPARATOR_UNIX);
                } else if (c3 == '\\') {
                    this.sb.append(IOUtils.DIR_SEPARATOR_WINDOWS);
                } else if (c3 == 'b') {
                    this.sb.append('\b');
                } else if (c3 == 'f') {
                    this.sb.append('\f');
                } else if (c3 == 'n') {
                    this.sb.append('\n');
                } else if (c3 == 'r') {
                    this.sb.append(CharUtils.CR);
                } else if (c3 == 'x') {
                    this.sb.append(readUnicode(2));
                } else if (c3 == 't') {
                    this.sb.append('\t');
                } else if (c3 == 'u') {
                    this.sb.append(readUnicode(4));
                }
            } else {
                if (c2 != 127) {
                    switch (c2) {
                        case 0:
                        case 1:
                        case 2:
                        case 3:
                        case 4:
                        case 5:
                        case 6:
                        case 7:
                        case '\b':
                        case '\t':
                        case '\n':
                        case 11:
                        case '\f':
                        case '\r':
                        case 14:
                        case 15:
                        case 16:
                        case 17:
                        case 18:
                        case 19:
                        case 20:
                        case 21:
                        case 22:
                        case 23:
                        case 24:
                        case 25:
                        case 27:
                        case 28:
                        case 29:
                        case 30:
                        case 31:
                            break;
                        case 26:
                            throw new ParseException(this.pos - 1, 3, null);
                        default:
                            this.sb.append(c2);
                            continue;
                    }
                }
                if (!this.ignoreControlChar) {
                    throw new ParseException(this.pos, 0, ResponseData.ResponseDataStat.valueOf(this.c));
                }
            }
        }
    }

    /* JADX WARN: Type inference failed for: r1v3, types: [char, java.lang.String] */
    protected char readUnicode(int i) throws ParseException, IOException {
        int i2;
        int i3 = 0;
        for (int i4 = 0; i4 < i; i4++) {
            int i5 = i3 * 16;
            read();
            char c = this.c;
            if (c <= '9' && c >= '0') {
                i2 = c - '0';
            } else if (c <= 'F' && c >= 'A') {
                i2 = c - '7';
            } else {
                if (c < 'a' || c > 'f') {
                    if (c == 26) {
                        throw new ParseException(this.pos, 3, "EOF");
                    }
                    throw new ParseException(this.pos, 4, ResponseData.ResponseDataStat.valueOf(this.c));
                }
                i2 = c - 'W';
            }
            i3 = i5 + i2;
        }
        return (char) i3;
    }

    protected void skipDigits() throws IOException {
        while (true) {
            char c = this.c;
            if (c < '0' || c > '9') {
                return;
            } else {
                readS();
            }
        }
    }

    protected void skipNQString(boolean[] zArr) throws IOException {
        while (true) {
            char c = this.c;
            if (c == 26) {
                return;
            }
            if (c >= 0 && c < '~' && zArr[c]) {
                return;
            } else {
                readS();
            }
        }
    }

    protected void skipSpace() throws IOException {
        while (true) {
            char c = this.c;
            if (c > ' ' || c == 26) {
                return;
            } else {
                readS();
            }
        }
    }

    public static class MSB {
        char[] b;
        int p = -1;

        public MSB(int i) {
            this.b = new char[i];
        }

        public void append(char c) {
            int i = this.p + 1;
            this.p = i;
            char[] cArr = this.b;
            if (cArr.length <= i) {
                char[] cArr2 = new char[(cArr.length * 2) + 1];
                System.arraycopy(cArr, 0, cArr2, 0, cArr.length);
                this.b = cArr2;
            }
            this.b[this.p] = c;
        }

        public void append(int i) {
            int i2 = this.p + 1;
            this.p = i2;
            char[] cArr = this.b;
            if (cArr.length <= i2) {
                char[] cArr2 = new char[(cArr.length * 2) + 1];
                System.arraycopy(cArr, 0, cArr2, 0, cArr.length);
                this.b = cArr2;
            }
            this.b[this.p] = (char) i;
        }

        public String toString() {
            return new String(this.b, 0, this.p + 1);
        }

        public void clear() {
            this.p = -1;
        }
    }
}
