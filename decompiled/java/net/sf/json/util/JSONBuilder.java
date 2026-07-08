package net.sf.json.util;

import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.io.IOException;
import java.io.Writer;
import net.sf.json.JSONException;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public class JSONBuilder {
    private static final int MAXDEPTH = 20;
    private boolean comma = false;
    protected char mode = 'i';
    private char[] stack = new char[20];
    private int top = 0;
    protected Writer writer;

    public JSONBuilder(Writer writer) {
        this.writer = writer;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private JSONBuilder append(String str) throws NestableRuntimeException {
        if (str == null) {
            throw new JSONException("Null pointer");
        }
        char c = this.mode;
        if (c == 'o' || c == 'a') {
            try {
                if (this.comma && c == 'a') {
                    this.writer.write(44);
                }
                this.writer.write(str);
                if (this.mode == 'o') {
                    this.mode = 'k';
                }
                this.comma = true;
                return this;
            } catch (IOException e) {
                throw new JSONException(e);
            }
        }
        throw new JSONException("Value out of sequence.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONBuilder array() throws NestableRuntimeException {
        char c = this.mode;
        if (c == 'i' || c == 'o' || c == 'a') {
            push('a');
            append("[");
            this.comma = false;
            return this;
        }
        throw new JSONException("Misplaced array.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private JSONBuilder end(char c, char c2) throws NestableRuntimeException {
        if (this.mode != c) {
            throw new JSONException(c == 'o' ? "Misplaced endObject." : "Misplaced endArray.");
        }
        pop(c);
        try {
            this.writer.write(c2);
            this.comma = true;
            return this;
        } catch (IOException e) {
            throw new JSONException(e);
        }
    }

    public JSONBuilder endArray() {
        return end('a', ']');
    }

    public JSONBuilder endObject() {
        return end('k', DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONBuilder key(String str) throws NestableRuntimeException {
        if (str == null) {
            throw new JSONException("Null key.");
        }
        if (this.mode == 'k') {
            try {
                if (this.comma) {
                    this.writer.write(44);
                }
                this.writer.write(JSONUtils.quote(str));
                this.writer.write(58);
                this.comma = false;
                this.mode = 'o';
                return this;
            } catch (IOException e) {
                throw new JSONException(e);
            }
        }
        throw new JSONException("Misplaced key.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONBuilder object() throws NestableRuntimeException {
        if (this.mode == 'i') {
            this.mode = 'o';
        }
        char c = this.mode;
        if (c == 'o' || c == 'a') {
            append("{");
            push('k');
            this.comma = false;
            return this;
        }
        throw new JSONException("Misplaced object.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private void pop(char c) throws NestableRuntimeException {
        int i = this.top;
        if (i > 0) {
            char[] cArr = this.stack;
            if (cArr[i - 1] == c) {
                int i2 = i - 1;
                this.top = i2;
                this.mode = i2 == 0 ? 'd' : cArr[i - 2];
                return;
            }
        }
        throw new JSONException("Nesting error.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private void push(char c) throws NestableRuntimeException {
        int i = this.top;
        if (i >= 20) {
            throw new JSONException("Nesting too deep.");
        }
        this.stack[i] = c;
        this.mode = c;
        this.top = i + 1;
    }

    public JSONBuilder value(boolean z) {
        return append(z ? "true" : "false");
    }

    public JSONBuilder value(double d) {
        return value(new Double(d));
    }

    public JSONBuilder value(long j) {
        return append(Long.toString(j));
    }

    public JSONBuilder value(Object obj) {
        return append(JSONUtils.valueToString(obj));
    }
}
