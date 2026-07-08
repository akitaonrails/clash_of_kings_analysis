package org.jboss.netty.handler.codec.http;

import java.nio.charset.Charset;
import java.util.Iterator;
import java.util.List;
import org.jboss.netty.util.CharsetUtil;

/* JADX INFO: loaded from: classes7.dex */
class HttpCodecUtil {
    static final byte COLON = 58;
    static final byte COMMA = 44;
    static final byte CR = 13;
    static final byte[] CRLF = {13, 10};
    static final Charset DEFAULT_CHARSET = CharsetUtil.UTF_8;
    static final byte DOUBLE_QUOTE = 34;
    static final byte EQUALS = 61;
    static final byte HT = 9;
    static final byte LF = 10;
    static final byte SEMICOLON = 59;
    static final byte SP = 32;

    private HttpCodecUtil() {
    }

    static void validateHeaderName(String str) {
        if (str == null) {
            throw new NullPointerException("name");
        }
        for (int i = 0; i < str.length(); i++) {
            char cCharAt = str.charAt(i);
            if (cCharAt > 127) {
                throw new IllegalArgumentException("name contains non-ascii character: " + str);
            }
            if (cCharAt != ' ' && cCharAt != ',' && cCharAt != '=' && cCharAt != ':' && cCharAt != ';') {
                switch (cCharAt) {
                    case '\t':
                    case '\n':
                    case 11:
                    case '\f':
                    case '\r':
                        break;
                    default:
                        break;
                }
            }
            throw new IllegalArgumentException("name contains one of the following prohibited characters: =,;: \\t\\r\\n\\v\\f: " + str);
        }
    }

    static void validateHeaderValue(String str) {
        if (str == null) {
            throw new NullPointerException("value");
        }
        char c = 0;
        for (int i = 0; i < str.length(); i++) {
            char cCharAt = str.charAt(i);
            if (cCharAt == 11) {
                throw new IllegalArgumentException("value contains a prohibited character '\\v': " + str);
            }
            if (cCharAt == '\f') {
                throw new IllegalArgumentException("value contains a prohibited character '\\f': " + str);
            }
            if (c != 0) {
                if (c == 1) {
                    if (cCharAt != '\n') {
                        throw new IllegalArgumentException("Only '\\n' is allowed after '\\r': " + str);
                    }
                    c = 2;
                } else if (c != 2) {
                    continue;
                } else {
                    if (cCharAt != '\t' && cCharAt != ' ') {
                        throw new IllegalArgumentException("Only ' ' and '\\t' are allowed after '\\n': " + str);
                    }
                    c = 0;
                }
            } else if (cCharAt == '\n') {
                c = 2;
            } else if (cCharAt == '\r') {
                c = 1;
            }
        }
        if (c == 0) {
            return;
        }
        throw new IllegalArgumentException("value must not end with '\\r' or '\\n':" + str);
    }

    static boolean isTransferEncodingChunked(HttpMessage httpMessage) {
        List<String> headers = httpMessage.getHeaders("Transfer-Encoding");
        if (headers.isEmpty()) {
            return false;
        }
        Iterator<String> it = headers.iterator();
        while (it.hasNext()) {
            if (it.next().equalsIgnoreCase("chunked")) {
                return true;
            }
        }
        return false;
    }
}
