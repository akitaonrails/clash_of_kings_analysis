package org.apache.http.message;

import com.amazon.identity.auth.map.device.token.MAPCookie;
import java.util.ArrayList;
import org.apache.http.HeaderElement;
import org.apache.http.NameValuePair;
import org.apache.http.ParseException;
import org.apache.http.protocol.HTTP;
import org.apache.http.util.Args;
import org.apache.http.util.CharArrayBuffer;

/* JADX INFO: loaded from: classes7.dex */
public class BasicHeaderValueParser implements HeaderValueParser {
    private static final char PARAM_DELIMITER = ';';

    @Deprecated
    public static final BasicHeaderValueParser DEFAULT = new BasicHeaderValueParser();
    public static final BasicHeaderValueParser INSTANCE = new BasicHeaderValueParser();
    private static final char ELEM_DELIMITER = ',';
    private static final char[] ALL_DELIMITERS = {';', ELEM_DELIMITER};

    public static HeaderElement[] parseElements(String str, HeaderValueParser headerValueParser) throws ParseException {
        Args.notNull(str, MAPCookie.KEY_VALUE);
        CharArrayBuffer charArrayBuffer = new CharArrayBuffer(str.length());
        charArrayBuffer.append(str);
        ParserCursor parserCursor = new ParserCursor(0, str.length());
        if (headerValueParser == null) {
            headerValueParser = INSTANCE;
        }
        return headerValueParser.parseElements(charArrayBuffer, parserCursor);
    }

    @Override // org.apache.http.message.HeaderValueParser
    public HeaderElement[] parseElements(CharArrayBuffer charArrayBuffer, ParserCursor parserCursor) {
        Args.notNull(charArrayBuffer, "Char array buffer");
        Args.notNull(parserCursor, "Parser cursor");
        ArrayList arrayList = new ArrayList();
        while (!parserCursor.atEnd()) {
            HeaderElement headerElement = parseHeaderElement(charArrayBuffer, parserCursor);
            if (headerElement.getName().length() != 0 || headerElement.getValue() != null) {
                arrayList.add(headerElement);
            }
        }
        return (HeaderElement[]) arrayList.toArray(new HeaderElement[arrayList.size()]);
    }

    public static HeaderElement parseHeaderElement(String str, HeaderValueParser headerValueParser) throws ParseException {
        Args.notNull(str, MAPCookie.KEY_VALUE);
        CharArrayBuffer charArrayBuffer = new CharArrayBuffer(str.length());
        charArrayBuffer.append(str);
        ParserCursor parserCursor = new ParserCursor(0, str.length());
        if (headerValueParser == null) {
            headerValueParser = INSTANCE;
        }
        return headerValueParser.parseHeaderElement(charArrayBuffer, parserCursor);
    }

    @Override // org.apache.http.message.HeaderValueParser
    public HeaderElement parseHeaderElement(CharArrayBuffer charArrayBuffer, ParserCursor parserCursor) {
        Args.notNull(charArrayBuffer, "Char array buffer");
        Args.notNull(parserCursor, "Parser cursor");
        NameValuePair nameValuePair = parseNameValuePair(charArrayBuffer, parserCursor);
        return createHeaderElement(nameValuePair.getName(), nameValuePair.getValue(), (parserCursor.atEnd() || charArrayBuffer.charAt(parserCursor.getPos() + (-1)) == ',') ? null : parseParameters(charArrayBuffer, parserCursor));
    }

    protected HeaderElement createHeaderElement(String str, String str2, NameValuePair[] nameValuePairArr) {
        return new BasicHeaderElement(str, str2, nameValuePairArr);
    }

    public static NameValuePair[] parseParameters(String str, HeaderValueParser headerValueParser) throws ParseException {
        Args.notNull(str, MAPCookie.KEY_VALUE);
        CharArrayBuffer charArrayBuffer = new CharArrayBuffer(str.length());
        charArrayBuffer.append(str);
        ParserCursor parserCursor = new ParserCursor(0, str.length());
        if (headerValueParser == null) {
            headerValueParser = INSTANCE;
        }
        return headerValueParser.parseParameters(charArrayBuffer, parserCursor);
    }

    @Override // org.apache.http.message.HeaderValueParser
    public NameValuePair[] parseParameters(CharArrayBuffer charArrayBuffer, ParserCursor parserCursor) {
        Args.notNull(charArrayBuffer, "Char array buffer");
        Args.notNull(parserCursor, "Parser cursor");
        int pos = parserCursor.getPos();
        int upperBound = parserCursor.getUpperBound();
        while (pos < upperBound && HTTP.isWhitespace(charArrayBuffer.charAt(pos))) {
            pos++;
        }
        parserCursor.updatePos(pos);
        if (parserCursor.atEnd()) {
            return new NameValuePair[0];
        }
        ArrayList arrayList = new ArrayList();
        while (!parserCursor.atEnd()) {
            arrayList.add(parseNameValuePair(charArrayBuffer, parserCursor));
            if (charArrayBuffer.charAt(parserCursor.getPos() - 1) == ',') {
                break;
            }
        }
        return (NameValuePair[]) arrayList.toArray(new NameValuePair[arrayList.size()]);
    }

    public static NameValuePair parseNameValuePair(String str, HeaderValueParser headerValueParser) throws ParseException {
        Args.notNull(str, MAPCookie.KEY_VALUE);
        CharArrayBuffer charArrayBuffer = new CharArrayBuffer(str.length());
        charArrayBuffer.append(str);
        ParserCursor parserCursor = new ParserCursor(0, str.length());
        if (headerValueParser == null) {
            headerValueParser = INSTANCE;
        }
        return headerValueParser.parseNameValuePair(charArrayBuffer, parserCursor);
    }

    @Override // org.apache.http.message.HeaderValueParser
    public NameValuePair parseNameValuePair(CharArrayBuffer charArrayBuffer, ParserCursor parserCursor) {
        return parseNameValuePair(charArrayBuffer, parserCursor, ALL_DELIMITERS);
    }

    private static boolean isOneOf(char c, char[] cArr) {
        if (cArr != null) {
            for (char c2 : cArr) {
                if (c == c2) {
                    return true;
                }
            }
        }
        return false;
    }

    /* JADX WARN: Code restructure failed: missing block: B:12:0x002e, code lost:
    
        r5 = false;
     */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public org.apache.http.NameValuePair parseNameValuePair(org.apache.http.util.CharArrayBuffer r13, org.apache.http.message.ParserCursor r14, char[] r15) {
        /*
            r12 = this;
            java.lang.String r0 = "Char array buffer"
            org.apache.http.util.Args.notNull(r13, r0)
            java.lang.String r0 = "Parser cursor"
            org.apache.http.util.Args.notNull(r14, r0)
            int r0 = r14.getPos()
            int r1 = r14.getPos()
            int r2 = r14.getUpperBound()
        L16:
            r3 = 1
            r4 = 0
            if (r0 >= r2) goto L2e
            char r5 = r13.charAt(r0)
            r6 = 61
            if (r5 != r6) goto L23
            goto L2e
        L23:
            boolean r5 = isOneOf(r5, r15)
            if (r5 == 0) goto L2b
            r5 = 1
            goto L2f
        L2b:
            int r0 = r0 + 1
            goto L16
        L2e:
            r5 = 0
        L2f:
            if (r0 != r2) goto L37
            java.lang.String r1 = r13.substringTrimmed(r1, r2)
            r5 = 1
            goto L3d
        L37:
            java.lang.String r1 = r13.substringTrimmed(r1, r0)
            int r0 = r0 + 1
        L3d:
            if (r5 == 0) goto L48
            r14.updatePos(r0)
            r13 = 0
            org.apache.http.NameValuePair r13 = r12.createNameValuePair(r1, r13)
            return r13
        L48:
            r6 = r0
            r7 = 0
            r8 = 0
        L4b:
            r9 = 34
            if (r6 >= r2) goto L72
            char r10 = r13.charAt(r6)
            if (r10 != r9) goto L59
            if (r7 != 0) goto L59
            r8 = r8 ^ 1
        L59:
            if (r8 != 0) goto L64
            if (r7 != 0) goto L64
            boolean r11 = isOneOf(r10, r15)
            if (r11 == 0) goto L64
            goto L73
        L64:
            if (r7 == 0) goto L68
        L66:
            r7 = 0
            goto L6f
        L68:
            if (r8 == 0) goto L66
            r7 = 92
            if (r10 != r7) goto L66
            r7 = 1
        L6f:
            int r6 = r6 + 1
            goto L4b
        L72:
            r3 = r5
        L73:
            if (r0 >= r6) goto L82
            char r15 = r13.charAt(r0)
            boolean r15 = org.apache.http.protocol.HTTP.isWhitespace(r15)
            if (r15 == 0) goto L82
            int r0 = r0 + 1
            goto L73
        L82:
            r15 = r6
        L83:
            if (r15 <= r0) goto L94
            int r2 = r15 + (-1)
            char r2 = r13.charAt(r2)
            boolean r2 = org.apache.http.protocol.HTTP.isWhitespace(r2)
            if (r2 == 0) goto L94
            int r15 = r15 + (-1)
            goto L83
        L94:
            int r2 = r15 - r0
            r4 = 2
            if (r2 < r4) goto Lab
            char r2 = r13.charAt(r0)
            if (r2 != r9) goto Lab
            int r2 = r15 + (-1)
            char r2 = r13.charAt(r2)
            if (r2 != r9) goto Lab
            int r0 = r0 + 1
            int r15 = r15 + (-1)
        Lab:
            java.lang.String r13 = r13.substring(r0, r15)
            if (r3 == 0) goto Lb3
            int r6 = r6 + 1
        Lb3:
            r14.updatePos(r6)
            org.apache.http.NameValuePair r13 = r12.createNameValuePair(r1, r13)
            return r13
        */
        throw new UnsupportedOperationException("Method not decompiled: org.apache.http.message.BasicHeaderValueParser.parseNameValuePair(org.apache.http.util.CharArrayBuffer, org.apache.http.message.ParserCursor, char[]):org.apache.http.NameValuePair");
    }

    protected NameValuePair createNameValuePair(String str, String str2) {
        return new BasicNameValuePair(str, str2);
    }
}
