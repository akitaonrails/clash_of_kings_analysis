package net.sf.json;

import com.amazonaws.services.s3.internal.Constants;
import java.io.IOException;
import java.io.Writer;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public final class JSONNull implements JSON {
    private static JSONNull instance = new JSONNull();

    public int hashCode() {
        return 3392940;
    }

    @Override // net.sf.json.JSON
    public boolean isArray() {
        return false;
    }

    public static JSONNull getInstance() {
        return instance;
    }

    private JSONNull() {
    }

    public boolean equals(Object obj) {
        return obj == null || obj == this || obj == instance || ((obj instanceof JSONObject) && ((JSONObject) obj).isNullObject()) || Constants.NULL_VERSION_ID.equals(obj);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    @Override // net.sf.json.JSON, java.util.List, java.util.Collection
    public boolean isEmpty() throws NestableRuntimeException {
        throw new JSONException("Object is null");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    @Override // net.sf.json.JSON, java.util.List, java.util.Collection
    public int size() throws NestableRuntimeException {
        throw new JSONException("Object is null");
    }

    public String toString() {
        return Constants.NULL_VERSION_ID;
    }

    @Override // net.sf.json.JSON
    public String toString(int i) {
        return toString();
    }

    @Override // net.sf.json.JSON
    public String toString(int i, int i2) {
        StringBuffer stringBuffer = new StringBuffer();
        for (int i3 = 0; i3 < i2; i3++) {
            stringBuffer.append(' ');
        }
        stringBuffer.append(toString());
        return stringBuffer.toString();
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    @Override // net.sf.json.JSON
    public Writer write(Writer writer) throws NestableRuntimeException {
        try {
            writer.write(toString());
            return writer;
        } catch (IOException e) {
            throw new JSONException(e);
        }
    }
}
