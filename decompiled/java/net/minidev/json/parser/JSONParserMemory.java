package net.minidev.json.parser;

import com.nhn.android.naverlogin.connection.ResponseData;
import java.io.IOException;

/* JADX INFO: loaded from: classes6.dex */
abstract class JSONParserMemory extends JSONParserBase {
    protected int len;

    protected abstract void extractString(int i, int i2);

    protected abstract int indexOf(char c, int i);

    public JSONParserMemory(int i) {
        super(i);
    }

    @Override // net.minidev.json.parser.JSONParserBase
    protected void readNQString(boolean[] zArr) throws IOException {
        int i = this.pos;
        skipNQString(zArr);
        extractStringTrim(i, this.pos);
    }

    @Override // net.minidev.json.parser.JSONParserBase
    protected Object readNumber(boolean[] zArr) throws ParseException, IOException {
        int i = this.pos;
        read();
        skipDigits();
        if (this.c != '.' && this.c != 'E' && this.c != 'e') {
            skipSpace();
            if (this.c >= 0 && this.c < '~' && !zArr[this.c] && this.c != 26) {
                skipNQString(zArr);
                extractStringTrim(i, this.pos);
                if (!this.acceptNonQuote) {
                    throw new ParseException(this.pos, 1, this.xs);
                }
                return this.xs;
            }
            extractStringTrim(i, this.pos);
            return parseNumber(this.xs);
        }
        if (this.c == '.') {
            read();
            skipDigits();
        }
        if (this.c != 'E' && this.c != 'e') {
            skipSpace();
            if (this.c >= 0 && this.c < '~' && !zArr[this.c] && this.c != 26) {
                skipNQString(zArr);
                extractStringTrim(i, this.pos);
                if (!this.acceptNonQuote) {
                    throw new ParseException(this.pos, 1, this.xs);
                }
                return this.xs;
            }
            extractStringTrim(i, this.pos);
            return extractFloat();
        }
        this.sb.append('E');
        read();
        if (this.c == '+' || this.c == '-' || (this.c >= '0' && this.c <= '9')) {
            this.sb.append(this.c);
            read();
            skipDigits();
            skipSpace();
            if (this.c >= 0 && this.c < '~' && !zArr[this.c] && this.c != 26) {
                skipNQString(zArr);
                extractStringTrim(i, this.pos);
                if (!this.acceptNonQuote) {
                    throw new ParseException(this.pos, 1, this.xs);
                }
                return this.xs;
            }
            extractStringTrim(i, this.pos);
            return extractFloat();
        }
        skipNQString(zArr);
        extractStringTrim(i, this.pos);
        if (!this.acceptNonQuote) {
            throw new ParseException(this.pos, 1, this.xs);
        }
        if (!this.acceptLeadinZero) {
            checkLeadinZero();
        }
        return this.xs;
    }

    /* JADX WARN: Type inference failed for: r2v5, types: [char, java.lang.String] */
    @Override // net.minidev.json.parser.JSONParserBase
    protected void readString() throws ParseException, IOException {
        if (!this.acceptSimpleQuote && this.c == '\'') {
            if (this.acceptNonQuote) {
                readNQString(stopAll);
                return;
            }
            throw new ParseException(this.pos, 0, ResponseData.ResponseDataStat.valueOf(this.c));
        }
        int iIndexOf = indexOf(this.c, this.pos + 1);
        if (iIndexOf == -1) {
            throw new ParseException(this.len, 3, null);
        }
        extractString(this.pos + 1, iIndexOf);
        if (this.xs.indexOf(92) == -1) {
            checkControleChar();
            this.pos = iIndexOf;
            read();
        } else {
            this.sb.clear();
            readString2();
        }
    }

    protected void extractStringTrim(int i, int i2) {
        extractString(i, i2);
        this.xs = this.xs.trim();
    }
}
