package net.sf.json.util;

import com.nhn.android.naverlogin.connection.ResponseData;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import net.sf.json.JSONException;
import org.apache.commons.lang.StringUtils;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public abstract class JavaIdentifierTransformer {
    public static final JavaIdentifierTransformer CAMEL_CASE;
    public static final JavaIdentifierTransformer NOOP;
    public static final JavaIdentifierTransformer STRICT;
    public static final JavaIdentifierTransformer UNDERSCORE;
    public static final JavaIdentifierTransformer WHITESPACE;

    public abstract String transformToJavaIdentifier(String str);

    static {
        CAMEL_CASE = new CamelCaseJavaIdentifierTransformer();
        NOOP = new NoopJavaIdentifierTransformer();
        STRICT = new StrictJavaIdentifierTransformer();
        UNDERSCORE = new UnderscoreJavaIdentifierTransformer();
        WHITESPACE = new WhiteSpaceJavaIdentifierTransformer();
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    protected final String shaveOffNonJavaIdentifierStartChars(String str) throws NestableRuntimeException {
        String strSubstring = str;
        boolean z = false;
        while (!z) {
            if (Character.isJavaIdentifierStart(strSubstring.charAt(0))) {
                z = true;
            } else {
                strSubstring = strSubstring.substring(1);
                if (strSubstring.length() == 0) {
                    throw new JSONException(new StringBuffer("Can't convert '").append(str).append("' to a valid Java identifier").toString());
                }
            }
        }
        return strSubstring;
    }

    private static final class CamelCaseJavaIdentifierTransformer extends JavaIdentifierTransformer {
        private CamelCaseJavaIdentifierTransformer() {
        }

        /* JADX WARN: Multi-variable type inference failed */
        /* JADX WARN: Type inference failed for: r3v5, types: [char, com.nhn.android.naverlogin.connection.ResponseData$ResponseDataStat[]] */
        @Override // net.sf.json.util.JavaIdentifierTransformer
        public String transformToJavaIdentifier(String str) {
            if (str == null) {
                return null;
            }
            char[] charArray = shaveOffNonJavaIdentifierStartChars(str).toCharArray();
            StringBuffer stringBuffer = new StringBuffer();
            boolean z = false;
            for (int i = 0; i < charArray.length; i++) {
                if (!Character.isJavaIdentifierPart(charArray[i]) || Character.isWhitespace(charArray[i])) {
                    z = true;
                } else if (z) {
                    char c = charArray[i];
                    stringBuffer.append((char) ResponseData.ResponseDataStat.valuesCustom());
                    z = false;
                } else {
                    stringBuffer.append(charArray[i]);
                }
            }
            return stringBuffer.toString();
        }
    }

    private static final class NoopJavaIdentifierTransformer extends JavaIdentifierTransformer {
        @Override // net.sf.json.util.JavaIdentifierTransformer
        public String transformToJavaIdentifier(String str) {
            return str;
        }

        private NoopJavaIdentifierTransformer() {
        }
    }

    private static final class StrictJavaIdentifierTransformer extends JavaIdentifierTransformer {
        private StrictJavaIdentifierTransformer() {
        }

        /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
        @Override // net.sf.json.util.JavaIdentifierTransformer
        public String transformToJavaIdentifier(String str) throws NestableRuntimeException {
            throw new JSONException(new StringBuffer(JSONUtils.SINGLE_QUOTE).append(str).append("' is not a valid Java identifier.").toString());
        }
    }

    private static final class UnderscoreJavaIdentifierTransformer extends JavaIdentifierTransformer {
        private UnderscoreJavaIdentifierTransformer() {
        }

        @Override // net.sf.json.util.JavaIdentifierTransformer
        public String transformToJavaIdentifier(String str) {
            if (str == null) {
                return null;
            }
            char[] charArray = shaveOffNonJavaIdentifierStartChars(str).toCharArray();
            StringBuffer stringBuffer = new StringBuffer();
            boolean z = false;
            for (int i = 0; i < charArray.length; i++) {
                if (!Character.isJavaIdentifierPart(charArray[i]) || Character.isWhitespace(charArray[i])) {
                    z = true;
                } else {
                    if (z) {
                        stringBuffer.append(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
                        z = false;
                    }
                    stringBuffer.append(charArray[i]);
                }
            }
            if (stringBuffer.charAt(stringBuffer.length() - 1) == '_') {
                stringBuffer.deleteCharAt(stringBuffer.length() - 1);
            }
            return stringBuffer.toString();
        }
    }

    private static final class WhiteSpaceJavaIdentifierTransformer extends JavaIdentifierTransformer {
        private WhiteSpaceJavaIdentifierTransformer() {
        }

        @Override // net.sf.json.util.JavaIdentifierTransformer
        public String transformToJavaIdentifier(String str) {
            if (str == null) {
                return null;
            }
            char[] charArray = StringUtils.deleteWhitespace(shaveOffNonJavaIdentifierStartChars(str)).toCharArray();
            StringBuffer stringBuffer = new StringBuffer();
            for (int i = 0; i < charArray.length; i++) {
                if (Character.isJavaIdentifierPart(charArray[i])) {
                    stringBuffer.append(charArray[i]);
                }
            }
            return stringBuffer.toString();
        }
    }
}
