package net.minidev.json.reader;

import java.io.IOException;
import net.minidev.json.JSONStyle;

/* JADX INFO: loaded from: classes6.dex */
public interface JsonWriterI<T> {
    <E extends T> void writeJSONString(E e, Appendable appendable, JSONStyle jSONStyle) throws IOException;
}
