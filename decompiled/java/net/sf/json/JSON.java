package net.sf.json;

import java.io.Serializable;
import java.io.Writer;

/* JADX INFO: loaded from: classes6.dex */
public interface JSON extends Serializable {
    boolean isArray();

    boolean isEmpty();

    int size();

    String toString(int i);

    String toString(int i, int i2);

    Writer write(Writer writer);
}
