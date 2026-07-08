package net.sf.json.util;

import com.amazonaws.services.s3.internal.Constants;
import com.google.android.gms.ads.AdError;
import net.sf.json.JSONArray;
import net.sf.json.JSONException;
import net.sf.json.JSONNull;
import net.sf.json.JSONObject;
import net.sf.json.JsonConfig;
import net.sf.json.regexp.RegexpUtils;
import org.apache.commons.io.IOUtils;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public class JSONTokener {
    private int myIndex = 0;
    private String mySource;

    public static int dehexchar(char c) {
        if (c >= '0' && c <= '9') {
            return c - '0';
        }
        if (c >= 'A' && c <= 'F') {
            return c - '7';
        }
        if (c < 'a' || c > 'f') {
            return -1;
        }
        return c - 'W';
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONTokener(String str) throws NestableRuntimeException {
        String strTrim;
        if (str != null) {
            strTrim = str.trim();
        } else {
            strTrim = "";
        }
        if (strTrim.length() > 0) {
            char cCharAt = strTrim.charAt(0);
            char cCharAt2 = strTrim.charAt(strTrim.length() - 1);
            if (cCharAt == '[' && cCharAt2 != ']') {
                throw syntaxError("Found starting '[' but missing ']' at the end.");
            }
            if (cCharAt == '{' && cCharAt2 != '}') {
                throw syntaxError("Found starting '{' but missing '}' at the end.");
            }
        }
        this.mySource = strTrim;
    }

    public void back() {
        int i = this.myIndex;
        if (i > 0) {
            this.myIndex = i - 1;
        }
    }

    public int length() {
        String str = this.mySource;
        if (str == null) {
            return 0;
        }
        return str.length();
    }

    public boolean matches(String str) {
        return RegexpUtils.getMatcher(str).matches(this.mySource.substring(this.myIndex));
    }

    public boolean more() {
        return this.myIndex < this.mySource.length();
    }

    public char next() {
        if (!more()) {
            return (char) 0;
        }
        char cCharAt = this.mySource.charAt(this.myIndex);
        this.myIndex++;
        return cCharAt;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public char next(char c) throws NestableRuntimeException {
        char next = next();
        if (next == c) {
            return next;
        }
        throw syntaxError(new StringBuffer("Expected '").append(c).append("' and instead saw '").append(next).append("'.").toString());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public String next(int i) throws NestableRuntimeException {
        int i2 = this.myIndex;
        int i3 = i2 + i;
        if (i3 >= this.mySource.length()) {
            throw syntaxError("Substring bounds error");
        }
        this.myIndex += i;
        return this.mySource.substring(i2, i3);
    }

    public char nextClean() {
        char next;
        char next2;
        char next3;
        while (true) {
            next = next();
            if (next == '/') {
                char next4 = next();
                if (next4 == '*') {
                    while (true) {
                        char next5 = next();
                        if (next5 == 0) {
                            throw syntaxError("Unclosed comment.");
                        }
                        if (next5 == '*') {
                            if (next() == '/') {
                                break;
                            }
                            back();
                        }
                    }
                } else {
                    if (next4 != '/') {
                        back();
                        return IOUtils.DIR_SEPARATOR_UNIX;
                    }
                    do {
                        next2 = next();
                        if (next2 == '\n' || next2 == '\r') {
                            break;
                        }
                    } while (next2 != 0);
                }
            } else if (next == '#') {
                do {
                    next3 = next();
                    if (next3 == '\n' || next3 == '\r') {
                        break;
                    }
                } while (next3 != 0);
            } else if (next == 0 || next > ' ') {
                break;
            }
        }
        return next;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Code restructure failed: missing block: B:38:0x0084, code lost:
    
        throw syntaxError("Unterminated string");
     */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public java.lang.String nextString(char r6) throws org.apache.commons.lang.exception.NestableRuntimeException {
        /*
            r5 = this;
            java.lang.StringBuffer r0 = new java.lang.StringBuffer
            r0.<init>()
        L5:
            char r1 = r5.next()
            if (r1 == 0) goto L7e
            r2 = 10
            if (r1 == r2) goto L7e
            r3 = 13
            if (r1 == r3) goto L7e
            r4 = 92
            if (r1 == r4) goto L22
            if (r1 != r6) goto L1e
            java.lang.String r6 = r0.toString()
            return r6
        L1e:
            r0.append(r1)
            goto L5
        L22:
            char r1 = r5.next()
            r4 = 98
            if (r1 == r4) goto L78
            r4 = 102(0x66, float:1.43E-43)
            if (r1 == r4) goto L72
            r4 = 110(0x6e, float:1.54E-43)
            if (r1 == r4) goto L6e
            r2 = 114(0x72, float:1.6E-43)
            if (r1 == r2) goto L6a
            r2 = 120(0x78, float:1.68E-43)
            r3 = 16
            if (r1 == r2) goto L5c
            r2 = 116(0x74, float:1.63E-43)
            if (r1 == r2) goto L56
            r2 = 117(0x75, float:1.64E-43)
            if (r1 == r2) goto L48
            r0.append(r1)
            goto L5
        L48:
            r1 = 4
            java.lang.String r1 = r5.next(r1)
            int r1 = java.lang.Integer.parseInt(r1, r3)
            char r1 = (char) r1
            r0.append(r1)
            goto L5
        L56:
            r1 = 9
            r0.append(r1)
            goto L5
        L5c:
            r1 = 2
            java.lang.String r1 = r5.next(r1)
            int r1 = java.lang.Integer.parseInt(r1, r3)
            char r1 = (char) r1
            r0.append(r1)
            goto L5
        L6a:
            r0.append(r3)
            goto L5
        L6e:
            r0.append(r2)
            goto L5
        L72:
            r1 = 12
            r0.append(r1)
            goto L5
        L78:
            r1 = 8
            r0.append(r1)
            goto L5
        L7e:
            java.lang.String r6 = "Unterminated string"
            net.sf.json.JSONException r6 = r5.syntaxError(r6)
            throw r6
        */
        throw new UnsupportedOperationException("Method not decompiled: net.sf.json.util.JSONTokener.nextString(char):java.lang.String");
    }

    public String nextTo(char c) {
        char next;
        StringBuffer stringBuffer = new StringBuffer();
        while (true) {
            next = next();
            if (next == c || next == 0 || next == '\n' || next == '\r') {
                break;
            }
            stringBuffer.append(next);
        }
        if (next != 0) {
            back();
        }
        return stringBuffer.toString().trim();
    }

    public String nextTo(String str) {
        char next;
        StringBuffer stringBuffer = new StringBuffer();
        while (true) {
            next = next();
            if (str.indexOf(next) >= 0 || next == 0 || next == '\n' || next == '\r') {
                break;
            }
            stringBuffer.append(next);
        }
        if (next != 0) {
            back();
        }
        return stringBuffer.toString().trim();
    }

    public Object nextValue() {
        return nextValue(new JsonConfig());
    }

    public Object nextValue(JsonConfig jsonConfig) {
        char cNextClean = nextClean();
        if (cNextClean == '\"' || cNextClean == '\'') {
            return nextString(cNextClean);
        }
        if (cNextClean == '[') {
            back();
            return JSONArray.fromObject(this, jsonConfig);
        }
        if (cNextClean == '{') {
            back();
            return JSONObject.fromObject(this, jsonConfig);
        }
        StringBuffer stringBuffer = new StringBuffer();
        char next = cNextClean;
        while (next >= ' ' && ",:]}/\\\"[{;=#".indexOf(next) < 0) {
            stringBuffer.append(next);
            next = next();
        }
        back();
        String strTrim = stringBuffer.toString().trim();
        if (strTrim.equals("")) {
            throw syntaxError("Missing value.");
        }
        if (strTrim.equalsIgnoreCase("true")) {
            return Boolean.TRUE;
        }
        if (strTrim.equalsIgnoreCase("false")) {
            return Boolean.FALSE;
        }
        if (strTrim.equals(Constants.NULL_VERSION_ID) || (jsonConfig.isJavascriptCompliant() && strTrim.equals(AdError.UNDEFINED_DOMAIN))) {
            return JSONNull.getInstance();
        }
        if ((cNextClean >= '0' && cNextClean <= '9') || cNextClean == '.' || cNextClean == '-' || cNextClean == '+') {
            if (cNextClean == '0') {
                try {
                    if (strTrim.length() > 2 && (strTrim.charAt(1) == 'x' || strTrim.charAt(1) == 'X')) {
                        return new Integer(Integer.parseInt(strTrim.substring(2), 16));
                    }
                    return new Integer(Integer.parseInt(strTrim, 8));
                } catch (Exception unused) {
                }
            }
            try {
                try {
                    try {
                        return new Integer(strTrim);
                    } catch (Exception unused2) {
                        return new Long(strTrim);
                    }
                } catch (Exception unused3) {
                    return strTrim;
                }
            } catch (Exception unused4) {
                return new Double(strTrim);
            }
        }
        if (JSONUtils.isFunctionHeader(strTrim) || JSONUtils.isFunction(strTrim)) {
            return strTrim;
        }
        char cPeek = peek();
        if (cPeek == ',' || cPeek == '[' || cPeek == ']' || cPeek == '{' || cPeek == '}') {
            throw new JSONException(new StringBuffer("Unquotted string '").append(strTrim).append(JSONUtils.SINGLE_QUOTE).toString());
        }
        return strTrim;
    }

    public char peek() {
        if (more()) {
            return this.mySource.charAt(this.myIndex);
        }
        return (char) 0;
    }

    public void reset() {
        this.myIndex = 0;
    }

    public void skipPast(String str) {
        int iIndexOf = this.mySource.indexOf(str, this.myIndex);
        this.myIndex = iIndexOf;
        if (iIndexOf < 0) {
            this.myIndex = this.mySource.length();
        } else {
            this.myIndex = iIndexOf + str.length();
        }
    }

    public char skipTo(char c) {
        char next;
        int i = this.myIndex;
        do {
            next = next();
            if (next == 0) {
                this.myIndex = i;
                return next;
            }
        } while (next != c);
        back();
        return next;
    }

    public JSONException syntaxError(String str) {
        return new JSONException(new StringBuffer().append(str).append(toString()).toString());
    }

    public String toString() {
        return new StringBuffer(" at character ").append(this.myIndex).append(" of ").append(this.mySource).toString();
    }
}
